# 第9ラン RC1の実装と既存API

Godot 4.7.2 / GDScript / Compatibility、ゲーム0.3.0。起動と画面操作は `../release/README.md`。既存20名にC21・C22・C23・C25を追加し、対象24名・全48系統の本文、513イベントを統合した。技能・成果・保存の既存APIを維持する。30肖像と体育館を組込み済み。第9ランはPCの2列配置・キー操作・期限通知・クイック保存を追加。最終検証の状態はdocs/STATE.mdとreports/run9_delivery.mdを参照。

| 境界 | ファイル | 責任 |
|---|---|---|
| 入力 | `../data/`、`../tools/sync_data.py` | JSONとハッシュを生成。masterを手で編集しない |
| 本文 | `content/story/Cxx.json`、`team.json` | 513イベントの正本。話者ID・条件・選択・許可済み効果。M4-3までの429イベントは保持 |
| マスター | `src/infrastructure/master_data.gd` | ID結合・索引・コンテンツ版 |
| 状態・コマンド | `src/domain/game_state.gd`、`src/application/game_session.gd` | G・奥義課題・交際・T/Pを分離。revision・ID・日付を検査し、複製へ原子的に適用 |
| 日次・育成 | `daily_resolver.gd`、`training_resolver.gd` | 主人公行動と練習の独立入力、小数成長、疲労、日次の重複排除 |
| 年間 | `annual_service.gd`、`progression_service.gd` | 日程、6校の活動と乱数、仕事、引退・進路・卒業 |
| 大会 | `tournament_service.gd` | 手動登録・オーダー・交代、5地域の予選、全国、秋冬 |
| 評価 | `objective_service.gd`、`result_ledger.gd` | 全24名の本人P、汐風のT、夏固定と年度末評価、所属・種目・職務の分離 |
| 奥義・試合 | `skill_service.gd`、`match_simulator.gd`、`match_rules.gd` | 24奥義の条件・CP・効果・期限、得点ごとの決定的な処理 |
| 物語・既読 | `story_resolver.gd`、`profile_service.gd` | 条件・保留・選択、読了本文の回想、同じ本文だけのスキップ |
| 保存 | `save_repository.gd`、`profile_repository.gd`、`state_validator.gd`、`m2_state_validator.gd`、`m3_state_validator.gd` | ゲームschema 3・プロフィールschema 1、型・版・参照・前世代・破損元保持 |
| 数値の直列化 | `deterministic_json.gd` | 小数の完全往復と、保存前後で同じ得点ログハッシュ |
| 表示 | `src/ui/` | コマンドを送信し、計算結果を表示。幅700px以上はワイドモード |

## コマンド

既存入口を維持する。`Session.new(master, seed, profile)` のseedとprofileは省略可能。`session.command(kind, payload)` と `session.dispatch(command)` を使う。戻り値は `{ok, error?, duplicate?}`。同じIDは再実行せず、不正な日付・revision・入力は状態・乱数・プロフィールを変更しない。

```text
plan_actions → plan_training → resolve_day → daily_result → next_day
会話: event → advance_event / choose_event / skip_read
交流試合: match_ready → start_match → point / cheer / skill → match_result
団体大会: tournament_ready → register_team / substitute / advance_tournament
3/31の結末読了後: next_day → year_complete
```

| M3追加コマンド | payloadと制約 |
|---|---|
| `register_team` | `{roster:[ID...],order:[[S1],[S2],[D1,D2],[S3],[S4]],withdrawn:false}`。朝または各回戦前。5〜12名、Sは1人1枠、SとDの兼任可、欠員は空配列 |
| `substitute` | `{outgoing:ID,incoming:ID}`。活動可能な汐風選手へ交代。起用済み選手との重複は拒否 |
| `register_individual` | `{kind:"singles"/"doubles"/"open",entries:[ID...]}`。Dはペア配列。朝、夏は5/19まで、秋冬は9/1〜11/19 |
| `advance_tournament` | 団体の1回戦を進める。各対戦は3勝で打ち切る。最終回戦後に記録を確定 |
| `practice_lineup` | `{home:[ID...],away:[ID...]}`。交流試合の前に双方同人数の1名または2名を選ぶ |
| `support_owner` | `{owner_id:"C24"/"C25"}`。朝または試合前に支援役を選ぶ |
| `start_skill_task` | `{owner_id:ID}`。朝に本人の奥義課題を開始。物語のGは変更しない |
| `learn_skill` | `{owner_id:ID}`。朝、絆60・信頼50と本人課題を検査。R/Fの性能差なし |
| `career` | `{owner_id:ID,choice:"study"/"competition"/"work"/"undecided"}`。高3の10/1〜卒業前の朝に希望を記録 |
| `skip_read` | 既読と同じevent/stage/choice/本文だけを進める。選択肢と未読の結果差分では拒否 |

M2のselect_route、request_friendship、advance_event、choose_event、defer_event、skill、personal_entry、support_attendanceは継続する。主要ルートの対象はC02〜C25の24名。既存のpersonal_entryは桜の個人登録と同期する。

## 年間と評価

4/1〜翌3/31の365日。5/20個人予選、6/15団体予選、8/5個人全国、8/10団体全国、8/31夏固定、9/1引退、11/20秋冬個人、12/5秋冬団体、3/1卒業、3/31年度末評価。交流試合は4/7・7/15・11/15で、編成に応じてS/Dを決める。

6校は日数・練習履歴・学校の乱数を別に持つ。他校は独立したメニューと休養判断で育成し、学校内の課題から奥義を習得する。汐風と夕凪は兵庫、他4校は京都・愛知・福岡・神奈川で予選に出る。各地域の団体優勝校が全国へ、個人は予選上位4枠から全国へ進む初期ルール。32枠を埋める匿名選手はSUP/NPCSCH名前空間に置き、人物30名・学校6校の正本には追加しない。

Tは汐風団体だけを参照する。Pは `objective_runtime.json` の本人・学校・対象種目・対象シリーズと一致する公式記録から評価する。実勝利・獲得ゲーム・順位を区別し、未出場・欠場・控え・棄権を実勝利に変えない。C24は検証済み分析報告と選手への説明、C25は準備・連絡・分担・引継ぎと企画改善を評価する。夏は全24名を固定し、秋冬は別記録、年度末は全24名の評価と夏のPを併記する。

奥義の正本は `skill_runtime.json`。CP2・1対戦1回・1〜3得点の効果、能力補正合計20%上限を維持する。団体の支援奥義はマネージャー合計1回。C25は準備済みのゲーム間に基礎休息4へ20%を加え、最大4.8の疲労を回復する。他校の発動は所属校AIが判断する。恋愛感情・起用判断・技術指導は別状態。

高3のC02・C03・C04・C16は引退後に公式戦から外れる。進路未定でも年度を終えられる。4名とも10月の個別進路相談と3月の卒業後連絡を用意した。`student.Cxx.status/career`は既存状態を読む条件で、保存領域の追加はない。現役の練習を描く共通01〜04・奥義01〜02は8月31日まで。成功終章は個別の卒業章読了も必要。C20は高2であり、進路への迷いを描いても今年度の引退・卒業対象にはしない。

`encounter.Cxx.Cxx` は既存の実対戦記録だけを読む本文条件。本人と相手が別サイドで実際に出場した試合から、勝利・敗戦・両方・未対戦を判別する。公式戦の集計勝数、不戦、ダブルスの同じペアは特定相手との勝敗へ変換しない。状態・乱数・保存領域を変更せず、C15と莉緒、C22とめぐみ、C23と由奈の対戦差分に使う。第5ランの数値比較と型ガードは維持している。

C22・C23の `school.SCH_E_qualified` は星鳳の団体全国出場を読む。汐風のT、本人の個人戦P、特定相手との対戦とは別条件。C25の結果場面は競技の出場区分を使わず、既存の仕事記録から評価したPを参照する。夏の仕事と年度後半の本人課題Gも分ける。

## 回想と保存

`story.completed` に実際に読んだ本文・返答・T/Pを残し、profileに本文ハッシュ別で集める。回想の操作はゲームコマンドを送らず、日付・能力・乱数・成績を変えない。次の周回へ持ち越すのは閲覧履歴、見た奥義と結末のIDで、進行状態は新規作成する。

ゲームはschema 3 / 0.3.0 / 同一コンテンツハッシュのみ読み込む。旧schema 1・2は自動移行せず、元ファイルを保持して拒否。保存先は `table-tennis-game-m3`、上限8 MiB。手動20・auto3・quickのAPI、原子的置換、正常な前世代、破損元の保持を継続する。quickの画面操作は未実装。

プロフィールは `user://profile-m3.json`、schema 1、上限4 MiB。別コンテンツ版と原稿にない本文は拒否する。ゲーム保存の読込みでプロフィールを巻き戻さない。

非整数のfloat64は `{"$f64":"16桁の16進文字列"}` で8バイトを保持する。任意コードやVariantオブジェクトは復号しない。同じ正規化を得点ログのハッシュにも使い、保存後の整数/小数型の差で試合の記録が変わることを防ぐ。ネイティブで年間・会話・回戦前の復帰を検査する。ブラウザ実行と永続保存は未検証。

## 検査と撮影

ルートディレクトリで `python3 tools/run_checks.py` を実行する。入力整合、変換一致、本文台帳・参照、M3データ、文言とソースの一致、import、M1、UI、M2、M3、M4、推敲・到達証拠のハッシュ照合、M4/M3撮影準備を別段階で記録する。

`tests/m3_bot.gd` は新規Sessionへ通常コマンドだけを送る。通常・両校全国不出場・マネージャー支援中心の3年度と、残り21名の習得・実発動を検査する。既存6系統は `m2_runner.gd` で回帰検査。条件を直接設定する境界検査は `CONDITION_TEST_ONLY` とし、年間到達とは分ける。

```bash
python3 tools/capture_m3.py --prepare-only
# X11を使える環境で司令塔が実行する
python3 tools/capture_m3.py
```

M3の撮影スクリプトは通常コマンドで到達した11画面を390×844と1280×720で準備する。朝・登録・学校・回想・ルートに加え、試合・結果・団体回戦前・年度後半の状態を含む。準備だけの場合はPNGを作らない。記録は `reports/capture_m3_preparation.json`、実描画時は別の `reports/capture_m3_rendering.json`。M2の司令塔撮影画像と記録を上書きしない。

`tests/m4_bot.gd` は人物別の練習メニューと通常コマンドで42年度を進める。M2の6年度と合わせて全48系統を検査する。`m4_runner.gd` は成功終章、奥義実発動、会話3段階と年度末の保存復帰、夏固定を検査。T4×P3、選手の出場6区分、C25の仕事6状態、競合・保留・期限・進路4種は条件検査として別報告にする。原稿ハッシュ・CLIレビュー・実到達・条件報告を `tools/validate_m4.py` で照合する。最終コンテンツ版と全48系統の成功終章本文を照合した結果は `reports/m4_4_all_48_routes.json` に記録する。

`python3 tools/capture_m4.py --prepare-only` はM4-1の12終章、`python3 tools/capture_m4.py --prepare-only --batch m4-2` はM4-2の新12終章と初期ホームを、それぞれ390×844と1280×720で準備する。終章の入力は実年度中の保存 `reports/m4_capture_RTxx_R/F.json`。ホームは新規Sessionの初期状態で、年度到達とは分けて記録する。

M4-3の10終章は `python3 tools/capture_m4.py --prepare-only --batch m4-3` で20状態、M4-4の新8終章は `python3 tools/capture_m4.py --prepare-only --batch m4-4` で16状態を準備する。いずれも390×844と1280×720。新本文の実描画はMuseが `python3 tools/capture_m4.py --batch m4-4` を実行し、`reports/screenshots_m4_4/` へ保存する。batch省略時は既存M4-1の撮影。今回のCodex作業ではPNGを取得しない。過去の実描画検収を、新本文の実描画検証へ代用しない。

`m4_runner.gd` はC15〜C23の追加R/Fも、両校が夏の団体全国へ出場しない方針で365日進める。通常の登録・練習・交流コマンドと初期seedだけを使い、結果や能力を注入しない。記録は `reports/m4_independent_paths.json` と `m4_Cxx_both_absent_R/F.json`。通常42年度と168保存の集計とは別に、追加18年度を記録する。引退後のC16は交流試合のaway側からも通常コマンドで交代する。マネージャーC25は通常の仕事コマンドで準備・連絡・分担・引継ぎ・企画改善を進め、本人の競技出場記録がないことも検査する。

`annual_rules.owners` と `evaluation_owners` は全24名。各人物の本文・推敲・R/F到達まで1名ずつ完成させて台帳を進める。48系統・53関係は維持する。`reports/m4_authoring/`、`reports/m4_2_authoring/`、`reports/m4_3_authoring/`、`reports/m4_4_authoring/` のCxx.pyは初稿の履歴であり、推敲後の正本へ再実行しない。最終全検査は `python3 tools/run_checks.py` の18段階。同じソースで検査が中断した場合の段階再開は `--resume`。最新の結果と制限は `../docs/STATE.md`。
