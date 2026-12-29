#!/usr/bin/env python3
"""
Extract translatable strings from Rust files and synchronize JSON locales.
"""

import json
import os
import re

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CRATES_DIR = os.path.join(REPO_ROOT, "crates")
LOCALES_DIR = os.path.join(REPO_ROOT, "assets", "locales")


def extract_all_strings():
    strings = set()
    rust_patterns = [
        re.compile(
            r'(?:i18n::tr|cs_engine::i18n::tr|\bt)\s*\(\s*"((?:[^"\\]|\\.)*)"\s*\)'
        ),
        re.compile(
            r'(?:tr_noop|cs_engine::tr_noop)\s*!\s*\(\s*"((?:[^"\\]|\\.)*)"\s*\)'
        ),
        re.compile(r'\.with_info\s*\(\s*"((?:[^"\\]|\\.)*)"\s*\)'),
        re.compile(r'act\s*\(\s*"[^"]*"\s*,\s*"((?:[^"\\]|\\.)*)"'),
    ]
    for root, _, files in os.walk(CRATES_DIR):
        for name in files:
            if not name.endswith(".rs"):
                continue
            path = os.path.join(root, name)
            with open(path, encoding="utf-8") as source:
                content = source.read()
            for pattern in rust_patterns:
                for match in pattern.finditer(content):
                    value = (
                        match.group(1)
                        .replace('\\"', '"')
                        .replace("\\\\", "\\")
                        .replace("\\n", "\n")
                        .replace("\\t", "\t")
                        .replace("\\r", "\r")
                    )
                    if value:
                        strings.add(value)
    return strings


def update_locale(path, strings, default_translation):
    if os.path.exists(path):
        with open(path, encoding="utf-8") as source:
            catalog = json.load(source)
    else:
        catalog = {}
    added = 0
    for source in sorted(strings):
        if source not in catalog:
            catalog[source] = default_translation(source)
            added += 1
    with open(path, "w", encoding="utf-8") as target:
        json.dump(catalog, target, ensure_ascii=False, indent=2, sort_keys=True)
        target.write("\n")
    print(f"{os.path.basename(path)}: added {added} strings")


def main():
    strings = extract_all_strings()
    print(f"Found {len(strings)} distinct translatable strings in Rust sources.")
    os.makedirs(LOCALES_DIR, exist_ok=True)
    update_locale(
        os.path.join(LOCALES_DIR, "en.json"), strings, lambda source: source
    )
    update_locale(os.path.join(LOCALES_DIR, "tr.json"), strings, lambda _source: "")
    print("Translation synchronization complete.")


if __name__ == "__main__":
    main()
