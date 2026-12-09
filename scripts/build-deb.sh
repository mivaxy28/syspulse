#!/bin/sh
# Сборка .deb из готового бинарника. Версия берётся из main.go.
set -eu

PKG=syspulse
BIN="${1:-dist/syspulse}"
OUT="${OUT:-dist}"

VER=$(sed -n 's/^const Version = "\([0-9][0-9.]*\)".*/\1/p' main.go)
[ -n "$VER" ] || { echo "Version not found in main.go" >&2; exit 1; }
echo "Building package ${PKG} version ${VER}"

ROOT="build/${PKG}_${VER}"
rm -rf "$ROOT"
mkdir -p "${ROOT}/DEBIAN" "${ROOT}/usr/bin" "$OUT"
install -m 755 "$BIN" "${ROOT}/usr/bin/${PKG}"

cat > "${ROOT}/DEBIAN/control" <<CTL
Package: ${PKG}
Version: ${VER}
Section: utils
Priority: optional
Architecture: amd64
Maintainer: DevOps Team <devops@example.com>
Depends: libc6 (>= 2.17)
Description: Lightweight CLI tool for a system health snapshot
 Reads /proc and reports uptime, load average and memory info.
CTL

DEB="${OUT}/${PKG}_${VER}_amd64.deb"
dpkg-deb --build --root-owner-group "$ROOT" "$DEB"
echo "$VER" > "${OUT}/VERSION"

echo "---- dpkg-deb -I ----"
dpkg-deb -I "$DEB"
echo "---- dpkg-deb -c ----"
dpkg-deb -c "$DEB"
