#!/usr/bin/env bash
# HOAD - Heist of Active Directory
# Installs the HOAD labs and the hoad-web extension into a GOAD clone.
#
#   ./install.sh /path/to/GOAD
#
# What it does:
#   - copies ad/HOAD and ad/HOAD-Light to <GOAD>/ad/
#   - copies extensions/hoad-web to <GOAD>/extensions/ with the portal source from web/schooltrip
#   - copies extensions/hoad-kali (optional Kali in VLAN 10) to <GOAD>/extensions/
#   - copies ansible/hoad-enroll_linux.yml to <GOAD>/ansible/
#   - adds the HOAD and HOAD-Light playbook lists to <GOAD>/playbooks.yml
#
# It can be run again: the previous HOAD files and playbook lists are replaced.

set -euo pipefail

HOAD_VERSION="2026.12.2"
HOAD_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
    echo "Usage: $0 /path/to/GOAD"
    exit 1
}

[ $# -eq 1 ] || usage
GOAD_DIR="$(cd "$1" 2>/dev/null && pwd)" || { echo "[-] Folder not found: $1"; exit 1; }

for item in playbooks.yml goad.py ad extensions ansible; do
    if [ ! -e "$GOAD_DIR/$item" ]; then
        echo "[-] $GOAD_DIR does not look like a GOAD clone (missing $item)"
        exit 1
    fi
done

echo "[*] HOAD $HOAD_VERSION -> $GOAD_DIR"

# --- labs ---------------------------------------------------------------------
for lab in HOAD HOAD-Light; do
    rm -rf "${GOAD_DIR:?}/ad/$lab"
    cp -R "$HOAD_DIR/ad/$lab" "$GOAD_DIR/ad/$lab"
    echo "[+] lab $lab"
done

# --- extensions ---------------------------------------------------------------
for ext in hoad-web hoad-kali; do
    rm -rf "${GOAD_DIR:?}/extensions/$ext"
    cp -R "$HOAD_DIR/extensions/$ext" "$GOAD_DIR/extensions/$ext"
done
echo "[+] extension hoad-kali (optional Kali in VLAN 10)"
mkdir -p "$GOAD_DIR/extensions/hoad-web/files"
tar -C "$HOAD_DIR/web" -cf - \
    --exclude=node_modules --exclude=.next --exclude='.env*' \
    schooltrip | tar -C "$GOAD_DIR/extensions/hoad-web/files" -xf -
echo "[+] extension hoad-web (portal source from web/schooltrip)"

# --- playbooks ----------------------------------------------------------------
cp "$HOAD_DIR/ansible/hoad-enroll_linux.yml" "$GOAD_DIR/ansible/hoad-enroll_linux.yml"
echo "[+] ansible/hoad-enroll_linux.yml"

PLAYBOOKS="$GOAD_DIR/playbooks.yml"
TMP="$(mktemp)"
# drop a previous HOAD block, then append the current one
awk '/^# >>> HOAD/{skip=1} !skip{print} /^# <<< HOAD/{skip=0}' "$PLAYBOOKS" > "$TMP"
# make sure the file ends with a newline before appending
[ -z "$(tail -c1 "$TMP")" ] || echo >> "$TMP"

hoad_list() {
    cat <<'EOF'
  - build.yml
  - ad-servers.yml
  - ad-parent_domain.yml
  - ad-members.yml
  - hoad-enroll_linux.yml
  - ad-trusts.yml
  - ad-data.yml
  - ad-gmsa.yml
  - laps.yml
  - ad-relations.yml
  - adcs.yml
  - servers.yml
  - security.yml
  - vulnerabilities.yml
  # ACLs after vulnerabilities.yml: the RedJumpsuit template must exist first
  - ad-acl.yml
  - reboot.yml
EOF
}

{
    echo "# >>> HOAD $HOAD_VERSION (added by HOAD install.sh, do not edit between the markers)"
    echo "HOAD:"
    hoad_list
    echo
    echo "HOAD-Light:"
    hoad_list
    echo "# <<< HOAD"
} >> "$TMP"

cp "$PLAYBOOKS" "$PLAYBOOKS.hoad.bak"
cat "$TMP" > "$PLAYBOOKS" && rm -f "$TMP"   # keep the permissions of playbooks.yml
echo "[+] playbooks.yml (backup in playbooks.yml.hoad.bak)"

cat <<EOF

[*] Done. Next steps on the Ludus server:

    cd $GOAD_DIR
    ./goad.sh -t install -l HOAD -p ludus -e hoad-web

    or HOAD-Light (only The Mint):

    ./goad.sh -t install -l HOAD-Light -p ludus -e hoad-web

    On an instance that already exists, from the GOAD console:

    install_extension hoad-web

    Optional Kali inside VLAN 10 (4 GB more, see extensions/hoad-kali/README.md):

    install_extension hoad-kali
EOF
