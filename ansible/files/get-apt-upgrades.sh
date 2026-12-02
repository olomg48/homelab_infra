#!/usr/bin/env bash
set -euo pipefail

OUT_DIR="/var/lib/apt_upgrades_collector"
TMP_FILE="${OUT_DIR}/apt_updates.prom.tmp"
FINAL_FILE="${OUT_DIR}/apt_updates.prom"

apt-get update -qq

UPGRADABLE=$(apt list --upgradable 2>/dev/null | grep -vc '^Listing\.\.\.' || true)
SECURITY=$(apt list --upgradable 2>/dev/null | grep -iE 'security|esm-apps|esm-infra' | grep -vc '^Listing\.\.\.' || true)

cat <<PROM > "${TMP_FILE}"
# HELP node_apt_upgrades_pending Number of available APT package upgrades.
# TYPE node_apt_upgrades_pending gauge
node_apt_upgrades_pending ${UPGRADABLE}
# HELP node_apt_security_upgrades_pending Number of available APT security upgrades.
# TYPE node_apt_security_upgrades_pending gauge
node_apt_security_upgrades_pending ${SECURITY}
PROM

mv "${TMP_FILE}" "${FINAL_FILE}"
chmod 644 "${FINAL_FILE}"