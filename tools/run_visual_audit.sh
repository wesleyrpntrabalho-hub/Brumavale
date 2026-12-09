#!/usr/bin/env bash
set -euo pipefail
root="$(pwd)"
out="$root/audit"
mkdir -p "$out/captures"
baseline="$(gh release view --json tagName --jq .tagName)"
git fetch --tags --quiet
echo "$baseline" > "$out/baseline-tag.txt"
capture() {
  local ref="$1" label="$2" work
  work="$(mktemp -d)"
  rmdir "$work"
  git worktree add --detach "$work" "$ref" >/dev/null
  (
    cd "$work"
    cp "$root/tests/render_visual_audit.gd" tests/render_visual_audit.gd
    export AUDIT_OUT="$out/captures/$label"
    export XDG_DATA_HOME="$(mktemp -d)"
    mkdir -p "$AUDIT_OUT"
    godot --headless --editor --import --quit > "$AUDIT_OUT/import.log" 2>&1 || exit $?
    LIBGL_ALWAYS_SOFTWARE=1 timeout 300 xvfb-run -a -s "-screen 0 1280x900x24" godot --audio-driver Dummy --rendering-method gl_compatibility --script tests/render_visual_audit.gd > "$AUDIT_OUT/render.log" 2>&1 || exit $?
    if grep -E "SCRIPT ERROR|Parse Error|Failed loading resource" "$AUDIT_OUT/render.log"; then exit 1; fi
    rm -rf "$XDG_DATA_HOME"
  ) || { cat "$out/captures/$label/"*.log; git worktree remove --force "$work"; return 1; }
  git worktree remove --force "$work"
}
capture "$baseline" baseline
capture "$GITHUB_SHA" candidate
python tools/visual_audit.py compare "$out/captures/baseline" "$out/captures/candidate" "$out/current" "$baseline to candidate" --candidate-sha "$GITHUB_SHA" --baseline-tag "$baseline"
cp "$out/current/report.json" "$out/report.json"
# Initial retrospective: replay the identical fixture on the four prior
# graphical releases plus their predecessor. Never use old marketing images.
if [ "$baseline" = content-91 ] && [ "${AUDIT_RETROSPECTIVE:-0}" = 1 ]; then
  for tag in content-83 content-87 content-88 content-90 content-91; do
    if [ "$tag" = "$baseline" ]; then
      cp -a "$out/captures/baseline" "$out/captures/$tag"
    else
      capture "$tag" "$tag"
    fi
  done
  old=content-83
  for new in content-87 content-88 content-90 content-91; do
    python tools/visual_audit.py compare "$out/captures/$old" "$out/captures/$new" "$out/history/$old-to-$new" "$old to $new"
    old="$new"
  done
fi
