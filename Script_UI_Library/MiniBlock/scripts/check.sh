#!/usr/bin/env bash
# One-command MiniBlock checks: syntax, version consistency and full regression.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

VERSION=$(sed -n 's/^local VERSION = "\([^"]*\)".*/\1/p' loader/MiniBlock.lua | head -n 1)
if [ -z "$VERSION" ]; then
    echo "FAIL: cannot read VERSION from loader/MiniBlock.lua" >&2
    exit 1
fi

for file in loader/MiniBlock.lua modules/*.lua Demo.lua Install.luau tests/regression.lua; do
    lua -e "assert(loadfile('$file'))" >/dev/null
done

grep -q "Current version: \*\*$VERSION\*\*" README.md
grep -q "版本：$VERSION" docs/DEVELOPMENT_ZH-CN.md

lua tests/regression.lua

echo "PASS: MiniBlock $VERSION (syntax, version and regression)"
