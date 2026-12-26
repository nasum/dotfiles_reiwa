# dotfiles_reiwa

## setup

`~` にシンボリックリンクを張り、zplug / tfenv / rustup / deno がなければインストールする。
既存のファイルは `~/.dotfiles_backup/` に退避される。

```bash
$ ./setup.sh
```

## Dockerで試す

```bash
$ ./start.sh
```

## 変更する

`~` のファイルはこのリポジトリへのリンクなので、ブランチを切り替えると `~` の設定も変わる。
編集は別の作業フォルダで行う。

```bash
$ git worktree add -b my-change ../dotfiles-work origin/master
$ cd ../dotfiles-work
$ ./check.sh   # shellcheck, gitleaks, tmux, zshが必要
```

PRをマージしたら、元のフォルダで `git pull` すると `~` に反映される。

## 秘密情報を入れない

- トークンやマシン固有の設定は `~/.zshrc.local` と `~/.gitconfig.local` に書く
- 新しいファイルは `.gitignore` の許可リストに追加しない限り管理されない
- `setup.sh` を実行すると、commit前とpush前にgitleaksの検査が走る
