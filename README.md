# dotfiles_reiwa

## setup

`~` にシンボリックリンクを張り、zplug / rustup / deno がなければインストールする。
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

## 外部のコードを更新する

zshプラグインは `.zshrc` のコミットIDで固定しているので、`zplug update` だけでは新しくならない。

```bash
$ ./update-plugins.sh   # 差分を確認し、取り込むものだけ.zshrcのIDを書き換える
$ zplug update          # マージして~に反映した後に実行する
```

候補は14日以上前のコミットに限る（`COOLDOWN_DAYS` で変更できる）。

rustupとdenoのインストーラーは、`setup.sh` のコミットIDとSHA-256で固定している。
