#!/bin/sh
# ARSwap installer for Enigma2 receivers (Vu+ Uno4K SE, OpenBH)
#
# One line, from telnet or DCC:
#   wget -qO- https://raw.githubusercontent.com/ahmedriad90/ARSwap/main/install.sh | sh
#
# It reads "version" from the repo, downloads the matching .ipk and installs it,
# then restarts Enigma2 so the plugin shows up in the menu.

REPO="ahmedriad90/ARSwap"
BRANCH="main"
RAW="https://raw.githubusercontent.com/${REPO}/${BRANCH}"
TMP="/tmp/arswap-install"
PKG="enigma2-plugin-extensions-arswap"

say() {
    echo "[ARSwap] $*"
}

VERSION=$(wget -qO- "${RAW}/version" | tr -d ' \t\r\n')
if [ -z "$VERSION" ]; then
    say "cannot read version from the repo, using 1.0"
    VERSION="1.0"
fi

IPK="${PKG}_${VERSION}_all.ipk"
say "installing ${IPK}"

mkdir -p "$TMP" || exit 1
wget -qO "${TMP}/${IPK}" "${RAW}/${IPK}"
if [ ! -s "${TMP}/${IPK}" ]; then
    say "download failed, check the internet connection on the box"
    exit 1
fi

opkg install --force-reinstall --force-overwrite "${TMP}/${IPK}"
RC=$?
rm -f "${TMP}/${IPK}"
if [ $RC -ne 0 ]; then
    say "opkg failed, nothing installed"
    exit 1
fi

say "installed. restarting Enigma2"
sync
if command -v init >/dev/null 2>&1; then
    init 4
    sleep 2
    init 3
else
    killall -9 enigma2
fi
