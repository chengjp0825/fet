#!/usr/bin/env python3
"""Validate PROJECT.yaml against PROJECT.schema.json."""

import argparse
import json
import sys
from pathlib import Path


def parse_args():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project", nargs="?", default="PROJECT.yaml")
    parser.add_argument("--schema", default="PROJECT.schema.json")
    return parser.parse_args()


def format_path(parts):
    return ".".join(str(part) for part in parts) or "<root>"


def main():
    try:
        import yaml
        from jsonschema import Draft202012Validator
        from jsonschema.exceptions import SchemaError
    except ImportError as exc:
        print("ERROR: missing Python dependency: " + str(exc), file=sys.stderr)
        print("Run tools/cocotb/setup_cocotb.sh or install PyYAML and jsonschema.", file=sys.stderr)
        return 2

    args = parse_args()
    project_path = Path(args.project)
    schema_path = Path(args.schema)

    try:
        project_data = yaml.safe_load(project_path.read_text(encoding="ascii"))
        schema_data = json.loads(schema_path.read_text(encoding="ascii"))
    except FileNotFoundError as exc:
        print("ERROR: file not found: " + str(exc.filename), file=sys.stderr)
        return 2
    except (UnicodeDecodeError, yaml.YAMLError, json.JSONDecodeError) as exc:
        print("ERROR: metadata or schema parse error: " + str(exc), file=sys.stderr)
        return 2

    try:
        Draft202012Validator.check_schema(schema_data)
    except SchemaError as exc:
        print("ERROR: invalid JSON Schema: " + exc.message, file=sys.stderr)
        return 2

    validator = Draft202012Validator(schema_data)
    errors = sorted(
        validator.iter_errors(project_data),
        key=lambda error: tuple(str(part) for part in error.absolute_path),
    )
    if errors:
        for error in errors:
            print(
                "ERROR: " + format_path(error.absolute_path) + ": " + error.message,
                file=sys.stderr,
            )
        print("GATE: FAIL", file=sys.stderr)
        return 1

    print("PROJECT metadata: PASS")
    print("GATE: PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
