# with_tall_in_school

## AIファイル運用

このプロジェクトは `Claude Code` / `Codex` / `GPT` を併用します。
二重管理を避けるため、AI向けルールを次の構成に整理しています。

- AI参照索引: `docs/ai/reference-map.md`
- 共通ルール: `docs/ai/common.md`
- Codex入口: `AGENTS.md` + `docs/ai/codex.md`
- Claude入口: `CLAUDE.md` + `docs/ai/claude.md`
- GPT入口: `GPT.md` + `docs/ai/gpt.md`
- 仕様正本: `specs/spec.md`

## 更新手順

1. 仕様を追加・更新したら `specs/` に配置する
2. 参照対象を `docs/ai/reference-map.md` に追記する
3. 共通事項は `docs/ai/common.md` を編集する
4. ツール固有事項だけ各 `docs/ai/*.md` に追記する
5. `AGENTS.md` / `CLAUDE.md` / `GPT.md` は基本編集しない（入口として維持）
