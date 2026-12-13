#!/usr/bin/env bash
set -euo pipefail
export PATH="$HOME/.npm-global/bin:$HOME/layerfs/target/debug:$PATH"
# Load runtime key from local env file without echoing it
set -a
source "$HOME/.dsh/.env"
set +a

export LAYERFS_ROOT="${LAYERFS_ROOT:-$HOME/.cache/oar-layerfs-demo}"
export LAYERFS_CALLER="${LAYERFS_CALLER:-oar-demo}"
export DEMO_CWD="$LAYERFS_ROOT/ws"
export DEMO_OUT="${DEMO_OUT:-$HOME/oar/oar-trial-run/host-workspace-resume-live}"
export DSH_MODEL="${DSH_MODEL:?set DSH_MODEL to a configured model id}"

# Clean previous run if any
layerfs workspace unmount host:ws >/dev/null 2>&1 || true
layerfs workspace unmount host:other >/dev/null 2>&1 || true
rm -rf "$LAYERFS_ROOT" "$DEMO_OUT"
mkdir -p "$LAYERFS_ROOT/src" "$DEMO_CWD" "$DEMO_OUT"
printf '# Demo workspace\n' > "$LAYERFS_ROOT/src/README.md"

layerfs home init
layerfs store create demo
layerfs project init demo/oar "$LAYERFS_ROOT/src"

layerfs branch fork demo/oar ws main
printf 'ws\n' | layerfs file write demo/oar ws /.workspace-id -m "write sentinel for ws"

layerfs branch fork demo/oar other main
printf 'other\n' | layerfs file write demo/oar other /.workspace-id -m "write sentinel for other"

RESTORE='layerfs workspace mount demo/oar "$WS_REF" --host --path "$WS_CWD" --name "$WS_REF"'
RELEASE='layerfs workspace commit "host:$WS_REF" -m "release $WS_REF" || true; layerfs workspace unmount "host:$WS_REF"'

cd "$HOME/oar"
pnpm tsx experiments/host-workspace-resume/probe.ts dsh \
  --cwd "$DEMO_CWD" \
  --ref ws \
  --wrong-ref other \
  --restore "$RESTORE" \
  --release "$RELEASE" \
  --model "$DSH_MODEL" \
  --out "$DEMO_OUT"
