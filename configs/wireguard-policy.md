# Politica do WireGuard

## Interface

- Porta UDP: `51820`
- Rede tunnel: `10.10.30.0/24`
- Endereco do gateway: `10.10.30.1/24`
- NAT: habilitado apenas para os destinos permitidos

## Peer autorizado

- Identificador: `lab-admin`
- Endereco: `10.10.30.2/32`
- Destinos permitidos:
  - `10.10.20.10/32` porta 443
  - `10.10.10.1/32` porta 443
- Destinos negados:
  - toda a rede 10.10.10.0/24 exceto o gateway
  - porta 445
  - porta 22

## Controles

- Chaves privadas guardadas fora do repositorio;
- peer revogado por removacao da configuracao;
- keepalive desabilitado em redes estaveis;
- log de conexao habilitado;
- somente UDP 51820 permitido na interface WAN.
