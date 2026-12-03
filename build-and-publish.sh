#!/bin/sh
set -ex

DIRVISH_VERSION=1.2.1
DIRVISH_GIT_REF=d7811a8ca9db66f559ef9cc7eba0b13d8efec8ee

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
VERSION=$(git describe --tags "$(git rev-list --tags --max-count=1)")

BUILD_CONTEXT="${SCRIPT_DIR}/"

docker buildx build \
--build-arg DIRVISH_VERSION=${DIRVISH_VERSION} \
--build-arg DIRVISH_GIT_REF=${DIRVISH_GIT_REF} \
--no-cache \
--platform linux/amd64,linux/arm64 \
--progress=plain \
-f "${SCRIPT_DIR}/docker/Dockerfile" \
-t krautsalad/dirvish:latest \
-t krautsalad/dirvish:${VERSION} \
"${BUILD_CONTEXT}"

until docker buildx build \
    --build-arg DIRVISH_VERSION=${DIRVISH_VERSION} \
    --build-arg DIRVISH_GIT_REF=${DIRVISH_GIT_REF} \
    --platform linux/amd64,linux/arm64 \
    --push \
    -f "${SCRIPT_DIR}/docker/Dockerfile" \
    -t krautsalad/dirvish:latest \
    -t krautsalad/dirvish:${VERSION} \
    "${BUILD_CONTEXT}"; do
    echo "Retrying push for krautsalad/dirvish…" ; sleep 2
done
