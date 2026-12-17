# Receptor Multibanda 📻

![Receptor Multibanda](https://raw.githubusercontent.com/Leooliprado/ReceptorMultibanda/refs/heads/main/radio-img.png)

Um rádio de ondas curtas com visual retrô, desenvolvido em HTML, CSS e JavaScript, integrado ao WebSDR da Universidade de Twente por meio de um servidor proxy em Node.js.

A interface simula um transceptor HF antigo, com mostradores analógicos, tubos Nixie, botões de sintonia, seleção de modo, memórias e painel de espectrograma e chat.

O projeto pode ser executado diretamente no computador, sem necessidade de VPS ou servidor remoto. Basta ter o Node.js instalado e iniciar o servidor local.

## Tecnologias utilizadas

- **Node.js** — servidor HTTP local e proxy para o WebSDR.
- **HTML5** — estrutura da interface.
- **CSS3** — aparência do rádio, responsividade e animações.
- **JavaScript** — controles, sintonia, sincronização e efeitos sonoros.
- **WebSDR** — fonte do áudio, espectro e chat.
- **SSH** — opção de acesso remoto por túnel seguro.
- **Batch (.bat)** — automação da conexão SSH no Windows.
- **Shell Script (.sh)** — automação da conexão SSH no Linux.

O servidor utiliza apenas módulos nativos do Node.js (`http`, `net`, `fs` e `path`). Não é necessário instalar pacotes com `npm`.

## Funcionalidades

### Sintonia e frequência

- Ajuste de frequência pelo botão de sintonia.
- Ajuste de faixa em intervalos de 100 kHz.
- Entrada manual de frequência em kHz.
- Mostradores analógicos de faixa geral e ajuste fino.
- Exibição da frequência em tubos Nixie.

### Modos de operação

O rádio permite alternar entre:

- AM
- FM
- LSB
- USB
- CW

### Passos de sintonia

É possível alternar entre os seguintes passos:

- 0,1 kHz
- 1 kHz
- 5 kHz

### Memórias

O projeto possui frequências predefinidas:

| Memória | Frequência | Modo |
|---|---:|---|
| 80 m | 3700 kHz | LSB |
| The Buzzer | 4625 kHz | USB |
| VOLMET Shannon | 5505 kHz | USB |
| 6070 AM | 6070 kHz | AM |
| 40 m | 7100 kHz | LSB |
| 20 m | 14200 kHz | USB |

### Espectrograma e chat

- Exibição do espectrograma do WebSDR.
- Reprodução do áudio recebido pelo WebSDR.
- Opção para abrir ou fechar o chat.
- Ajuste automático da área de visualização.
- Sincronização da frequência e do modo entre a interface e o WebSDR.

### Interface e efeitos

- Efeito sonoro de chave mecânica ao ligar e desligar.
- Indicador luminoso de funcionamento.
- Controles giratórios com suporte a mouse, roda do mouse e teclado.
- Layout adaptável a diferentes tamanhos de tela.
- Armazenamento local da última frequência, modo e estado do chat no navegador.

## Requisitos

- Node.js instalado.
- Navegador Google Chrome ou Chromium.
- Conexão com a internet.
- Os arquivos `radio.js` e `radio.html` na mesma pasta.

Para verificar se o Node.js está instalado:

```bash
node --version
```

Caso não esteja instalado, acesse:

https://nodejs.org/

## Estrutura do projeto

```text
Receptor Multibanda/
├── radio.js
├── radio.html
├── abrir_radio.bat
├── abrir_radio.sh
└── vps_ed25519.pem (opcional)
```

**Importante:** o arquivo HTML precisa se chamar exatamente `radio.html`, pois esse é o nome utilizado pelo servidor Node.js.

Os arquivos `.bat` e `.sh` são opcionais e servem para automatizar o acesso remoto por SSH.

## Como executar localmente

Não é necessário utilizar um servidor remoto ou configurar um túnel SSH.

1. Abra o terminal na pasta do projeto.
2. Execute o servidor:

```bash
node radio.js
```

3. Abra o navegador e acesse:

http://localhost:8090/radio

Pronto! O Receptor Multibanda estará funcionando localmente.

Para encerrar o servidor, pressione `Ctrl + C` no terminal.

## Acesso remoto por túnel SSH (opcional)

Além da execução local, o projeto também permite acessar uma instalação executada em outro computador ou servidor por meio de um túnel SSH.

Para facilitar esse processo, estão disponíveis dois scripts:

- `abrir_radio.bat`: utilizado no Windows.
- `abrir_radio.sh`: utilizado no Linux.

Os scripts automatizam a conexão SSH, aguardam a disponibilidade do túnel e abrem o rádio em tela cheia no navegador.

### Configuração

Antes de executar os scripts, configure o endereço do servidor e o usuário SSH.

No arquivo `abrir_radio.bat`:

```bat
set "HOST=SEU_USUARIO@SEU_SERVIDOR"
```

No arquivo `abrir_radio.sh`:

```bash
HOST="SEU_USUARIO@SEU_SERVIDOR"
```

A chave privada `vps_ed25519.pem` deve estar na mesma pasta do script.

### Windows

Execute:

```text
abrir_radio.bat
```

O script realiza automaticamente:

1. Verificação da chave SSH.
2. Verificação da instalação do Google Chrome.
3. Inicialização do túnel SSH.
4. Verificação da disponibilidade da conexão.
5. Abertura do rádio em tela cheia.
6. Acompanhamento do fechamento do navegador.
7. Encerramento do túnel SSH.

### Linux

Dê permissão de execução:

```bash
chmod +x abrir_radio.sh
```

Execute:

```bash
./abrir_radio.sh
```

O script realiza o mesmo processo de automação no Linux.

### Funcionamento do túnel

```text
Computador local                 Servidor remoto
127.0.0.1:8080  ───── SSH ─────> 127.0.0.1:8090
```

- `8080`: porta utilizada no computador local.
- `8090`: porta do servidor Node.js remoto.

Com o túnel ativo, acesse:

http://localhost:8080/radio

**Observação:** o acesso remoto é opcional. Para utilizar o rádio diretamente no computador, basta executar `node radio.js` e acessar `http://localhost:8090/radio`.

## Implantação em servidor VPS Linux

Também é possível instalar o Receptor Multibanda em uma VPS Linux, mantendo o servidor Node.js em execução automaticamente, inclusive após reinicializações.

O procedimento abaixo utiliza SSH para transferir os arquivos e `systemd` para administrar o serviço.

**Exemplo:** os endereços, usuários e caminhos apresentados são fictícios. Substitua-os pelos dados da sua própria VPS.

### 1. Preparação no computador local

Rode um comando de cada vez, na ordem.

Entre na pasta do projeto:

```bash
cd /home/usuario/Downloads/ReceptorMultibanda
```

Confira os arquivos (`radio.js`, `radio.html` e `vps_ed25519.pem`):

```bash
ls
```

Proteja a chave privada SSH:

```bash
chmod 600 vps_ed25519.pem
```

Crie a pasta do projeto no servidor:

```bash
ssh -i vps_ed25519.pem usuario@203.0.113.10 "mkdir -p /opt/radio"
```

Envie os arquivos:

```bash
scp -i vps_ed25519.pem radio.js radio.html usuario@203.0.113.10:/opt/radio/
```

Entre no servidor:

```bash
ssh -i vps_ed25519.pem usuario@203.0.113.10
```

### 2. Configuração dentro do servidor

Os próximos comandos devem ser executados dentro da VPS.

Atualize a lista de pacotes:

```bash
sudo apt update
```

Instale o Node.js:

```bash
sudo apt install -y nodejs
```

Verifique a instalação:

```bash
node --version
```

Ajuste a permissão da pasta:

```bash
sudo chmod 755 /opt/radio
```

Ajuste a permissão dos arquivos:

```bash
sudo chmod 644 /opt/radio/*
```

### 3. Criando o serviço systemd

Crie o arquivo de configuração do serviço:

Este é um único comando. Copie o bloco inteiro:

```bash
sudo tee /etc/systemd/system/radio.service > /dev/null <<'FIM'
[Unit]
Description=Meu radio
After=network-online.target

[Service]
DynamicUser=yes
ExecStart=/usr/bin/node /opt/radio/radio.js
Restart=always

[Install]
WantedBy=multi-user.target
FIM
```

Recarregue as configurações do systemd:

```bash
sudo systemctl daemon-reload
```

Habilite e inicie o rádio:

```bash
sudo systemctl enable --now radio
```

Confira o funcionamento:

```bash
sudo systemctl status radio
```

Se aparecer `active (running)`, o serviço está funcionando.

Para sair da visualização, pressione `q`.

Saia do servidor:

```bash
exit
```

### 4. Acessando o rádio pela VPS

No seu computador local, abra o túnel SSH e mantenha o terminal aberto:

```bash
ssh -i /home/usuario/Downloads/ReceptorMultibanda/vps_ed25519.pem -L 8080:localhost:8090 usuario@203.0.113.10
```

Depois, abra o navegador:

http://localhost:8080/radio

Pronto! O rádio estará sendo executado na VPS, mas poderá ser acessado pelo navegador do seu computador por meio do túnel SSH.

### 5. Gerenciamento do serviço

Depois da instalação, você pode administrar o rádio diretamente pelo systemd.

Verificar o status:

```bash
sudo systemctl status radio
```

Iniciar:

```bash
sudo systemctl start radio
```

Parar:

```bash
sudo systemctl stop radio
```

Reiniciar:

```bash
sudo systemctl restart radio
```

Consultar os logs:

```bash
sudo journalctl -u radio -f
```

**Importante:** o serviço é iniciado automaticamente quando o servidor é reiniciado. Não é necessário executar `node radio.js` manualmente.



## Configurações técnicas

As principais configurações de conexão estão definidas no início de `radio.js`:

```javascript
const HOST = 'websdr.ewi.utwente.nl';
const PORTA = 8901;
const LOCAL = 8090;
```

- `HOST`: endereço do servidor WebSDR remoto.
- `PORTA`: porta do serviço WebSDR.
- `LOCAL`: porta do servidor Node.js.

O servidor encaminha as requisições HTTP e também repassa conexões WebSocket, utilizadas pelo áudio e pelo espectro.

## Observações

- O projeto pode ser executado localmente, sem VPS ou servidor remoto.
- É necessária uma conexão com a internet para acessar o WebSDR.
- O áudio, o espectrograma e o chat dependem da disponibilidade do serviço WebSDR remoto.
- O servidor local não armazena transmissões de rádio; ele encaminha as conexões para o serviço remoto.
- A frequência e o modo são salvos no `localStorage` do navegador.
- O servidor escuta em `127.0.0.1`, não ficando diretamente exposto em todas as interfaces de rede.
- Os scripts SSH são opcionais e necessários apenas para automatizar o acesso a uma instalação remota.
- Na implantação em VPS, o serviço é administrado pelo `systemd` e pode ser iniciado automaticamente após reinicializações.

## Licença

Copyright (c) 2026 Leooliprado.

O código original deste projeto é distribuído sob a **PolyForm Noncommercial License 1.0.0**.

O texto completo da licença está disponível no arquivo [`LICENSE`](LICENSE).

Esta licença se aplica exclusivamente ao código original desenvolvido para o Receptor Multibanda. Ela não concede direitos sobre softwares, serviços ou conteúdos de terceiros utilizados pelo projeto.

### WebSDR

Este projeto utiliza o serviço WebSDR disponibilizado em `websdr.ewi.utwente.nl`, associado à Universidade de Twente (University of Twente), nos Países Baixos.

O software cliente WebSDR possui direitos autorais próprios, atribuídos a P.T. de Boer (PA3FWM), e está sujeito às condições estabelecidas por seu responsável.

O WebSDR não faz parte do código original deste projeto e não está coberto pela licença PolyForm Noncommercial.

O Receptor Multibanda é um projeto independente, não oficial e sem vínculo institucional ou endosso da Universidade de Twente ou de P.T. de Boer.

**Créditos:**
- [WebSDR – Universidade de Twente](http://websdr.ewi.utwente.nl:8901/)
- P.T. de Boer (PA3FWM) – responsável pelo software WebSDR.

O WebSDR não faz parte do código original deste projeto e não está coberto pela licença deste projeto. Seu funcionamento, disponibilidade e utilização estão sujeitos às condições e políticas estabelecidas pelos responsáveis pelo serviço.

O Receptor Multibanda é um projeto independente, não oficial e sem vínculo institucional ou endosso da Universidade de Twente.
