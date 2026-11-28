#!/bin/sh
# hermes-starter entrypoint
# 1) /opt/data(HERMES_HOME)가 비어 있으면, 이미지에 포함된 스타터 설정을 시드한다.
#    - 이미 설정이 있으면(config.yaml 존재) 아무것도 덮어쓰지 않음.
#    - 소유권을 hermes 사용자(기본 uid 10000)로 맞춘다.
# 2) 이후 원본 entrypoint로 위임한다.
set -eu

HERMES_HOME="${HERMES_HOME:-/opt/data}"
STARTER=/opt/hermes-starter/home
HERMES_UID="${HERMES_UID:-$(id -u hermes 2>/dev/null || echo 10000)}"
HERMES_GID="${HERMES_GID:-$(id -g hermes 2>/dev/null || echo 10000)}"

mkdir -p "$HERMES_HOME"

if [ ! -e "$HERMES_HOME/.seeded" ] && [ ! -e "$HERMES_HOME/config.yaml" ]; then
  echo "[hermes-starter] Seeding $HERMES_HOME from $STARTER ..."
  cp -an "$STARTER"/. "$HERMES_HOME"/
  touch "$HERMES_HOME/.seeded"
  echo "[hermes-starter] Done. Edit $HERMES_HOME/.env (see .env.example) with your API keys."
fi

if [ "$(id -u)" = "0" ]; then
  chown -R "$HERMES_UID:$HERMES_GID" "$HERMES_HOME"
fi

exec /opt/hermes/docker/entrypoint-dispatch.sh "$@"
