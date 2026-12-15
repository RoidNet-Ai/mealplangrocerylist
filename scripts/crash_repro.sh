#!/usr/bin/env bash
# Fresh-install RELEASE walk for mealplangrocerylist on the booted emulator.
# Usage: crash_repro.sh <apk> <outdir> [locale]
# Path (text search via uiautomator dump, no blind coordinates):
#   cold launch -> Home -> Plan my week wizard (Next x3, Build my week)
#   -> paywall once after onboarding (closed with Continue free if shown)
#   -> back Home -> Recipes -> free recipe -> locked Meal Planner Plus row
#   (opens paywall) -> back Home -> Settings.
# Fails on process death / FATAL EXCEPTION, and on missing essential screens.
set -uo pipefail
APK="$1"; OUT="${2:-crash-out}"; LOCALE="${3:-}"
PKG=com.roidnet.mealplan.grocerylist
mkdir -p "$OUT"
WALK_FAIL=0
echo "== device =="; adb shell getprop ro.product.cpu.abi; adb shell getprop ro.build.version.sdk
if [ -n "$LOCALE" ]; then
  adb shell "cmd locale set-app-locales $PKG --locales $LOCALE" || true
  adb shell settings put system system_locales "$LOCALE" || true
fi
adb uninstall "$PKG" >/dev/null 2>&1 || true
echo "== install $APK =="
adb install -r "$APK" 2>&1 | tee "$OUT/install.txt"
adb shell dumpsys package "$PKG" | grep -E 'versionCode|versionName|primaryCpuAbi|firstInstallTime' | head -5 || true
adb logcat -c || true
echo "== cold launch =="
adb shell am start -S -W -n "$PKG/com.roidnet.mealplangrocerylist.MainActivity" 2>&1 | tee "$OUT/launch.txt" || true
sleep 20
PID=$(adb shell pidof "$PKG" 2>/dev/null | tr -d '\r' || true)
echo "PID after 20s: ${PID:-DEAD}"
adb shell dumpsys window 2>/dev/null | grep -E 'mCurrentFocus|mFocusedApp' | head -5 || true

dump_ui() {
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  adb pull /sdcard/ui.xml "$OUT/ui.xml" >/dev/null 2>&1 || true
}
shot() { adb exec-out screencap -p > "$OUT/$1.png" || true; dump_ui; cp "$OUT/ui.xml" "$OUT/$1.xml" 2>/dev/null || true; echo "captured $1"; }
# tap_text <needle>: first node whose text/content-desc contains needle.
tap_text() {
  local needle="$1"
  dump_ui
  python3 - "$needle" "$OUT/ui.xml" > /tmp/tap.txt <<'PYEOF'
import re,sys
needle,path=sys.argv[1],sys.argv[2]
try: xml=open(path,encoding='utf-8',errors='ignore').read()
except OSError: sys.exit(0)
for m in re.finditer(r'<node[^>]*>',xml):
    tag=m.group(0)
    labels=re.findall(r'(?:text|content-desc)="([^"]*)"',tag)
    b=re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',tag)
    if b and any(needle.lower() in l.lower() for l in labels if l):
        print((int(b.group(1))+int(b.group(3)))//2,(int(b.group(2))+int(b.group(4)))//2); break
PYEOF
  local x y; read -r x y < /tmp/tap.txt || true
  if [ -z "${x:-}" ]; then echo "tap not found: $needle"; return 1; fi
  echo "tap $needle at $x $y"; adb shell input tap "$x" "$y"; sleep 3
}
# tap_any <label...>: try EN then AR labels.
tap_any() { local l; for l in "$@"; do tap_text "$l" && return 0; done; return 1; }
has_text() { dump_ui; grep -qiF "$1" "$OUT/ui.xml" 2>/dev/null; }
essential() { # essential <description> <labels...>
  local desc="$1"; shift
  if ! tap_any "$@"; then echo "WALK_MISSING $desc"; WALK_FAIL=1; return 1; fi
}
# First free recipe card: topmost text node in the list area that is not
# chrome (title/search/filters/locked row).
tap_first_recipe() {
  dump_ui
  python3 - "$OUT/ui.xml" > /tmp/tap.txt <<'PYEOF'
import re,sys
xml=open(sys.argv[1],encoding='utf-8',errors='ignore').read()
skip=('recipes','search','all','favorites','fast','veggie','leftovers',
      'meal planner plus','الوصفات','ابحث','الكل','المفضلة','سريعة','نباتي',
      'يكفي ليلتين','خطة الوجبات بلس','rest of the recipes','بقية الوصفات')
best=None
for m in re.finditer(r'<node[^>]*>',xml):
    tag=m.group(0)
    labels=[l for l in re.findall(r'(?:text|content-desc)="([^"]*)"',tag) if l.strip()]
    b=re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',tag)
    if not b or not labels: continue
    x1,y1,x2,y2=map(int,b.groups())
    label=labels[0].strip()
    if y1<520 or len(label)<3: continue
    if any(s in label.lower() for s in skip): continue
    if best is None or y1<best[0]: best=(y1,(x1+x2)//2,(y1+y2)//2,label)
if best: print(best[1],best[2],best[3])
PYEOF
  local x y rest; read -r x y rest < /tmp/tap.txt || true
  if [ -z "${x:-}" ]; then echo "tap not found: first free recipe"; return 1; fi
  echo "tap first free recipe '$rest' at $x $y"; adb shell input tap "$x" "$y"; sleep 3
}
dismiss_anr() {
  # Emulator Pixel Launcher ANR dialog can cover the app; tap Wait.
  for i in 1 2 3 4 5; do
    if has_text "isn't responding"; then tap_text "Close app" || tap_text "Wait" || true; sleep 3; else break; fi
  done
}
dismiss_consent() {
  # Google UMP form may precede Home on a fresh install.
  if has_text "consent" || has_text "الموافقة"; then
    shot 01b_consent
    tap_any "Do not consent" "Consent" "موافق" "أوافق" || true
    sleep 3
  fi
}

shot 01_cold_launch_home
grep -oE 'text="[^"]+"' "$OUT/ui.xml" 2>/dev/null | head -40 || true

if [ -n "$PID" ]; then
  dismiss_anr
  dismiss_consent
  dismiss_anr
  shot 02_home
  # Wizard / onboarding.
  essential "Plan my week" "Plan my week" "خطّط وجبات الأسبوع" || true
  shot 03_wizard_people
  essential "wizard Next 1" "Next" "التالي" || true
  shot 04_wizard_dinners
  essential "wizard Next 2" "Next" "التالي" || true
  shot 05_wizard_kitchen
  essential "wizard Next 3" "Next" "التالي" || true
  shot 06_wizard_diet
  essential "Build my week" "Build my week" "جهّز خطة الأسبوع" || true
  sleep 6
  shot 07_after_wizard_paywall_or_plan
  # Paywall once after onboarding (only if an offer loaded); close it.
  if tap_any "Continue free" "تابع مجانًا"; then
    echo "paywall shown once after onboarding and closed"
    sleep 3; shot 07b_discount_paywall
    tap_any "Continue free" "تابع مجانًا" && echo "discount paywall shown after first close and closed"
  else
    echo "WARN no onboarding paywall visible (offer may not have loaded)"
  fi
  shot 08_plan
  adb shell input keyevent KEYCODE_BACK || true; sleep 3
  shot 09_home_with_plan
  # Recipes: free recipe opens in full.
  essential "Recipes" "Recipes" "الوصفات" || true
  shot 10_recipes
  if tap_first_recipe; then :; else echo "WALK_MISSING free recipe"; WALK_FAIL=1; fi
  shot 11_free_recipe
  adb shell input keyevent KEYCODE_BACK || true; sleep 3
  # Locked row at the end of the free list; scroll until it appears.
  FOUND_LOCKED=0
  for i in $(seq 1 25); do
    if has_text "Meal Planner Plus" || has_text "خطة الوجبات بلس"; then FOUND_LOCKED=1; break; fi
    adb shell input swipe 540 1800 540 700 400 || true; sleep 2
  done
  shot 12_locked_row
  if [ "$FOUND_LOCKED" = "1" ]; then
    tap_any "Meal Planner Plus" "خطة الوجبات بلس" || true
    sleep 4; shot 13_locked_paywall
    tap_any "Continue free" "تابع مجانًا" || adb shell input keyevent KEYCODE_BACK || true
    sleep 3
  else
    echo "WALK_MISSING locked Meal Planner Plus row"; WALK_FAIL=1
  fi
  adb shell input keyevent KEYCODE_BACK || true; sleep 3
  shot 14_home_again
  # Settings via its tooltip/content-desc (gear icon on Home).
  essential "Settings" "Settings" "الإعدادات" || true
  shot 15_settings
  PID=$(adb shell pidof "$PKG" 2>/dev/null | tr -d '\r' || true)
  echo "PID after walk: ${PID:-DEAD}"
fi

adb logcat -d > "$OUT/logcat.txt" 2>&1 || true
echo "== fatal / flutter errors =="
grep -nE 'FATAL EXCEPTION|AndroidRuntime|Process: com.roidnet|flutter.*(Exception|Error)|E/flutter|Unhandled|SIGSEGV|SIGABRT|tombstone' "$OUT/logcat.txt" | head -80 || true
echo "== logcat tail (app) =="
grep -iE 'mealplan|grocerylist|flutter|AdsInit|RevenueCat|Purchases|google_mobile_ads|UMP|consent' "$OUT/logcat.txt" | tail -60 || true
ls -la "$OUT"
if [ -z "$PID" ]; then echo "RESULT CRASH process-dead"; exit 2; fi
if grep -q 'FATAL EXCEPTION' "$OUT/logcat.txt"; then echo "RESULT CRASH fatal-exception"; exit 3; fi
if [ "$WALK_FAIL" != "0" ]; then echo "RESULT WALK_INCOMPLETE pid=$PID"; exit 4; fi
echo "RESULT ALIVE pid=$PID walk=complete"
