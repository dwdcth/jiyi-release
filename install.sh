#!/usr/bin/env bash
# jiyi one-line portable installer for Linux x86_64 and macOS ARM64 (Apple Silicon).
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/dwdcth/jiyi-release/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/dwdcth/jiyi-release/main/install.sh | bash -s -- --dir ~/jiyi
#   curl -fsSL https://raw.githubusercontent.com/dwdcth/jiyi-release/main/install.sh | bash -s -- --version v0.7.0
#   JIYI_GH_PROXY="https://ghfast.top/" curl -fsSL https://raw.githubusercontent.com/dwdcth/jiyi-release/main/install.sh | bash
set -euo pipefail

REPO="dwdcth/jiyi-release"
FALLBACK_VERSION="v0.7.0"
VERSION="${JIYI_VERSION:-}"
INSTALL_DIR="${JIYI_INSTALL_DIR:-$HOME/.local/share/jiyi}"
BIN_LINK_DIR="${JIYI_BIN_DIR:-$HOME/.local/bin}"
GH_PROXY="${JIYI_GH_PROXY:-}"
CREATE_LINK=1

while [ $# -gt 0 ]; do
  case "$1" in
    --version) VERSION="$2"; shift 2 ;;
    --dir)     INSTALL_DIR="$2"; shift 2 ;;
    --proxy)   GH_PROXY="$2"; shift 2 ;;
    --no-link) CREATE_LINK=0; shift ;;
    -h|--help)
      echo "Usage: install.sh [--version vX.Y.Z] [--dir PATH] [--proxy URL_PREFIX] [--no-link]"
      exit 0
      ;;
    *)
      echo "Error: unknown option: $1" >&2
      exit 1
      ;;
  esac
done

OS_RAW="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH_RAW="$(uname -m)"
case "$OS_RAW" in
  linux*)  OS_NORM="linux" ;;
  darwin*) OS_NORM="macos" ;;
  *)
    echo "Error: unsupported OS: $OS_RAW (supported: Linux x86_64, macOS ARM64)" >&2
    exit 1
    ;;
esac
case "$ARCH_RAW" in
  x86_64|amd64)  ARCH_NORM="x86_64" ;;
  arm64|aarch64) ARCH_NORM="arm64" ;;
  *)
    echo "Error: unsupported architecture: $ARCH_RAW" >&2
    exit 1
    ;;
esac

TARGET="${OS_NORM}-${ARCH_NORM}"
if [ "$TARGET" != "linux-x86_64" ] && [ "$TARGET" != "macos-arm64" ]; then
  echo "Error: prebuilt release not yet available for $TARGET (available: linux-x86_64, macos-arm64, windows-x86_64)" >&2
  exit 1
fi

if [ -z "$VERSION" ]; then
  EFFECTIVE="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/${REPO}/releases/latest" 2>/dev/null || true)"
  TAG="${EFFECTIVE##*/}"
  if [[ "$TAG" =~ ^v[0-9] ]]; then
    VERSION="$TAG"
  else
    VERSION="$FALLBACK_VERSION"
  fi
fi

PKG_NAME="jiyi-${VERSION}-${TARGET}"
ARCHIVE="${PKG_NAME}.tar.gz"
SHA_FILE="${ARCHIVE}.sha256"
BASE_URL="https://github.com/${REPO}/releases/download/${VERSION}"
if [ -n "$GH_PROXY" ]; then
  PROXY_TRIM="${GH_PROXY%/}"
  ARCHIVE_URL="${PROXY_TRIM}/${BASE_URL}/${ARCHIVE}"
  SHA_URL="${PROXY_TRIM}/${BASE_URL}/${SHA_FILE}"
else
  ARCHIVE_URL="${BASE_URL}/${ARCHIVE}"
  SHA_URL="${BASE_URL}/${SHA_FILE}"
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "==> Installing jiyi ${VERSION} (${TARGET})"
echo "    Download: ${ARCHIVE_URL}"
curl -fL --progress-bar "$ARCHIVE_URL" -o "$TMP/$ARCHIVE"
curl -fsSL "$SHA_URL" -o "$TMP/$SHA_FILE"

echo "==> Verifying SHA-256 checksum..."
if command -v sha256sum >/dev/null 2>&1; then
  (cd "$TMP" && sha256sum -c "$SHA_FILE")
else
  (cd "$TMP" && shasum -a 256 -c "$SHA_FILE")
fi

echo "==> Extracting to ${INSTALL_DIR} ..."
tar -xzf "$TMP/$ARCHIVE" -C "$TMP"
mkdir -p "$INSTALL_DIR"
# Preserve any previously downloaded base models in $INSTALL_DIR/models_gguf on upgrade
rm -rf "$INSTALL_DIR/bin" "$INSTALL_DIR/lib" "$INSTALL_DIR/webui" "$INSTALL_DIR/integrations"
cp -a "$TMP/$PKG_NAME/." "$INSTALL_DIR/"
chmod +x "$INSTALL_DIR/bin/jiyi"

if [ "$OS_NORM" = "macos" ] && command -v xattr >/dev/null 2>&1; then
  xattr -dr com.apple.quarantine "$INSTALL_DIR" 2>/dev/null || true
fi

if [ "$CREATE_LINK" -eq 1 ]; then
  mkdir -p "$BIN_LINK_DIR"
  cat > "$BIN_LINK_DIR/jiyi" <<SHIM
#!/usr/bin/env bash
exec "${INSTALL_DIR}/bin/jiyi" "\$@"
SHIM
  chmod +x "$BIN_LINK_DIR/jiyi"
fi

echo ""
echo "jiyi ${VERSION} installed to: ${INSTALL_DIR}"
if [ "$CREATE_LINK" -eq 1 ]; then
  echo "Launcher created at:          ${BIN_LINK_DIR}/jiyi"
fi
echo ""
echo "Next 3 steps:"
echo "  1. Pull open-weight base models & generate 0600 config (use --mirror in CN):"
echo "     \"${INSTALL_DIR}/bin/jiyi\" models pull --preset core --mirror --write-config"
echo "  2. Start local server & open WebUI (http://127.0.0.1:8787/ui):"
echo "     \"${INSTALL_DIR}/bin/jiyi\" serve"
echo "  3. Connect Claude Code / Codex / Cursor:"
echo "     \"${INSTALL_DIR}/bin/jiyi\" setup claude-code --hooks --project"
