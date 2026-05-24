# =============================================================================
# kibana-setup.md — Kibana Configuration & Service Account Setup
# Project:  Operation Dual Shield
# Node:     Kali 2 (SOC Defender) — 192.168.248.130
# File:     /etc/kibana/kibana.yml
# =============================================================================

## Why This Method?

Kibana enrollment tokens expire after **30 minutes**.  
If the token expires before use, the standard enrollment flow fails.  
The solution is to generate a **service account token** instead — it does not expire.

---

## Step 1 — Create the Kibana Service Account Token

Run this against the Elasticsearch API (replace credentials):

```bash
curl -X POST "https://127.0.0.1:9200/_security/service/elastic/kibana/credential/token/kibana_token" \
  -u elastic:<YOUR_ELASTIC_PASSWORD> \
  --cacert /etc/kibana/elasticsearch-ca.pem
```

Save the token value from the response — you will need it in Step 3.

---

## Step 2 — Copy the CA Certificate

```bash
sudo cp /tmp/http-ssl/kibana/elasticsearch-ca.pem /etc/kibana/elasticsearch-ca.pem
```

---

## Step 3 — Configure kibana.yml

File: `/etc/kibana/kibana.yml`

```yaml
server.port: 5601
server.host: "127.0.0.1"

# Point Kibana at Elasticsearch over HTTPS
elasticsearch.hosts: ["https://127.0.0.1:9200"]

# Service account token (does not expire — preferred over enrollment token)
elasticsearch.serviceAccountToken: "<YOUR_KIBANA_SERVICE_TOKEN>"

# TLS — trust the Elasticsearch CA cert
elasticsearch.ssl.certificateAuthorities: ["/etc/kibana/elasticsearch-ca.pem"]
elasticsearch.ssl.verificationMode: none

pid.file: /run/kibana/kibana.pid

logging:
  appenders:
    file:
      type: file
      fileName: /var/log/kibana/kibana.log
      layout:
        type: json
  root:
    appenders:
      - default
      - file
```

> ⚠️ Replace `<YOUR_KIBANA_SERVICE_TOKEN>` with the token generated in Step 1.  
> Never commit real tokens to version control.

---

## Step 4 — Start & Verify

```bash
sudo systemctl restart kibana
sudo systemctl status kibana

# Access Kibana
xdg-open http://127.0.0.1:5601
```
