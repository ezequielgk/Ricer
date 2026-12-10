#!/usr/bin/env bash
set -euo pipefail

REPO_RAW_URL="https://raw.githubusercontent.com/ezequielgk/Ricer/main"
SCRIPTS=("ricer" "noctalia-ricer" "wallpaper-to-noctalia")
INSTALL_DIR="${HOME}/.local/bin"
SCRIPT_PATH="${BASH_SOURCE[0]:-}"
SCRIPT_DIR=""
if [[ -n "$SCRIPT_PATH" ]]; then
    SCRIPT_DIR="$(cd -- "$(dirname -- "$SCRIPT_PATH")" && pwd)"
fi
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

if [[ -n "$SCRIPT_DIR" &&
      -f "${SCRIPT_DIR}/ricer" &&
      -f "${SCRIPT_DIR}/noctalia-ricer" &&
      -f "${SCRIPT_DIR}/wallpaper-to-noctalia" ]]; then
    for script in "${SCRIPTS[@]}"; do
        cp -- "${SCRIPT_DIR}/${script}" "${TMP_DIR}/${script}"
    done
else
    if ! command -v curl >/dev/null 2>&1; then
        printf 'Error: curl is required to download the scripts.\n' >&2
        exit 1
    fi
    for script in "${SCRIPTS[@]}"; do
        curl --fail --location --silent --show-error \
            "${REPO_RAW_URL}/${script}" --output "${TMP_DIR}/${script}"
    done
fi

mkdir -p -- "${INSTALL_DIR}"
for script in "${SCRIPTS[@]}"; do
    install -m 755 -- "${TMP_DIR}/${script}" "${INSTALL_DIR}/${script}"
done

printf 'Installed %s scripts to %s\n' "${#SCRIPTS[@]}" "${INSTALL_DIR}"
if [[ ":${PATH}:" != *":${INSTALL_DIR}:"* ]]; then
    printf 'Add it to your PATH to run them by name, e.g.:\n  fish_add_path %s\n' "${INSTALL_DIR}"
fi
