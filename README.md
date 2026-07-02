# Testnet Guide

Quick guide for setting up and running Gearbox Protocol testnet.

## Installation

### Global Installation (Recommended)

```bash
npm install -g @gearbox-protocol/permissionless-cli@0.1.4
```

After installation, the CLI is available as:

```bash
gbx-cli --help
```

### Local Installation

```bash
npm install @gearbox-protocol/permissionless-cli@0.1.4

# Use with npx
npx -p @gearbox-protocol/permissionless-cli@0.1.4 gbx-cli --help
```

## Commands

### 1. Generate Registry (ABI and Bytecodes)

Generate contracts abi and bytecode from compiled Solidity artifacts. It exepects that artifacts built by `forge` with `--ast` flag:

```bash
forge build --ast
```

**Command:**

```bash
gbx-cli generate-registry [options]
```

**Options:**

- `-i, --input <dir>` - Input directory with compiled artifacts (default: `out`)
- `-o, --output <dir>` - Output directory for abi and bytecodes (default: `generated`)

**Example:**

```bash
# Generate from custom directory
gbx-cli generate-registry --input ./artifacts --output ./generated
```

**Output:**

- Creates `generated/` folder with:
  - `abi.json` - Contract ABIs (contractType => version => abi)
  - `bytecodes.json` - Contract bytecodes (contractType => version => bytecode)

---

### 2. Generate Schema

Generate JSON schema for config validation. It expects path to abi.json file.

**Command:**

```bash
gbx-cli run-testnet --generate-schema --abi ./generated/abi.json
```

**Output:**
Creates `scriptConfigSchema.json` for validating YAML config files.

### 3. Upload Bytecodes

Upload bytecodes to BytecodeRepository on testnet.

**Command:**

```bash
gbx-cli upload-bytecodes [options]
```

**Options:**

- `-b, --bytecodes <path>` - Path to bytecodes.json file (required)
- `-a, --account <address>` - Account address (optional, uses default anvil account)
- `--anvil-url <url>` - Anvil URL (default: `http://127.0.0.1:8545`)

**Example:**

```bash
# With custom account and URL
gbx-cli upload-bytecodes \
  --bytecodes ./bytecodes.json \
  --account 0xa0Ee7A142d267C1f36714E4a8F75612F20a79720 \
  --anvil-url http://127.0.0.1:8545
```

**What it does:**

1. Connects to testnet
2. Loads bytecodes from JSON file
3. Uploads bytecodes to BytecodeRepository contract

---

### 4. Run Testnet

Launch testnet, setup market configurator, and execute transactions from YAML config.

**Command:**

```bash
gbx-cli run-testnet -c ./path_to_yaml_config --abi ./path_to_abi --bytecodes ./path_to_bytecodes
```

**Options:**

- `-c, --config <path>` - Path to YAML config file (required)
- `-a, --account <address>` - Account address
- `-b, --bytecodes <path>` - Path to bytecodes.json (optional)
- `--anvil-url <url>` - Anvil URL (default: `http://127.0.0.1:8545`)
- `--abi <path>` - Path to external abi.json file (optional)
- `--remote` - Launch remote testnet instead of deploying on anvil
- `--chain-id <chain-id>` -  Chain id of target remote network (only needed with `--remote` flag)

**Note:**

The account must hold the underlying token (e.g., USDC, DAI) as it will be transferred to the newly created market during initialization.

By default, the command uses a standard Anvil account, which typically doesn't hold the required tokens. So, specify an account with `--account` that has been funded with underlying tokens

---

## Use Cases

### Case 1: Complete Setup from Scratch

Full workflow from compilation to testnet.

```bash
# 1. Start Anvil testnet
anvil --fork-url rpc_url

# 2. Compile contracts
forge build --ast

# 3. Generate registry
gbx-cli generate-registry --input ./out --output ./generated

# 4. Generate config schema (optional, for validation)
gbx-cli run-testnet --generate-schema --abi ./generated/abi.json

# 5. Create config

# 6. Run testnet
gbx-cli run-testnet --config ./my-config.yaml --anvil-url http://127.0.0.1:8545 --abi ./generated/abi.json --bytecodes ./generated/bytecodes.json
```

### Case 2: Launch remote fork

```bash
# All steps from previous case

# Remote testnet launch
gbx-cli run-testnet --config ./my-config.yaml --abi ./generated/abi.json --bytecodes ./generated/bytecodes.json --remote --chain-id 1 --access-token access_token
```

---

## Config File Examples

This repository includes example market configs in `yaml/`:

- `midas-market.yaml` — Midas issuance and redemption adapters.
- `univ4-market.yaml` — Uniswap v4 gateway adapter.
- `kelp-market.yaml` — Kelp deposit and withdrawal adapters.
- `mellow-market.yaml` — Mellow deposit and redeem queue adapters.
- `midas-gateway-market.yaml` — Midas Gateway adapter with two configuration actions.

Adapter configuration is keyed by configurator function name. For example:

```yaml
configuration:
  setInputTokenAllowedStatusBatch:
    tokens: [...]
    allowed: [...]
  setOutputTokenAllowedStatusBatch:
    configs: [...]
```

### Understanding Address References (REF::)

The config files support special reference syntax for addresses that will be deployed or resolved during testnet setup:

#### REF::Helpers::

References deployed helper contracts. Helpers are deployed first and can be referenced by later configs.

**Format:** `REF::Helpers::<helper_name>`

**Example:**

```yaml
helpers:
  # Deploy a helper contract first
  midas_gateway:
    type: GATEWAY::MIDAS_REDEMPTION
    args:
      _underlying: "0xa0b86991c6218b36c1d19d4a2e9eb0ce3606eb48"

adapters:
  # Reference the helper by name
  - type: ADAPTER::MIDAS_REDEMPTION_VAULT
    target: REF::Helpers::midas_gateway # Resolves to deployed gateway address
    args:
      _gateway: REF::Helpers::midas_gateway
```

### VSCode / Cursor

Add this statement at the beginning of your market config file to enable schema validation and autocomplete:

```yaml
# yaml-language-server: $schema=../scriptConfigSchema.json
```
