#!/bin/bash
# dotfiles を ~ にシンボリックリンクする。
# 既存のファイルは ~/.dotfiles_backup/<日時>/ に退避する。
set -euo pipefail

links_only=false
case "${1:-}" in
  '') ;;
  --links-only) links_only=true ;;
  *)
    echo "usage: $0 [--links-only]" >&2
    exit 1
    ;;
esac

src_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
backup_dir="$HOME/.dotfiles_backup/$(date +%Y%m%d-%H%M%S)"

echo 'setup dotfiles'
files=(.zshrc ".zshrc_$(uname)" .zprofile .gitconfig .tmux.conf)
if [[ "$(uname)" == Darwin ]]; then
  files+=(.tmux.conf.osx)
fi

for name in "${files[@]}"; do
  src="$src_dir/$name"
  dest="$HOME/$name"

  # すでにリンク済み(またはリポジトリ自体が ~)なら何もしない
  if [[ "$src" -ef "$dest" ]]; then
    echo "skip:   $dest"
    continue
  fi

  if [[ -e "$dest" || -L "$dest" ]]; then
    mkdir -p "$backup_dir"
    mv "$dest" "$backup_dir/"
    echo "backup: $dest -> $backup_dir/$name"
  fi

  ln -s "$src" "$dest"
  echo "link:   $dest -> $src"
done

# commit前とpush前に秘密情報を検査する
if [[ -e "$src_dir/.git" ]]; then
  git -C "$src_dir" config core.hooksPath .githooks
fi

if "$links_only"; then
  echo 'done'
  exit 0
fi

# 未インストールのツールを入れる
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

sha256() {
  if command -v sha256sum >/dev/null; then
    sha256sum "$1"
  else
    shasum -a 256 "$1"
  fi | cut -d' ' -f1
}

# インストーラーを保存し、SHA-256が一致したときだけ実行する
# usage: run_installer <url> <sha256> [args...]
run_installer() {
  local url="$1" expected="$2" file="$work_dir/installer.sh" actual
  shift 2
  curl --proto '=https' --tlsv1.2 -fsSL -o "$file" "$url"
  actual="$(sha256 "$file")"
  if [[ "$actual" != "$expected" ]]; then
    echo "SHA-256が一致しないため中止します: $url" >&2
    echo "  expected: $expected" >&2
    echo "  actual:   $actual" >&2
    return 1
  fi
  sh "$file" "$@"
}

if [[ ! -d ~/.zplug ]]; then
  # 版は.zshrcの指定に合わせる
  zplug_commit="$(sed -nE 's|^ *zplug "zplug/zplug", at:([0-9a-f]{40}).*|\1|p' "$src_dir/.zshrc")"
  git clone https://github.com/zplug/zplug "$work_dir/zplug"
  git -C "$work_dir/zplug" checkout --quiet "$zplug_commit"
  mv "$work_dir/zplug" ~/.zplug
fi

if [[ ! -d ~/.cargo ]]; then
  # rustup 1.29.4
  RUSTUP_VERSION=1.29.4 run_installer \
    https://raw.githubusercontent.com/rust-lang/rustup/373310ae71a2ec150a7f14f039c244fbfec90cb3/rustup-init.sh \
    ebecdaf415e016c8f33721c5f8fddcd6bfb50e35a571113ff581baa9de4283a1 \
    -y --no-modify-path
fi

if [[ ! -d ~/.deno ]]; then
  run_installer \
    https://raw.githubusercontent.com/denoland/deno_install/41d4676f8677ec16449b9e2303e7bd52ed81f03b/install.sh \
    9c1a4a0ab8ec6c7e81ec7e4d82465693dc197e65632fec646d703a096b981778 \
    -y --no-modify-path v2.9.10
fi

echo 'done'
