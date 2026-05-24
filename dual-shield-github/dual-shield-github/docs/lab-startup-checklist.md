# =============================================================================
# lab-startup-checklist.md — Lab Startup & Verification Checklist
# Project:  Operation Dual Shield
# =============================================================================
# Run through this checklist at the start of every lab session to ensure
# all three nodes are operational before executing any attack phase.
# =============================================================================

## Network Map

| VM        | IP Address         | Role                                |
|-----------|--------------------|-------------------------------------|
| Kali 1    | 192.168.248.129/24 | Red Team — Attacker                 |
| Kali 2    | 192.168.248.130/24 | Blue Team — Snort 3, Wazuh, ELK     |
| Windows   | 192.168.248.128/24 | Target — DVWA + XAMPP + Wazuh Agent |
| Network   | 192.168.248.0/24   | VMware Host-Only (VMnet2) — isolated |

---

## Kibana & Elasticsearch Access

```
Kibana URL:        http://127.0.0.1:5601
Elasticsearch URL: https://127.0.0.1:9200
Username:          elastic
Password:          <set during initial Elasticsearch setup — see kibana-setup.md>
```

> ⚠️ Never commit real credentials to version control.  
> Store them in a local `.env` file that is listed in `.gitignore`.

---

## Step 1 — Start Defender Services (Kali 2 — 192.168.248.130)

SIEM and IDS services must be running **before** any attack begins.

```bash
# Start Elastic Stack
sudo systemctl start elasticsearch
sudo systemctl start kibana

# Start Wazuh Manager
sudo systemctl start wazuh-manager

# Start Filebeat (forwards Wazuh logs to Elasticsearch)
sudo systemctl start filebeat

# Start Snort 3 (daemon mode — runs in background)
sudo snort -c /etc/snort/snort.lua -i eth0 -A alert_fast -l /var/log/snort -D
```

---

## Step 2 — Prepare Target (Windows — 192.168.248.128)

```
1. Open XAMPP Control Panel
   → Start Apache
   → Start MySQL

2. Reset DVWA
   → Navigate to: http://localhost/DVWA-master/setup.php
   → Click "Create / Reset Database"
   → Log in: admin / password

3. Verify Wazuh Agent
   → Open Wazuh Agent Manager
   → Status must be: Running
   → Manager IP must point to: 192.168.248.130
```

---

## Step 3 — Verify Lab Connectivity (Kali 2)

Run all checks before proceeding to attack phases.

```bash
# Check active Wazuh agents — Windows target (ID: 001) must show Active
sudo /var/ossec/bin/agent_control -l

# Verify Snort is generating alerts
ls -lh /var/log/snort/alert_fast.txt

# Enable promiscuous mode (if not set in .vmx file)
sudo ip link set eth0 promisc on

# Quick connectivity test — triggers Snort ICMP rule
# Run from Kali 1: ping -c 4 192.168.248.130
```

---

## Kibana Verification

```
1. Open http://127.0.0.1:5601
2. Go to: Discover
3. Select data view: wazuh-alerts-*
4. Verify heartbeat events from Windows VM are arriving
```

### Useful Kibana Queries

```
# All Snort alerts
rule.groups: snort3

# Alerts from attacker IP
data.srcip: "192.168.248.129"

# SQL injection alerts
rule.description: *SQL*

# Alert by rule ID
rule.id: "100203"
```

---

## All-Clear Checklist

- [ ] Elasticsearch running (`sudo systemctl status elasticsearch`)
- [ ] Kibana accessible at http://127.0.0.1:5601
- [ ] Wazuh Manager running (`sudo systemctl status wazuh-manager`)
- [ ] Filebeat running (`sudo systemctl status filebeat`)
- [ ] Snort 3 running (`ps aux | grep snort`)
- [ ] Windows agent Active in Wazuh
- [ ] DVWA accessible at http://192.168.248.128/DVWA-master/
- [ ] Test ping from Kali 1 triggers Snort ICMP alert
- [ ] Alert appears in Kibana Discover
