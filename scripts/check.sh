#!/usr/bin/env bash
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 2

failed=()
step() {
  local name=$1
  shift
  echo "==> $name"
  "$@" || failed+=("$name")
}

if [ ! -d node_modules ] || [ package-lock.json -nt node_modules/.package-lock.json ]; then
  echo "==> install"
  npm ci --no-audit --no-fund || exit 1
fi

backend() {
  (cd backend && uv run --frozen "$@")
}

unchanged() {
  local file=$1 before
  shift
  before=$(mktemp)
  cp "$file" "$before"
  if "$@" && cmp -s "$before" "$file"; then
    rm "$before"
    return 0
  fi
  cat "$before" >"$file"
  rm "$before"
  echo "$file is out of date: run npm run gen:client and commit it"
  return 1
}

step "backend lint" backend ruff check .
step "backend format" backend ruff format --check .
step "backend types" backend mypy app
step "backend test" backend pytest -q
step "api schema up to date" unchanged packages/shared/openapi.json backend python -m scripts.dump_openapi
step "api client up to date" unchanged packages/shared/api-types.d.ts npm run gen -w @earth-monitor/shared
step "shared typecheck" npm run typecheck -w @earth-monitor/shared
step "build" npm run build -w @earth-monitor/web

if [ "${#failed[@]}" -gt 0 ]; then
  printf 'FAILED: %s\n' "${failed[@]}"
  exit 1
fi
echo "All checks passed"
