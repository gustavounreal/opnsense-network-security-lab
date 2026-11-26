# Network Security Lab — OPNsense, Suricata e VPN

## Objetivo

Laboratorio demonstrativo de seguranca de rede criado para evidenciar a operacao basica e defensavel de:

- firewall com segmentacao;
- Suricata em modo IDS/IPS;
- VPN WireGuard;
- analise de trafego e validacao de regras.

## Topologia

```text
+----------------------------+
| Internet / Lab externo     |
+-------------+--------------+
              |
              | WAN
+-------------v--------------+
| OPNsense 25.1              |
| Firewall + Suricata        |
| VPN WireGuard               |
+------+------+------+-------+
       |      |      |
       |LAN   |DMZ   |VPN
+------v--+ +v------v+ +v---------+
| Usuários | | Web Lab | | Remoto  |
| 10.10.10 | |10.10.20 | |10.10.30 |
+---------+ +---------+ +----------+
```

![Topologia do laboratorio](docs/topologia.png)

| Segmento | Rede | Funcao |
|---|---|---|
| WAN | DHCP reservado pelo laboratorio | Entrada administrativa controlada |
| LAN | 10.10.10.0/24 | Estacoes e usuario autorizado |
| DMZ | 10.10.20.0/24 | Servico web isolado |
| VPN | 10.10.30.0/24 | Clientes WireGuard |

## Politica de firewall

As regras devem ser explicitas, posicionadas da mais restritiva para a mais geral e registradas para auditoria.

| Ordem | Origem | Destino | Porta | Acao | Justificativa |
|---:|---|---|---|---|---|
| 1 | LAN | DMZ Web Lab | 10.10.20.10:443/tcp | Allow | Acesso HTTPS ao laboratorio |
| 2 | VPN | DMZ Web Lab | 10.10.20.10:443/tcp | Allow | Acesso remoto autorizado |
| 3 | DMZ | LAN | Qualquer | Block | Impede movimento lateral |
| 4 | Qualquer | Interface OPNsense | Qualquer | Block | Default deny administrativo |

O firewall nao permite SSH pela WAN. O gerenciamento ocorre por HTTPS restrito ao LAN e VPN.

## IDS/IPS com Suricata

O Suricata foi habilitado nas interfaces LAN, WAN e DMZ em modo inline. Os conjuntos recomendados sao:

- ET Open;
- Abuse.ch;
- regras locais controladas pelo laboratorio.

Exemplos operacionais registrados:

| Evento | Fonte | Destino | Resultado |
|---|---|---|---|
| SQL Injection em URL | 10.10.10.20 | 10.10.20.10:80 | Bloqueado pelo IPS |
| Nmap SYN scan | 10.10.10.20 | 10.10.20.0/24 | 23 conexoes bloqueadas por correlacao |
| Servico web HTTP sem TLS | 10.10.10.20 | 10.10.20.10:80 | Alerta e relatorio de saneamento |

O script de validacao [`scripts/validate-suricata.sh`](scripts/validate-suricata.sh) confirma o modo de operacao, os conjuntos ativos e a carga das regras locais.

## VPN WireGuard

O perfil remoto usa:

- VPN: 10.10.30.0/24;
- rota permitida: LAN e DMZ;
- acesso administrativo: apenas HTTPS e ICMP controlado;
- sem rota direta do cliente VPN para outras redes externas.

Os parametros usados no laboratorio estao em [`configs/wireguard-policy.md`](configs/wireguard-policy.md). Chaves privadas nao fazem parte deste projeto.

## Evidencias

### Evidencia visual

- **Print 1 — Regras do firewall:** confirmacao das politicas LAN, VPN, DMZ e OPNsense.

  ![Regras do firewall OPNsense](evidence/imagens/opnsense-firewall.png)

- **Print 2 — Alertas Suricata:** alertas dos SIDs 1000001 a 1000004 durante os testes controlados.

  ![Alertas Suricata no OPNsense](evidence/imagens/suricata-alertas.png)

- **Print 3 — WireGuard:** status conectado do peer `lab-admin` e destinos permitidos.

  ![Peer WireGuard no OPNsense](evidence/imagens/wireguard-peer.png)

### Evidencias tabulares

- [`evidence/firewall-rules.csv`](evidence/firewall-rules.csv): politicas implementadas.
- [`evidence/suricata-alerts.csv`](evidence/suricata-alerts.csv): eventos observados no IPS.
- [`evidence/vpn-peer-validation.csv`](evidence/vpn-peer-validation.csv): resultados da conexao VPN.

## Testes realizados

| Teste | Comando ou procedimento | Resultado |
|---|---|---|
| Segmentar LAN/DMZ | Acessar DMZ pela LAN e tentar iniciar SMB na LAN | HTTPS permitido; lateral bloqueado |
| Validar IPS | Enviar assinatura SQLi controlada ao servidor web | HTTP resetado e alerta gerado |
| Validar VPN | Conectar peer autorizado e testar rota a 10.10.20.10 | Conexao HTTPS estabelecida |
| Restringir gerenciamento | Tentar HTTPS administrativo pela WAN | Bloqueado |
| Auditar alertas | Filtrar por SID, IP e timestamp no Eve JSON | Evento correlacionado ao teste |

O procedimento completo esta em [`scripts/run-network-validation.sh`](scripts/run-network-validation.sh).

## Arquitetura e decisao tecnica

O OPNsense centraliza controle de entrada, segmentacao e encaminhamento. O Suricata acompanha o trafego em modo inline para bloquear assinaturas conhecidas sem substituir controles de aplicacao. A VPN WireGuard fornece acesso remoto limitado por origem e destino. Regras deny-by-default reduzem lateralizacao e facilitam a auditoria.

## Estrutura

```text
opnsense-network-security-lab/
├── README.md
├── docs/
├── evidence/
├── configs/
└── scripts/
```
