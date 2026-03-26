#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
ENV_FILE_LOCAL="${ROOT_DIR}/.env"
ENV_FILE_ROOT="${ROOT_DIR}/../.env"
if [[ -f "${ENV_FILE_LOCAL}" ]]; then
  ENV_FILE="${ENV_FILE_LOCAL}"
elif [[ -f "${ENV_FILE_ROOT}" ]]; then
  ENV_FILE="${ENV_FILE_ROOT}"
else
  ENV_FILE="${ENV_FILE_ROOT}"
fi

if [[ -f "${ENV_FILE}" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "${ENV_FILE}"
  set +a
fi

required_vars=(
  FRONTEND_IMAGE_NAME
  FRONTEND_CONTAINER_NAME
  AERY_OBSERVABILITY_NETWORK
  FRONTEND_HOST_PORT
)
for var in "${required_vars[@]}"; do
  if [[ -z "${!var:-}" ]]; then
    echo "Missing required env: ${var} (set in ${ENV_FILE})"
    exit 1
  fi
done

IMAGE_NAME="${FRONTEND_IMAGE_NAME}"
CONTAINER_NAME="${FRONTEND_CONTAINER_NAME}"
NETWORK_NAME="${AERY_OBSERVABILITY_NETWORK}"
FRONTEND_HOST_PORT="${FRONTEND_HOST_PORT}"

docker build -t "${IMAGE_NAME}" "${ROOT_DIR}/aery-frontend"
docker rm -f "${CONTAINER_NAME}" >/dev/null 2>&1 || true
docker run -d \
  --name "${CONTAINER_NAME}" \
  --restart unless-stopped \
  --network "${NETWORK_NAME}" \
  -p "${FRONTEND_HOST_PORT}:80" \
  "${IMAGE_NAME}"

echo "Started standalone frontend container: ${CONTAINER_NAME} (http://localhost:${FRONTEND_HOST_PORT})"
