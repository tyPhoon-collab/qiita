# nekonata-qiita

Qiita CLI で Qiita 記事を管理するためのリポジトリ。

## 構成

```text
public/
templates/
README.md
Justfile
mise.toml
.gitignore
```

`public/` は Qiita CLI の記事正本です。`qiita pull` 後の Markdown はここに入ります。

## 初回セットアップ

1. `mise install`
2. `qiita init`
3. `qiita login`
4. `qiita pull`

## よく使うコマンド

```bash
qiita preview
qiita publish --all
```

## 運用メモ

- 記事ファイルは `public/` 配下で管理する
- Organization 投稿する記事は `organization_url_name: nekonata` を設定する
- `public/.remote/` は Qiita CLI の内部比較用データなので Git 管理しない
- テンプレートは [`templates/Qiita-記事テンプレート.md`](templates/Qiita-記事テンプレート.md) を使う
