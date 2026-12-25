#!/bin/sh
# Installs blood-money, or brings it up to date:
#   curl -fsSL https://kamn.github.io/blood-money/install.sh | sh
# It goes to ~/.local/bin, or to the folder that BLOOD_MONEY_BIN names. To remove it, delete that one file.
set -eu

main() {
    from=${BLOOD_MONEY_FROM:-https://github.com/kamn/blood-money/releases/latest/download}
    to=${BLOOD_MONEY_BIN:-$HOME/.local/bin}
    case "$(uname -s)" in
        Darwin) system=apple-darwin ;;
        Linux) system=unknown-linux-musl ;;
        *) fail "there is no download for $(uname -s), only for macOS and Linux" ;;
    esac
    case "$(uname -m)" in
        arm64 | aarch64) chip=aarch64 ;;
        x86_64 | amd64) chip=x86_64 ;;
        *) fail "there is no download for $(uname -m)" ;;
    esac
    file=blood-money-$chip-$system.tar.gz

    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    echo "Downloading $file"
    get "$from/$file" "$work/$file" || fail "cannot download $from/$file"
    get "$from/$file.sha256" "$work/sum" || fail "cannot download $from/$file.sha256"
    if command -v sha256sum >/dev/null; then sum=$(sha256sum "$work/$file"); else sum=$(shasum -a 256 "$work/$file"); fi
    [ "${sum%% *}" = "$(cut -d ' ' -f 1 "$work/sum")" ] || fail "the download is damaged: its checksum is wrong"

    tar -xzf "$work/$file" -C "$work"
    "$work/blood-money" version >/dev/null || fail "the program does not run on this computer"
    mkdir -p "$to"
    # First beside the old one, then in its place, as that may be running.
    cp "$work/blood-money" "$to/.blood-money.new"
    chmod 755 "$to/.blood-money.new"
    mv -f "$to/.blood-money.new" "$to/blood-money"
    echo "Installed $("$to/blood-money" version) in $to"
    case ":$PATH:" in
        *":$to:"*) echo "Next: blood-money guide" ;;
        *) echo "$to is not in your PATH. Add it, or start the program as $to/blood-money" ;;
    esac
}
get() {
    if command -v curl >/dev/null; then curl -fsSL "$1" -o "$2"; else wget -qO "$2" "$1"; fi
}
fail() {
    echo "blood-money was not installed: $1." >&2
    echo "The downloads are at https://github.com/kamn/blood-money/releases" >&2
    exit 1
}
# At the end, so that a download that breaks off does nothing.
main
