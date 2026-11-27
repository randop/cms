#!/usr/bin/env bash

# IMPORTANT: Github ubuntu runner uses proprietary azure that has poor limitations and restrictions
# Refer at https://docs.github.com/en/actions/using-github-hosted-runners/using-github-hosted-runners

set -euo pipefail

export MONGODBCDRIVER_VERSION="2.5.10"

export MONGODBCDRIVER_DIR="/opt/mongo-c-driver/${MONGODBCDRIVER_VERSION}"
export MONGODBCDRIVER_CURRENT="/opt/mongo-c-driver/current"
export MONGODBCDRIVER_PKGCONFIG="${MONGODBCDRIVER_CURRENT}/lib/pkgconfig"

SUDO=(sudo)
if [[ -n "${MONGODB_NON_SUDO:-}" ]]; then
  SUDO=()
fi

if [ ! -d "${MONGODBCDRIVER_DIR}" ]; then
  "${SUDO[@]}" rm -rf "${MONGODBCDRIVER_CURRENT}" "${MONGODBCDRIVER_DIR}"
  "${SUDO[@]}" mkdir -p "${MONGODBCDRIVER_CURRENT}"
  "${SUDO[@]}" git clone \
    -b ${MONGODBCDRIVER_VERSION} \
    --depth 1 \
    https://github.com/mongodb/mongo-c-driver.git \
    "${MONGODBCDRIVER_DIR}"
  "${SUDO[@]}" sed -i \
    "/#if (OPENSSL_VERSION_NUMBER >= 0x10001000L)/i #define OPENSSL_NO_OCSP 1" \
    "${MONGODBCDRIVER_DIR}/src/libmongoc/src/mongoc/mongoc-openssl-private.h"
  "${SUDO[@]}" sed -i \
    's/MONGOC_ERROR("Could not set cipher list for TLSv1.2 and below: %s", ERR_STR)/char _err_buf[256]; ERR_error_string_n(ERR_get_error(), _err_buf, sizeof(_err_buf)); MONGOC_ERROR("Could not set cipher list for TLSv1.2 and below: %s", _err_buf)/' \
    "${MONGODBCDRIVER_DIR}/src/libmongoc/src/mongoc/mongoc-openssl.c"
  "${SUDO[@]}" mkdir -p "${MONGODBCDRIVER_DIR}/build"
  cd "${MONGODBCDRIVER_DIR}/build"
  "${SUDO[@]}" cmake .. -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="${MONGODBCDRIVER_CURRENT}" \
    -DENABLE_TESTS=OFF \
    -DENABLE_EXAMPLES=OFF
  "${SUDO[@]}" make -j$(nproc) && make install
  if command -v ldconfig >/dev/null 2>&1; then
    "${SUDO[@]}" echo "${MONGODBCDRIVER_CURRENT}/lib" | sudo tee /etc/ld.so.conf.d/mongoc-driver.conf
    "${SUDO[@]}" ldconfig
  else
    echo "WARNING: ldconfig not found; skipping dynamic linker configuration." >&2
  fi

  "${SUDO[@]}" rm -fv \
    /usr/lib/pkgconfig/mongoc.pc \
    /usr/lib/pkgconfig/bson.pc \
    /usr/lib/pkgconfig/mongoc-static.pc \
    /usr/lib/pkgconfig/bson-static.pc \
    /usr/lib/pkgconfig/mongoc2.pc \
    /usr/lib/pkgconfig/bson2.pc \
    /usr/lib/pkgconfig/mongoc2-static.pc \
    /usr/lib/pkgconfig/bson2-static.pc

  "${SUDO[@]}" ln -sv "${MONGODBCDRIVER_PKGCONFIG}/mongoc2.pc" \
    /usr/lib/pkgconfig/mongoc.pc

  "${SUDO[@]}" ln -sv "${MONGODBCDRIVER_PKGCONFIG}/mongoc2.pc" \
    /usr/lib/pkgconfig/mongoc2.pc

  "${SUDO[@]}" ln -sv "${MONGODBCDRIVER_PKGCONFIG}/mongoc2-static.pc" \
    /usr/lib/pkgconfig/mongoc2-static.pc

  "${SUDO[@]}" ln -sv "${MONGODBCDRIVER_PKGCONFIG}/bson2.pc" \
    /usr/lib/pkgconfig/bson.pc

  "${SUDO[@]}" ln -sv "${MONGODBCDRIVER_PKGCONFIG}/bson2.pc" \
    /usr/lib/pkgconfig/bson2.pc

  "${SUDO[@]}" ln -sv "${MONGODBCDRIVER_PKGCONFIG}/bson2-static.pc" \
    /usr/lib/pkgconfig/bson2-static.pc

  # Verify installation.
  if MONGOC_VERSION="$(pkg-config --modversion mongoc2)"; then
    echo "mongoc: OK (${MONGOC_VERSION})"
  else
    echo "mongoc: ERROR" >&2
    exit 1
  fi

  if BSON_VERSION="$(pkg-config --modversion bson2)"; then
    echo "bson: OK (${BSON_VERSION})"
  else
    echo "bson: ERROR" >&2
    exit 1
  fi
fi
