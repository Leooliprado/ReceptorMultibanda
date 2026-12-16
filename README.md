# Receptor Multibanda 📻

Um rádio de ondas curtas com visual retrô, desenvolvido em HTML, CSS e JavaScript, integrado ao WebSDR da Universidade de Twente por meio de um servidor proxy em Node.js.

A interface simula um transceptor HF antigo, com mostradores analógicos, tubos Nixie, botões de sintonia, seleção de modo, memórias e painel de espectrograma e chat.

## Tecnologias utilizadas

- **Node.js** — servidor HTTP local e proxy para o WebSDR.
- **HTML5** — estrutura da interface.
- **CSS3** — aparência do rádio, responsividade e animações.
- **JavaScript** — controles, sintonia, sincronização e efeitos sonoros.
- **WebSDR** — fonte do áudio, espectro e chat.

O servidor utiliza apenas módulos nativos do Node.js (`http`, `net`, `fs` e `path`). Não é necessário instalar pacotes com `npm`.

## Requisitos

- Node.js instalado.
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
meu-radio-antigo/
├── radio.js
└── radio.html
```

**Importante:** o arquivo HTML precisa se chamar exatamente `radio.html`, pois esse é o nome utilizado pelo servidor Node.js.

## Como executar

1. Abra o terminal na pasta do projeto.
2. Execute o servidor:

```bash
node radio.js
```

3. Acesse pelo navegador:

http://localhost:8090/radio

Para encerrar o servidor, pressione `Ctrl + C` no terminal.

## Acesso por túnel SSH

Caso o projeto esteja sendo executado em um servidor remoto, é possível utilizar um túnel SSH para acessar o rádio pelo computador local.

Exemplo:

```bash
ssh -N -i vps_ed25519.pem -L 8080:localhost:8090 root@IP_DO_SERVIDOR
```

Com o túnel ativo, abra:

http://localhost:8080/radio

Nesse cenário:

- `8080` é a porta utilizada no computador local.
- `8090` é a porta em que o Node.js está escutando no servidor remoto.
- O SSH encaminha a conexão local para o servidor remoto.

Mantenha o terminal do túnel SSH aberto enquanto estiver utilizando o rádio.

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

## Licença

Defina aqui a licença de distribuição do projeto, caso deseje disponibilizá-lo publicamente no Git.
