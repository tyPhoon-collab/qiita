# nekonata-qiita

Qiita CLI で Qiita 記事を管理するためのリポジトリ。

## 構成

```text
.
├── .agents/
│   └── skills/
│       └── tech-blog-writer/
│           └── SKILL.md
├── .github/
│   └── workflows/
│       └── publish.yml
├── .gitignore
├── AGENTS.md
├── README.md
├── justfile
├── mise.toml
├── public/
│   ├── .remote/
│   └── *.md
├── qiita.config.json
└── templates/
    └── nekonata-qiita-template.md
```

- `public/` は Qiita CLI の記事正本
- `public/.remote/` は Qiita CLI の内部比較用データ
- `templates/nekonata-qiita-template.md` は記事テンプレート

## 初回セットアップ

1. `mise install`
2. `qiita init`
3. `qiita login`
4. `qiita pull`

## よく使うコマンド

```bash
just new 2026-06-06-my-new-article
just top-tags Qiita
just top-tags-pick
just tag-info GitHubActions
just preview
just publish
```

- `qiita publish --all` は差分がある記事だけを更新する
- `qiita publish <basename>` は指定した記事を差分の有無に関係なく更新する
- `.github/workflows/publish.yml` の GitHub Actions も内部では `qiita publish --all` を使う

## 新規記事フロー

1. `just new YYYY-MM-DD-topic` で記事を作る
2. [`templates/nekonata-qiita-template.md`](templates/nekonata-qiita-template.md) を見ながら本文を書く
3. `just top-tags <keyword>` または `just top-tags-pick` で人気タグを確認する
4. 必要なら `just tag-info <tag>` でタグの存在と件数を確認する
5. frontmatter の `title`, `tags`, `organization_url_name` を整える
6. `just preview`
7. `just publish`

例:

```bash
just new 2026-06-06-my-new-article
just top-tags Qiita
just tag-info GitHubActions
```

## 運用メモ

- 記事ファイルは `public/` 配下で管理する
- 記事ファイル名は `YYYY-MM-DD-topic.md` 形式で統一する
- ファイル名は変更してよいが、frontmatter の `id` は変更しない
- 新規記事は最初から `YYYY-MM-DD-topic` 形式の basename で `qiita new` する
- 同じ `id` を持つ記事ファイルを複数作らない
- basename 指定で publish した場合は、差分がなくても `Updated` になることがある
- タグ候補は `just top-tags <keyword>` か `just top-tags-pick` で探し、詳細確認は `just tag-info <tag>` を使う
- Organization 投稿する記事は `organization_url_name: nekonata` を設定する
- `public/.remote/` は Qiita CLI の内部比較用データなので Git 管理しない
- テンプレートは [`templates/nekonata-qiita-template.md`](templates/nekonata-qiita-template.md) を使う
