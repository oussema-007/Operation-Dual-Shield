# =============================================================================
# snort3-commands.md — Snort 3 Run Commands Reference
# Project:  Operation Dual Shield
# Node:     Kali 2 (SOC Defender) — 192.168.248.130
# =============================================================================

## Start Snort 3 (foreground — testing)

```bash
sudo snort -c /etc/snort/snort.lua -i eth0 -A alert_fast -l /var/log/snort
```

## Start Snort 3 (daemon — production alongside Wazuh)

```bash
sudo snort -c /etc/snort/snort.lua -i eth0 -A alert_fast -l /var/log/snort -D
```

> `-D` runs Snort as a background daemon.  
> Required when running alongside Wazuh so both processes coexist.

## Monitor alerts in real time

```bash
sudo tail -f /var/log/snort/alert_fast.txt
```

## Output files created automatically under /var/log/snort/

| File | Description |
|------|-------------|
| `alert_fast.txt` | Human-readable fast alert log (consumed by Filebeat → Wazuh) |
| `alert_json.txt` | JSON-formatted alert log |

## Notes

- The `/var/log/snort/` directory must exist before starting Snort:
  ```bash
  sudo mkdir -p /var/log/snort
  ```
- The `-l` flag sets the output directory. Snort 3 does **not** accept a
  `filename` parameter inside `alert_fast {}` — use `-l` only.
- Enable promiscuous mode on the interface before starting:
  ```bash
  sudo ip link set eth0 promisc on
  ```
