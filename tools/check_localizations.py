#!/usr/bin/env python3
"""Checks that every user-facing string is translated, and that no translation is unused.

Usage: python3 tools/check_localizations.py
"""

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LANGUAGES = ("es",)
TARGETS = {
    "GateTap": "GateTap/Localizable.xcstrings",
    "GateTapWidget": "GateTapWidget/Localizable.xcstrings",
    "Packages/DoorStationKit/Sources": (
        "Packages/DoorStationKit/Sources/DoorStationKit/Resources/Localizable.xcstrings"
    ),
}

LITERAL = r'"((?:[^"\\]|\\.)*)"'
# Places where a literal is user-facing text.
CALLS = re.compile(
    r"(?:\b(?:Text|Label|Button|Section|TextField|SecureField|Picker|Link|LabeledContent"
    r"|NavigationLink|PermissionRow|IntentDescription|accessibilityLabel|navigationTitle"
    r"|configurationDisplayName|description|errorAlert)\(\s*"
    r"|InstructionRow\(\d+, |String\(localized: |title: |reason: |dialog: |shortTitle: "
    r"|: LocalizedStringResource = |^\s*case \.\w+: |confirmationDialog\(\s*)" + LITERAL,
    re.MULTILINE,
)
TERNARY = re.compile(r"(?:Text|accessibilityValue|accessibilityLabel)\([^\"\n]*\? " + LITERAL + " : " + LITERAL)


def key(literal: str) -> str:
    """Turns a Swift literal into its catalog key: interpolations become %@."""
    result, index = "", 0
    while index < len(literal):
        if literal.startswith("\\(", index):
            depth, index = 1, index + 2
            while depth:
                depth += {"(": 1, ")": -1}.get(literal[index], 0)
                index += 1
            result += "%@"
        elif literal[index] == "\\":
            result += literal[index + 1]
            index += 2
        else:
            result += literal[index]
            index += 1
    return result


def used_keys(folder: Path) -> set[str]:
    keys = set()
    for file in folder.rglob("*.swift"):
        source = file.read_text()
        for match in CALLS.finditer(source):
            # `case .idle: "door.garage.closed"` names a symbol, not a text.
            declarations = re.findall(r"\bvar (\w+):", source[: match.start()])
            is_symbol = match.group().lstrip().startswith("case") and declarations[-1:] == ["icon"]
            if not is_symbol:
                keys.add(key(match.group(1)))
        for match in TERNARY.finditer(source):
            keys.update(key(literal) for literal in match.groups())
    return keys


def main() -> int:
    problems = []
    for folder, catalog_path in TARGETS.items():
        strings = json.loads((ROOT / catalog_path).read_text())["strings"]
        used = used_keys(ROOT / folder)
        problems += [f"{folder}: not in catalog: {k!r}" for k in sorted(used - strings.keys())]
        problems += [f"{folder}: unused: {k!r}" for k in sorted(strings.keys() - used)]
        for text, entry in strings.items():
            for language in LANGUAGES:
                unit = entry.get("localizations", {}).get(language, {}).get("stringUnit", {})
                value = unit.get("value", "")
                if not value:
                    problems.append(f"{folder}: no {language} translation: {text!r}")
                elif len(re.findall(r"%(?:\d\$)?@", value)) != text.count("%@"):
                    problems.append(f"{folder}: placeholders differ in {language}: {text!r}")
    print("\n".join(problems) or "All strings are translated.")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
