#!/usr/bin/env bash
set -Eeuo pipefail

RULES="/usr/local/etc/suricata/rules/local.rules"
EVE="/var/log/suricata/eve.json"

if [[ "$EUID" -ne 0 ]]; then
  echo "Execute como root."
  exit 1
fi

echo "Validando regras locais..."
suricata -T -c /usr/local/etc/suricata/suricata.yaml

echo "Status de processos:"
service suricata status

echo "Regras locais:"
grep -v '^#' "$RULES" | sed '/^$/d'

echo "Ultimos alertas:"
grep '"event_type":"alert"' "$EVE" 2>/dev/null | tail -n 10 || true
