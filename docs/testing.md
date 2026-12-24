# Testing

Run these tests **only against systems you own or are authorised to test**.

## Scenarios

| # | Scenario | Tool | Expected rule |
|---|---|---|---|
| 1 | SSH brute force | Hydra | 5763 |
| 2 | SSH connection flood | Bash script | 100011 |
| 3 | Non-existent username brute force | Hydra / `wazuh-logtest` | 5712 |
| 4 | Rate limiting | Six rapid SSH attempts | none (iptables only) |
| 5 | Block persistence | Repeat scenario 1 | 5763 |

## Scenario 1: SSH brute force

```bash
hydra -l <valid_user> -P passwords.txt -s <ssh_port> -t 1 ssh://<target_host>
```

## Scenario 2: connection flood

```bash
bash -c 'for i in $(seq 1 25); do (echo > /dev/tcp/<target_host>/<ssh_port>) & sleep 0.1; done; wait'
```

## Scenario 4: rate limiting

Open six SSH connections within 60 seconds. The first four are accepted and the rest are dropped by the `SSH_RATE_LIMIT` chain.

## What to check each time

1. **Wazuh dashboard:** Threat Hunting, Events, the expected `rule.id` with the correct `data.srcip`.
2. **n8n:** a successful execution of every node.
3. **Telegram:** the alert message.
4. **Monitored host:** `sudo iptables -L INPUT -n --line-numbers` shows a new DROP rule for the source IP.
5. **Response time:** the execution duration shown by n8n.

## Unblocking after a test

```bash
sudo iptables -L INPUT -n --line-numbers
sudo iptables -D INPUT <line_number>
```

## Results

| # | Scenario | Rule | Response time (s) |
|---|---|---|---|
| 1 | SSH brute force | 5763 | 1.775 |
| 2 | Connection flood | 100011 | 1.869 |
| 3 | Non-existent username | 5712 | validated with `wazuh-logtest` |
| 4 | Rate limiting | standalone | n/a |
| 5 | Block persistence | 5763 | 1.677 |
