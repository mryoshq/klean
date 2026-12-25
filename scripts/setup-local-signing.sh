#!/usr/bin/env bash
set -euo pipefail

# Creates a free, persistent 10-year self-signed Code Signing certificate in the
# current user's macOS Login Keychain so local Klean rebuilds/upgrades keep the
# same Designated Requirement and never lose Accessibility or Screen Recording grants.

CERT_NAME="${1:-Klean Local Signing}"
KEYCHAIN="$HOME/Library/Keychains/login.keychain-db"

if security find-identity -v -p codesigning "$KEYCHAIN" 2>/dev/null | grep -Fq "\"${CERT_NAME}\""; then
  echo "Persistent code signing identity already exists and is trusted: ${CERT_NAME}"
  exit 0
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

CONF="$TMP_DIR/codesign.cnf"
KEY="$TMP_DIR/key.pem"
CERT="$TMP_DIR/cert.pem"
P12="$TMP_DIR/cert.p12"
PASS="$(openssl rand -hex 16)"

cat > "$CONF" << EOF
[ req ]
default_bits       = 2048
distinguished_name = req_distinguished_name
x509_extensions    = v3_codesign
prompt             = no

[ req_distinguished_name ]
CN = ${CERT_NAME}

[ v3_codesign ]
basicConstraints = critical, CA:FALSE
keyUsage         = critical, digitalSignature
extendedKeyUsage = critical, codeSigning
EOF

echo "Generating 10-year self-signed Code Signing certificate: ${CERT_NAME}..."
openssl req -x509 -newkey rsa:2048 -nodes \
  -keyout "$KEY" \
  -out "$CERT" \
  -days 3650 \
  -config "$CONF" 2>/dev/null

openssl pkcs12 -export \
  -inkey "$KEY" \
  -in "$CERT" \
  -out "$P12" \
  -passout "pass:${PASS}" \
  -legacy 2>/dev/null || openssl pkcs12 -export \
  -inkey "$KEY" \
  -in "$CERT" \
  -out "$P12" \
  -passout "pass:${PASS}"

echo "Importing identity into Login Keychain..."
security import "$P12" \
  -k "$KEYCHAIN" \
  -P "$PASS" \
  -T /usr/bin/codesign \
  -T /usr/bin/security >/dev/null

echo "Trusting certificate for Code Signing (macOS may prompt for your login password / Touch ID once)..."
security add-trusted-cert -p codeSign -k "$KEYCHAIN" "$CERT"

echo ""
security find-identity -v -p codesigning "$KEYCHAIN" | grep -F "\"${CERT_NAME}\"" || true
echo ""
echo "Done. Future local builds via ./scripts/build-app.sh will automatically sign with \"${CERT_NAME}\""
echo "so macOS Accessibility and Screen Recording permissions persist across upgrades."
