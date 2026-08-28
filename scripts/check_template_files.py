#!/usr/bin/env python3
"""Check repository-level static invariants for the FPGA template."""

import argparse
import json
import re
import sys
from pathlib import Path


SCRIPT_SUFFIXES = {".sh", ".tcl", ".ps1", ".bat"}
LINK_PATTERN = re.compile(r"\[[^\]]+\]\(([^)]+)\)")
FENCE_PATTERN = re.compile(r"```.*?```", re.DOTALL)
INLINE_CODE_PATTERN = re.compile(r"`[^`]*`")


def parse_args():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("root", nargs="?", default=".")
    return parser.parse_args()


def is_script(path):
    return path.suffix in SCRIPT_SUFFIXES or path.name == "Makefile"


def check_ascii(root, errors):
    for path in sorted(root.rglob("*")):
        if not path.is_file() or ".git" in path.parts:
            continue
        if not (
            is_script(path)
            or path.suffix in {".py", ".v", ".json", ".txt"}
            or path.name in {".gitattributes", ".gitignore"}
        ):
            continue
        data = path.read_bytes()
        if data.startswith(b"\xef\xbb\xbf"):
            errors.append(str(path) + ": UTF-8 BOM is forbidden")
        if any(byte > 127 for byte in data):
            errors.append(str(path) + ": non-ASCII byte found")


def check_markdown_links(root, errors):
    for path in sorted(root.rglob("*.md")):
        if ".git" in path.parts:
            continue
        text = path.read_text(encoding="utf-8")
        text = FENCE_PATTERN.sub("", text)
        text = INLINE_CODE_PATTERN.sub("", text)
        for raw_target in LINK_PATTERN.findall(text):
            target = raw_target.strip().split("#", 1)[0]
            if not target or target.startswith(("http://", "https://", "mailto:")):
                continue
            if "<" in target or ">" in target:
                continue
            resolved = (path.parent / target).resolve()
            if not resolved.exists():
                errors.append(str(path) + ": missing link target: " + raw_target)


def check_language_contract(root, errors):
    for path in sorted(root.rglob("*.sv")):
        if ".git" not in path.parts:
            errors.append(str(path) + ": .sv files are forbidden")


def check_schema_json(root, errors):
    schema_path = root / "PROJECT.schema.json"
    try:
        json.loads(schema_path.read_text(encoding="ascii"))
    except (FileNotFoundError, UnicodeDecodeError, json.JSONDecodeError) as exc:
        errors.append(str(schema_path) + ": " + str(exc))


def main():
    args = parse_args()
    root = Path(args.root).resolve()
    errors = []

    check_ascii(root, errors)
    check_markdown_links(root, errors)
    check_language_contract(root, errors)
    check_schema_json(root, errors)

    if errors:
        for error in errors:
            print("ERROR: " + error, file=sys.stderr)
        return 1

    print("Template file invariants: PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
