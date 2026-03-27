# AI Reference Map

## 目的

AI が「どのドキュメントを、いつ、何のために読むか」を迷わないようにする索引。
仕様追加時はこのファイルを更新し、参照経路を一本化する。

## 常時参照（Must Read）

| パス | 役割 | 優先度 |
|---|---|---|
| `specs/spec.md` | ゲーム仕様の正本（Single Source of Truth） | 最優先 |
| `docs/ai/common.md` | AI運用ルールの正本 | 最優先 |

## AI別参照（必要時）

| パス | 対象AI | 役割 |
|---|---|---|
| `docs/ai/codex.md` | Codex | Codex固有差分 |
| `docs/ai/claude.md` | Claude Code | Claude固有差分 |
| `docs/ai/gpt.md` | GPT | GPT固有差分 |

## 仕様ドキュメント追加ルール

1. 新しい仕様は `specs/` 配下に配置する
2. この `docs/ai/reference-map.md` に必ず追記する
3. 古い仕様は削除せず、置き換え先を明記して残す
