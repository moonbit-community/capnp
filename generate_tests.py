#!/usr/bin/env python3
"""
Generate MoonBit test code from Cap'n Proto test fixtures.
This script creates test data, encodes it with capnp, base64 encodes it,
and generates MoonBit test code with embedded base64 data.
"""

import subprocess
import base64
import json


def generate_capnp_binary(json_data, schema_path, schema_type):
    """Use capnp convert to encode JSON to binary"""
    # Convert JSON to binary using capnp convert
    result = subprocess.run(
        ["capnp", "convert", "json:binary", schema_path, schema_type],
        input=json.dumps(json_data).encode("utf-8"),
        capture_output=True,
    )

    if result.returncode != 0:
        raise RuntimeError(
            f"capnp convert failed: {result.stderr.decode('utf-8', errors='replace')}"
        )

    return result.stdout


def encode_to_base64(binary_data):
    """Encode binary data to base64"""
    return base64.b64encode(binary_data).decode("utf-8")


class TestFixture:
    def __init__(
        self,
        name,
        category,
        json_data,
        schema_path,
        schema_type,
        expected_values=None,
        description="",
    ):
        self.name = name
        self.category = category
        self.json_data = json_data
        self.schema_path = schema_path
        self.schema_type = schema_type
        self.expected_values = expected_values or {}
        self.description = description

    def to_moonbit_test(self):
        """Generate MoonBit test code with base64 embedded data"""
        # Encode JSON -> Cap'n Proto binary -> base64
        binary = generate_capnp_binary(
            self.json_data, self.schema_path, self.schema_type
        )
        b64_data = encode_to_base64(binary)

        # Use base64 as single line (splitting causes parsing issues)
        b64_str = f'"{b64_data}"'

        # Generate the test code
        test_code = f'''///|
/// {self.description}
test "{self.name}" {{
  let binary = base64_decode({b64_str})
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {{
    let val = Decoder::decode_root(decoder)
    inspect(val)
  }} catch {{
    e => inspect(e.to_string())
  }}
}}
'''
        return test_code


# SIMPLE FIXTURES - Primitives and simple API usage
simple_fixtures = [
    TestFixture(
        name="primitives_all_types",
        category="simple",
        json_data={
            "boolField": True,
            "int8Field": -42,
            "int16Field": -1000,
            "int32Field": -100000,
            "int64Field": -10000000000,
            "uint8Field": 255,
            "uint16Field": 65535,
            "uint32Field": 4294967295,
            "uint64Field": 18446744073709551615,
            "float32Field": 3.14159,
            "float64Field": 3.141592653589793,
        },
        schema_path="test/schemas/capnp_e2e_test.capnp",
        schema_type="AllPrimitives",
        description="Test all primitive types with boundary values",
    ),
    TestFixture(
        name="simple_struct",
        category="simple",
        json_data={
            "name": "test string",
            "value": 123456,
        },
        schema_path="test/schemas/capnp_e2e_test.capnp",
        schema_type="Simple",
        description="Test simple struct with text and int64 fields",
    ),
    TestFixture(
        name="zero_values",
        category="simple",
        json_data={
            "boolField": False,
            "int8Field": 0,
            "int16Field": 0,
            "int32Field": 0,
            "int64Field": 0,
            "uint8Field": 0,
            "uint16Field": 0,
            "uint32Field": 0,
            "uint64Field": 0,
            "float32Field": 0.0,
            "float64Field": 0.0,
        },
        schema_path="test/schemas/capnp_e2e_test.capnp",
        schema_type="AllPrimitives",
        description="Test all primitive types with zero values",
    ),
]

# MIDDLE FIXTURES - Lists and nested structs
middle_fixtures = [
    TestFixture(
        name="list_of_uint8",
        category="middle",
        json_data={
            "bytes": [1, 2, 3, 4, 5],
        },
        schema_path="test/schemas/complex.capnp",
        schema_type="ListTest",
        description="Test list of uint8 (byte1) elements",
    ),
    TestFixture(
        name="list_of_int32",
        category="middle",
        json_data={
            "numbers": [10, 20, 30],
        },
        schema_path="test/schemas/complex.capnp",
        schema_type="ListTest",
        description="Test list of int32 (byte4) elements",
    ),
    TestFixture(
        name="list_of_text",
        category="middle",
        json_data={
            "strings": ["hello", "world"],
        },
        schema_path="test/schemas/complex.capnp",
        schema_type="ListTest",
        description="Test list of Text (pointer) elements",
    ),
    TestFixture(
        name="list_of_float64",
        category="middle",
        json_data={
            "floats": [1.1, 2.2, 3.3],
        },
        schema_path="test/schemas/complex.capnp",
        schema_type="ListTest",
        description="Test list of float64 (byte8) elements",
    ),
    TestFixture(
        name="nested_struct",
        category="middle",
        json_data={
            "inner": {
                "id": 123456789,
                "name": "nested name",
                "data": [0x01, 0x02, 0x03, 0x04],
                "value": 42.5,
            },
            "enum": "bar",
        },
        schema_path="test/schemas/complex.capnp",
        schema_type="NestedStruct",
        description="Test nested struct with enum field",
    ),
]

# DIFFICULT FIXTURES - Complex nested structures, large lists, edge cases
difficult_fixtures = [
    TestFixture(
        name="empty_lists_all",
        category="difficult",
        json_data={
            "bytes": [],
            "numbers": [],
            "strings": [],
            "floats": [],
        },
        schema_path="test/schemas/complex.capnp",
        schema_type="ListTest",
        description="Test empty lists of all element types",
    ),
    TestFixture(
        name="single_element_lists",
        category="difficult",
        json_data={
            "bytes": [42],
            "numbers": [999],
            "strings": ["single"],
            "floats": [1.23],
        },
        schema_path="test/schemas/complex.capnp",
        schema_type="ListTest",
        description="Test single element lists",
    ),
    TestFixture(
        name="unicode_strings",
        category="difficult",
        json_data={
            "strings": ["", "a", "hello world", "unicode: 你好世界"],
        },
        schema_path="test/schemas/complex.capnp",
        schema_type="ListTest",
        description="Test Unicode strings including empty and multi-byte characters",
    ),
    TestFixture(
        name="bool_list_mixed",
        category="difficult",
        json_data={
            "flags": [True, False, True, True, False, False, True, False],
            "singleBool": True,
        },
        schema_path="test/schemas/complex.capnp",
        schema_type="BoolTest",
        description="Test boolean list (bit1) with mixed values",
    ),
    TestFixture(
        name="large_lists",
        category="difficult",
        json_data={
            "bytes": [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16],
            "numbers": [100, 200, 300, 400, 500, 600, 700, 800],
            "strings": ["a", "b", "c", "d", "e", "f", "g", "h"],
            "floats": [1.1, 2.2, 3.3, 4.4, 5.5, 6.6, 7.7, 8.8],
        },
        schema_path="test/schemas/complex.capnp",
        schema_type="ListTest",
        description="Test large lists with 8-16 elements",
    ),
    TestFixture(
        name="empty_data_blob",
        category="difficult",
        json_data={
            "id": 0,
            "name": "",
            "data": [],
            "value": 0.0,
        },
        schema_path="test/schemas/complex.capnp",
        schema_type="TestStruct",
        description="Test empty data blob and empty string",
    ),
]


def generate_moonbit_tests(output_file):
    """Generate complete MoonBit test file"""

    # Collect all fixtures
    all_fixtures = {
        "simple": simple_fixtures,
        "middle": middle_fixtures,
        "difficult": difficult_fixtures,
    }

    # Generate file header
    content = "///|\n"
    content += "/// Auto-generated test cases from Python fixtures\n"
    content += "/// Category: simple, middle, difficult\n"
    content += "\n"

    # Generate tests for each category
    for category in ["simple", "middle", "difficult"]:
        fixtures = all_fixtures[category]
        content += "///|\n"
        content += "/// ===========================================\n"
        content += f"/// {category.upper()} TESTS\n"
        content += "/// ===========================================\n"

        for fixture in fixtures:
            content += fixture.to_moonbit_test()
            content += "\n"

    # Write to file
    with open(output_file, "w") as f:
        f.write(content)

    print(f"Generated {output_file}")

    # Print summary
    total = sum(len(f) for f in all_fixtures.values())
    print(f"Total fixtures: {total}")
    for category, fixtures in all_fixtures.items():
        print(f"  {category}: {len(fixtures)}")


if __name__ == "__main__":
    import sys

    output_file = sys.argv[1] if len(sys.argv) > 1 else "generated_test.mbt"
    generate_moonbit_tests(output_file)
