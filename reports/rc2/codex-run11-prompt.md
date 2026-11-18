# Codex Run 11 発注プロンプト（RC2 縦切り試作：青木桜 C05）

あなたは卓球部育成ADV「RC2化」Run 11（縦切り試作）の主実装担当です。司令塔（Muse）が検収し、その後にユーザーの見た目承認ゲートがあります。自己申告は正確に。コミット・push・公開は禁止（コミットは司令塔が行う）。

## 最初に読むもの

- `AGENTS.md`（共通指示。特に：確定数を崩さない、data/ を正として変換し複製先を手編集しない、STATE/TASKS/TRACEABILITY/DECISIONS を節目で更新、実装済み・検証済み・未検証・未制作を分ける）
- `README.md`、`docs/00_requirements.md`、`docs/01_execution_decisions.md`、`docs/02_technical_contract.md`、`docs/03_story_and_content_guide.md`、`docs/05_delivery_and_qa.md`
- `docs/DESIGN_V2.md` — 本ランの正本。特に **(h) Run 11詳細仕様**、(b) 恋愛青春システム、(d) スキーマ・セーブ移行、(e) UI仕様、(f) 素材リスト、(i) 公平性。(h) と本プロンプトが食い違う場合は (h) を優先し、食い違いを納品報告に書くこと。
- `docs/RC2_LEDGER.md`（段階表と承認内容 Q1〜Q5）

## フェーズAで用意済みの素材（司令塔サブエージェントが生成・QA済み）

QA記録：`reports/rc2/run11_art_qa.md`、方式比較シート：`reports/rc2/expr_method_comparison.png`。
台帳 `game/assets/ASSET_MANIFEST.json` に15件追加済み（合計54件）。パスは以下の通り。

- 表情・全身編集方式：`game/assets/portraits/expr_full/C05_{JOY,FRUSTRATED,UNCERTAIN,SHY,FOCUSED}.png`（1120×2240）
- 表情・顔パッチ方式：`game/assets/portraits/expr/C05_{同上}.png`（285×255、矩形は台帳の `patch_rect` [355,210,640,465]、feather 24px）
- 背景5場面：`game/assets/backgrounds/{BG_SHIOKAZE_GYM_EVENING,BG_SCHOOLROAD,BG_COMMUNITY_HALL,BG_HOME_LIVING,BG_CLASSROOM}.png`（1920×1280）
- 中立 `NEUTRAL` は既存 `game/assets/portraits/C05.png`。

**表情解決の既定は全身編集方式**とする（QAで、パッチ方式は生成側の顔位置ずれにより JOY／UNCERTAIN で破綻が確認されたため）。ただしパッチ方式も台帳の `method_detail` で切り替えられる実装にし、方式選択を1か所（マニフェスト参照側）に集約すること。最終決定はユーザーのゲートで行われる。

## 実装範囲（DESIGN_V2 (h) h.2 の全項目）

1. **データ新設**：`data/youth_calendar.json`（行事・バナー・再会日。試作では season イベント3本分＋バナー＋再会日を含める）、`data/outing_destinations.json`（D01〜D09。D10〜D12 は `asset_ready: false`）、`data/outing_profiles.json`（C05のみ。好みタグは仮置き `active`・`sea` とし、原資料未確定である旨をコメント的に明記）、`data/youth_rules.json`（(b)・(i) の数値。上限・効果値をコードに直書きしない）。
   - 最初に `tools/sync_data.py` が新規 data ファイルと `game/content/story/season.json` を取り込むか確認し、取り込まない場合は対象に追加する（data/ が正、変換で同期する原則を維持）。
2. **エンジン**（h.2-2 の①〜⑦）：`youth` ブロック追加（`game_state.gd`、(d) d.2 の形）、`outing_Cxx` 行動の検証と解決（新設 `game/src/domain/youth_service.gd` ＋ `daily_resolver.gd` の `validate_actions` 接続）、新fact（`calendar.day`、`youth.lover.owner`、`youth.outing.count.Cxx`、`youth.outing.destination.Cxx.Dxx`）と新type（`seasonal`／`date`／`lover`／`buddy`）の出現処理（`story_resolver.gd`）、固定日キュー（`queue_endings` を `queue_fixed` に一般化）、`focus_chain`・`guarantee_day`・`notify_and_skip`、C05のみ `R_03`／`F_03` の窓変更＋追加条件（(b) b.3 の requires 書き換え）、`request_friendship` の `accepted` 時禁止（理由表示）。
3. **表情切替**：`story_portrait.gd`・`story_screen.gd`・`art_resources.gd` で `expression_id`→素材の解決、120msクロスフェード、欠落時は `NEUTRAL` フォールバック。`tools/validate_story.py` の expression_id 強制を (f) f.1 の規則（`placeholder` または話者と一致する `Cxx_<状態>`）へ更新。
4. **背景切替**：`background_id` の解決と320msクロスフェード、欠落時フォールバック（`BG_CODE_GYM` → `BG_SHIOKAZE_GYM` の別名維持）。
5. **おでかけUI**：新設 `game/src/ui/outing_sheet.gd`（行き先カード、効果の事前表示、残り回数、選べない理由）。C05の `DATE_R_01`／`02`・`DATE_F_01`／`02`（(b) b.5・b.6 のトリガーと効果。効果はおでかけ効果の置き換えで二重に足さない）。定型短景は行き先D01〜D05×恋愛／友情の各1パターン最小限（台詞パックとして管理し、イベント数に数えない）。
6. **恋人／相棒期間**：C05の `LOVER_01`〜`03`・`BUDDY_01`〜`03` の本文を作成する。配置・時期・効果・禁止効果は (b) b.4・b.6 の通り。本文は**試作稿**として `content_status: "draft"` を明記し、完成に数えない。日本語の推敲：`~/workspace/custom-skills/yomiyasu/SKILL.md` が読める場合はその手順（lint／verify を含む）で推敲し、記録を `reports/rc2/story_review/C05_rc2/` に残す。読めない・実行できない場合は手作業で推敲し、その旨を納品報告と推敲記録に明記する（スキル推敲済みと偽らない）。口調は docs/03 の C05 行（さっぱりした常体、一毅への呼称「一毅」）に従う。
7. **行事**：`game/content/story/season.json`（新設）に `EV_SEASON_08`・`EV_SEASON_09`（文化祭1・2日目）・`EV_SEASON_11`（クリスマス会）。C05の `cameos` 挿入を含む。`EV_SEASON_09` 完了時の `focus_chain` で条件達成者の `R_03`／`F_03` が同日に続くこと。
8. **ADV／ホームUI試作**（(e) の該当節）：⑥ADV会話（表情・背景・名前札・選択肢・UI非表示 `H` キー）、②カレンダーホーム（日付帯・今日の行事・主対象の人物パネル・週ストリップ。月カレンダー全体は任意）、③計画のおでかけ部分。①④⑤⑦⑧⑨⑩⑪は試作しない（⑨は移行結果の表示に必要な最小限のみ）。レイアウトは `compact`（390×844）を主、`regular`（1280×720）と `wide` を最小限。色トークンは (e) e.0 の新トークンへ `ui_theme.gd` 内で移行（RC1定数を置き換える形でよいが、他画面の表示が壊れないこと）。
   - アイコン4種（旗・
...[truncated 3202 chars]