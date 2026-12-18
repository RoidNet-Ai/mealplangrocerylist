#!/usr/bin/env python3
"""Remove only the legacy surplus product meal_pack_lifetime.

Guards: Apple copy must be READY_TO_SUBMIT (never submitted), Play copy
must have only DRAFT purchase options, RevenueCat must not contain it.
The six core products are snapshotted before/after and must be unchanged.
Modes: inspect | apply. Secrets come from CI env and are never printed.
"""
import json
import os
import sys
import time

import jwt
import requests
from google.auth.transport.requests import AuthorizedSession
from google.oauth2 import service_account

MODE = sys.argv[1] if len(sys.argv) > 1 else "inspect"
PKG = "com.roidnet.mealplan.grocerylist"
SURPLUS = "meal_pack_lifetime"
CORE = ["pro_weekly", "pro_monthly", "pro_yearly", "pro_yrdisc",
        "pro_lifetime", "pro_lifetime_discount"]
ASC = "https://api.appstoreconnect.apple.com"
APP_ID = os.environ.get("ASC_APP_ID", "6847136706")
RC_PROJECT = os.environ.get("RC_PROJECT_ID", "proj62082882")
failures = []


def asc_token():
    now = int(time.time())
    return jwt.encode(
        {"iss": os.environ["ASC_ISSUER_ID"], "iat": now, "exp": now + 900,
         "aud": "appstoreconnect-v1"},
        os.environ["ASC_KEY_P8"], algorithm="ES256",
        headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"})


def asc(method, path):
    r = requests.request(method, ASC + path, timeout=60,
                         headers={"Authorization": "Bearer " + asc_token()})
    try:
        data = r.json() if r.content else {}
    except Exception:
        data = {"raw": r.text[:500]}
    return r.status_code, data


def asc_all(path):
    out, url = [], path + "?limit=200"
    while url:
        status, data = asc("GET", url)
        if status >= 300:
            print("ASC GET", url, status, json.dumps(data)[:500])
            failures.append(f"asc list {status}")
            break
        out += data.get("data", [])
        nxt = (data.get("links") or {}).get("next")
        url = nxt.replace(ASC, "") if nxt else None
    return out


def apple_state():
    subs = {}
    for g in asc_all(f"/v1/apps/{APP_ID}/subscriptionGroups"):
        for s in asc_all(f"/v1/subscriptionGroups/{g['id']}/subscriptions"):
            subs[s["attributes"]["productId"]] = (s["id"], s["attributes"].get("state"))
    iaps = {i["attributes"]["productId"]: (i["id"], i["attributes"].get("state"))
            for i in asc_all(f"/v1/apps/{APP_ID}/inAppPurchasesV2")}
    print("APPLE subs", sorted(subs.items()))
    print("APPLE iaps", sorted(iaps.items()))
    core = {f"{PKG}.{c}": (subs.get(f"{PKG}.{c}") or iaps.get(f"{PKG}.{c}"))[1]
            for c in CORE}
    return subs, iaps, core


def play_session():
    creds = service_account.Credentials.from_service_account_info(
        json.loads(os.environ["PLAY_SA_JSON"]),
        scopes=["https://www.googleapis.com/auth/androidpublisher"])
    return AuthorizedSession(creds)


def play_state(s):
    base = f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}"
    subs, otps = {}, {}
    r = s.get(base + "/subscriptions")
    print("PLAY subs status", r.status_code)
    for x in r.json().get("subscriptions", []) if r.ok else []:
        subs[x["productId"]] = sorted(bp.get("state") for bp in x.get("basePlans", []))
    r = s.get(base + "/oneTimeProducts")
    print("PLAY otps status", r.status_code)
    for x in r.json().get("oneTimeProducts", []) if r.ok else []:
        otps[x["productId"]] = sorted(po.get("state") for po in x.get("purchaseOptions", []))
    print("PLAY subs", sorted(subs.items()))
    print("PLAY otps", sorted(otps.items()))
    core = {c: subs.get(c) or otps.get(c) for c in CORE}
    return base, subs, otps, core


def rc_state():
    r = requests.get(
        f"https://api.revenuecat.com/v2/projects/{RC_PROJECT}/products?limit=100",
        headers={"Authorization": "Bearer " + os.environ["REVENUECAT_DEV_KEY"]},
        timeout=60)
    items = r.json().get("items", []) if r.ok else []
    ids = sorted(p.get("store_identifier") for p in items)
    print("RC products status", r.status_code, "count", len(items), ids)
    return ids


def main():
    print("mode", MODE, "package", PKG)
    _, iaps, apple_core_before = apple_state()
    s = play_session()
    base, _, otps, play_core_before = play_state(s)
    rc_ids = rc_state()
    if SURPLUS in rc_ids or any(i.endswith("." + SURPLUS) for i in rc_ids):
        print("BLOCKER surplus exists in RevenueCat; not deleting stores")
        return 1
    if MODE != "apply":
        print("INSPECT_ONLY")
        return 0 if not failures else 1

    # Apple: delete only if present and never submitted.
    if SURPLUS in iaps:
        iap_id, state = iaps[SURPLUS]
        if state != "READY_TO_SUBMIT":
            print("BLOCKER apple surplus state", state)
            failures.append("apple surplus state")
        else:
            status, data = asc("DELETE", f"/v2/inAppPurchases/{iap_id}")
            print("APPLE delete surplus", status, json.dumps(data)[:500])
            if status >= 300:
                failures.append(f"apple delete {status}")
    else:
        print("APPLE surplus already absent")

    # Play: delete only if every purchase option is DRAFT.
    if SURPLUS in otps:
        if otps[SURPLUS] != ["DRAFT"]:
            print("BLOCKER play surplus states", otps[SURPLUS])
            failures.append("play surplus state")
        else:
            r = s.delete(f"{base}/oneTimeProducts/{SURPLUS}")
            print("PLAY delete surplus", r.status_code, r.text[:500])
            if r.status_code >= 300:
                failures.append(f"play delete {r.status_code}")
    else:
        print("PLAY surplus already absent")

    print("== AFTER ==")
    _, iaps_after, apple_core_after = apple_state()
    _, _, otps_after, play_core_after = play_state(s)
    rc_after = rc_state()
    print("SURPLUS_PRESENT apple", SURPLUS in iaps_after,
          "play", SURPLUS in otps_after,
          "rc", any(SURPLUS in (i or "") for i in rc_after))
    print("CORE_UNCHANGED apple", apple_core_before == apple_core_after,
          apple_core_after)
    print("CORE_UNCHANGED play", play_core_before == play_core_after,
          play_core_after)
    if SURPLUS in iaps_after or SURPLUS in otps_after:
        failures.append("surplus still present")
    if apple_core_before != apple_core_after or play_core_before != play_core_after:
        failures.append("core changed")
    print("FAILURES", failures)
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
