#!/usr/bin/env bash
# HOAD - Heist of Active Directory
# Installs the HOAD labs, with their webs, into a GOAD clone.
#
#   ./install.sh /path/to/GOAD
#
# What it does:
#   - copies ad/HOAD and ad/HOAD-Light to <GOAD>/ad/ (every GOAD provider)
#   - copies extensions/hoad-web to <GOAD>/extensions/ with the portal source from web/schooltrip
#   - copies extensions/hoad-kali (optional Kali in the lab network) to <GOAD>/extensions/
#   - copies ansible/hoad-enroll_linux.yml and ansible/hoad-verify.yml to <GOAD>/ansible/
#   - writes <GOAD>/ansible/hoad-web.yml, so the webs install with the lab
#   - adds the HOAD and HOAD-Light playbook lists to <GOAD>/playbooks.yml
#
# It can be run again: the previous HOAD files and playbook lists are replaced.

set -euo pipefail

HOAD_VERSION="2026.12.5"
# GOAD commit this HOAD version was tested with (a newer GOAD usually works too)
GOAD_TESTED_COMMIT="74af01e"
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

GOAD_COMMIT="$(git -C "$GOAD_DIR" rev-parse --short=7 HEAD 2>/dev/null || true)"
if [ -z "$GOAD_COMMIT" ]; then
    echo "[!] Could not read the GOAD commit (not a git clone?). HOAD $HOAD_VERSION was tested with GOAD $GOAD_TESTED_COMMIT"
elif [ "$GOAD_COMMIT" != "$GOAD_TESTED_COMMIT" ]; then
    echo "[!] GOAD is at $GOAD_COMMIT; HOAD $HOAD_VERSION was tested with $GOAD_TESTED_COMMIT."
    echo "    It usually works. If the install fails: git -C $GOAD_DIR checkout $GOAD_TESTED_COMMIT"
fi

# --- labs ---------------------------------------------------------------------
for lab in HOAD HOAD-Light; do
    rm -rf "${GOAD_DIR:?}/ad/$lab"
    cp -R "$HOAD_DIR/ad/$lab" "$GOAD_DIR/ad/$lab"
    # HOAD sets a Debian 12 router for Ludus. If GOAD already sets one for every lab, a second
    # "router:" block would be a duplicate key in the Ludus config: keep the first line and the VMs.
    if grep -q '^router:' "$GOAD_DIR/template/provider/ludus/config.yml" 2>/dev/null; then
        config="$GOAD_DIR/ad/$lab/providers/ludus/config.yml"
        sed -n -i.tmp '1p;/^ludus:/,$p' "$config" && rm -f "$config.tmp"
    fi
    echo "[+] lab $lab"
done

# --- extensions ---------------------------------------------------------------
for ext in hoad-web hoad-kali; do
    rm -rf "${GOAD_DIR:?}/extensions/$ext"
    cp -R "$HOAD_DIR/extensions/$ext" "$GOAD_DIR/extensions/$ext"
done
echo "[+] extension hoad-kali (optional Kali in the lab network)"
mkdir -p "$GOAD_DIR/extensions/hoad-web/files"
tar -C "$HOAD_DIR/web" -cf - \
    --exclude=node_modules --exclude=.next --exclude='.env*' \
    schooltrip | tar -C "$GOAD_DIR/extensions/hoad-web/files" -xf -
echo "[+] extension hoad-web (portal source from web/schooltrip)"

# --- playbooks ----------------------------------------------------------------
for playbook in hoad-enroll_linux.yml hoad-verify.yml; do
    cp "$HOAD_DIR/ansible/$playbook" "$GOAD_DIR/ansible/$playbook"
    echo "[+] ansible/$playbook"
done

# The webs are part of the lab: without them the chain breaks. The playbook is the
# hoad-web extension's, so existing instances can still use install_extension hoad-web.
cat > "$GOAD_DIR/ansible/hoad-web.yml" <<'EOF'
---
# HOAD webs (School Trip Visits portal and Mint Git), installed with the lab.
# Written by HOAD install.sh: the playbook lives in extensions/hoad-web.
- import_playbook: "../extensions/hoad-web/ansible/install.yml"
EOF
echo "[+] ansible/hoad-web.yml"

PLAYBOOKS="$GOAD_DIR/playbooks.yml"
if [ "$(grep -c '^# >>> HOAD' "$PLAYBOOKS")" != "$(grep -c '^# <<< HOAD' "$PLAYBOOKS")" ]; then
    echo "[-] The HOAD block of $PLAYBOOKS is damaged (a marker is missing). Fix or restore the file and try again, for example:"
    echo "    git -C $GOAD_DIR checkout playbooks.yml"
    exit 1
fi
TMP="$(mktemp)"
# drop a previous HOAD block, then append the current one
awk '/^# >>> HOAD/{skip=1} !skip{print} /^# <<< HOAD/{skip=0}' "$PLAYBOOKS" > "$TMP"
# make sure the file ends with a newline before appending
[ -z "$(tail -c1 "$TMP")" ] || echo >> "$TMP"
# the backup never has HOAD in it, however many times this script runs
if grep -q '^# >>> HOAD' "$PLAYBOOKS"; then
    cp "$TMP" "$PLAYBOOKS.hoad.bak"
else
    cp "$PLAYBOOKS" "$PLAYBOOKS.hoad.bak"
fi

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
  # webs last, on the finished domain (the order tested with the hoad-web extension)
  - hoad-web.yml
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

cat "$TMP" > "$PLAYBOOKS" && rm -f "$TMP"   # keep the permissions of playbooks.yml
echo "[+] playbooks.yml (backup in playbooks.yml.hoad.bak)"

cat <<EOF

[*] Done. Next steps (provider: ludus, virtualbox, vmware, vmware_esxi, proxmox, aws or azure):

    cd $GOAD_DIR
    ./goad.sh -t install -l HOAD -p <provider>

    or HOAD-Light (only The Mint):

    ./goad.sh -t install -l HOAD-Light -p <provider>

    The webs install with the lab. When it ends, check the lab from the GOAD console
    (load <instance>), read-only:

    provision hoad-verify.yml

    On an instance made with HOAD 2026.12.2 or older, add the webs with:

    install_extension hoad-web

    Optional Kali inside the lab network (ludus, virtualbox and vmware;
    4 GB more, see extensions/hoad-kali/README.md):

    install_extension hoad-kali
EOF
