# Setup guide

Two Ubuntu hosts are assumed: **VPS1** (detection and orchestration) and **VPS2** (monitored host). Replace `<VPS1_IP>` and `<VPS2_IP>` with your own addresses.

## 1. VPS1: Wazuh (single-node, Docker)

```bash
git clone https://github.com/wazuh/wazuh-docker.git -b v4.9.2
cd wazuh-docker/single-node
docker compose -f generate-indexer-certs.yml run --rm generator
docker compose up -d
```

The dashboard is then available at `https://<VPS1_IP>`.

## 2. VPS1: n8n (Docker)

```bash
docker volume create n8n_data
docker run -d --name n8n -p 5678:5678 -v n8n_data:/home/node/.n8n docker.n8n.io/n8nio/n8n
```

## 3. VPS2: Wazuh agent

```bash
curl -so wazuh-agent.deb https://packages.wazuh.com/4.x/apt/pool/main/w/wazuh-agent/wazuh-agent_4.9.2-1_amd64.deb
sudo WAZUH_MANAGER='<VPS1_IP>' dpkg -i ./wazuh-agent.deb
sudo systemctl enable --now wazuh-agent
```

## 4. VPS1: custom decoder and rules

Run from the repository root on VPS1 (container name may differ, check with `docker ps`):

```bash
sudo docker cp wazuh/decoders/local_decoder.xml single-node-wazuh.manager-1:/var/ossec/etc/decoders/local_decoder.xml
sudo docker cp wazuh/rules/local_rules.xml single-node-wazuh.manager-1:/var/ossec/etc/rules/local_rules.xml
```

Test before restarting:

```bash
sudo docker exec -it single-node-wazuh.manager-1 /var/ossec/bin/wazuh-logtest 2>&1
```

## 5. VPS1: n8n integration

Add the block from `wazuh/integration/ossec_integration_snippet.xml` to `/var/ossec/etc/ossec.conf` inside the manager container (change the `hook_url`), then restart:

```bash
sudo docker exec single-node-wazuh.manager-1 /var/ossec/bin/wazuh-control restart
```

## 6. n8n workflow

1. Import `n8n/workflow.json` (see `n8n/README.md`).
2. Create your own credentials for VirusTotal, Telegram and SSH (key-based access from VPS1 to VPS2).
3. Activate the workflow.

## 7. VPS2: rate limiting

```bash
sudo bash scripts/ssh_rate_limit.sh
```

## 8. Verify

Follow [testing.md](testing.md). Confirm that an alert appears in the Wazuh dashboard, the n8n execution succeeds, a Telegram message arrives and a DROP rule is added on VPS2.
