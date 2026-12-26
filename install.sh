#!/bin/sh
set -eu

REPO="sergiotapia/vrakhir"
INSTALL_DIR="${VRAKHIR_INSTALL_DIR:-$HOME/.local/bin}"

os=$(uname -s)
arch=$(uname -m)

case "$os" in
  Linux) os_slug="linux" ;;
  Darwin) os_slug="macos" ;;
  *)
    echo "vrakhir: unsupported OS '$os'" >&2
    exit 1
    ;;
esac

case "$arch" in
  x86_64|amd64) arch_slug="x86_64" ;;
  aarch64|arm64) arch_slug="arm64" ;;
  *)
    echo "vrakhir: unsupported architecture '$arch'" >&2
    exit 1
    ;;
esac

target="${os_slug}-${arch_slug}"
if [ "$target" = "macos-x86_64" ]; then
  echo "vrakhir: prebuilt macOS binaries are arm64 only; build from source with 'blood build --release'" >&2
  exit 1
fi

if [ -n "${VRAKHIR_VERSION:-}" ]; then
  tag="$VRAKHIR_VERSION"
else
  tag=$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" \
    | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
    | head -n 1)
  if [ -z "$tag" ]; then
    echo "vrakhir: failed to resolve latest release tag from GitHub" >&2
    exit 1
  fi
fi

archive="vrakhir-${tag}-${target}.tar.gz"
base_url="https://github.com/${REPO}/releases/download/${tag}"

tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/vrakhir-install.XXXXXX")
cleanup() {
  rm -rf "$tmp_dir"
}
trap cleanup EXIT INT TERM

echo "Downloading ${archive}..."
curl -fsSL "${base_url}/${archive}" -o "${tmp_dir}/${archive}"
curl -fsSL "${base_url}/SHA256SUMS.txt" -o "${tmp_dir}/SHA256SUMS.txt"

(
  cd "$tmp_dir"
  grep "  ${archive}\$" SHA256SUMS.txt > archive.sha256
  if [ ! -s archive.sha256 ]; then
    echo "vrakhir: checksum entry not found for ${archive}" >&2
    exit 1
  fi
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum -c archive.sha256
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 -c archive.sha256
  else
    echo "vrakhir: neither sha256sum nor shasum found to verify download" >&2
    exit 1
  fi
)

tar -xzf "${tmp_dir}/${archive}" -C "$tmp_dir"
mkdir -p "$INSTALL_DIR"
cp "${tmp_dir}/vrakhir" "${INSTALL_DIR}/vrakhir"
chmod +x "${INSTALL_DIR}/vrakhir"

echo "Installed to ${INSTALL_DIR}/vrakhir"
"${INSTALL_DIR}/vrakhir" --version

case ":${PATH}:" in
  *":${INSTALL_DIR}:"*) ;;
  *)
    echo "Add ${INSTALL_DIR} to your PATH:"
    echo "  export PATH=\"${INSTALL_DIR}:\$PATH\""
    ;;
esac
