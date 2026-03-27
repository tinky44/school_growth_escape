# with_tall_in_school

## AIファイル運用

このプロジェクトは `Claude Code` / `Codex` / `GPT` を併用します。
二重管理を避けるため、AI向けルールを次の構成に整理しています。

- 共通ルール: `docs/ai/common.md`
- Codex入口: `AGENTS.md` + `docs/ai/codex.md`
- Claude入口: `CLAUDE.md` + `docs/ai/claude.md`
- GPT入口: `GPT.md` + `docs/ai/gpt.md`

## 更新手順

1. 共通事項は `docs/ai/common.md` を編集する
2. ツール固有事項だけ各 `docs/ai/*.md` に追記する
3. `AGENTS.md` / `CLAUDE.md` / `GPT.md` は基本編集しない（入口として維持）
