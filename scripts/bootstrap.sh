#!/bin/bash

set -e

echo "=> Bootstrapping turborepo development environment..."

# Install system dependencies: protobuf compiler, jq, sponge (moreutils)
function install_system_deps {
  if command -v apt-get >/dev/null 2>&1; then
    echo "=> Installing system deps via apt-get..."
    sudo apt-get update -y
    sudo apt-get install -y protobuf-compiler jq moreutils
  elif command -v brew >/dev/null 2>&1; then
    echo "=> Installing system deps via brew..."
    brew install protobuf jq moreutils
  else
    echo "!! No supported package manager found (apt-get or brew)."
    echo "!! Please install manually: protobuf, jq, moreutils (sponge)"
    exit 1
  fi
}

# Check Go is available
function check_go {
  if ! command -v go >/dev/null 2>&1; then
    echo "!! Go is not installed. Install it from https://go.dev/dl/"
    exit 1
  fi
  echo "=> Found $(go version)"
}

# Install protoc Go plugins
function install_protoc_plugins {
  echo "=> Installing protoc-gen-go and protoc-gen-go-grpc..."
  go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
  go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest
  case ":$PATH:" in
    *":$(go env GOPATH)/bin:"*) ;;
    *) echo "!! Note: add \$(go env GOPATH)/bin to your PATH to use the plugins" ;;
  esac
}

# Enable pnpm and install node dependencies
function install_node_deps {
  NODE_MAJOR=$(node -p 'process.versions.node.split(".")[0]')
  if [ "$NODE_MAJOR" -ge 20 ]; then
    # pnpm 7 (pinned in package.json) is incompatible with Node >= 20
    # (fails with ERR_INVALID_THIS), so use a recent pnpm instead.
    echo "=> Node $NODE_MAJOR detected: installing latest pnpm..."
    npm install -g pnpm@latest
    # Resolve explicitly: a stale pnpm earlier in PATH may shadow it.
    PNPM_BIN="$(npm prefix -g)/bin/pnpm"
  else
    if ! command -v corepack >/dev/null 2>&1; then
      echo "=> Installing corepack..."
      npm install -g corepack@latest
    fi
    echo "=> Enabling corepack (pnpm)..."
    corepack enable
    PNPM_BIN="pnpm"
  fi
  echo "=> Using pnpm $("$PNPM_BIN" --version)"
  echo "=> Running pnpm install..."
  "$PNPM_BIN" install
}

if ! command -v protoc >/dev/null 2>&1; then
  install_system_deps
else
  echo "=> protoc already installed: $(protoc --version)"
fi

check_go
install_protoc_plugins
install_node_deps

echo "=> Bootstrap complete! Run 'make build' to build turbo."
