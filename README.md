# GateTap

[![CI](https://github.com/denisgranha/DoorbirdCarplay/actions/workflows/ci.yml/badge.svg)](https://github.com/denisgranha/DoorbirdCarplay/actions/workflows/ci.yml)

Open a garage or gate connected to a DoorBird door station from your iPhone,
from a CarPlay widget or with Siri. There is no server: the iPhone talks
directly to the station, at home over Wi-Fi and outside over your own VPN.

> GateTap is an independent project. It is not affiliated with or endorsed by
> DoorBird or Bird Home Automation GmbH.

## What it does

- Guides you through creating a limited user in the DoorBird app.
- Finds the station on your network and tells it apart from indoor monitors.
- Lists the relays, including those of paired devices, and lets you test one.
- Explains how to reach the station from outside with WireGuard.
- Adds a widget that needs two taps, so a stray touch does not open the gate.
- Adds an "Open Gate" action for Siri and Shortcuts.

The app is in English and Spanish.

## Requirements

- iOS 17 or later. Widgets in CarPlay need iOS 26 and a car with a touchscreen.
- Xcode 16 or later.
- A DoorBird door station and its administrator login.
- To open from outside: a VPN to your home. Many routers include WireGuard.

## Build it

1. Copy `Config/Local.xcconfig.example` to `Config/Local.xcconfig`, and set your
   bundle identifier and team in it. Git ignores that file.
2. Open `GateTap.xcodeproj`, choose your iPhone and press Run.

With a free Apple account the app stops working after 7 days and must be
installed again. With the paid Apple Developer Program it lasts up to a year.

## Try it without a gate

```sh
python3 tools/mock_station.py
```

This starts a fake station on your Mac. Search for it from the app with the user
`abcdef0006` and the password `secret`. Add `--no-watch-always` to see how the
app handles the missing permission.

## How it is organised

| Path | Content |
|---|---|
| `Packages/DoorStationKit` | Station client, network search, Keychain, button logic and tests. No UI. |
| `GateTap` | The app: guided setup, main screen, guides and Siri. |
| `GateTapWidget` | The widget. |
| `Config` | Build settings, property lists and entitlements. |
| `tools` | Fake station and translation check. |

The app uses three calls of the
[DoorBird LAN API](https://www.doorbird.com/downloads/api_lan.pdf):

| Call | Used for |
|---|---|
| `info.cgi` | Finding stations and listing relays |
| `image.cgi` | Checking the connection and the permission without opening |
| `open-door.cgi` | Opening |

## Troubleshooting

| Message | Likely cause |
|---|---|
| The station rejected this username or password | Wrong password, or the user was created on the indoor monitor. "Devices tried" shows which addresses answered. |
| The API operator permission is missing | Firmware 000155 answered 401 to `info.cgi` without it, although the API document does not mention it. The setup needs it; opening may not. |
| The user is valid but may not open the gate | The user lacks "Watch always". |
| No door station found | The iPhone is on another network, or Local Network access is off in Settings. |
| It works at home but not outside | The VPN is off, or your provider gives you no public IP address. |

## Security

Read [SECURITY.md](SECURITY.md) before you rely on this app, in particular the
part about Siri on a locked iPhone.

## Limits

- One station and one relay.
- IPv4 only. The search covers the 254 addresses around the iPhone; enter the
  address by hand for anything else.

## License

[MIT](LICENSE)
