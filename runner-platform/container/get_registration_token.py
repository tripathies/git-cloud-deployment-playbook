"""Create a short-lived repository runner registration token using a GitHub App."""
import os
import sys
import time
import jwt
import requests

API = "https://api.github.com"
API_VERSION = "2022-11-28"


def required(name):
    value = os.environ.get(name)
    if not value:
        raise RuntimeError("Missing required environment variable: " + name)
    return value


def main():
    owner = required("GH_OWNER")
    repo = required("GH_REPO")
    app_id = required("GH_APP_ID")
    installation_id = required("GH_APP_INSTALLATION_ID")
    private_key = required("GH_APP_PRIVATE_KEY")
    now = int(time.time())
    app_jwt = jwt.encode({"iat": now - 60, "exp": now + 8 * 60, "iss": app_id}, private_key, algorithm="RS256")
    response = requests.post(API + "/app/installations/" + installation_id + "/access_tokens",
        headers={"Accept": "application/vnd.github+json", "Authorization": "Bearer " + app_jwt,
                 "X-GitHub-Api-Version": API_VERSION}, timeout=20)
    response.raise_for_status()
    installation_token = response.json()["token"]
    registration = requests.post(API + "/repos/" + owner + "/" + repo + "/actions/runners/registration-token",
        headers={"Accept": "application/vnd.github+json", "Authorization": "Bearer " + installation_token,
                 "X-GitHub-Api-Version": API_VERSION}, timeout=20)
    registration.raise_for_status()
    token = registration.json().get("token")
    if not token:
        raise RuntimeError("Registration-token response did not contain token")
    sys.stdout.write(token)


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print("Runner token bootstrap failed: " + type(exc).__name__, file=sys.stderr)
        raise SystemExit(1)
