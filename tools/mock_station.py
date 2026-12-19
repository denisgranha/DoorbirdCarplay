#!/usr/bin/env python3
"""A fake DoorBird station, to try the app without moving a real gate.

Usage: python3 tools/mock_station.py
Then use the user abcdef0006 with the password "secret" in the app.
The app talks to port 80, which macOS lets any user open.
"""

import argparse
import hashlib
import json
import secrets
import unicodedata
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlsplit
from urllib.request import parse_http_list, parse_keqv_list

REALM = "DoorBird Station"
RELAYS = ["1", "ghijkl@1"]


def md5(text: str) -> str:
    return hashlib.md5(text.encode()).hexdigest()


class Station(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    nonces: set[str] = set()
    options: argparse.Namespace

    def do_GET(self) -> None:
        if not self.is_authorized():
            return self.challenge()

        url = urlsplit(self.path)
        if url.path == "/bha-api/info.cgi" and self.options.no_api_operator:
            return self.challenge()
        if url.path == "/bha-api/info.cgi":
            version = {"FIRMWARE": "000155", "RELAYS": RELAYS, "DEVICE-TYPE": "Mock station"}
            return self.reply_json({"RETURNCODE": "1", "VERSION": [version]})
        if url.path in ("/bha-api/image.cgi", "/bha-api/open-door.cgi") and self.options.no_watch_always:
            return self.reply(204)
        if url.path == "/bha-api/image.cgi":
            return self.reply(200, b"\xff\xd8\xff\xd9", "image/jpeg")
        if url.path == "/bha-api/open-door.cgi":
            relay = parse_qs(url.query).get("r", ["1"])[0]
            if relay not in RELAYS:
                return self.reply(400)
            print(f"*** GATE OPENED with relay {relay} ***", flush=True)
            return self.reply_json({"RETURNCODE": "1"})
        return self.reply(404)

    def is_authorized(self) -> bool:
        scheme, _, rest = self.headers.get("Authorization", "").partition(" ")
        if scheme.lower() != "digest":
            return False
        sent = parse_keqv_list(parse_http_list(rest))
        if sent.get("username") != self.options.user or sent.get("nonce") not in self.nonces:
            return False
        ha1 = md5(f"{self.options.user}:{REALM}:{self.options.password}")
        ha2 = md5(f"{self.command}:{self.path}")
        expected = md5(
            ":".join([ha1, sent["nonce"], sent.get("nc", ""), sent.get("cnonce", ""), "auth", ha2])
        )
        return sent.get("uri") == self.path and secrets.compare_digest(
            sent.get("response", ""), expected
        )

    def challenge(self) -> None:
        nonce = f"{secrets.token_hex(4)}:{secrets.token_hex(16)}"
        self.nonces.add(nonce)
        header = f'Digest realm="{REALM}", charset="UTF-8", algorithm=MD5, nonce="{nonce}", qop="auth"'
        self.reply(401, b"<h1>401 Unauthorized</h1>", "text/html", {"WWW-Authenticate": header})

    def reply_json(self, body: dict) -> None:
        self.reply(200, json.dumps({"BHA": body}).encode(), "application/json")

    def reply(
        self, status: int, body: bytes = b"", content_type: str = "text/plain", headers: dict | None = None
    ) -> None:
        self.send_response(status)
        for name, value in (headers or {}).items():
            self.send_header(name, value)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


def main() -> None:
    parser = argparse.ArgumentParser(description="A fake DoorBird station.")
    parser.add_argument("--port", type=int, default=80)
    parser.add_argument("--user", default="abcdef0006")
    parser.add_argument("--password", default="secret")
    parser.add_argument("--no-watch-always", action="store_true", help="answer 204, as without the permission")
    parser.add_argument("--no-api-operator", action="store_true", help="reject info.cgi, as firmware 000155 does")
    Station.options = parser.parse_args()
    # macOS may pass "ñ" as "n" plus a tilde; keyboards and curl send one character.
    Station.options.password = unicodedata.normalize("NFC", Station.options.password)
    print(f"Mock station on port {Station.options.port}. Press Ctrl+C to stop.", flush=True)
    try:
        ThreadingHTTPServer(("", Station.options.port), Station).serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
