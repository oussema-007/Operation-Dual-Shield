# 🛡️ Operation Dual Shield

> **Purple Team Cybersecurity Lab Exercise**  
> 19/19 MITRE ATT&CK Techniques Detected · 100% Detection Rate · SOAR Auto-Block < 5 seconds

---

## Overview

**Operation Dual Shield** is a structured purple team exercise combining offensive (red team)
and defensive (blue team) cybersecurity operations within a fully isolated, three-node
VMware virtualised laboratory environment.

The project simulates a complete attack chain against a vulnerable Windows host
running DVWA, while a four-layer defensive stack detects, correlates, and automatically
responds to every attacker action in real time.

---

## Quick Stats

| Metric | Result |
|--------|--------|
| Attack Phases | 4 (Recon → Web Exploitation → Post-Exploitation → Persistence) |
| Techniques Executed | 19 |
| Techniques Detected | 19 |
| Detection Rate | **100%** |
| SOAR Response Time | **< 5 seconds** |
| MITRE ATT&CK Tactics | 8 |
| Defensive Layers | 4 (Snort 3 · Wazuh · Elastic SIEM · SOAR) |

---

## Lab Architecture

```
Network: VMware Host-Only VMnet2 — 192.168.248.0/24 (fully isolated)

┌──────────────────────┐     ┌──────────────────────┐     ┌─────────────────────────────┐
│   Kali Linux 1        │     │   Windows 10          │     │   Kali Linux 2               │
│   192.168.248.129    │     │   192.168.248.128     │     │   192.168.248.130            │
│                      │     │                       │     │                              │
│   RED TEAM           │────▶│   TARGET              │────▶│   BLUE TEAM (SOC)           │
│   Metasploit         │     │   DVWA + XAMPP        │     │   Snort 3  IDS               │
│   SQLmap             │     │   Wazuh Agent         │     │   Wazuh    EDR               │
│   BurpSuite          │     │                       │     │   Elastic  SIEM              │
│   Nmap               │     │                       │     │   Kibana   Dashboard         │
│   msfvenom           │     │                       │     │   SOAR     Auto-Response     │
└──────────────────────┘     └──────────────────────┘     └─────────────────────────────┘
```

---

## Repository Structure

```
Operation-Dual-Shield/
│
├── 📄 docs/
│   ├── network-topology.md          # Network diagram + full attack chain
│   ├── lab-startup-checklist.md     # Session startup procedure
│   └── vmware-promiscuous-mode.md   # Enabling packet capture on VMware
│
├── 🔵 blue-team/
│   ├── snort3/
│   │   ├── snort.lua                # Main Snort 3 configuration
│   │   ├── local.rules              # 7 custom detection signatures
│   │   └── snort3-commands.md       # Run commands reference
│   │
│   ├── wazuh/
│   │   ├── wazuh-snort3-decoder.xml # Custom decoder for Snort 3 alert_fast
│   │   └── wazuh-local-rules.xml    # Detection rules (IDs 100200–100206)
│   │
│   ├── elasticsearch/
│   │   └── elasticsearch.yml        # Elasticsearch 8.x configuration
│   │
│   └── kibana/
│       └── kibana-setup.md          # Kibana service account token setup
│
├── .gitignore                       # Excludes credentials, logs, binaries
└── README.md
```

---

## Defensive Stack

| Layer | Tool | Function |
|-------|------|----------|
| 1 — IDS | Snort 3 | Network packet inspection, 7 custom rules |
| 2 — EDR | Wazuh | Host-based event monitoring, log forwarding |
| 3 — SIEM | Elasticsearch + Kibana | Alert indexing, correlation, investigation |
| 4 — SOAR | Wazuh Active Response | Automated iptables block on first Snort alert |

---

## Attack Phases & MITRE ATT&CK Coverage

| Phase | Tools Used | Techniques | MITRE IDs |
|-------|-----------|-----------|-----------|
| Reconnaissance | Nmap, Gobuster, Nikto | Port scan, service enum, dir enum | T1595, T1046, T1083 |
| Web Exploitation | BurpSuite, SQLmap, msfvenom | SQLi, XSS, PHP upload, RCE | T1190, T1059.007, T1505.003 |
| Post-Exploitation | Metasploit, Meterpreter | Priv-esc, hashdump, process inject | T1548, T1003.002, T1055 |
| Persistence & Evasion | PowerShell, Meterpreter | Registry, new user, sched. task, log clear | T1547.001, T1136, T1053.005, T1070.001 |

---

## SOAR — Automated Incident Response

The Wazuh Active Response module triggers automatically on any `snort3` rule group alert:

```xml
<active-response>
  <command>firewall-drop</command>
  <location>local</location>
  <rules_group>snort3,</rules_group>
  <timeout>300</timeout>
</active-response>
```

**Result:** Attacker IP blocked via `iptables DROP` in under 5 seconds.  
Auto-unblocked after 300 seconds (no manual intervention required).

---

## Getting Started

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/Operation-Dual-Shield.git

# 2. Review the lab architecture
cat docs/network-topology.md

# 3. Deploy defensive tools — follow each setup guide in order:
#    blue-team/elasticsearch/elasticsearch.yml
#    blue-team/kibana/kibana-setup.md
#    blue-team/snort3/snort.lua + local.rules
#    blue-team/wazuh/wazuh-snort3-decoder.xml + wazuh-local-rules.xml

# 4. Start the lab session
cat docs/lab-startup-checklist.md
```

---

## Key Insight

> Attempting to clear Windows event logs (anti-forensic evasion)
> generated **Event ID 1102** — captured by Wazuh immediately.
> In a monitored environment, covering your tracks creates new evidence.

---

## Author

**Oussama Hamada**  
4th Year Engineering Cycle — Cybersecurity  
TEK-UP École Supérieure Privée Technologie & Ingénierie  
Supervisors: Khaoula AMMAR · Hamdi Chebbi

---

## License

[MIT License](LICENSE) — Free to use, adapt, and share with attribution.
