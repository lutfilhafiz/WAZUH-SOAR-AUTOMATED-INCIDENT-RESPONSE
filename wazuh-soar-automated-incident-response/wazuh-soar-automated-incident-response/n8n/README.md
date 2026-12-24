# n8n workflow

Workflow name: **SOAR - SSH Brute Force Response**

| # | Node | Purpose |
|---|---|---|
| 1 | Webhook | Receives the Wazuh alert JSON at `/webhook/wazuh-alert` |
| 2 | Edit Fields | Extracts source IP and rule ID |
| 3 | HTTP Request | Queries VirusTotal API v3 for the IP reputation |
| 4 | If | Malicious engines greater than 2, **or** private/NAT address |
| 5 | Execute a Command | Blocks the IP with `iptables` on the monitored host over SSH |
| 6 | Send a Text Message | Sends the alert to Telegram |

## Export your workflow

1. In n8n, open the workflow, then **menu, Download**.
2. Save the file as `n8n/workflow.json` in this repository.

## Sanitise before committing

Exported workflows can contain values you typed directly into nodes. Open `workflow.json` in a text editor and check:

- the VirusTotal API key (header `x-apikey`)
- the Telegram bot token and chat ID
- SSH host, username, password or private key
- any public IP address or domain name

Replace each with a placeholder such as `<YOUR_VIRUSTOTAL_API_KEY>`, then run:

```bash
bash scripts/check_secrets.sh
```

Prefer n8n **Credentials** over values typed into nodes, so secrets are never part of the exported file.
