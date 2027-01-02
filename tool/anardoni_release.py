"""Submit an exact, previously built iOS IPA using the app-scoped Anardoni CI API.

No automatic publication claim. No credentials in arguments, outputs or artifacts.
The runner must be an authorized manually-dispatched, protected release job.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import plistlib
import re
import secrets
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import zipfile
from pathlib import Path

ORIGIN = "https://api.anardoni.com"
BASE = ORIGIN + "/api/v2/developer/applications/ci"
BUNDLE = "com.lexiconrealms.lexiconRealms"
CHUNK = 4 * 1024 * 1024  # Headroom below the documented 50 MiB limit and proxy body limits.
MAX_BYTES = 2 * 1024**3

class ReleaseError(RuntimeError):
    """Fixed diagnostic category, with no server response or URL in its message."""
    def __init__(self, message, *, kind="validation", http_status=None):
        super().__init__(message)
        self.kind = kind
        self.http_status = http_status

class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        raise ReleaseError("API redirects refused", kind="redirect", http_status=code)

def approved_url(endpoint: str) -> str:
    url = urllib.parse.urljoin(ORIGIN, endpoint)
    parsed = urllib.parse.urlsplit(url)
    if (parsed.scheme != "https" or parsed.netloc != "api.anardoni.com"
            or not parsed.path.startswith("/api/v2/developer/applications/")
            or parsed.fragment):
        raise ReleaseError("Unexpected upload origin or API route")
    return url

def safe_id(value):
    if not isinstance(value, (str, int)) or not re.fullmatch(r"[A-Za-z0-9_-]{1,128}", str(value)):
        raise ReleaseError("Invalid API resource identifier")
    return str(value)

def file_info(path: Path, version: str, build: str) -> dict:
    if path.suffix.lower() != ".ipa" or not path.is_file():
        raise ReleaseError("Expected an existing IPA artifact")
    if not re.fullmatch(r"\d+(?:\.\d+){2}", version) or not re.fullmatch(r"[1-9]\d{0,8}", build):
        raise ReleaseError("Version must be numeric x.y.z and build a positive integer")
    length = path.stat().st_size
    if not 0 < length <= MAX_BYTES:
        raise ReleaseError("IPA size outside supported range")
    with zipfile.ZipFile(path) as archive:
        infos = [n for n in archive.namelist() if re.fullmatch(r"Payload/[^/]+\.app/Info\.plist", n)]
        if len(infos) != 1 or archive.testzip() is not None:
            raise ReleaseError("IPA archive invalid or ambiguous")
        meta = plistlib.loads(archive.read(infos[0]))
    expected = {"CFBundleIdentifier": BUNDLE, "CFBundleShortVersionString": version, "CFBundleVersion": build}
    if any(str(meta.get(k)) != v for k, v in expected.items()):
        raise ReleaseError("IPA bundle/version/build mismatch")
    with path.open("rb") as f:
        digest = hashlib.file_digest(f, "sha256").hexdigest()
    return {"file_name": path.name, "file_size": length, "sha256": digest,
            "total_chunks": (length + CHUNK - 1) // CHUNK}

def multipart(fields: dict, data: bytes, filename: str):
    boundary = "LR" + secrets.token_hex(20)
    body = bytearray()
    for key, value in fields.items():
        body.extend(f'--{boundary}\r\nContent-Disposition: form-data; name="{key}"\r\n\r\n{value}\r\n'.encode())
    body.extend(f'--{boundary}\r\nContent-Disposition: form-data; name="file"; filename="{filename}"\r\nContent-Type: application/octet-stream\r\n\r\n'.encode())
    body.extend(data)
    body.extend(f'\r\n--{boundary}--\r\n'.encode())
    return bytes(body), f"multipart/form-data; boundary={boundary}"

def request_fn(token: str):
    if not token or "\r" in token or "\n" in token:
        raise ReleaseError("ANARDONI_API_TOKEN is missing or invalid")
    opener = urllib.request.build_opener(NoRedirect())
    def request(method, endpoint, payload=None, binary=None):
        headers = {"Authorization": "Bearer " + token, "Accept": "application/json"}
        data = None
        if binary is not None:
            data, headers["Content-Type"] = binary
        elif payload is not None:
            data = json.dumps(payload, ensure_ascii=False).encode()
            headers["Content-Type"] = "application/json"
        req = urllib.request.Request(approved_url(endpoint), data=data, headers=headers, method=method)
        try:
            with opener.open(req, timeout=90) as r:
                reply = json.load(r)
        except urllib.error.HTTPError as error:
            # Error details can contain account data; only safe status is logged.
            raise ReleaseError("Anardoni API HTTP failure", kind="http", http_status=error.code) from None
        if not isinstance(reply, dict) or reply.get("status") is not True:
            raise ReleaseError("Anardoni API did not confirm success", kind="api_rejected")
        return reply
    return request

def submit(path, version, build, notes, request, receipt, pause=time.sleep):
    info = file_info(path, version, build)
    if not notes.strip() or len(notes) > 4000:
        raise ReleaseError("Release notes missing or too long")
    if not re.fullmatch(r"[A-Za-z0-9_.-]+\.ipa", info["file_name"]):
        raise ReleaseError("Unsafe IPA filename")
    key = hashlib.sha256(f"{BUNDLE}:{version}:{build}:{info['sha256']}".encode()).hexdigest()
    # Persist non-secret evidence before any request. Use exact payload/key for retries.
    state = {**info, "bundle": BUNDLE, "version": version, "build": build,
             "idempotency_key": key, "phase": "verified"}
    def save():
        receipt.write_text(json.dumps(state, ensure_ascii=False, indent=2) + "\n")
    save()
    opened = request("POST", BASE + "/uploads", info)
    upload_id = safe_id(opened["upload_id"])
    chunk_url = approved_url(opened["chunk_endpoint"])
    state.update(upload_id=upload_id, phase="uploading", chunk_size=CHUNK, chunk_index=0)
    save()
    status_url = BASE + "/uploads/" + upload_id
    with path.open("rb") as stream:
        for i in range(1, info["total_chunks"] + 1):
            state["chunk_index"] = i
            save()
            data = stream.read(CHUNK)
            fields = {
                "resumableIdentifier": upload_id, "resumableChunkNumber": i,
                "resumableChunkSize": CHUNK, "resumableCurrentChunkSize": len(data),
                "resumableTotalSize": info["file_size"], "resumableType": "ipa",
                "resumableFilename": info["file_name"], "resumableRelativePath": info["file_name"],
                "resumableTotalChunks": info["total_chunks"],
            }
            try:
                request("POST", chunk_url, binary=multipart(fields, data, info["file_name"]))
            except (TimeoutError, urllib.error.URLError):
                check = request("GET", status_url)
                status = check.get("upload_status")
                if status in ("ready", "processing") and i == info["total_chunks"]:
                    break
                if status != "uploading":
                    raise ReleaseError("Upload state uncertain; inspect recorded upload ID")
                request("POST", chunk_url, binary=multipart(fields, data, info["file_name"]))
    state["phase"] = "assembly_poll"
    save()
    for _ in range(60):
        status = request("GET", status_url).get("upload_status")
        if status == "ready":
            break
        if status == "failed":
            raise ReleaseError("Artifact assembly failed", kind="assembly_failed")
        if status not in ("uploading", "processing"):
            raise ReleaseError("Unexpected upload state")
        pause(3)
    else:
        raise ReleaseError("Upload not ready; inspect recorded upload ID, do not submit", kind="assembly_timeout")
    payload = dict(upload_id=upload_id, idempotency_key=key, version=version,
                   version_code=int(build), build=build, bundle=BUNDLE, new_feature=notes)
    state["phase"] = "submission_pending"
    save()
    try:
        submitted = request("POST", BASE + "/releases", payload)
    except (TimeoutError, urllib.error.URLError):
        # The API explicitly supports identical retry with the same idempotency key.
        submitted = request("POST", BASE + "/releases", payload)
    version_id = safe_id(submitted["version_id"])
    state.update(version_id=version_id, phase="submitted",
                 review_status=submitted.get("review_status"), review_status_name=submitted.get("review_status_name"))
    save()
    verified = request("GET", BASE + "/releases/" + version_id)
    state.update(review_status=verified.get("review_status"), review_status_name=verified.get("review_status_name"))
    save()
    print(f"Anardoni version {version}, build {build}, review status {state['review_status']}. Not a publication confirmation.")
    return state

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--ipa", required=True, type=Path)
    parser.add_argument("--version", required=True)
    parser.add_argument("--build", required=True)
    parser.add_argument("--notes", required=True)
    parser.add_argument("--receipt", required=True, type=Path)
    args = parser.parse_args()
    try:
        submit(args.ipa, args.version, args.build, args.notes,
               request_fn(os.environ.get("ANARDONI_API_TOKEN", "")), args.receipt)
    except (ReleaseError, KeyError, ValueError, OSError, zipfile.BadZipFile) as error:
        # Never print an arbitrary exception, HTTP body, token, resource ID or URL.
        if isinstance(error, ReleaseError):
            category = error.kind
            http_status = error.http_status
        elif isinstance(error, (TimeoutError, urllib.error.URLError)):
            category, http_status = "transport", None
        elif isinstance(error, KeyError):
            category, http_status = "missing_response_field", None
        elif isinstance(error, (ValueError, zipfile.BadZipFile)):
            category, http_status = "invalid_response_or_artifact", None
        else:
            category, http_status = "io_error", None
        try:
            state = json.loads(args.receipt.read_text()) if args.receipt.exists() else {"phase": "preflight"}
            state["failure_kind"] = category
            if type(http_status) is int and 100 <= http_status <= 599:
                state["http_status"] = http_status
            args.receipt.write_text(json.dumps(state, ensure_ascii=False, indent=2) + "\n")
        except (OSError, ValueError):
            pass
        status = f" HTTP {http_status}" if type(http_status) is int and 100 <= http_status <= 599 else ""
        print(f"Anardoni release not confirmed: {category}{status}. Inspect existing portal state before retry.", file=sys.stderr)
        return 1
    return 0

if __name__ == "__main__":
    sys.exit(main())
