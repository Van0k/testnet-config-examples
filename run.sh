#!/bin/bash

# Run testnet with remote fork
# Usage: ACCESS_TOKEN=your_token ./run.sh

PATH_TO_CONFIG="yaml/upshift-market.yaml"
PATH_TO_REPO="/Users/ivankamakin/Documents/Code/Gearbox/integrations-v3"

ACCOUNT="0xda00000035fef4082F78dEF6A8903bee419FbF8E"
BYTECODES_PATH="${PATH_TO_REPO}/generated/bytecodes.json"
ABI_PATH="${PATH_TO_REPO}/generated/abi.json"

# Save current directory
ORIGINAL_DIR=$(pwd)

# Change to repo directory, run forge build --ast, and return
cd "${PATH_TO_REPO}" || exit 1
forge build --ast
gbx-cli generate-registry --input ./out --output ./generated
cd "${ORIGINAL_DIR}" || exit 1

# gbx-cli run-testnet --generate-schema --abi ${ABI_PATH}

gbx-cli run-testnet \
  --config ${PATH_TO_CONFIG} \
  --account ${ACCOUNT} \
  --abi ${ABI_PATH} \
  --bytecodes ${BYTECODES_PATH} \
  --remote \
  --chain-id 1 \
  --access-token ${ACCESS_TOKEN}