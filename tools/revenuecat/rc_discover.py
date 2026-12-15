#!/usr/bin/env python3
"""Discover the RevenueCat project for mealplangrocerylist (read-only).

RC_PROJECT_ID is not known for this app yet. Reads GET /v2/projects with
REVENUECAT_DEV_KEY and prints id/name ONLY for projects whose name contains
'mealplan' (spaces/punctuation ignored). Never prints the key or other
projects. Exit 0 only when exactly one project matches.
"""
import json
import os
import sys
import urllib.error
import urllib.request

API = "https://api.revenuecat.com/v2"


def call(path):
    url = path if path.startswith("http") else API + path
    req = urllib.request.Request(url, method="GET", headers={
        "Authorization": "Bearer " + os.environ["REVENUECAT_DEV_KEY"],
        "Accept": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            raw = resp.read().decode("utf-8", "replace")
            return resp.status, (json.loads(raw) if raw else {})
    except urllib.error.HTTPError as e:
        raw = e.read().decode("utf-8", "replace")
        try:
            return e.code, json.loads(raw)
        except Exception:
            return e.code, {"raw": raw[:500]}


def main():
    if not os.environ.get("REVENUECAT_DEV_KEY", "").strip():
        print("RESULT missing_secret REVENUECAT_DEV_KEY")
        return 1
    items, url = [], "/projects?limit=100"
    while url:
        status, data = call(url)
        if status >= 300:
            print("GET /projects ->", status, json.dumps(data)[:500])
            return 1
        items += data.get("items", [])
        nxt = data.get("next_page")
        url = ("https://api.revenuecat.com" + nxt) if nxt else None

    def norm(s):
        return "".join(ch for ch in (s or "").lower() if ch.isalnum())

    matches = [p for p in items if "mealplan" in norm(p.get("name"))]
    for p in matches:
        print("RC_PROJECT_MATCH", p.get("id"), p.get("name"))
    print("RESULT matches=", len(matches))
    return 0 if len(matches) == 1 else 1


if __name__ == "__main__":
    sys.exit(main())
