#!/usr/bin/env bash
# One-command MiniBlock checks: syntax, version consistency and full regression.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

LUA=lua5.4
command -v "$LUA" >/dev/null 2>&1 || LUA=lua

VERSION=$(sed -n 's/^local VERSION = "\([^"]*\)".*/\1/p' loader/MiniBlock.lua | head -n 1)
if [ -z "$VERSION" ]; then
    echo "FAIL: cannot read VERSION from loader/MiniBlock.lua" >&2
    exit 1
fi

for file in loader/MiniBlock.lua modules/*.lua Demo.lua Install.luau tests/regression.lua; do
    "$LUA" -e "assert(loadfile('$file'))" >/dev/null
done

grep -q "Current version: \*\*$VERSION\*\*" README.md
grep -q "版本：$VERSION" docs/DEVELOPMENT_ZH-CN.md
grep -q "MiniBlock $VERSION" Demo.lua
python3 - "$VERSION" <<'PY'
import re, sys
v = sys.argv[1]
assert ('MiniBlock ' + v) in open('Demo.lua').read()
loader = open('loader/MiniBlock.lua').read()
order = re.findall(r'"([a-z_]+)"', re.search(r'MODULE_ORDER = \{(.*?)\}', loader, re.S).group(1))
install = open('Install.luau').read()
installed = re.findall(r'"([a-z_]+)"', re.search(r'MODULES = \{(.*?)\}', install, re.S).group(1))
assert order == installed, (order, installed)
PY

"$LUA" tests/regression.lua

echo "PASS: MiniBlock $VERSION (syntax, version and regression)"
