#!/bin/bash

# Run testnet with remote fork
# Usage: ACCESS_TOKEN=your_token ./run.sh

PATH_TO_CONFIG="yaml/mellow-market.yaml"
PATH_TO_REPO="" # Path to integrations-v3 repo

ACCOUNT="0xda0002859B2d05F66a753d8241fCDE8623f26F4f"
BYTECODES_PATH="${PATH_TO_REPO}/generated/bytecodes.json"
ABI_PATH="${PATH_TO_REPO}/generated/abi.json"
GBX_CLI="npx -y -p @gearbox-protocol/permissionless-cli@0.1.4 gbx-cli"

# Save current directory
ORIGINAL_DIR=$(pwd)

# Change to repo directory, run forge build --ast, and return
cd "${PATH_TO_REPO}" || exit 1
forge build --ast
${GBX_CLI} generate-registry --input ./out --output ./generated
cd "${ORIGINAL_DIR}" || exit 1

# ${GBX_CLI} run-testnet --generate-schema --abi ${ABI_PATH}

${GBX_CLI} run-testnet \
  --config ${PATH_TO_CONFIG} \
  --account ${ACCOUNT} \
  --abi ${ABI_PATH} \
  --bytecodes ${BYTECODES_PATH}
#   --remote \
#   --chain-id 1 \
#   --access-token ${ACCESS_TOKEN}
