#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT_DIR="${1:-$ROOT/.signing}"
IDENTITY="TinyTwo Local Code Signing"
P12="$OUT_DIR/tinytwo.p12"
PASSWORD_FILE="$OUT_DIR/tinytwo.p12.password"
BASE64_FILE="$OUT_DIR/tinytwo.p12.base64"

if [[ -e "$P12" || -e "$PASSWORD_FILE" || -e "$BASE64_FILE" ]]; then
  echo "Signing files already exist in $OUT_DIR" >&2
  echo "Move them aside before creating a new certificate." >&2
  exit 1
fi

mkdir -p "$OUT_DIR"
chmod 700 "$OUT_DIR"

WORKDIR="$(mktemp -d)"
cleanup() {
  rm -rf "$WORKDIR"
}
trap cleanup EXIT

KEY="$WORKDIR/key.pem"
CERT="$WORKDIR/cert.pem"
PASSWORD="$(openssl rand -hex 24)"

openssl req -x509 -newkey rsa:2048 -sha256 -days 3650 -nodes \
  -keyout "$KEY" \
  -out "$CERT" \
  -subj "/CN=$IDENTITY" \
  -addext "basicConstraints=critical,CA:FALSE" \
  -addext "keyUsage=critical,digitalSignature" \
  -addext "extendedKeyUsage=codeSigning"

openssl pkcs12 -export -legacy \
  -inkey "$KEY" \
  -in "$CERT" \
  -out "$P12" \
  -passout "pass:$PASSWORD" \
  -name "$IDENTITY"

printf '%s\n' "$PASSWORD" > "$PASSWORD_FILE"
base64 < "$P12" | tr -d '\n' > "$BASE64_FILE"
printf '\n' >> "$BASE64_FILE"
chmod 600 "$P12" "$PASSWORD_FILE" "$BASE64_FILE"

echo "Certificate: $P12"
echo "Password:    $PASSWORD_FILE"
echo "Base64:      $BASE64_FILE"
echo "Identity:    $IDENTITY"
echo "Do not commit these files."
