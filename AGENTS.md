# AGENTS.md

joker1007 の個人用 Gentoo overlay (`::joker1007`, `masters = gentoo`, `thin-manifests = true`)。

## 検証とコミットには pkgdev / pkgcheck を使う

ebuild や metadata.xml を追加・変更したら、手作業の `git commit` ではなく
pkgdev と pkgcheck で Manifest の更新・QA チェック・コミットを行う。

### Manifest の更新

```sh
pkgdev manifest <category>/<pkg>
```

(`ebuild <file>.ebuild manifest` でもよい。thin-manifests なので Manifest には DIST 行だけが入る)

### 正当性のチェック

```sh
pkgcheck scan <category>/<pkg>
```

- 新規追加・変更したパッケージについて、指摘がなくなるまで修正する
  (metadata.xml の XSD 違反、DESCRIPTION の長さ、依存が解決できない、など)
- 既存パッケージの指摘は、その変更の範囲外なら別コミットで扱う
- `pkgcheck` が PATH に無い場合は `uvx pkgcheck scan ...` で実行する

### コミット

```sh
git add <category>/<pkg>
pkgdev commit
```

- `pkgdev commit` は staged な変更に対して pkgcheck を実行し (`--scan` はデフォルトで有効)、
  Manifest の更新とコミットメッセージの summary 生成を行う。QA エラーがあればコミットせずに修正する
- メッセージを明示する場合は `pkgdev commit -m "<summary>"`。summary は既存の履歴に合わせる:
  - 新規パッケージ: `<category>/<pkg>: new package, add <ver>`
  - バージョン追加・削除: `<category>/<pkg>: add <ver>, drop <old>`
  - 複数パッケージにまたがる変更: `*/*: <内容>`
- 実行前に `pkgdev commit -n` (dry-run) で内容を確認できる

### ビルド確認

- `ebuild <file>.ebuild clean install` まで確認し、`merge` / `emerge` による実インストールはしない
- 一般ユーザー (userpriv) で `ebuild ... install` を実行すると `dobin` などの chown が失敗するので、
  `PORTAGE_INST_UID=$(id -u) PORTAGE_INST_GID=$(id -g)` を付けて実行する
