#!/usr/bin/env bash
# Log new TCP SYN packets to ports other than the ones you use, so Wazuh can detect scanning.
# Log-only: this chain never drops traffic. Run on the monitored host.
# Usage: sudo bash scripts/portscan_logging.sh
# Undo:  sudo iptables -D INPUT -p tcp --syn -j PORTSCAN && sudo iptables -F PORTSCAN && sudo iptables -X PORTSCAN
set -euo pipefail

# Ports that should NOT be logged (comma separated, max 15)
ALLOWED_PORTS="${ALLOWED_PORTS:-22,3389,1514}"

iptables -N PORTSCAN 2>/dev/null || iptables -F PORTSCAN
iptables -A PORTSCAN -p tcp --syn -m multiport --dports "${ALLOWED_PORTS}" -j RETURN
iptables -A PORTSCAN -m limit --limit 30/sec --limit-burst 60 -j LOG --log-prefix "PORTSCAN: " --log-level 4

iptables -C INPUT -p tcp --syn -j PORTSCAN 2>/dev/null || iptables -I INPUT 1 -p tcp --syn -j PORTSCAN

echo "PORTSCAN logging chain active (excluded ports: ${ALLOWED_PORTS})."
echo "Rules are not persistent across reboots."
