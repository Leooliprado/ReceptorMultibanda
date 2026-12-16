
#!/bin/bash

CHAVE="$(dirname "$(readlink -f "$0")")/vps_ed25519.pem"
HOST="SEU_USUARIO@SEU_SERVIDOR"
URL="http://localhost:8080/radio"
PERFIL="/tmp/ChromeRadioSSH"

BROWSER="google-chrome"

if ! command -v "$BROWSER" >/dev/null 2>&1; then
    BROWSER="chromium"
fi

if ! command -v "$BROWSER" >/dev/null 2>&1; then
    BROWSER="chromium-browser"
fi

if ! command -v "$BROWSER" >/dev/null 2>&1; then
    echo "ERRO: Google Chrome nao encontrado!"
    exit 1
fi

if [ ! -f "$CHAVE" ]; then
    echo "ERRO: Chave SSH nao encontrada!"
    exit 1
fi

echo
echo "Iniciando tunel SSH..."

ssh -o ExitOnForwardFailure=yes -N \
    -i "$CHAVE" \
    -L 8080:localhost:8090 \
    "$HOST" &

SSH_PID=$!

echo "Aguardando tunel SSH..."

OK=false

for i in $(seq 1 30); do
    if ! kill -0 "$SSH_PID" 2>/dev/null; then
        break
    fi

    if (echo > /dev/tcp/127.0.0.1/8080) 2>/dev/null; then
        OK=true
        break
    fi

    sleep 0.5
done

if [ "$OK" != true ]; then
    echo "ERRO: Nao foi possivel iniciar o tunel."
    kill "$SSH_PID" 2>/dev/null
    wait "$SSH_PID" 2>/dev/null
    exit 1
fi

echo "Tunel ativo!"
echo "Abrindo radio..."

"$BROWSER" \
    --user-data-dir="$PERFIL" \
    --no-first-run \
    --new-window \
    --start-fullscreen \
    "$URL" &

BROWSER_PID=$!

echo
echo "Aguardando fechar o navegador..."

wait "$BROWSER_PID"

echo
echo "Navegador fechado!"
echo "Encerrando tunel SSH..."

kill "$SSH_PID" 2>/dev/null
wait "$SSH_PID" 2>/dev/null

echo "Tunel encerrado!"
sleep 2

exit 0
