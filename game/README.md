# M2実装とAPI

Godot 4.7.2 / GDScript / Compatibility、ゲーム0.2.0。起動・操作は `../release/README.md`。C05・C14・C24の6系統が今回の実装範囲。残る21名42系統は本文未制作。

| 境界 | ファイル | 責任 |
|---|---|---|
| 入力 | `../data/`、`../tools/sync_data.py` | JSONとハッシュを生成。生成先masterを手で編集しない |
| 本文 | `content/story/{C05,C14,C24,team}.json` | 原稿正本。話者ID、条件、選択、許可済み効果。マニフェストにもハッシュを含める |
| マスター | `src/infrastructure/master_data.gd` | ID結合、所有者・参照、コンテンツ版確認 |
| 状態 | `src/domain/game_state.gd` | 22選手、24対象の関係・G・奥義課題・交際・T/Pを分離 |
| 日次 | `src/domain/daily_resolver.gd`、`training_resolver.gd` | 行動と練習の独立入力、小数成長、疲労、処理済み日次ID |
| 物語 | `src/domain/story_resolver.gd` | 条件、優先、保留、台詞・応答・既読、ルート、結末を解決 |
| 年間 | `src/domain/annual_service.gd` | 大会、夕凪の独立育成、分析活動、3名の目標評価、8/31固定 |
| 奥義 | `src/domain/skill_service.gd` | 所有者、課題、種目、CP、サーブ、ペア合意、支援観測・回数 |
| 試合 | `match_simulator.gd`、`match_rules.gd` | 得点1回に乱数1回、デュース、3ゲーム先取、ペア・団体の最小進行 |
| 声援 | `cheer_resolver.gd` | 得点間、対象、CP、間隔、期限 |
| 記録 | `result_ledger.gd` | 競技・活動、夏・秋冬・練習、出場区分を分離。マネ競技を拒否 |
| コマンド | `src/application/game_session.gd` | 日付・revision・ID確認、複製状態への原子的適用、失敗時は原状維持 |
| 保存 | `save_repository.gd`、`state_validator.gd`、`m2_state_validator.gd` | schema 2、数値の完全往復、会話位置・版・参照・型検証、前世代 |
| 表示 | `src/ui/` | コマンドを送信。計算結果を描画。仮の図形絵 |

## コマンドの呼び方

M1の入口を維持する。`Session.new(master, seed)`、`session.command(kind, payload)`、`session.dispatch(command)`。戻り値は `{ok, error?, duplicate?}`。同IDは再実行せず、古い日付・revision・不正入力は状態・ログ・乱数を変更しない。描画速度は送信間隔だけを変える。

```text
plan_actions({actions:["visit_C05"], night:"journal"})
plan_training({primary:"TR_TACTICS", secondary:"TR_REVIEW", intensity:"light", rest_ids:[], focus:{}})
resolve_day → daily_result → next_day
交流を予約した日: resolve_day → event → advance_event / choose_event → daily_result
交流試合の日: resolve_day → match_ready → start_match → point / cheer / skill → match_result
試合後に会話がある日: match_result → event → match_result
3/31の読了後: next_day → year_complete
```

休日の主要行動は2枠。`reserve_week`は練習7日分、`copy_plan`は前日の練習。編集途中のUI選択はメモリーに保持し、確定済み計画を保存する。試合は得点単位で処理し、ラリー図形は確定ログの演出。声援選択時は自動進行を停止する。

| M2追加コマンド | payload / 制約 |
|---|---|
| `select_route` | `{owner_id:"C05", mode:"romance"}` / friendshipも可。朝、5/1〜9/30、共通4、絆50、信頼40。恋愛は共通04でinterest。1名1系統 |
| `advance_event` | 台詞または選択後の応答を1行進める。末尾を読んでから効果を1回反映 |
| `choose_event` | `{choice_id:"respect"}` 等。choices段階のみ。条件を再確認 |
| `defer_event` | 会話の先頭だけ。翌日の解決へ保留。結末は保留不可 |
| `request_friendship` | 恋愛系統・信頼50・12/31までの朝。相談を予約するだけ。本人同意で変更し、友情のイベントは別途必要 |
| `skill` | `{owner_id:"C05"}` / C24。得点間・習得済・CP2・各固有条件。他校C14はAIのみ |
| `personal_entry` | `{enter:false}`。5/19までの朝、桜の個人戦参加希望。未出場を敗北にしない |
| `support_attendance` | `{attend:false}`。朝、支援役の同行を指定 |

## 本文と状態

`story.active`はevent_id / stage（lines・choices・response）/ index / choice_id / 描画対象lines。本文はコードとして実行しない。条件factと比較演算、effectsは許可集合のみ。保存内の本文はマスターで再計算した本文と照合する。

`pending_events`は優先度順に読み、条件不一致は理由を記録して次の交流で再提示する。共通・個別・奥義の多くは同等の再配置が可能。固定結末は期限を持つ。既読はevent_idごとに1回。主対象・route_mode、romance_status、friendship_status、growth_status、skill_taskは別領域。主要ルートを選んだだけで交際・友情成立にはならない。

原稿台帳は `../reports/content_ledger.json`。原資料 `data/routes.json` のoutlineを完成本文と扱わない。描画は仮素材。回想での全文再生・既読スキップ・周回プロフィールはM3/M4の残作業。

## 年間進行・成績・奥義

4/1〜翌3/31の365日。5/20個人県大会、6/15団体県予選、8/10全国団体、8/31夏固定、9/1高3引退、11/20秋冬個人大会。4/7・7/15はシングルス交流、11/15はダブルス交流。3/25から成功最終章、3/31に個別未完または主対象未選択の年度末を読む。結末後も残りの日と記録・保存へ進める。

公式大会は32枠の点計算から勝者を決める最小の自動進行。団体はS1・S2・D・S3・S4の3勝で打切り、残りを未実施とする。名前つきの30人物を増やさず、匿名補助選手をSUP名前空間に置く。手動登録・大会別オーダー・交代・全他校のAIはM3。ダブルスは能力平均と弱い側の引継ぎ・連携の補正を持つ得点モデルで、打球ごとの物理計算ではない。

Tは汐風団体だけを参照。PはRP05/RP14の夏季個人順位（P1県16、P2県4）と、RP24の分析報告2件の提出・事後検証、選手2人への説明・試行・確認を自動評価する。C14の所属校結果は別に残す。C24に競技能力・打球・勝利数を作らない。秋冬は別記録で夏の値を変更しない。今回 `freeze_summer` の通常進行で判定済みとする範囲は3名。残る21名のPはnullのままで、全24判定完了とはしない。旧記録APIの引数省略時は全24名の判定を要求する。

SK05は配球練習5日・共通課題・絆60/信頼50から習得し、自分のサーブのシングルスで使用。SK14は夕凪での練習と実演、ダブルスの連携50・相棒の合意で使用。夕凪AIには日数120の独立した学校内習得経路もある。SK24は検証済み報告2件の課題と交流から習得。同行・準備・4得点の観測後、1対戦1回の支援。未来の乱数を参照せず、観測済みの4得点だけから説明する。映像共有時には0.06の学習補助が働く。数値の正本はdataのruntimeデータ。

## 保存

schema 2 / ゲーム0.2.0 / コンテンツハッシュ一致のみ読込み可能。schema 1の自動移行はせず、元ファイルを保持する。保存先は `user://` の `table-tennis-game-m2`。M1の保存先を上書きしない。手動20・auto3・quickのAPI、原子的置換、正常な前世代、破損元の保持を維持する。quickの画面操作は後続。

上限は年間ログを含め8 MiB。整数はJSON数値、非整数のfloat64は `{"$f64":"16桁の16進文字列"}` としてIEEE-754の8バイトを保持し、読込み時に通常の数値へ復元する。年度末の成長量にGodotの十進JSON読込みによる1 ULPのずれを検出したため。任意コード・Variantオブジェクトの復号はしない。長さ・16進文字・有限値・復号後の状態を検証する。外部JSONは本APIのencode/decodeを使う。

ネイティブ保存は6系統の台詞中・選択肢・応答中・年度末で往復し、全状態と次の操作の一致を検査する。ブラウザのIndexedDB永続性・再起動・容量不足は未検証。

## 検証と撮影

`python3 ../tools/run_checks.py` はルートディレクトリで `python3 tools/run_checks.py` として実行。入力整合、変換一致、本文参照、import、M1コア、UI、M2を分ける。`tests/calendar_bot.gd` は新規Sessionへ通常コマンドだけを送り、`tests/m2_runner.gd` が6系統の到達日時・主要分岐・読了本文・結末IDと保存照合をreportsへ出す。T/Pと条件境界を直接設定する試験は、到達証拠とは別のCONDITION_TEST_ONLY。

実描画が可能な環境で:

```bash
xvfb-run -a /absolute/path/to/godot --path game --display-driver x11 --audio-driver Dummy --resolution 390x844 -s res://tests/capture_screens.gd -- --screen=event --route=RT05_R --line=1
python3 tools/capture_m2.py
```

screenはhome/actions/training/match/result/members/records/routes/event/ending。routeはRT05_R/F、RT14_R/F、RT24_R/F。`--event=EV_C14_R_03` で特定の読めるイベント、`--output-dir=/absolute/path`、`--seed=20261111`も可。全てAPIで進めた本物のSessionを表示する。直接注入の画面モックは使わない。

`python3 tools/capture_m2.py --prepare-only` はheadlessの390×844 SubViewportで状態準備と横はみ出しを検査し、**PNGは作らない**。実描画・実タッチの証拠には数えない。本サンドボックスのX11はBLOCKED。既存home画像は司令塔が取得したM1の証拠として保持する。
