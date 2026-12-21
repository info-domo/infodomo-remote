#!/usr/bin/env bash
# Applies the info-domo branding and fixed server settings before a build.
set -euo pipefail
cd "$(dirname "$0")/.."

APP_NAME="info-domo"
SERVER="5.250.186.65"
KEY="z9vTyNsKJag35VQBp5769my+qOuMs2TLtrJzhOoulkk="

cfg=libs/hbb_common/src/config.rs
sed -i -E "s|^(pub const RENDEZVOUS_SERVERS: &\[&str\] = )&\[[^]]*\];|\1\&[\"${SERVER}\"];|" "$cfg"
sed -i -E "s|^(pub const RS_PUB_KEY: &str = )\"[^\"]*\";|\1\"${KEY}\";|" "$cfg"
sed -i -E "s|(pub static ref APP_NAME: RwLock<String> = RwLock::new\()\"RustDesk\"|\1\"${APP_NAME}\"|" "$cfg"

grep -q "RENDEZVOUS_SERVERS: &\[&str\] = &\[\"${SERVER}\"\];" "$cfg"
grep -qF "RS_PUB_KEY: &str = \"${KEY}\";" "$cfg"
grep -qF "RwLock::new(\"${APP_NAME}\".to_owned())" "$cfg"

# Servidor de cuentas (libreta de direcciones compartida): rustdesk-api en el VPS
API_URL="https://soporte.infodomo.org"
sed -i -E "s|^(    )\"https://admin\.rustdesk\.com\"\.to_owned\(\)$|\1\"${API_URL}\".to_owned()|" src/common.rs
grep -qF "\"${API_URL}\".to_owned()" src/common.rs

# hbbs de código abierto no inicia el intercambio de claves por TCP: con sesión iniciada
# el cliente esperaba 18 s y fallaba con "deadline has elapsed". Esperar 3 s y seguir.
sed -i 's|    match timeout(READ_TIMEOUT, conn.next()).await? {|    match timeout(3_000, conn.next()).await.ok().flatten() {|' src/common.rs
grep -qF 'match timeout(3_000, conn.next()).await.ok().flatten() {' src/common.rs

b=infodomo
cp "$b/icon.png" res/icon.png
cp "$b/32x32.png" res/32x32.png
cp "$b/64x64.png" res/64x64.png
cp "$b/128x128.png" res/128x128.png
cp "$b/128x128@2x.png" res/128x128@2x.png
cp "$b/icon.ico" res/icon.ico
cp "$b/tray-icon.ico" res/tray-icon.ico
cp "$b/icon.ico" flutter/windows/runner/resources/app_icon.ico
cp "$b/icon.png" flutter/assets/icon.png
cp "$b/logo.png" flutter/assets/logo.png

echo "info-domo branding applied"
