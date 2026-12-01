#!/usr/bin/env bash
# Verify a backup archive against its SHA-256 checksum and list its contents.
#
# Usage:
#   verify-backup.sh                         # newest archive in $BACKUP_DIR
#   verify-backup.sh /path/to/archive.tar.gz
#   verify-backup.sh --latest
#
# Environment:
#   BACKUP_DIR   Directory to search when no path is given (default: $HOME/backups)

set -euo pipefail

BACKUP_DIR="${BACKUP_DIR:-$HOME/backups}"
BACKUP_DIR="${BACKUP_DIR%/}"

usage() {
  echo "usage: $0 [--latest | /path/to/archive.tar.gz]" >&2
  exit 2
}

find_latest() {
  local dir="$1"
  local latest=""
  local f

  shopt -s nullglob
  for f in "$dir"/documents-*.tar.gz "$dir"/*.tar.gz; do
    [[ -f "$f" ]] || continue
    if [[ -z "$latest" || "$f" -nt "$latest" ]]; then
      latest="$f"
    fi
  done
  shopt -u nullglob

  if [[ -z "$latest" ]]; then
    echo "error: no .tar.gz archives found in $dir" >&2
    return 1
  fi
  printf '%s\n' "$latest"
}

archive=""
if [[ $# -eq 0 || "${1:-}" == "--latest" ]]; then
  if [[ ! -d "$BACKUP_DIR" ]]; then
    echo "error: backup directory does not exist: $BACKUP_DIR" >&2
    exit 1
  fi
  archive="$(find_latest "$BACKUP_DIR")"
elif [[ "$1" == "-h" || "$1" == "--help" ]]; then
  usage
else
  archive="$1"
fi

if [[ ! -f "$archive" ]]; then
  echo "error: archive not found: $archive" >&2
  exit 1
fi

archive_dir="$(cd "$(dirname "$archive")" && pwd)"
archive_name="$(basename "$archive")"
checksum_path="${archive_dir}/${archive_name}.sha256"

if [[ ! -f "$checksum_path" ]]; then
  echo "error: checksum file not found: $checksum_path" >&2
  exit 1
fi

echo "Archive:  ${archive_dir}/${archive_name}"
echo "Checksum: $checksum_path"

# Check in the archive's directory so the filename inside the .sha256 file matches.
(
  cd "$archive_dir"
  sha256sum -c "$archive_name.sha256"
)

echo
echo "Contents:"
tar -tzf "${archive_dir}/${archive_name}"
