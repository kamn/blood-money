#!/bin/bash
# docs/install.sh with a download made here: it installs, brings up to date, and refuses what is damaged.
# tests/install.sh PROGRAM
set -eu
cd "$(dirname "$0")/.."
sum256() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir "$T/from" "$T/tmp"
chip=$(uname -m | sed 's/arm64/aarch64/'); [ "$(uname -s)" = Darwin ] && system=apple-darwin || system=unknown-linux-musl
file=blood-money-$chip-$system.tar.gz
tar -czf "$T/from/$file" -C "$(dirname "$1")" blood-money
(cd "$T/from" && sum256 "$file" >"$file.sha256")
export BLOOD_MONEY_FROM="file://$T/from" BLOOD_MONEY_BIN="$T/a folder/bin" TMPDIR="$T/tmp"
bad() { echo "FAILED: $1"; exit 1; }

sh docs/install.sh | grep -q "not in your PATH" || bad "PATH"
cmp "$1" "$BLOOD_MONEY_BIN/blood-money" || bad "first time"
echo old >"$BLOOD_MONEY_BIN/blood-money"
PATH="$BLOOD_MONEY_BIN:$PATH" sh docs/install.sh | grep -q "Next: blood-money guide" || bad "with PATH"
cmp "$1" "$BLOOD_MONEY_BIN/blood-money" || bad "again"
cp "$T/from/$file" "$T/good"
# One byte more, a program that does not run, and no download at all: what is there stays.
echo >>"$T/from/$file"; if sh docs/install.sh 2>"$T/err"; then bad "damaged"; fi; grep -q checksum "$T/err" || bad "says damaged"
(cd "$T" && echo "exit 1" >blood-money && chmod +x blood-money && tar -czf "from/$file" blood-money && cd from && sum256 "$file" >"$file.sha256")
if sh docs/install.sh 2>"$T/err"; then bad "does not run"; fi; grep -q "does not run" "$T/err" || bad "says does not run"
rm "$T/from/$file"; if sh docs/install.sh 2>"$T/err"; then bad "missing"; fi; grep -q "/releases" "$T/err" || bad "says how else"
# Broken off anywhere before its last line, it does nothing.
rm "$BLOOD_MONEY_BIN/blood-money"
mv "$T/good" "$T/from/$file"; (cd "$T/from" && sum256 "$file" >"$file.sha256")
for n in $(seq 1 $(($(wc -l <docs/install.sh) - 1))); do head -n "$n" docs/install.sh | sh >/dev/null 2>&1 || true; done
[ ! -e "$BLOOD_MONEY_BIN/blood-money" ] || bad "broken off"
[ -z "$(ls -A "$T/tmp")" ] || bad "left something behind"
echo "7 passed"
