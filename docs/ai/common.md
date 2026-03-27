# AI共通運用ガイド

## 目的

複数AI（Claude Code / Codex / GPT）でのファイル重複管理をなくし、
運用ルールを一箇所で保守する。

## ルール

- 仕様の正本（Single Source of Truth）は `specs/spec.md`
- AI運用ルールの正本はこの `docs/ai/common.md`
- 入口ファイル（`AGENTS.md` / `CLAUDE.md` / `GPT.md`）には共通事項を書かない
- ツール固有の差分のみ `docs/ai/*.md` に書く

## 変更管理

- 運用ルール変更時は、まずこのファイルを更新する
- 差分ファイルは「そのAIでしか必要ない内容」だけに限定する
- 同じ文章を複数ファイルにコピペしない

## 作業開始チェック

1. `specs/spec.md` を読む
2. `docs/ai/common.md` を読む
3. 使用AIの差分ファイル（`docs/ai/codex.md` など）を読む

## メモ

必要があればこのファイル末尾に更新履歴を追加する。
