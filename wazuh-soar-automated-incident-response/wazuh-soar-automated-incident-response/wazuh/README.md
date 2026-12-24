# Wazuh configuration

| Path | Contents |
|---|---|
| `decoders/local_decoder.xml` | Custom decoder `sshd-connection-attempt` (copy from your manager, see below) |
| `rules/local_rules.xml` | Custom rules 100010 and 100011 (copy from your manager, see below) |
| `rules/portscan_rules.xml` | Experimental port-scan rules 100012 and 100013 |
| `integration/ossec_integration_snippet.xml` | `custom-n8n` webhook integration block |

## Export your real decoder and rules

The decoder and rules 100010/100011 live inside the Wazuh manager container. From the repository root on VPS1:

```bash
sudo bash scripts/export_wazuh_config.sh
```

This copies `local_decoder.xml` and `local_rules.xml` into this folder. Review both files before committing.

## Port-scan rules (experimental)

`portscan_rules.xml` depends on the iptables logging chain created by `scripts/portscan_logging.sh` on the monitored host. Append the rules to `local_rules.xml` (or keep them in a separate file inside the manager's rules directory) and add `100013` to the integration `rule_id` list to send those alerts to n8n.
