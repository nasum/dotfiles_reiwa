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
if [[ ! -d ~/.zplug ]]; then
  git clone https://github.com/zplug/zplug ~/.zplug
fi

if [[ ! -d ~/.tfenv ]]; then
  git clone https://github.com/tfutils/tfenv.git ~/.tfenv
fi

if [[ ! -d ~/.cargo ]]; then
  curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs | sh -s -- -y --no-modify-path
fi

if [[ ! -d ~/.deno ]]; then
  curl -fsSL https://deno.land/install.sh | sh -s -- -y --no-modify-path
fi

echo 'done'
