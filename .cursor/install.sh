#!/usr/bin/env bash
# Idempotent Cloud Agent bootstrap for the Google Antigravity Python SDK.
#
# Installs runtime, dev (pytest), and otel dependencies plus the protobuf
# compiler, then generates the protobuf modules the SDK imports at runtime.
# Safe to re-run: pip resolves to the same versions and protoc overwrites the
# generated modules in place.
set -euo pipefail

# Resolve the repository root relative to this script (.cursor/install.sh).
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${REPO_ROOT}"

echo "--- Installing dependencies (runtime + dev + otel) and grpcio-tools ---"
python3 -m pip install -e ".[dev,otel]" grpcio-tools

echo "--- Generating protobuf modules ---"
# The SDK imports google.antigravity.proto.localharness_pb2 / content_pb2.
# These are generated (not committed) and required for the package to import.
python3 -m grpc_tools.protoc -I. --python_out=. \
  google/antigravity/proto/content.proto \
  google/antigravity/proto/localharness.proto
touch google/antigravity/proto/__init__.py

echo "--- Verifying the package imports ---"
python3 -c "from google.antigravity.agent import Agent; print('Import OK: Agent')"

echo "--- Install complete ---"
