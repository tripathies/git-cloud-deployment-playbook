#!/usr/bin/env python3
"""Register one ephemeral repository runner using a GitHub App installation."""

import base64
import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.request
import uuid
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import padding

API = "https://api.github.com"
API_VERSION = "2022-11-28"


def required(name):
    value = os.environ.pop(name, "").strip()
    if not value:
        raise RuntimeError(f"Missing required environment variable: {name}")
    return value


def b64url(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode("ascii")


def request(method, url, token, body=None):
    payload = None if body is None else json.dumps(body).encode()
    req = urllib.request.Request(url, data=payload, method=method)
    req.add_header("Accept", "application/vnd.github+json")
    req.add_header("Authorization", f"Bearer {token}")
    req.add_header("X-GitHub-Api-Version", API_VERSION)
    req.add_header("User-Agent", "aca-ephemeral-runner")
    if payload is not None:
        req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(req, timeout=20) as response:
            return json.loads(response.read().decode())
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode(errors="replace")[:300]
        raise RuntimeError(f"GitHub API HTTP {exc.code}: {detail}") from exc


def create_app_jwt(app_id, pem):
    now = int(time.time())
    header = b64url(json.dumps({"alg":"RS256","typ":"JWT"}).encode())
    payload = b64url(json.dumps({"iat":now-60,"exp":now+540,"iss":app_id}).encode())
    message = f"{header}.{payload}".encode("ascii")
    key = serialization.load_pem_private_key(pem.encode(), password=None)
    signature = key.sign(message, padding.PKCS1v15(), hashes.SHA256())
    return f"{header}.{payload}.{b64url(signature)}"


def main():
    owner = required("GITHUB_OWNER")
    repository = required("GITHUB_REPOSITORY")
    app_id = required("GITHUB_APP_ID")
    installation_id = required("GITHUB_APP_INSTALLATION_ID")
    private_key = required("GITHUB_APP_PRIVATE_KEY")
    label = required("RUNNER_LABEL")
    runner_home = os.environ.get("RUNNER_HOME", "/opt/actions-runner")

    if "/" in repository or not owner or not label:
        raise RuntimeError("Invalid owner, repository or runner label")

    jwt = create_app_jwt(app_id, private_key)
    install = request("POST", f"{API}/app/installations/{installation_id}/access_tokens", jwt, {})
    registration = request(
        "POST",
        f"{API}/repos/{owner}/{repository}/actions/runners/registration-token",
        install["token"],
        {},
    )
    runner_name = f"aca-{repository.lower()}-{uuid.uuid4().hex[:10]}"
    args = [
        "./config.sh", "--unattended", "--url", f"https://github.com/{owner}/{repository}",
        "--token", registration["token"], "--name", runner_name, "--labels", label,
        "--ephemeral", "--disableupdate", "--work", "_work"
    ]
    subprocess.run(args, cwd=runner_home, check=True)

    # Do not keep App key material or tokens in the environment longer than bootstrap.
    private_key = jwt = install = registration = None

    try:
        return subprocess.run(["./run.sh"], cwd=runner_home, check=False).returncode
    finally:
        # --ephemeral deregisters the runner after one job. Clean local writable data.
        for name in ("_work", "_diag", ".runner", ".credentials", ".credentials_rsaparams"):
            path = os.path.join(runner_home, name)
            if os.path.isdir(path):
                subprocess.run(["rm", "-rf", path], check=False)
            elif os.path.exists(path):
                os.remove(path)


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"Runner bootstrap failed: {exc}", file=sys.stderr)
        raise SystemExit(1)
