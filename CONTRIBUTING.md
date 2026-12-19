# Contributing

Thank you for helping. Reports of which station models and firmware versions
work are as welcome as code.

## Before a pull request

```sh
swift test --package-path Packages/DoorStationKit
python3 tools/check_localizations.py
```

## Guidelines

- Put logic in `DoorStationKit` with a test, and keep views simple.
- Never retry `open-door.cgi`. On many motors a second pulse reverses the gate.
- Give every text an English key and a Spanish translation in the String Catalog
  of its target. Siri phrases live in `AppShortcuts.strings`.
- Never commit real usernames, device IDs, MAC addresses or passwords, not even
  in tests or screenshots. Use `abcdef0006`.

To add a language, translate the three `Localizable.xcstrings` files,
`InfoPlist.xcstrings` and `AppShortcuts.strings`, and add its code to
`LANGUAGES` in `tools/check_localizations.py`.
