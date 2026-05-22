#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SOURCE_FILE="${REPO_ROOT}/AGENTS.md"

CODEX_CONFIG_DIR_DEFAULT="${HOME}/.codex"
CLAUDE_CONFIG_DIR_DEFAULT="${HOME}/.claude"
CURSOR_CONFIG_DIR_DEFAULT="${HOME}/.cursor/rules"
TRAE_CONFIG_DIR_DEFAULT="${HOME}/.trae"

CODEX_CONFIG_DIR="${CODEX_CONFIG_DIR:-${CODEX_CONFIG_DIR_DEFAULT}}"
CLAUDE_CONFIG_DIR="${CLAUDE_CONFIG_DIR:-${CLAUDE_CONFIG_DIR_DEFAULT}}"
CURSOR_CONFIG_DIR="${CURSOR_CONFIG_DIR:-${CURSOR_CONFIG_DIR_DEFAULT}}"
TRAE_CONFIG_DIR="${TRAE_CONFIG_DIR:-${TRAE_CONFIG_DIR_DEFAULT}}"

TIMESTAMP="$(date +%Y%m%d%H%M%S)"

if [[ ! -f "${SOURCE_FILE}" ]]; then
  echo "Source file not found: ${SOURCE_FILE}" >&2
  exit 1
fi

usage() {
  cat <<EOF
Usage:
  bash scripts/link-global-agent-configs.sh [options]

Options:
  --codex-config-dir PATH
  --claude-config-dir PATH
  --cursor-config-dir PATH
  --trae-config-dir PATH
  -h, --help

Examples:
  TRAE_CONFIG_DIR="\$HOME/.trae-cn" bash scripts/link-global-agent-configs.sh
  export TRAE_CONFIG_DIR="\$HOME/.trae-cn" && bash scripts/link-global-agent-configs.sh
  bash scripts/link-global-agent-configs.sh --trae-config-dir "\$HOME/.trae-cn"
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --codex-config-dir)
      CODEX_CONFIG_DIR="$2"
      shift 2
      ;;
    --claude-config-dir)
      CLAUDE_CONFIG_DIR="$2"
      shift 2
      ;;
    --cursor-config-dir)
      CURSOR_CONFIG_DIR="$2"
      shift 2
      ;;
    --trae-config-dir)
      TRAE_CONFIG_DIR="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

link_target() {
  local label="$1"
  local target_path="$2"
  local target_dir
  target_dir="$(dirname "${target_path}")"

  mkdir -p "${target_dir}"

  if [[ -L "${target_path}" ]]; then
    local current_target
    current_target="$(readlink "${target_path}")"
    if [[ "${current_target}" == "${SOURCE_FILE}" ]]; then
      echo "[skip] ${label}: ${target_path} already links to ${SOURCE_FILE}"
      return
    fi

    local backup_path="${target_path}.bak.${TIMESTAMP}"
    mv "${target_path}" "${backup_path}"
    echo "[backup] ${label}: moved existing symlink to ${backup_path}"
  elif [[ -e "${target_path}" ]]; then
    local backup_path="${target_path}.bak.${TIMESTAMP}"
    mv "${target_path}" "${backup_path}"
    echo "[backup] ${label}: moved existing file to ${backup_path}"
  fi

  ln -s "${SOURCE_FILE}" "${target_path}"
  echo "[link] ${label}: ${target_path} -> ${SOURCE_FILE}"
}

echo "Resolved targets:"
echo "  codex       -> ${CODEX_CONFIG_DIR}/AGENTS.md"
echo "  claude-code -> ${CLAUDE_CONFIG_DIR}/CLAUDE.md"
echo "  cursor      -> ${CURSOR_CONFIG_DIR}/global.mdc"
echo "  trae        -> ${TRAE_CONFIG_DIR}/user_rules.md"
echo

link_target "codex" "${CODEX_CONFIG_DIR}/AGENTS.md"
link_target "claude-code" "${CLAUDE_CONFIG_DIR}/CLAUDE.md"
link_target "cursor" "${CURSOR_CONFIG_DIR}/global.mdc"
link_target "trae" "${TRAE_CONFIG_DIR}/user_rules.md"

cat <<EOF

Done.

Linked source:
  ${SOURCE_FILE}

Targets:
  codex       -> ${CODEX_CONFIG_DIR}/AGENTS.md
  claude-code -> ${CLAUDE_CONFIG_DIR}/CLAUDE.md
  cursor      -> ${CURSOR_CONFIG_DIR}/global.mdc
  trae        -> ${TRAE_CONFIG_DIR}/user_rules.md
EOF
