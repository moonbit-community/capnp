#!/usr/bin/env python3
import pathlib
import struct
import subprocess


ROOT = pathlib.Path(__file__).resolve().parents[1]
SCHEMA = ROOT / "test" / "category_fixtures.capnp"
OUTPUT = ROOT / "test" / "generated_category_fixtures_test.mbt"


def run_convert(type_name: str, text_input: str) -> bytes:
    cmd = ["capnp", "convert", "text:binary", str(SCHEMA), type_name]
    try:
        completed = subprocess.run(
            cmd,
            input=text_input.encode("utf-8"),
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            cwd=ROOT,
            check=True,
        )
    except FileNotFoundError as exc:
        raise SystemExit("capnp tool not found in PATH") from exc
    except subprocess.CalledProcessError as exc:
        stderr = exc.stderr.decode("utf-8", errors="replace").strip()
        raise SystemExit(f"capnp convert failed: {stderr}") from exc
    return completed.stdout


def escape_bytes(data: bytes) -> str:
    out = []
    for value in data:
        if value == 0x22:
            out.append("\\\"")
        elif value == 0x5C:
            out.append("\\\\")
        elif 0x20 <= value <= 0x7E:
            out.append(chr(value))
        else:
            out.append(f"\\x{value:02x}")
    return "".join(out)


def format_bytes_literal(data: bytes, indent: str = "  ") -> str:
    if len(data) <= 32:
        return f'{indent}let bytes : Bytes = b"{escape_bytes(data)}"\n'
    hex_values = [f"0x{value:02x}" for value in data]
    lines = []
    for i in range(0, len(hex_values), 12):
        chunk = ", ".join(hex_values[i : i + 12])
        if i + 12 < len(hex_values):
            chunk = f"{chunk},"
        lines.append(f"{indent}  {chunk}")
    joined = "\n".join(lines)
    return f"{indent}let bytes : Bytes = [\n{joined}\n{indent}]\n"


def render_fixture(name: str, data: bytes) -> str:
    literal = format_bytes_literal(data)
    return (
        "///|\n"
        f"fn {name}() -> Bytes {{\n"
        f"{literal}"
        "  bytes\n"
        "}\n"
    )


def parse_header(data: bytes) -> tuple[int, list[int]]:
    if len(data) < 8:
        raise ValueError("message too short for segment table")
    (segment_count_minus1,) = struct.unpack_from("<I", data, 0)
    segment_count = segment_count_minus1 + 1
    sizes = list(struct.unpack_from(f"<{segment_count}I", data, 4))
    header_size = 4 + segment_count * 4
    if segment_count % 2 == 0:
        header_size += 4
    return header_size, sizes


def decode_signed_30(value: int) -> int:
    if value & (1 << 29):
        return value | (~0x3FFFFFFF)
    return value


def parse_struct_pointer(word: int) -> tuple[int, int, int]:
    offset = decode_signed_30((word >> 2) & 0x3FFFFFFF)
    data_words = (word >> 32) & 0xFFFF
    ptr_words = (word >> 48) & 0xFFFF
    return offset, data_words, ptr_words


def parse_list_pointer(word: int) -> tuple[int, int, int]:
    offset = decode_signed_30((word >> 2) & 0x3FFFFFFF)
    element_size = (word >> 32) & 0x7
    size = (word >> 35) & 0x1FFFFFFF
    return offset, element_size, size


def encode_struct_pointer(offset: int, data_words: int, ptr_words: int) -> int:
    offset_word = offset & 0x3FFFFFFF
    return (offset_word << 2) | (data_words << 32) | (ptr_words << 48)


def encode_list_pointer(offset: int, element_size: int, size: int) -> int:
    offset_word = offset & 0x3FFFFFFF
    return 1 | (offset_word << 2) | (element_size << 32) | (size << 35)


def list_word_count(element_size: int, size: int) -> int:
    if element_size == 1:
        byte_count = (size + 7) // 8
    elif element_size == 2:
        byte_count = size
    elif element_size == 3:
        byte_count = size * 2
    elif element_size == 4:
        byte_count = size * 4
    elif element_size == 5:
        byte_count = size * 8
    elif element_size == 6:
        byte_count = size * 8
    else:
        raise ValueError(f"unsupported list element size: {element_size}")
    return (byte_count + 7) // 8


def make_difficult_backwards(data: bytes) -> bytes:
    header_size, sizes = parse_header(data)
    if len(sizes) != 1:
        raise ValueError("difficult fixture expects single-segment message")
    segment_bytes = data[header_size : header_size + sizes[0] * 8]

    root_word = struct.unpack_from("<Q", segment_bytes, 0)[0]
    root_offset, root_data_words, root_ptr_words = parse_struct_pointer(root_word)
    root_start_word = 1 + root_offset
    ptr_start_word = root_start_word + root_data_words
    if root_ptr_words != 4:
        raise ValueError("difficult fixture expects 4 pointer fields")

    pointers = []
    for i in range(root_ptr_words):
        word = struct.unpack_from("<Q", segment_bytes, (ptr_start_word + i) * 8)[0]
        pointers.append(word)

    name_offset, name_kind, name_size = parse_list_pointer(pointers[0])
    numbers_offset, numbers_kind, numbers_size = parse_list_pointer(pointers[1])
    child_offset, child_data_words, child_ptr_words = parse_struct_pointer(pointers[2])
    flags_offset, flags_kind, flags_size = parse_list_pointer(pointers[3])

    if child_ptr_words != 0:
        raise ValueError("child struct should not contain pointers")

    name_word = ptr_start_word + 0 + 1 + name_offset
    numbers_word = ptr_start_word + 1 + 1 + numbers_offset
    child_word = ptr_start_word + 2 + 1 + child_offset
    flags_word = ptr_start_word + 3 + 1 + flags_offset

    name_words = list_word_count(name_kind, name_size)
    numbers_words = list_word_count(numbers_kind, numbers_size)
    child_words = child_data_words + child_ptr_words
    flags_words = list_word_count(flags_kind, flags_size)

    name_bytes = segment_bytes[name_word * 8 : (name_word + name_words) * 8]
    numbers_bytes = segment_bytes[
        numbers_word * 8 : (numbers_word + numbers_words) * 8
    ]
    child_bytes = segment_bytes[child_word * 8 : (child_word + child_words) * 8]
    flags_bytes = segment_bytes[flags_word * 8 : (flags_word + flags_words) * 8]

    cursor = 1
    name_start = cursor
    cursor += name_words
    numbers_start = cursor
    cursor += numbers_words
    child_start = cursor
    cursor += child_words
    flags_start = cursor
    cursor += flags_words
    root_struct_start = cursor
    cursor += root_ptr_words

    total_words = cursor
    buf = bytearray(total_words * 8)

    root_pointer = encode_struct_pointer(
        root_struct_start - 1,
        0,
        root_ptr_words,
    )
    struct.pack_into("<Q", buf, 0, root_pointer)

    buf[name_start * 8 : (name_start + name_words) * 8] = name_bytes
    buf[numbers_start * 8 : (numbers_start + numbers_words) * 8] = numbers_bytes
    buf[child_start * 8 : (child_start + child_words) * 8] = child_bytes
    buf[flags_start * 8 : (flags_start + flags_words) * 8] = flags_bytes

    def write_ptr(index: int, word: int) -> None:
        struct.pack_into("<Q", buf, (root_struct_start + index) * 8, word)

    write_ptr(
        0,
        encode_list_pointer(
            name_start - (root_struct_start + 1),
            name_kind,
            name_size,
        ),
    )
    write_ptr(
        1,
        encode_list_pointer(
            numbers_start - (root_struct_start + 2),
            numbers_kind,
            numbers_size,
        ),
    )
    write_ptr(
        2,
        encode_struct_pointer(
            child_start - (root_struct_start + 3),
            child_data_words,
            child_ptr_words,
        ),
    )
    write_ptr(
        3,
        encode_list_pointer(
            flags_start - (root_struct_start + 4),
            flags_kind,
            flags_size,
        ),
    )

    header = struct.pack("<II", 0, total_words)
    return header + buf


def main() -> int:
    fixtures = [
        (
            "simple_bool_fixture",
            "SimpleBool",
            "(flag = true)",
            None,
        ),
        (
            "simple_int32_fixture",
            "SimpleInt32",
            "(value = -123456)",
            None,
        ),
        (
            "simple_uint64_fixture",
            "SimpleUInt64",
            "(value = 9000000000000000000)",
            None,
        ),
        (
            "simple_float64_fixture",
            "SimpleFloat64",
            "(value = -2.25)",
            None,
        ),
        (
            "medium_root_fixture",
            "MediumRoot",
            '(\n'
            '  name = "medium",\n'
            "  values = [10, -20, 30],\n"
            '  child = (value = 7, label = "child"),\n'
            '  children = [(value = 1, label = "one"), (value = 2, label = "two")]\n'
            ")",
            None,
        ),
        (
            "medium_list_fixture",
            "MediumListRoot",
            '(\n'
            '  items = [(value = -1, label = "a"), (value = 5, label = "bb")],\n'
            "  flags = [true, false, true, false]\n"
            ")",
            None,
        ),
        (
            "difficult_backwards_fixture",
            "DifficultRoot",
            '(\n'
            '  name = "difficult",\n'
            "  numbers = [1, 2, 300],\n"
            "  child = (value = -9),\n"
            "  flags = [true, false, true]\n"
            ")",
            make_difficult_backwards,
        ),
    ]

    contents = [
        "// Code generated by scripts/gen_category_fixtures.py; DO NOT EDIT.\n",
        "// Schema: test/category_fixtures.capnp\n",
        "\n",
    ]
    for name, type_name, text_input, transform in fixtures:
        data = run_convert(type_name, text_input)
        if transform is not None:
            data = transform(data)
        contents.append(render_fixture(name, data))
        contents.append("\n")

    OUTPUT.write_text("".join(contents).rstrip() + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
