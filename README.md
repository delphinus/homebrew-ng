# delphinus/homebrew-ng

[Shougo/ng](https://github.com/Shougo/ng) の main を、macOS 用のパッチを当ててビルドする Homebrew tap。

> [!NOTE]
> 個人用の非公式なもので、サポートはしない。本家は Linux 専用なので、macOS での不具合を本家に報告しないこと。

```sh
brew trust delphinus/ng
brew install --HEAD delphinus/ng/ng
ln -sfn "$(brew --prefix)/opt/ng/ng.app" ~/Applications/ng.app
```

更新は `brew upgrade --fetch-HEAD delphinus/ng/ng`。

## パッチの内容

### [`patches/macos.patch`](patches/macos.patch)

- macOS で動かすための変更。[gw31415/ng](https://github.com/gw31415/ng) (MIT) を元にしている: 文字の大きさを 72 dpi で決める、スクロールの向き、Dock のアイコン、起動時に渡されたファイル、`ng.app` の `Info.plist`
- 起動用のプログラム: Finder から開いても端末と同じ環境になるよう、ログインシェル (Homebrew の fish があれば fish、無ければ zsh) を通して起動し、`LANG` を地域の設定から決める
- `g:ng_ime`: `0` にすると、どのモードでもキーを IME に渡さず、直接 Neovim に送る。Neovim の中で動く SKK などを使う人向け
- Option キーを Alt として扱う
- Cmd+V / Cmd+C でも貼り付け・コピーをする (Ctrl+Shift+V / Ctrl+Shift+C と同じ)

- Cmd+Q・Cmd+W・Cmd+M・Cmd+H など、メニューバーのショートカットを Neovim に送らない。送ると Cmd+Q が `q` として働き、終了せずにバッファを書き換えることがあった

### [`patches/alt-shift.patch`](patches/alt-shift.patch)

- Option (Alt) や Cmd と一緒に押した Shift+英字を、大文字として送る。`<M-A>` のようなマッピングが動く。macOS に限らない不具合なので、本家に取り込まれたら外す

## パッチが当たらなくなったら

本家の変更とぶつかるとビルドが失敗する。入っている版はそのまま残る。[CI](.github/workflows/build.yml) が毎日ビルドするので、落ちたら本家の main にパッチを当て直し、`git diff --full-index` で `patches/` の該当するパッチを作り直す。

## ライセンス

MIT (本家と同じ)。
