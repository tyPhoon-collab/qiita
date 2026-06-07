# AGENTS.md

- このリポジトリは Qiita 記事の保管庫。詳細な運用は `README.md` を参照する
- 記事は `public/` 配下で管理する
- 既存記事の frontmatter `id` は変更しない
- `public/.remote/` は Qiita CLI の内部比較用データなので手で触らない
- 新規記事や更新は `justfile` のコマンドを優先して使う
- `just publish` は `qiita publish --all`。GitHub Actions も内部では `qiita publish --all` を使う
- `qiita publish <basename>` は差分がなくても更新されることがある
- Qiita CLI や Qiita の仕様は推測で書かず、必要なら確認してから反映する
- 記事編集では差分を最小限にし、無関係な記事までまとめて触らない
