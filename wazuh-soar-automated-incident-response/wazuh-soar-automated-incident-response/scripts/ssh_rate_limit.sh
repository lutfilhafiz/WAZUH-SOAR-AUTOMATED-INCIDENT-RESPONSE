#!/usr/bin/env bash
# Reference implementation of the always-on SSH rate limit (run on the monitored host).
# Drops a source that makes more than 4 new SSH connections within 60 seconds.
# Adjust SSH_PORT if your SSH daemon listens on another port.
# Usage: sudo bash scripts/ssh_rate_limit.sh
set -euo pipefail

SSH_PORT="${SSH_PORT:-22}"

iptables -N SSH_RATE_LIMIT 2>/dev/null || iptables -F SSH_RATE_LIMIT
iptables -A SSH_RATE_LIMIT -m recent --name SSH --set
iptables -A SSH_RATE_LIMIT -m recent --name SSH --update --seconds 60 --hitcount 5 -j DROP

# Jump to the chain for new SSH connections (skip if already present)
iptables -C INPUT -p tcp --dport "${SSH_PORT}" -m conntrack --ctstate NEW -j SSH_RATE_LIMIT 2>/dev/null \
  || iptables -I INPUT -p tcp --dport "${SSH_PORT}" -m conntrack --ctstate NEW -j SSH_RATE_LIMIT

echo "SSH_RATE_LIMIT chain active on port ${SSH_PORT}."
echo "Rules are not persistent. Save them (for example with iptables-persistent) if needed."
