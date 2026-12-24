# Automated Incident Response (SOAR) Using Wazuh

A lightweight, open-source SOAR pipeline that detects SSH attacks with **Wazuh**, verifies the attacker with **VirusTotal**, blocks the source with **iptables** through **n8n**, and notifies the operator on **Telegram**, all automatically in under two seconds.

> Final Year Project (Bachelor of Networking Systems), UniKL MIIT.
> Built for small and medium enterprises (SMEs) that cannot afford a commercial SOAR platform.

## Why this project

Manual incident response is slow. An SSH brute force or connection flood can run for minutes before an analyst reacts. This project closes that gap with an automated detect, verify, respond and notify loop built only from free and open-source tools.

## How it works

```mermaid
flowchart LR
    A["Kali Linux attacker"] -->|"SSH brute force / connection flood"| B["VPS2 monitored host + Wazuh agent"]
    B -->|"logs"| C["VPS1 Wazuh Manager"]
    C -->|"alert JSON via webhook"| D["n8n workflow"]
    D -->|"IP reputation"| E["VirusTotal API v3"]
    D -->|"iptables DROP over SSH"| B
    D -->|"alert message"| F["Telegram"]
```

1. The **Wazuh agent** on the monitored host (VPS2) forwards logs to the **Wazuh Manager** on VPS1.
2. Wazuh rules raise an alert and the **custom-n8n integration** posts it to an n8n webhook.
3. **n8n** extracts the source IP and queries **VirusTotal**.
4. If the IP is malicious (more than 2 engines) **or** private/NAT (for lab validation), n8n blocks it with `iptables` on VPS2.
5. A formatted alert is sent to **Telegram**.

## Features

- Detection of SSH brute force (Wazuh rule 5763) and non-existent-username brute force (rule 5712)
- **Custom decoder and rules** for an SSH connection-flood (DDoS) pattern that Wazuh does not cover by default (rules 100010 and 100011, mapped to MITRE ATT&CK T1498)
- One shared verification-and-response workflow for every blocking decision
- Always-on `iptables` rate limiting as a defence-in-depth layer (`SSH_RATE_LIMIT` chain)
- Detection and response and notification fully automated, no analyst action required
- Experimental port-scan detection (rules 100012 and 100013, MITRE ATT&CK T1046)

## Detection rules

| Rule ID | Source | Purpose | Level | MITRE |
|---|---|---|---|---|
| 5763 | Wazuh built-in | SSH brute force (repeated authentication failures from one source) | 10 | T1110 |
| 5712 | Wazuh built-in | Brute force against non-existent usernames | 10 | T1110 |
| 100010 | Custom | Single SSH connection attempt (pre-authentication) | 3 | n/a |
| 100011 | Custom | SSH connection flood (10 attempts in 10 s, 60 s suppression) | 12 | T1498 |
| 100012 / 100013 | Custom (experimental) | Port probe and multi-port scan | 3 / 10 | T1046 |

## Results

Target: automated response in **under 10 seconds**.

| # | Scenario | Rule | Response time (s) |
|---|---|---|---|
| 1 | SSH brute force (Hydra) | 5763 | 1.775 |
| 2 | DDoS connection flood | 100011 | 1.869 |
| 3 | Non-existent username brute force | 5712 | validated with `wazuh-logtest` |
| 4 | Rate limiting | standalone control | not SOAR-triggered |
| 5 | Block persistence verification | 5763 | 1.677 |

Response time is measured from the n8n workflow execution (webhook received to Telegram message sent).

## Repository structure

```
.
├── docs/            Architecture, setup guide, test plan
├── wazuh/
│   ├── decoders/    Custom decoder (sshd-connection-attempt)
│   ├── rules/       Custom rules
│   └── integration/ ossec.conf snippet for the n8n webhook
├── n8n/             Workflow export and notes
└── scripts/         iptables helpers and utility scripts
```

## Quick start

See [docs/setup-guide.md](docs/setup-guide.md) for the full walkthrough. In short:

1. Deploy Wazuh (single-node, Docker) and n8n (Docker) on VPS1.
2. Install the Wazuh agent on VPS2.
3. Copy the custom decoder and rules into the Wazuh manager and add the integration block.
4. Import the n8n workflow and add your own VirusTotal, Telegram and SSH credentials.
5. Run `scripts/ssh_rate_limit.sh` on VPS2, then test as described in [docs/testing.md](docs/testing.md).

## Limitations

- Tested in a virtualised lab behind NAT, so the monitored host sees the gateway address instead of the attacker's real IP.
- One monitored host and one automated response action (IP block).
- `iptables` rules are not persistent across reboots unless saved.
- Port-scan detection was validated with controlled connection tests; it is experimental.

## Future work

- Place the attacker on its own network segment or public IP for accurate attribution
- Automatic unblock after a set period
- More attack types and multiple monitored agents
- Persistent firewall rules

## Disclaimer

The attack commands in this repository are for **testing systems you own or are authorised to test**. Do not use them against anyone else's infrastructure.

## Author

**Lutfil Hafiz Bin Imran**, Bachelor of Networking Systems (Honours), UniKL MIIT.

## License

Released under the [MIT License](LICENSE).
