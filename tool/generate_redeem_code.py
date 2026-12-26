import argparse
import base64
import hashlib
import hmac
import json
import secrets
import time
from pathlib import Path

PREFIX = "LR1"
VERSION = 1
DEFAULT_KEY_FILE = Path.home() / "Desktop" / "LexiconRealms-CafeBazaar-AppBundle" / "Redeme Code Key.txt"


def b64url(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).decode("ascii").rstrip("=")


def generate(code_id: str, entitlement_id: str, key: bytes, expires_at: int | None) -> str:
    body = {"i": code_id, "e": entitlement_id, "v": VERSION}
    if expires_at is not None:
        body["x"] = expires_at
    payload = b64url(json.dumps(body, separators=(",", ":"), ensure_ascii=False).encode("utf-8"))
    message = f"{PREFIX}.{payload}".encode("utf-8")
    mac = b64url(hmac.new(key, message, hashlib.sha256).digest())
    return f"{PREFIX}.{payload}.{mac}"


def main() -> None:
    parser = argparse.ArgumentParser(description="Generate signed Lexicon Realms gift codes")
    parser.add_argument("--entitlement", default="premium_lifetime")
    parser.add_argument("--id", help="Unique code identifier (default: random)")
    parser.add_argument("--expires-days", type=int, default=None)
    parser.add_argument("--count", type=int, default=1)
    parser.add_argument("--key-file", type=Path, default=DEFAULT_KEY_FILE)
    args = parser.parse_args()

    raw_key = args.key_file.read_text(encoding="utf-8").strip()
    key = base64.urlsafe_b64decode(raw_key + "=" * (-len(raw_key) % 4))
    if len(key) != 32:
        raise SystemExit(f"Expected a 32-byte redeem key, got {len(key)} bytes")

    expires_at = None
    if args.expires_days is not None:
        expires_at = int(time.time() * 1000) + args.expires_days * 86_400_000

    for _ in range(args.count):
        code_id = args.id or secrets.token_hex(6).upper()
        print(generate(code_id, args.entitlement, key, expires_at))


if __name__ == "__main__":
    main()
