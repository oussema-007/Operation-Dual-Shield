# =============================================================================
# network-topology.md — Lab Network Topology & Attack Flow
# Project:  Operation Dual Shield
# Network:  VMware Host-Only VMnet2 — 192.168.248.0/24 (isolated)
# =============================================================================

## Node Summary

| VM        | IP                 | OS           | Role                        |
|-----------|--------------------|--------------|-----------------------------|
| Kali 1    | 192.168.248.129/24 | Kali Linux   | Red Team — Attacker         |
| Windows   | 192.168.248.128/24 | Windows 10   | Target — DVWA + Wazuh Agent |
| Kali 2    | 192.168.248.130/24 | Kali Linux   | Blue Team — SOC (Snort+ELK) |

---

## Phase 4 Attack Flow — Persistence & Evasion

```
Kali 1 (Attacker)                    Windows Target
192.168.248.129                       192.168.248.128
      │                                     │
      │  1. Create registry persistence ───▶│  (T1547.001)
      │  2. Create new admin user ─────────▶│  (T1136)
      │  3. Clear Windows event logs ──────▶│  (T1070.001)
      │  4. Simulate C2 beacon ────────────▶│  (T1071)
      │                                     │
      │                                     ▼
      │                            [Wazuh Agent captures ALL events]
      │                            [Forwards to Kali 2 in real time]
      │                                     │
      │                                     ▼
      │                            Kali 2 (Defender — 192.168.248.130)
      │                            ┌─────────────────────────────────┐
      │                            │  Snort 3     → network alerts   │
      │                            │  Wazuh Mgr   → host events      │
      │                            │  Elasticsearch → indexed logs   │
      │                            │  Kibana      → SIEM dashboard   │
      │                            │  SOAR        → auto IP block    │
      │                            └─────────────────────────────────┘
      │
      ▼
  IR Evidence collected
  (registry events, EID 1102 log-clear, EID 4720 account creation)
```

> Note: Even the log-clearing action (Step 3) generates **Windows Event ID 1102**
> which is captured by Wazuh — the anti-forensic attempt is itself detected.

---

## Full 4-Phase Attack Chain

```
Phase 1: Reconnaissance
  Kali 1 ──[Nmap SYN scan]──────────────────▶ Windows / Kali 2
  Kali 1 ──[Gobuster enum]──────────────────▶ Windows (DVWA)
  Kali 1 ──[Nikto scan]─────────────────────▶ Windows (DVWA)

Phase 2: Web Exploitation
  Kali 1 ──[SQL injection / SQLmap]─────────▶ Windows (DVWA:80)
  Kali 1 ──[XSS payload]────────────────────▶ Windows (DVWA:80)
  Kali 1 ──[PHP shell upload]───────────────▶ Windows (DVWA:80)
  Kali 1 ──[RCE via shell.php]──────────────▶ Windows (DVWA:80)

Phase 3: Post-Exploitation (via Meterpreter)
  Kali 1 ──[Meterpreter session]────────────▶ Windows
  Kali 1 ──[getsystem → SYSTEM]─────────────▶ Windows
  Kali 1 ──[hashdump]───────────────────────▶ Windows (NTLM hashes)
  Kali 1 ──[Invoke-WebRequest payload]──────▶ Windows

Phase 4: Persistence & Evasion
  Kali 1 ──[Registry Run key]───────────────▶ Windows (T1547.001)
  Kali 1 ──[New admin account "backdoor"]───▶ Windows (T1136)
  Kali 1 ──[Scheduled task]─────────────────▶ Windows (T1053.005)
  Kali 1 ──[Clear-EventLog]─────────────────▶ Windows (T1070.001)
  Kali 1 ──[C2 beacon simulation]───────────▶ Internet / Kali 2

Automated Response (SOAR):
  Snort alert ──▶ Wazuh Active Response ──▶ iptables DROP (192.168.248.129)
  [< 5 seconds from first alert to block]
```
