# Receptor Multibanda 📻

Um rádio de ondas curtas com visual retrô, desenvolvido em HTML, CSS e JavaScript, integrado ao WebSDR da Universidade de Twente por meio de um servidor proxy em Node.js.

A interface simula um transceptor HF antigo, com mostradores analógicos, tubos Nixie, botões de sintonia, seleção de modo, memórias e painel de espectrograma e chat.

## Tecnologias utilizadas

- **Node.js** — servidor HTTP local e proxy para o WebSDR.
- **HTML5** — estrutura da interface.
- **CSS3** — aparência do rádio, responsividade e animações.
- **JavaScript** — controles, sintonia, sincronização e efeitos sonoros.
- **WebSDR** — fonte do áudio, espectro e chat.
- **SSH** — criação de túnel seguro para acesso remoto ao rádio.
- **Batch (.bat)** — automação da conexão SSH e abertura do rádio no Windows.
- **Shell Script (.sh)** — automação da conexão SSH e abertura do rádio no Linux.

O servidor utiliza apenas módulos nativos do Node.js (`http`, `net`, `fs` e `path`). Não é necessário instalar pacotes com `npm`.

## Requisitos

- Node.js instalado no servidor.
- Cliente SSH instalado no computador.
- Google Chrome ou Chromium.
- Conexão com a internet.
- Chave privada SSH (`vps_ed25519.pem`).
- Os arquivos `radio.js` e `radio.html` na mesma pasta do servidor.

Para verificar se o Node.js está instalado:

```bash
node --version
```

Caso não esteja instalado, acesse:

https://nodejs.org/

## Estrutura do projeto

### Servidor

```text
Receptor Multibanda/
├── radio.js
└── radio.html
```

### Computador cliente

```text
Receptor Multibanda/
├── abrir_radio.bat
├── abrir_radio.sh
└── vps_ed25519.pem
```

**Importante:** o arquivo HTML precisa se chamar exatamente `radio.html`, pois esse é o nome utilizado pelo servidor Node.js.

A chave privada SSH deve permanecer protegida e não deve ser publicada no Git.

## Como executar o servidor

1. Acesse a pasta do projeto no servidor.
2. Execute:

```bash
node radio.js
```

3. O servidor ficará disponível na porta `8090`.

Para encerrar o servidor, pressione `Ctrl + C` no terminal.

## Acesso por túnel SSH

Caso o projeto esteja sendo executado em um servidor remoto, é possível utilizar um túnel SSH para acessar o rádio pelo computador local.

O projeto disponibiliza dois scripts para automatizar esse processo:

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

Substitua os valores pelos dados de acesso ao seu servidor.

A chave privada `vps_ed25519.pem` deve estar na mesma pasta do script.

### Windows

Execute o arquivo:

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

Primeiro, dê permissão de execução ao script:

```bash
chmod +x abrir_radio.sh
```

Depois, execute:

```bash
./abrir_radio.sh
```

O script realiza automaticamente:

1. Verificação da chave SSH.
2. Identificação do navegador instalado.
3. Inicialização do túnel SSH.
4. Verificação da disponibilidade da conexão.
5. Abertura do rádio em tela cheia.
6. Acompanhamento do fechamento do navegador.
7. Encerramento do túnel SSH.

### Configuração das portas

Os scripts utilizam o seguinte encaminhamento:

```text
Computador local                 Servidor remoto
127.0.0.1:8080  ───── SSH ─────> 127.0.0.1:8090
```

- `8080`: porta utilizada no computador local.
- `8090`: porta em que o servidor Node.js está escutando no servidor remoto.

Com o túnel ativo, o acesso é realizado por:

http://localhost:8080/radio

**Importante:** mantenha o servidor Node.js em execução no servidor remoto enquanto estiver utilizando o rádio.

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

- É necessária uma conexão com a internet para acessar o WebSDR.
- O áudio, o espectrograma e o chat dependem da disponibilidade do serviço WebSDR remoto.
- O servidor local não armazena transmissões de rádio; ele encaminha as conexões para o serviço remoto.
- A frequência e o modo são salvos no `localStorage` do navegador.
- O servidor escuta em `127.0.0.1`, não ficando diretamente exposto em todas as interfaces de rede.
- Os scripts de automação precisam de acesso ao cliente SSH e à chave privada configurada.
- A porta local `8080` precisa estar disponível no computador cliente.

## Licença

Defina aqui a licença de distribuição do projeto, caso deseje disponibilizá-lo publicamente no Git.
