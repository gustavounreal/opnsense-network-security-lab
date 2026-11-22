#!/usr/bin/env bash
set -Eeuo pipefail

LAN_TEST="10.10.10.20"
DMZ_WEB="10.10.20.10"
VPN_RANGE="10.10.30.0/24"

echo "1. Validando acesso HTTPS LAN -> DMZ"
curl --connect-timeout 3 --head "https://$DMZ_WEB" || true

echo "2. Validando bloqueio lateral SMB"
nc -vz -w 3 "$LAN_TEST" 445 2>&1 || true

echo "3. Gerando evento SQLi controlado"
curl --path-as-is --get \
  --data-urlencode "q=union select 1" \
  "http://$DMZ_WEB/" || true

echo "4. Gerando cabeçalho de teste controlado"
curl -H "X-Lab-Test: block-validation" "http://$DMZ_WEB/" || true

echo "5. Validando faixa VPN"
echo "$VPN_RANGE"

echo "Teste concluido. Consulte Eve JSON e os logs de firewall."
