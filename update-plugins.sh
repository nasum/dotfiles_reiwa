#!/bin/bash
# zshプラグインの更新候補を差分で確認し、取り込むものだけ.zshrcのコミットIDを書き換える。
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

cooldown_days="${COOLDOWN_DAYS:-14}"
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

# 標準入力は確認の回答に使うので、一覧はfd 3から読む
while read -r repo current <&3; do
  clone="$work_dir/${repo//\//_}"
  git clone --quiet "https://github.com/$repo" "$clone"
  latest="$(git -C "$clone" rev-list -1 --before="$cooldown_days days ago" HEAD)"

  if [[ -z "$latest" || "$latest" == "$current" ]] ||
    git -C "$clone" merge-base --is-ancestor "$latest" "$current"; then
    echo "最新: $repo"
    continue
  fi

  echo
  echo "== $repo ${current:0:7} -> ${latest:0:7}"
  git -C "$clone" --no-pager log --oneline "$current..$latest"
  git -C "$clone" --no-pager diff --stat "$current" "$latest"

  answer=
  read -r -p '差分を表示しますか? [y/N]: ' answer || true
  if [[ "$answer" == [yY] ]]; then
    git -C "$clone" diff "$current" "$latest"
  fi

  answer=
  read -r -p "$repo を更新しますか? [y/N]: " answer || true
  if [[ "$answer" == [yY] ]]; then
    sed "s/$current/$latest/" .zshrc >"$work_dir/zshrc"
    cat "$work_dir/zshrc" >.zshrc
    echo "更新: $repo"
  fi
done 3< <(sed -nE 's|^ *zplug "([^"]+)", at:([0-9a-f]{40}).*|\1 \2|p' .zshrc)

echo
git --no-pager diff --stat -- .zshrc
