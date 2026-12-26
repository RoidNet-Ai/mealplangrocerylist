#!/usr/bin/env bash
# Runs on the CI runner inside an Android emulator: installs the debug build,
# walks the app, and captures real screenshots from the device.
set -uo pipefail

pkg=com.roidnet.mealplan.grocerylist
out=build/emulator-shots
mkdir -p "$out"

shot() { local f="$out/$1.png"; for i in 1 2; do adb exec-out screencap -p > "$f" 2>/dev/null; [ -s "$f" ] && break; sleep 2; done; [ -s "$f" ] || { echo "::error::screencap wrote nothing for $1 after two attempts; this lane's evidence would be missing that frame"; exit 1; }; echo "captured $1"; }
tap() { adb shell input tap "$1" "$2" || true; sleep "${3:-2}"; }

dump_ui() {
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  adb pull /sdcard/ui.xml "$out/ui-$1.xml" >/dev/null 2>&1 || true
  cp /tmp/ui.xml "$out/ui-$1.xml" 2>/dev/null || true
}

find_node() {
  local pattern="$1"
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  adb pull /sdcard/ui.xml /tmp/ui.xml >/dev/null 2>&1 || true
  python3 - "$pattern" <<'PY'
import re, sys, xml.etree.ElementTree as ET
try:
    root = ET.parse('/tmp/ui.xml').getroot()
except Exception:
    sys.exit(0)
pat = re.compile(sys.argv[1])
for node in root.iter('node'):
    text = (node.get('text') or '') + ' ' + (node.get('content-desc') or '')
    m = re.match(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]', node.get('bounds') or '')
    if not (text.strip() and pat.search(text) and m):
        continue
    x = (int(m.group(1)) + int(m.group(3))) // 2
    y = (int(m.group(2)) + int(m.group(4))) // 2
    print(x, y)
    break
PY
}

wait_node() {
  local pattern="$1" limit="${2:-150}" t=0 coords
  while [ "$t" -lt "$limit" ]; do
    coords=$(find_node "$pattern")
    if [ -n "$coords" ]; then echo "'$pattern' on screen after ${t}s"; return 0; fi
    sleep 3; t=$((t + 3))
  done
  echo "'$pattern' never appeared"; return 1
}

tap_text() {
  local pattern="$1" fx="$2" fy="$3" wait="${4:-3}" coords
  coords=$(find_node "$pattern")
  if [ -n "$coords" ]; then echo "tap '$pattern' at $coords"; adb shell input tap $coords || true
  else echo "no node for '$pattern', tapping $fx,$fy"; adb shell input tap "$fx" "$fy" || true; fi
  sleep "$wait"
}

echo "waiting for device"; adb wait-for-device
for s in window_animation_scale transition_animation_scale animator_duration_scale; do
  adb shell settings put global "$s" 0 || true
done
adb shell wm size || true
adb shell am force-stop com.google.android.apps.nexuslauncher || true
adb shell settings put global anr_show_background 0 || true

echo "installing"
adb install -r build/app/outputs/flutter-apk/app-debug.apk

echo "launching"
adb shell monkey -p "$pkg" -c android.intent.category.LAUNCHER 1 || true
sleep 12

# The store set is taken in the listing's language; the app keeps its own
# language setting, which the capture build seeds from CAPTURE_LOCALE.
LOC="${CAPTURE_LOCALE:-en}"
if [ "$LOC" = "ar" ]; then
  L_CTAW='خطّط وجبات الأسبوع|خطّط'; L_NEXT='^التالي$'; L_BUILD='جهّز خطة الأسبوع'
  L_GROCERY='قائمة التسوق'; L_RECIPES='^الوصفات$'; L_COOK='ابدأ الطهي|ابدأ الطبخ'
  FX_RECIPES=880
else
  L_CTAW='Plan my week'; L_NEXT='^Next$'; L_BUILD='Build my week'
  L_GROCERY='Grocery list'; L_RECIPES='^Recipes$'; L_COOK='Start cooking'
  FX_RECIPES=200
fi

# 1. Home, as a fresh install shows it.
wait_node "$L_CTAW|Dinner this week|Meal Planner" 240
shot 01-home; dump_ui 01

# 2. The wizard: people, then three Nexts, then build.
tap_text "$L_CTAW" 540 1100 5
shot 02-wizard; dump_ui 02
for i in 1 2 3; do tap_text "$L_NEXT" 540 2200 4; done
shot 03-wizard-last; dump_ui 03
tap_text "$L_BUILD" 540 2200 10
shot 04-plan; dump_ui 04

# 3. Grocery list, then the recipes tab from home.
tap_text "$L_GROCERY" 540 2200 6
shot 05-grocery; dump_ui 05
adb shell input keyevent 4 || true; sleep 4
adb shell input keyevent 4 || true; sleep 4
shot 06-home-again; dump_ui 06
tap_text "$L_RECIPES" 200 2300 6
shot 07-recipes; dump_ui 07
tap_text 'Mujadara|Chickpeas|Stew|Bake' 540 900 6
shot 08-recipe; dump_ui 08
tap_text "$L_COOK" 540 2200 6
shot 09-cook; dump_ui 09
adb shell input keyevent 4 || true; sleep 4

# 4. Pantry packs and saved plans, from the home tab bar.
adb shell input keyevent 4 || true; sleep 4
tap_text 'Pantry packs' 540 2300 6
shot 10-pantry; dump_ui 10
adb shell input keyevent 4 || true; sleep 4
tap_text 'Saved plans' 900 2300 6
shot 11-saved; dump_ui 11

ls -la "$out"
