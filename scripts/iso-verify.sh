#!/bin/sh
# ISO signature verifier. Confirms that a downloaded OS-anything ISO
# matches a known SHA-256 checksum and (if GPG is available) verifies
# the project's signature over that checksum file.
#
# Usage:
#   sh scripts/iso-verify.sh os-anything.iso os-anything.iso.sha256 [os-anything.iso.sha256.asc]
set -eu

ISO=${1:-}
SHA=${2:-}
ASC=${3:-}

if [ -z "$ISO" ] || [ -z "$SHA" ]; then
    cat <<USAGE
Usage: sh scripts/iso-verify.sh ISO SHA256 [ASC]

  ISO   — the .iso file you downloaded.
  SHA   — the .sha256 checksum file published with the ISO.
  ASC   — (optional) the GPG signature over the .sha256 file.

Example:
  sh scripts/iso-verify.sh \
      os-anything-0.2.0.iso \
      os-anything-0.2.0.iso.sha256 \
      os-anything-0.2.0.iso.sha256.asc
USAGE
    exit 2
fi

if [ ! -f "$ISO" ]; then echo "ISO file not found: $ISO" >&2; exit 1; fi
if [ ! -f "$SHA" ]; then echo "Checksum file not found: $SHA" >&2; exit 1; fi

echo "== Step 1: SHA-256 checksum verification =="
if ! command -v sha256sum >/dev/null 2>&1; then
    echo "sha256sum is required (usually in coreutils)." >&2
    exit 1
fi

expected=$(awk '{print $1}' "$SHA" | head -n 1)
actual=$(sha256sum "$ISO" | awk '{print $1}')

echo "Expected: $expected"
echo "Actual:   $actual"
if [ "$expected" != "$actual" ]; then
    echo "FAIL: checksums do not match. Do not use this ISO." >&2
    exit 1
fi
echo "OK: SHA-256 matches."

if [ -z "$ASC" ]; then
    echo
echo "(No signature file supplied; skipping GPG verification.)"
    echo "To verify the project signature, supply the .asc file as the 3rd argument."
    exit 0
fi

echo
echo "== Step 2: GPG signature verification =="
if ! command -v gpg >/dev/null 2>&1; then
    echo "gpg is required (usually in gnupg)." >&2
    exit 1
fi

# Import the project's public key if available.
if [ -f /usr/share/os-anything/keys/release-key.asc ]; then
    gpg --import /usr/share/os-anything/keys/release-key.asc 2>/dev/null || true
fi

if gpg --verify "$ASC" "$SHA" 2>/dev/null; then
    echo "OK: signature is valid."
    exit 0
else
    echo "WARNING: signature could not be verified." >&2
    echo "Either the signature file is corrupted, the ISO was tampered with," >&2
    echo "or the project's public key has not been imported." >&2
    exit 1
fi
