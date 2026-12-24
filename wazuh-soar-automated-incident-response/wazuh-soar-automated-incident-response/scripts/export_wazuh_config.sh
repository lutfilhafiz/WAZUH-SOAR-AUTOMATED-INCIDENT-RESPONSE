#!/usr/bin/env bash
# Copy the custom decoder and rules from the Wazuh manager container into this repo.
# Usage (from repo root, on VPS1): sudo bash scripts/export_wazuh_config.sh [container_name]
set -euo pipefail

CONTAINER="${1:-single-node-wazuh.manager-1}"

mkdir -p wazuh/decoders wazuh/rules
docker cp "${CONTAINER}:/var/ossec/etc/decoders/local_decoder.xml" wazuh/decoders/local_decoder.xml
docker cp "${CONTAINER}:/var/ossec/etc/rules/local_rules.xml" wazuh/rules/local_rules.xml

echo "Exported decoder and rules from ${CONTAINER}. Review them before committing."
