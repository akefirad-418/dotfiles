#!/usr/bin/env bash
# Bumping the version re-triggers run_onchange; take the sha256s from the release's
# orca-server-sha256sums.txt.
set -euo pipefail

[ "${INSTALL_ORCA_SERVER:-0}" = "1" ] || exit 0

version="1.4.284"
case "$(uname -m)" in
  x86_64|amd64)  arch="x64";   sha256="ed9885a892e59f373a0d192e982d1d56b60b9e776133d5c20bdcad9a744c11fa" ;;
  aarch64|arm64) arch="arm64"; sha256="acab3ac606620f2df70497992d1ab805f3604f1843d130c2da08901d13bc50e0" ;;
  *) echo "❌ unsupported arch: $(uname -m)" >&2; exit 1 ;;
esac
prefix="$HOME/.local/share/orca-server"
bindir="$HOME/.local/bin"

if [ "$(head -n1 "$prefix/VERSION" 2>/dev/null)" = "orca $version" ]; then
  echo "✅ orca-server $version already installed."
else
  mkdir -p "$(dirname "$prefix")"
  # Staged next to $prefix so the swap is a same-filesystem rename.
  tmp="$(mktemp -d "$prefix.XXXXXX")"; trap 'rm -rf "$tmp"' EXIT
  tarball="orca-server-linux-$arch.tar.gz"
  curl -fsSL "https://github.com/stablyai/orca/releases/download/v$version/$tarball" -o "$tmp/$tarball"
  echo "$sha256  $tmp/$tarball" | sha256sum --check --quiet
  mkdir "$tmp/new"
  tar -xzf "$tmp/$tarball" -C "$tmp/new" --strip-components=1
  rm -rf "$prefix"
  mv "$tmp/new" "$prefix"
fi
mkdir -p "$bindir"
ln -sfn "$prefix/bin/orca-ide" "$bindir/orca-ide"
"$bindir/orca-ide" --version

# `service install` restarts the unit, so this also picks up a new version.
if ! systemctl --user show-environment >/dev/null 2>&1; then
  echo "ℹ️  no systemd user manager; skipping the service (run 'orca-ide serve' yourself)."
  exit 0
fi
args=(--command "$prefix/bin/orca-ide")
addr="$(tailscale ip -4 2>/dev/null | head -n1 || true)"
[ -n "$addr" ] && args+=(--pairing-address "$addr")
"$bindir/orca-ide" serve service install "${args[@]}"

# Without lingering the user manager, and the server with it, stops at logout.
user="$(id -un)"
if [ "$(loginctl show-user "$user" --property=Linger --value 2>/dev/null)" != "yes" ]; then
  loginctl enable-linger "$user" </dev/null 2>/dev/null \
    || echo "⚠️  could not enable lingering; run 'sudo loginctl enable-linger $user' or the server stops at logout." >&2
fi
echo "ℹ️  pair a client: orca-ide pair --address ${addr:-<host-address>}"
