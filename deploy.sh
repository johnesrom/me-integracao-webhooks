#!/usr/bin/env sh
set -eu

# ===== Servidor de destino =====
SERVER_HOST="${SERVER_HOST:-172.33.16.72}"
SERVER_USER="${SERVER_USER:-John}"
SERVER_PORT="${SERVER_PORT:-22}"

# ===== Caminhos no servidor =====
REMOTE_DIR="${REMOTE_DIR:-/Btc/Apis/Prd/mercado-eletronico/webhooks/me-integracao-webhooks}"
REMOTE_JAR_DIR="${REMOTE_JAR_DIR:-$REMOTE_DIR}"

# ===== Jar local gerado pelo Maven =====
JAR_FILE="${JAR_FILE:-target/me-integracao-webhooks-0.0.1-SNAPSHOT.jar}"
JAR_NAME="$(basename "$JAR_FILE")"

if [ -z "$SERVER_HOST" ] || [ -z "$SERVER_USER" ]; then
  echo "Defina SERVER_HOST e SERVER_USER antes de executar."
  exit 1
fi

echo "==> Gerando o .jar (mvn package)..."
mvn -q -DskipTests package

echo "==> Descobrindo a pasta home no servidor..."
REMOTE_HOME="$(ssh -p "$SERVER_PORT" "$SERVER_USER@$SERVER_HOST" 'printf %s "$HOME"')"

echo "==> Enviando $JAR_NAME via scp para $SERVER_USER@$SERVER_HOST:$REMOTE_HOME/"
scp -P "$SERVER_PORT" "$JAR_FILE" "$SERVER_USER@$SERVER_HOST:$REMOTE_HOME/"

echo "==> Movendo o .jar para $REMOTE_JAR_DIR e subindo o container (sudo)..."
ssh -t -p "$SERVER_PORT" "$SERVER_USER@$SERVER_HOST" \
  "sudo bash -c 'mv \"$REMOTE_HOME/$JAR_NAME\" \"$REMOTE_JAR_DIR/$JAR_NAME\" && cd \"$REMOTE_DIR\" && ./run-docker.sh'"
