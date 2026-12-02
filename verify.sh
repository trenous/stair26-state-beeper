#!/bin/sh
set -eu
repo=$(CDPATH='' cd "$(dirname "$0")" && pwd)
revision=e1fb9aaee9eebaacd3f8c1e2911ad80c2714d48e
family=turing-machines/pa-independent-beepers
checkout=$(mktemp -d "${TMPDIR:-/tmp}/stair26-state.XXXXXXXX")
trap 'rm -rf "$checkout"' EXIT
trap 'exit 1' HUP INT TERM

git -C "$checkout" init -q
git -C "$checkout" remote add origin https://github.com/Mira-Cult/math.git
git -C "$checkout" sparse-checkout set lean/tmlib "$family"
git -C "$checkout" fetch -q --depth 1 --filter=blob:none origin "$revision"
git -C "$checkout" checkout -q --detach "$revision"
cd "$checkout/$family/lean"
cmp lean-toolchain "$repo/lean-toolchain"
lake build BeeperPA.Stair26.PublicTable
mkdir witness
cp "$repo/State27.lean" "$repo/machine.tm" witness/
lake env lean witness/State27.lean
