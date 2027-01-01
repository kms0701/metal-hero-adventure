#!/usr/bin/env bash
set -euo pipefail

APK_PATH="${1:-build/metal-hero-adventure.apk}"
PKG="com.kms0701.metalheroadventure"
OUT_DIR="build/smoke-results"
mkdir -p "${OUT_DIR}"

echo "=== 1. Installing APK: ${APK_PATH} ==="
adb install -r "${APK_PATH}"

echo "=== 2. Clearing logcat & resetting gfxinfo ==="
adb logcat -c
adb shell dumpsys gfxinfo "${PKG}" reset || true

echo "=== 3. Launching Metal Hero Adventure ==="
adb shell monkey -p "${PKG}" -c android.intent.category.LAUNCHER 1
sleep 6

# Detect screen dimensions (landscape width x height)
SIZE_RAW=$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -n 1)
W=$(echo "${SIZE_RAW}" | cut -dx -f1)
H=$(echo "${SIZE_RAW}" | cut -dx -f2)
if [ "${W}" -lt "${H}" ]; then
  TMP="${W}"; W="${H}"; H="${TMP}"
fi
echo "Detected landscape resolution: ${W}x${H}"

pct_x() { awk -v v="${W}" -v p="$1" 'BEGIN { printf "%d", v * p }'; }
pct_y() { awk -v v="${H}" -v p="$1" 'BEGIN { printf "%d", v * p }'; }

adb exec-out screencap -p > "${OUT_DIR}/01_title_screen.png"

echo "=== 4. Tapping START button ==="
adb shell input tap "$(pct_x 0.58)" "$(pct_y 0.36)"
sleep 3
adb exec-out screencap -p > "${OUT_DIR}/02_stage1_start.png"

echo "=== 5. Running scripted touch sequence (Move -> Jump -> Bomb -> Aim Up) ==="
# Hold Right (swipe in place for 1200ms)
RX=$(pct_x 0.20); RY=$(pct_y 0.86)
JX=$(pct_x 0.91); JY=$(pct_y 0.85)
BX=$(pct_x 0.78); BY=$(pct_y 0.86)
UX=$(pct_x 0.14); UY=$(pct_y 0.69)

for round in 1 2 3; do
  echo "  Round ${round}: move right + jump + bomb"
  adb shell input swipe "${RX}" "${RY}" "${RX}" "${RY}" 900
  adb shell input tap "${JX}" "${JY}"
  sleep 0.5
  adb shell input tap "${BX}" "${BY}"
  sleep 0.5
  adb shell input swipe "${UX}" "${UY}" "${UX}" "${UY}" 500
done

adb exec-out screencap -p > "${OUT_DIR}/03_in_combat.png"

echo "=== 6. Collecting gfxinfo FPS / frame stats & logcat ==="
adb shell dumpsys gfxinfo "${PKG}" > "${OUT_DIR}/gfxinfo.txt" || true
adb logcat -d > "${OUT_DIR}/logcat.txt" || true

echo "--- Frame Stats Summary ---"
grep -E "Total frames rendered|Janky frames|50th percentile|90th percentile|95th percentile|99th percentile" "${OUT_DIR}/gfxinfo.txt" || true

echo "=== 7. Checking for Fatal Crashes / ANRs ==="
if grep -qE "FATAL EXCEPTION|ANR in ${PKG}|SIGSEGV" "${OUT_DIR}/logcat.txt"; then
  echo "[FAIL] Crash or ANR detected in logcat!"
  grep -nE "FATAL EXCEPTION|ANR in ${PKG}|SIGSEGV" "${OUT_DIR}/logcat.txt" | head -n 30
  exit 1
fi

# Verify app process is still alive
if ! adb shell pidof "${PKG}" >/dev/null 2>&1; then
  echo "[FAIL] App process ${PKG} exited unexpectedly!"
  exit 1
fi

echo "=== Smoke Test PASSED! Process alive, 0 crashes/ANRs ==="
