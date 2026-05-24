-- =============================================================================
-- snort.lua — Snort 3 Main Configuration
-- Project:  Operation Dual Shield
-- Node:     Kali 2 (SOC Defender) — 192.168.248.130
-- Version:  Snort 3.12.1.0
-- File:     /etc/snort/snort.lua
-- =============================================================================

-- Network variables
HOME_NET     = '192.168.248.0/24'
EXTERNAL_NET = '!$HOME_NET'

-- IPS engine: load custom rules and enable built-in detection
ips =
{
    enable_builtin_rules = true,
    include               = '/etc/snort/local.rules',
    variables             = default_variables
}

-- Output: write alerts to /var/log/snort/alert_fast.txt
-- Run Snort with: sudo snort -c /etc/snort/snort.lua -i eth0 -A alert_fast -l /var/log/snort
alert_fast =
{
    file = true
}
