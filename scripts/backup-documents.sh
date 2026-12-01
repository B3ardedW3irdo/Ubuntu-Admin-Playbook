#!/usr/bin/env bash
# Create a timestamped, gzip-compressed archive of a documents folder
# and write a SHA-256 checksum next to it.
#
# Defaults:
#   SOURCE_DIR=$HOME/Documents
#   BACKUP_DIR=$HOME/backups
#
# Optional arguments:
#   backup-documents.sh [source_dir] [backup_dir]

set -euo pipefail

SOURCE_DIR="${1:-${SOURCE_DIR:-$HOME/Documents}}"
BACKUP_DIR="${2:-${BACKUP_DIR:-$HOME/backups}}"

# Drop a trailing slash so basename works as expected.
SOURCE_DIR="${SOURCE_DIR%/}"
BACKUP_DIR="${BACKUP_DIR%/}"

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "error: source directory does not exist: $SOURCE_DIR" >&2
  exit 1
fi

mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR" 2>/dev/null || true

# Keep the backup store outside the folder being archived.
source_abs="$(cd "$SOURCE_DIR" && pwd)"
backup_abs="$(cd "$BACKUP_DIR" && pwd)"
if [[ "$backup_abs" == "$source_abs" || "$backup_abs" == "$source_abs"/* ]]; then
  echo "error: backup directory must not be inside the source directory" >&2
  exit 1
fi

timestamp="$(date +%F-%H%M%S)"
source_name="$(basename "$SOURCE_DIR")"
# Use a stable prefix for the default Documents folder so the verifier can
# find the newest archive easily.
if [[ "$source_name" == "Documents" ]]; then
  archive_name="documents-${timestamp}.tar.gz"
else
  archive_name="${source_name}-${timestamp}.tar.gz"
fi

archive_path="${BACKUP_DIR}/${archive_name}"
checksum_path="${archive_path}.sha256"

parent_dir="$(cd "$(dirname "$SOURCE_DIR")" && pwd)"

tar -czf "$archive_path" -C "$parent_dir" "$source_name"

# Write the checksum with a bare filename so it still verifies after the
# archive is copied into another directory alongside this .sha256 file.
(
  cd "$BACKUP_DIR"
  sha256sum "$archive_name" > "${archive_name}.sha256"
)

chmod 600 "$archive_path" "$checksum_path" 2>/dev/null || true

echo "Created:  $archive_path"
echo "Checksum: $checksum_path"
(
  cd "$BACKUP_DIR"
  sha256sum -c "${archive_name}.sha256" --quiet
)
echo "SHA-256:  OK"
