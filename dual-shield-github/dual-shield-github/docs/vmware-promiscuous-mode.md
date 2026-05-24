# =============================================================================
# vmware-promiscuous-mode.md — Enabling Promiscuous Mode on Kali 2
# Project:  Operation Dual Shield
# Node:     Kali 2 (SOC Defender) — 192.168.248.130
# =============================================================================

## Why Promiscuous Mode?

VMware operates as a virtual switch — by default it **only delivers traffic
addressed to the specific VM's MAC address**.  
Snort 3 needs to capture ALL traffic on the segment (including traffic between
Kali 1 and Windows) to function as a network IDS.

Promiscuous mode disables this MAC-level filtering, making Kali 2 see
**every frame on the VMnet2 segment**.

---

## Method 1 — VMX Configuration File (Persistent)

Edit the `.vmx` file for the Kali 2 virtual machine and add:

```
ethernet0.noPromisc = "FALSE"
ethernet1.noPromisc = "FALSE"
```

**Steps:**
1. Power off Kali 2 VM
2. Open **VMware Virtual Network Editor** with Administrator/root privileges
3. Locate the `.vmx` file (e.g. `~/vmware/Kali2/Kali2.vmx`)
4. Add the two lines above
5. Power on Kali 2

> This setting persists across reboots.

---

## Method 2 — Linux Command (Temporary, per session)

Run on Kali 2 after boot:

```bash
sudo ip link set eth0 promisc on
sudo ip link set eth1 promisc on
```

Verify it is active:

```bash
ip link show eth0 | grep PROMISC
# Expected output contains: PROMISC
```

> This setting is **lost on reboot** — use Method 1 for a permanent setup.

---

## Verification

After enabling promiscuous mode, verify Snort captures traffic from other VMs:

```bash
# Start Snort and immediately run a ping from Kali 1
sudo snort -c /etc/snort/snort.lua -i eth0 -A alert_fast -l /var/log/snort

# From Kali 1 (192.168.248.129):
ping -c 4 192.168.248.128

# On Kali 2 — check alerts file updated:
sudo tail -f /var/log/snort/alert_fast.txt
```

You should see `ICMP Ping Sweep Detected` alerts from `192.168.248.129`.
