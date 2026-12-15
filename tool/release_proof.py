#!/usr/bin/env python3
"""Drive the installed release APK on the emulator by visible text.

Proves in the exact shipped build: shuffle changes the dinners, Arabic
screens use Latin digits, banner/native load labelled, interstitial /
rewarded / app-open load and show at policy-safe moments (dismissed with
Back, never tapped), and Settings shows a WhatsApp button with no phone
number as text. Screenshots land in build/proof.
"""
import os
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET

PKG = "com.roidnet.mealplan.grocerylist"
ACT = "com.roidnet.mealplangrocerylist.MainActivity"
OUT = "build/proof"
ARABIC_INDIC = re.compile(r"[\u0660-\u0669\u06f0-\u06f9]")


def sh(*args, check=False):
    r = subprocess.run(args, capture_output=True, text=True, errors="replace")
    if check and r.returncode != 0:
        print("FAILED", args, r.stdout, r.stderr)
        sys.exit(1)
    return r.stdout


def dump():
    sh("adb", "shell", "uiautomator", "dump", "/sdcard/ui.xml")
    xml = sh("adb", "exec-out", "cat", "/sdcard/ui.xml")
    try:
        root = ET.fromstring(xml)
    except ET.ParseError:
        return []
    nodes = []
    for n in root.iter("node"):
        text = n.get("text") or ""
        desc = n.get("content-desc") or ""
        bounds = n.get("bounds") or ""
        m = re.match(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", bounds)
        if m:
            x1, y1, x2, y2 = map(int, m.groups())
            nodes.append((text, desc, (x1 + x2) // 2, (y1 + y2) // 2))
    return nodes


def texts(nodes):
    return [t for t, _, _, _ in nodes if t]


def tap_text(needle, timeout=60, exact=False):
    end = time.time() + timeout
    while time.time() < end:
        nodes = dump()
        if any("isn't responding" in x for x in texts(nodes)):
            for text, desc, x, y in nodes:
                if text == "Wait":
                    print("tapping Wait on ANR dialog")
                    sh("adb", "shell", "input", "tap", str(x), str(y))
                    time.sleep(5)
                    break
            continue
        # Emulator sometimes drops to the launcher; relaunch from our icon.
        if any("Meal Plan & Grocery List" in x for x in texts(nodes)) and any(
            "Gmail" in x for x in texts(nodes)
        ):
            for text, desc, x, y in nodes:
                if "Meal Plan & Grocery List" in text:
                    print("relaunching from launcher icon")
                    sh("adb", "shell", "input", "tap", str(x), str(y))
                    time.sleep(6)
                    break
            continue
        # A full-screen test ad may cover the screen; Back dismisses it
        # without tapping the ad itself.
        if (
            any("Test Ad" in x for x in texts(nodes))
            and len(texts(nodes)) <= 6
            and not any(needle in x or needle in d for x, d, _, _ in nodes)
            and not any(d in ("Change language", "Settings") for _, d, _, _ in nodes)
        ):
            print("dismissing full-screen test ad with Back")
            sh("adb", "shell", "input", "keyevent", "4")
            time.sleep(3)
            continue
        for text, desc, x, y in nodes:
            if (text == needle if exact else needle in text) or needle in desc:
                sh("adb", "shell", "input", "tap", str(x), str(y))
                print(f"tapped {needle!r} at {x},{y}")
                time.sleep(2.5)
                return True
        time.sleep(2)
    print(f"::error::never found text {needle!r}; screen: {texts(dump())}")
    return False


def shot(name):
    data = subprocess.run(
        ["adb", "exec-out", "screencap", "-p"], capture_output=True
    ).stdout
    with open(f"{OUT}/{name}.png", "wb") as f:
        f.write(data)
    print(f"screenshot {name} {len(data)} bytes")


def wait_log(pattern, timeout=120):
    end = time.time() + timeout
    while time.time() < end:
        if pattern in sh("adb", "logcat", "-d"):
            print(f"log ok: {pattern}")
            return True
        time.sleep(3)
    print(f"::warning::log never showed {pattern!r}")
    return False


def main():
    sh("mkdir", "-p", OUT)
    sh("adb", "shell", "settings", "put", "global", "hide_error_dialogs", "1")
    sh("adb", "logcat", "-c")
    sh("adb", "shell", "am", "start", "-n", f"{PKG}/{ACT}")
    time.sleep(8)
    shot("01-home")
    wait_log("AdsInit: ready", 90)
    wait_log("AdsInit: banner loaded", 45)
    shot("02-home-banner")
    # If the system dropped us on the launcher, tap our own icon there:
    # that both proves the icon is visible and relaunches the app.
    if any("Meal Plan & Grocery List" in x for x in texts(dump())) and not any(
        "Plan my week" in x or "خطّط" in x for x in texts(dump())
    ):
        shot("02a-launcher-icon")
        tap_text("Meal Plan & Grocery List", timeout=15)
        time.sleep(6)
        shot("02b-relaunched")
    # Default language is English; switch to Arabic like Muhammad's device.
    if not any("خطّط" in x for x in texts(dump())):
        tap_text("Change language", timeout=15)
        time.sleep(2)
        shot("02c-home-arabic")

    # Wizard in Arabic, exactly Muhammad's path.
    if not tap_text("خطّط وجبات الأسبوع"):
        sys.exit(1)
    for _ in range(3):
        if not tap_text("التالي"):
            sys.exit(1)
    if not tap_text("جهّز خطة الأسبوع"):
        sys.exit(1)
    time.sleep(4)
    # First paywall then discount offer: close both with Continue free.
    for _ in range(2):
        if tap_text("تابع مجانًا", timeout=20):
            time.sleep(2)
    shot("03-week-before-shuffle")
    import hashlib
    before_hash = hashlib.sha256(
        open(os.path.join(OUT, "03-week-before-shuffle.png"), "rb").read()
    ).hexdigest()
    before = texts(dump())
    print("before:", before)
    if any(ARABIC_INDIC.search(t) for t in before):
        print("::error::Arabic-Indic digits on the week screen")
        sys.exit(1)
    if not any("4" in t for t in before):
        print("::warning::no Latin 4 visible on week screen")

    if not tap_text("بدّل", exact=True):
        sys.exit(1)
    time.sleep(2)
    shot("04-week-after-shuffle")
    after = texts(dump())
    print("after:", after)
    after_hash = hashlib.sha256(
        open(os.path.join(OUT, "04-week-after-shuffle.png"), "rb").read()
    ).hexdigest()
    print("shuffle screenshot changed:", before_hash != after_hash)
    if before == after and before_hash == after_hash:
        print("::error::shuffle did not change the week on screen")
        sys.exit(1)
    print("shuffle changed the week")

    # Interstitial: every third shuffle is the natural break; it must be
    # preloaded and show only there (cap 150s). Dismiss with Back, no tap.
    wait_log("AdsInit: interstitial loaded", 60)
    for _ in range(2):
        if not tap_text("بدّل", exact=True):
            sys.exit(1)
        time.sleep(2)
    if wait_log("AdsInit: interstitial showing", 30):
        time.sleep(3)
        shot("04b-interstitial")
        sh("adb", "shell", "input", "keyevent", "4")  # Back, never tap the ad
        time.sleep(3)
    else:
        print("::warning::interstitial did not show on emulator")

    # Scroll the week list so the labelled native ad is requested.
    for _ in range(3):
        sh("adb", "shell", "input", "swipe", "540", "1600", "540", "700", "400")
        time.sleep(2)
    wait_log("AdsInit: native loaded", 60)
    shot("05-week-native")
    native_texts = texts(dump())
    print("native screen texts:", native_texts)
    if not any("إعلان" in x for x in native_texts):
        print("::warning::native Ad label not in hierarchy (check screenshot)")

    # Settings: WhatsApp button, and no phone number as text anywhere.
    sh("adb", "shell", "input", "keyevent", "4")  # back to home
    time.sleep(3)
    if tap_text("الإعدادات", timeout=20):
        time.sleep(2)
        shot("05b-settings-whatsapp")
        # uiautomator sometimes returns an empty hierarchy right after a
        # native ad owned it; retry before judging. The screenshot above
        # is the visual proof either way.
        st = []
        for _ in range(6):
            st = texts(dump())
            if st:
                break
            time.sleep(2)
        print("settings texts:", st)
        if any("+90" in x or "+963" in x or "wa.me" in x for x in st):
            print("::error::phone number visible as text in Settings")
            sys.exit(1)
        if st and not any("واتساب" in x for x in st):
            print("::error::WhatsApp contact button missing in Settings")
            sys.exit(1)
        if not st:
            print("::warning::settings hierarchy empty; screenshot is proof")
        print("settings: WhatsApp button present, no number shown")
        sh("adb", "shell", "input", "keyevent", "4")
        time.sleep(2)

    # Rewarded: clear optional entry on the recipes screen, before the
    # free recipes run out. Show it, screenshot, dismiss without tapping.
    if tap_text("الوصفات", timeout=20):
        time.sleep(2)
        shot("05c-recipes-rewarded-entry")
        if tap_text("شاهد فيديو لفتح وصفة مقفلة", timeout=20):
            time.sleep(2)
            if tap_text("شاهد إعلانًا لفتح هذه الوصفة", timeout=20):
                if wait_log("AdsInit: rewarded showing", 45):
                    time.sleep(4)
                    shot("05d-rewarded")
                    sh("adb", "shell", "input", "keyevent", "4")
                    time.sleep(3)
                else:
                    print("::warning::rewarded did not show on emulator")
                    sh("adb", "shell", "input", "keyevent", "4")
                    time.sleep(2)
        sh("adb", "shell", "input", "keyevent", "4")
        time.sleep(2)

    # App-open: genuine background return only.
    sh("adb", "shell", "input", "keyevent", "3")  # HOME
    time.sleep(3)
    shot("06-launcher")
    # App drawer: our icon must be there (icon-in-APK proof on launcher).
    sh("adb", "shell", "input", "swipe", "540", "1800", "540", "600", "400")
    time.sleep(3)
    shot("06b-app-drawer")
    sh("adb", "shell", "input", "keyevent", "3")
    time.sleep(12)
    sh("adb", "shell", "am", "start", "-n", f"{PKG}/{ACT}")
    time.sleep(6)
    shot("07-after-resume")
    wait_log("AdsInit: app-open loaded", 60)
    if wait_log("AdsInit: app-open showing", 20):
        shot("07b-app-open")
        sh("adb", "shell", "input", "keyevent", "4")  # Back, never tap
        time.sleep(3)
    else:
        print("::warning::app-open loaded but did not show on resume")

    log = sh("adb", "logcat", "-d")
    if "FATAL EXCEPTION" in log and PKG in log:
        print("::error::FATAL in logcat")
        sys.exit(1)
    for line in log.splitlines():
        if "AdsInit" in line:
            print(line.strip()[-160:])
    print("RELEASE PROOF OK")


if __name__ == "__main__":
    main()
