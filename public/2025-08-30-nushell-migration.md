---
title: "Nushellにすんなり移行する\U0001F431"
tags:
  - シェル
  - クロスプラットフォーム
  - nushell
  - mise
private: false
updated_at: '2025-08-30T11:59:10+09:00'
id: 403df371b719ec7c78e5
organization_url_name: nekonata
slide: false
ignorePublish: false
---
## 要約
- **Nushell**はモダンで優れたクロスプラットフォームシェルですが、既存のシェルとは異なる仕様のため、移行の壁が高い
- まずは`.zlogin`を使って、既存のzsh環境を保ちながらNushellの恩恵を享受するとよい
- `carapace-bin`や`nu_scripts`、`mise`で補完とエイリアス、シェル系ツールの問題も軽減可能

## はじめに

WindowsとMacを使っていると、PowerShellとzshの使い分けが必要になります。それぞれコマンドやオプションを覚えるのは結構認知負荷が高く、辛いものです。

Nushellは、そんな悩みを解決する可能性を秘めた新しい**クロスプラットフォームシェル**です。しかし、既存のシェルとは根本的に異なり、Nu言語で動く設計のため、既存のシェルスクリプトが使えません。また、環境変数の設定方法も変更が必要です。

この記事では、**既存のzsh環境を活かす方法**や**シェルスクリプトが使えない問題への対処法**など、実際に私が行った移行戦略を紹介します。

:::note info
筆者は普段Macを使用しているため、主にMac向けの内容となります。
:::

:::note warn
この記事では、Nushell自体の導入については触れません。ただし、`brew`や`winget`で簡単にインストールできます。
:::

https://www.nushell.sh/

### 対象読者
- PowerShellとzshの使い分けに疲れている人
- Nushellに興味があるが移行に不安を感じている人
- クロスプラットフォームのシェルを探している人

## Nushellの魅力

### クロスプラットフォーム対応
PowerShellとzshのコンテキストスイッチから解放されます。Windows、macOS、Linuxで同じコマンドが使えるのは大きなメリットです。

### 構造化データの扱いが得意
```bash
# 従来のシェル（複雑で知識が必要）
curl -s https://api.github.com/users/octocat | jq '.public_repos'

# Nushell（直感的なコマンドで、リスト、JSON、CSVの扱いが得意）
http get https://api.github.com/users/octocat | get public_repos
```

### 型安全なパイプライン
```bash
# ファイルサイズでソートして、大きなファイルのみ表示
ls | where size > 1mb | sort-by modified | reverse
```

### 見やすい出力

構造的なデータやエラーが見やすく表示されます。個人的にはコマンドの履歴検索（`Ctrl+r`）も見やすいと感じました。画像は公式サイトをご覧ください。

https://www.nushell.sh/

### 高いパフォーマンス
Rustで書かれており、高速に動作します。

## 移行時の課題

しかし、Nushellには以下のような移行の壁があります。

### 既存スクリプトとの非互換性
`.sh`ファイルが直接実行できません。公式ドキュメントでも以下のように明記されています。

https://www.nushell.sh/book/thinking_in_nu.html#nushell-isn-t-bash

> Nushell isn't Bash
> It can sometimes look like Bash

nvmやVSCodeの一部機能など、**シェルスクリプトで動作するツールが使えなくなります。**

### 環境変数の扱いの違い

環境変数の移行が必要です。数が多いと大変ですが、後述する回避策があります。

```bash
# zsh
export PATH="/usr/local/bin:$PATH"

# Nushell
$env.PATH = ($env.PATH | prepend "/usr/local/bin")
```

### 補完機能の弱さ
従来のbash-completionやzsh-completionsがそのまま使えません。

## 解決策：段階的移行戦略

### .zloginを使った安全な移行

**キーアイデア：** `.zlogin`にNushell起動コードを記述することで、ログインシェル時のみNushellを使用し、それ以外はzshを維持します。

```bash
# ~/.zlogin に追加
exec nu
```

`exec`は現在のシェルプロセスを新しいプロセスに置き換える組み込みコマンドです。

:::note info
.zloginはログインシェルの一番最後に実行される設定ファイルです。これにより：
- 既存のzshの設定（.zshrc等）がすべて読み込まれた後にNushellが起動（zshで設定した環境変数がそのまま使える）
- システムが使用する非ログインシェルでは引き続きzshが使用される
- 問題があればすぐに元に戻せる
:::

:::note warn
VSCodeでは問題が発生する場合があります。ptyhost（統合シェル）などに影響する可能性があるようです。

筆者の環境では以下のようなエラーが発生しました：

> シェル環境を解決できません: 生成されたシェルでの予期しない終了コード (コード 1、シグナル null)

![image.png](https://qiita-image-store.s3.ap-northeast-1.amazonaws.com/0/2086747/4a961b4d-58eb-4489-b71b-c57fb6cff56d.png)

以下で回避できます。VSCodeが起動したシェルは`VSCODE_PID`が設定されているため、これらで判別します。

VSCodeでは、Nushellの起動を手動で行う方がよいでしょう。

```zsh
if [[ -z "$VSCODE_PID" ]]; then
  exec nu
fi
```
:::

### 互換性のないツールへの対処

一部のシェルベースのツールは、この機会に**モダンなツール**に乗り換えることをおすすめします。

例えば、Node.jsのバージョン管理ツールである**nvmはシェルスクリプトで動作するため、Nushellでは使用できません。** 互換スクリプトを使用する方法もありますが、個人的には**mise**をおすすめします。

miseは、プロジェクトごとに必要なツールのバージョンを単一の設定ファイルで管理・自動切り替えできるコマンドラインツールです。

https://mise.jdx.dev/

miseはNushellにも対応しています。miseを利用することで、大抵のツールのバージョン管理をNushellでも利用できるようになります。

:::note info
これで〜vmや〜env系のツールを別途インストールする必要がなくなり、遅いシェルスクリプトにも依存しなくて済みます。
:::

### 補完機能の強化

Nushellはデフォルトでは補完機能が弱いですが、ツールを使って改善できます。

**carapace-bin**を使うことで、豊富な補完機能を追加できます。

```bash
# インストール
brew install carapace-bin

# 以下、セットアップを抜粋。詳細は元記事を参照してください
# ~/.config/nushell/env.nu
$env.CARAPACE_BRIDGES = 'zsh,fish,bash,inshellisense' # optional
mkdir ~/.cache/carapace
carapace _carapace nushell | save --force ~/.cache/carapace/init.nu

# ~/.config/nushell/config.nu
source ~/.cache/carapace/init.nu
```

参考：
- https://carapace-sh.github.io/carapace-bin/carapace-bin.html
- https://carapace-sh.github.io/carapace-bin/setup.html#nushell

### 便利なエイリアス

nu_scriptsリポジトリから有用なエイリアスを取得できます：

https://github.com/nushell/nu_scripts/tree/main/aliases

特にGitのエイリアスは有用で、Oh My Zshのgitプラグインに近い体験を得られます。

もちろん、エイリアスは自分でカスタマイズすることも可能です。

## 他のシェルとの比較

### vs Fish
- **Fish**：すぐに使える、優秀な補完機能、既存ツールとの互換性が高い
- **Nushell**：構造化データ処理が強力、型安全、長期的な生産性向上

### vs PowerShell Core
- **PowerShell**：オブジェクト指向、.NET統合、企業環境での実績
- **Nushell**：より軽量、直感的な構文、クロスプラットフォーム対応

:::note info
現時点ではFishの方が成熟しており、日常使いの安定性は高いです。しかし、Nushellの構造化データ処理の強みと、わかりやすいコマンド体系が魅力で採用しています。
:::

## まとめ

Nushellは確かに移行のハードルが高いシェルですが、`.zlogin`を使った段階的移行戦略により、リスクを最小化しながらその恩恵を享受できます。

特に構造化データを扱う機会の多い現代の開発において、Nushellの型安全で直感的なデータ処理能力は大きな価値があります。まずはこの記事を参考に、非破壊的にNushellへ移行してみてはいかがでしょうか。

## 参考資料

- [Nushell公式ドキュメント](https://www.nushell.sh/)
- [carapace-bin](https://github.com/rsteube/carapace-bin)
- [nu_scripts](https://github.com/nushell/nu_scripts)
- [mise](https://mise.jdx.dev/)
