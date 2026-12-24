# Architecture

## Components

| Component | Host | Role |
|---|---|---|
| Wazuh Indexer, Manager, Dashboard | VPS1 (Docker) | Collect logs, run rules, raise alerts |
| n8n | VPS1 (Docker) | Orchestrate verification and response |
| Wazuh agent, OpenSSH, iptables | VPS2 | Monitored host that is attacked and protected |
| Kali Linux | Separate machine | Attack simulation |
| VirusTotal API v3 | Cloud | IP reputation lookup |
| Telegram Bot API | Cloud | Operator notification |

## Why two virtual machines

The detection and orchestration layer (VPS1) is kept separate from the monitored host (VPS2). A block applied on the monitored host affects all traffic from that source address, including legitimate administrative access. Keeping Wazuh, n8n and the alerting channel on a separate machine means the operator's own access is never cut off by a response action, similar to how a production SOC is kept independent from the hosts it protects.

## Alert flow

1. Wazuh raises an alert for rule 5712, 5763, 100011 (and experimentally 100013).
2. The `custom-n8n` integration in `ossec.conf` sends the alert as JSON to the n8n webhook.
3. n8n nodes:
   1. **Webhook** receives the alert.
   2. **Edit Fields** extracts the source IP and rule ID.
   3. **HTTP Request** queries VirusTotal API v3 for the IP.
   4. **If** checks: VirusTotal malicious count greater than 2, **or** the IP is in a private range.
   5. **Execute a Command** runs `iptables -I INPUT -s <ip> -j DROP` on VPS2 over SSH.
   6. **Send a Text Message** posts the alert to Telegram.

The private-range condition exists because, in a NAT lab, attack traffic appears to come from a private gateway address that VirusTotal cannot rate. In production only the public-IP reputation check would apply.

## Supporting layer: rate limiting

A standalone `SSH_RATE_LIMIT` iptables chain drops any source that makes more than four new SSH connections within 60 seconds. It is always active and independent of Wazuh and n8n.
