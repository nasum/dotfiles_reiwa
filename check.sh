#!/bin/bash
# dotfilesを検査する。~ のファイルは変更しない。CIでも同じものを実行する。
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

step() { printf '\n== %s\n' "$1"; }
fail() { echo "NG: $1" >&2; exit 1; }

for cmd in git zsh tmux shellcheck gitleaks; do
  command -v "$cmd" >/dev/null || fail "$cmd がインストールされていません"
done

step '管理対象のファイル'
unexpected="$(git ls-files --cached --ignored --exclude-standard)"
[[ -z "$unexpected" ]] || fail ".gitignoreで許可していないファイルがあります: $unexpected"

step 'シェルスクリプト'
shellcheck ./*.sh .githooks/*
for file in .zprofile .zshrc .zshrc_Darwin .zshrc_Linux; do
  zsh -n "$file"
done

step '秘密情報'
gitleaks git --redact --no-banner --log-level warn --verbose .
gitleaks git --pre-commit --redact --no-banner --log-level warn --verbose .
gitleaks git --pre-commit --staged --redact --no-banner --log-level warn --verbose .

step '仮のホームでのセットアップ'
tmp_home="$(mktemp -d)"
tmux_socket="dotfiles-check-$$"
cleanup() {
  tmux -L "$tmux_socket" kill-server 2>/dev/null || true
  rm -rf "$tmp_home"
}
trap cleanup EXIT

HOME="$tmp_home" ./setup.sh --links-only >/dev/null
second_run="$(HOME="$tmp_home" ./setup.sh --links-only)"
if grep -qE '^(link|backup):' <<<"$second_run"; then
  fail 'setup.shを再実行するとリンクが作り直されます'
fi

HOME="$tmp_home" GIT_CONFIG_NOSYSTEM=1 git config --global --list >/dev/null

echo 'export DOTFILES_LOCAL_LOADED=1' >"$tmp_home/.zshrc.local"
# shellcheck disable=SC2016 # 変数は起動したzshの中で展開する
shell_output="$(env -i HOME="$tmp_home" TERM=xterm-256color PATH="$PATH" \
  zsh -ic 'echo "local=$DOTFILES_LOCAL_LOADED"' 2>&1 </dev/null)"
grep -q 'local=1' <<<"$shell_output" || fail "zshが起動しません: $shell_output"
if grep -qE 'command not found|no such file|parse error' <<<"$shell_output"; then
  fail "zshの起動時にエラーがあります: $shell_output"
fi

env -u TMUX HOME="$tmp_home" tmux -L "$tmux_socket" -f /dev/null new-session -d
env -u TMUX HOME="$tmp_home" tmux -L "$tmux_socket" source-file "$tmp_home/.tmux.conf"

printf '\nOK\n'
