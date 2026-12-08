#!/usr/bin/env bash
set -euo pipefail
# This runner-only build is never published. It contains the same gameplay,
# but starts a deterministic test scene instead of the release launcher.
mkdir -p dist
if [ "${1:-}" = "build" ]; then
sed -e 's/^extends SceneTree$/extends Node/' \
    -e 's/^func _initialize()/func _ready()/' \
    -e 's/\<root\>/get_tree().root/g' \
    -e 's/await process_frame/await get_tree().process_frame/g' \
    -e 's/quit(failures)/get_tree().quit(failures)/' \
    tests/test_runtime.gd > game/runtime_test_ci.gd
cat > game/runtime_test_ci.tscn <<'SCENE'
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://game/runtime_test_ci.gd" id="1"]
[node name="AndroidRuntimeTest" type="Node"]
script = ExtResource("1")
SCENE
sed -i 's|^run/main_scene=.*|run/main_scene="res://game/runtime_test_ci.tscn"|' project.godot
sed -i -e 's/^architectures\/armeabi-v7a=true/architectures\/armeabi-v7a=false/' \
       -e 's/^architectures\/arm64-v8a=true/architectures\/arm64-v8a=false/' \
       -e 's/^architectures\/x86_64=false/architectures\/x86_64=true/' export_presets.cfg
# Testing signs with an ephemeral debug key; release signing secrets are not used.
key="$RUNNER_TEMP/brumavale-runtime-debug.keystore"
keytool -genkeypair -noprompt -keystore "$key" -storepass android -keypass android -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 7 -dname "CN=Android Debug,O=Android,C=US"
mkdir -p "$HOME/.config/godot"
printf '[gd_resource type="EditorSettings" format=3]\n\n[resource]\nexport/android/android_sdk_path = "%s"\nexport/android/java_sdk_path = "%s"\nexport/android/debug_keystore = "%s"\nexport/android/debug_keystore_user = "androiddebugkey"\nexport/android/debug_keystore_pass = "android"\n' "$ANDROID_HOME" "$JAVA_HOME" "$key" > "$HOME/.config/godot/editor_settings-4.7.tres"
export GODOT_ANDROID_KEYSTORE_DEBUG_PATH="$key"
export GODOT_ANDROID_KEYSTORE_DEBUG_USER=androiddebugkey
export GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD=android
godot --headless --editor --import --quit
godot --headless --check-only --script game/runtime_test_ci.gd
godot --headless --export-debug Android dist/Brumavale-runtime.apk
test -s dist/Brumavale-runtime.apk
exit 0
fi
if [ "${1:-}" != "run" ]; then echo "Use build or run"; exit 2; fi
test -s dist/Brumavale-runtime.apk
# The editor can shut down its own ADB server, so build before the emulator
# starts. Reconnect explicitly if the emulator is still registering.
adb start-server
adb reconnect offline || true
timeout 90 adb wait-for-device
adb devices -l
# Actual native Android WebSocket integration, not a mocked connection.
PORT=18263 python server/relay.py >dist/android-relay.log 2>&1 &
relay_pid=$!
trap 'adb reverse --remove tcp:18263 >/dev/null 2>&1 || true; kill "$relay_pid" 2>/dev/null || true' EXIT
for _ in $(seq 1 30); do
    if curl -fsS "http://127.0.0.1:18263/health" >/dev/null; then break; fi
    sleep .2
done
curl -fsS "http://127.0.0.1:18263/health"
adb reverse tcp:18263 tcp:18263
installed=0
for _ in $(seq 1 5); do
    if adb install -r dist/Brumavale-runtime.apk; then installed=1; break; fi
    sleep 3
    adb reconnect offline || true
    timeout 30 adb wait-for-device
done
test "$installed" -eq 1
adb logcat -c
adb shell monkey -p org.brumavale.rpg -c android.intent.category.LAUNCHER 1
success=0
for _ in $(seq 1 90); do
    sleep 2
    adb logcat -d -v threadtime > dist/android-runtime.log
    if grep -q 'ANDROID RUNTIME TEST: .* · OK' dist/android-runtime.log; then
        success=1
        break
    fi
    if grep -Eq 'ANDROID RUNTIME TEST: .*failures|SCRIPT ERROR' dist/android-runtime.log; then break; fi
done
# Catch native exceptions in the actual Android process, including teardown.
sleep 3
adb logcat -d -v threadtime > dist/android-runtime.log
grep -E 'ANDROID RUNTIME TEST:|ANDROID ONLINE SOCKET:|SCRIPT ERROR|FATAL EXCEPTION|Fatal signal|org.brumavale.rpg' dist/android-runtime.log | tail -45 || true
if [ "$success" -ne 1 ]; then
    echo "Android gameplay did not reach the success marker."
    exit 1
fi
if grep -q 'SCRIPT ERROR' dist/android-runtime.log; then exit 1; fi
grep -q 'ANDROID ONLINE SOCKET: .* · OK' dist/android-runtime.log
adb logcat -b crash -d -v threadtime > dist/android-runtime-crash.log
if grep -q 'org.brumavale.rpg' dist/android-runtime-crash.log; then
    cat dist/android-runtime-crash.log
    exit 1
fi
