#!/usr/bin/env python3
"""Check native strings tables for key/format parity and the legacy catalogs."""
import json
import re
from pathlib import Path

root = Path(__file__).resolve().parents[1]
tables = {}
for lang in ("en", "zh-Hans", "zh-Hant"):
    path = root / "modern/settings/Resources" / (lang + ".lproj") / "Localizable.strings"
    table = {}
    for line in path.read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("/*"):
            continue
        match = re.fullmatch(r'("(?:\\.|[^"\\])*") = ("(?:\\.|[^"\\])*");', line)
        assert match, (lang, line)
        key, value = map(json.loads, match.groups())
        assert key not in table, (lang, key)
        table[key] = value
    tables[lang] = table

formats = lambda s: re.findall(r"%(?:[0-9]+\$)?(?:lld|lu|u|d|@)", s)
for lang, table in tables.items():
    assert set(table) == set(tables["en"]), lang
    for key, value in table.items():
        assert value and formats(key) == formats(value), (lang, key, value)
source = (root / "modern/settings/ui/AssignmentRules.swift").read_text()
catalogs = source.split("var gestureCatalog", 1)[1].split("let allApplicationsName", 1)[0]
names = [json.loads(v) for v in re.findall(r'"(?:\\.|[^"\\])*"', catalogs)]
missing = [v for v in names if len(v) > 1 and v not in tables["en"]]
assert not missing, missing
assert tables["zh-Hans"]["One-Fix Left-Tap"] != tables["en"]["One-Fix Left-Tap"]
assert tables["zh-Hant"]["Trackpad"] != tables["zh-Hans"]["Trackpad"]
print(f"Localization parity passed ({len(tables['en'])} keys × 3 locales)")
