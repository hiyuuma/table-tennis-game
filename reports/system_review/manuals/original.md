# release/README.md

# 卓球部育成ゲーム・第3ラン M3

24名の奥義と成果評価、6校の年間進行、大会の登録とオーダー、引退・進路・卒業、回想・既読スキップ・周回プロフィールを実装したGodot 4.7.2製のゲームです。本文は青木桜・桐谷茜・黒柳楓子の恋愛と友達、計6系統。残り21名42系統の本文と個別の卒業場面は未制作です。人物・体育館は仮素材、音は未制作です。

## 起動

ソースZIPを展開した場所で、Godotの絶対パスを指定します。

```bash
/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64 --path game
```

Web ZIPの `web/` 以下を全て展開し、HTTPで配信します。

```bash
python3 -m http.server 8000 --bind 127.0.0.1 --directory web
```

ブラウザで `http://127.0.0.1:8000/` を開きます。WebAssembly・WebGL2が必要な単一スレッド出力です。本ランではブラウザ実行・保存の永続性・iPhone/Android実機を検証していません。Web生成物と同梱PCKの検査結果は `reports/web_export.json` にあります。

## 遊び方

1. 「主人公の行動」と「チームの練習」をそれぞれ確定して「今日の計画を実行」。主要行動は平日1枠、休日2枠、夜は短時間の1枠です。
2. 交流で絆と信頼を育てます。桜・茜・楓子には本文があります。会話は「次へ」で読み、選択肢では返答を選びます。先頭なら翌日に保留できます。
3. この3名の共通交流4件、絆50・信頼40を満たすと、5月1日〜9月30日に主要ルートを選べます。恋愛は共通04で個人的な関心を伝える選択も必要です。ルート選択と告白は別で、友情への見直しは12月31日までに相談できます。
4. 「交流と主要ルート」で各人物の奥義課題を確認します。本文未制作の人物も課題の着手・習得が可能です。絆60・信頼50に加え、本人の練習や学校活動、マネージャーの仕事が必要です。友情と恋愛で奥義の性能は変わりません。
5. 「大会の登録とオーダー」で汐風の登録者、S1・S2・D・S3・S4、欠員、交代を確定します。団体は3勝で打ち切り、残りの対戦は未実施です。各回戦の前に編成を直せます。個人種目の参加希望は受付期間中の朝に変更します。
6. 同じ画面で交流試合の出場者と支援役を選べます。4月7日・7月15日・11月15日の交流試合は打球自動、声援は得点間です。通常声援はCP1、奥義はCP2。他校選手は所属校のAIが発動を判断します。公式大会の得点は自動処理し、画面から回戦を進めます。
7. 夏の汐風団体Tと全24名の本人Pは8月31日に固定します。個人順位は本人の所属校・対象種目で、マネージャーは職務の記録で評価します。秋冬の成績は別に保存し、3月31日に年度末の評価を生成します。
8. 「学校・進路・卒業」で6校の進行と高3の状態を確認できます。9月に引退、10月から進路相談、2月に選んだ進路を確認、3月に卒業します。引退後も相談、卒業後も連絡ができます。
9. 「回想・周回プロフィール」では読了した本文と返答を読み返せます。会話中の既読スキップは同じ本文だけを進め、選択肢と未読部分で止まります。3月末に年度を終え、「新しい一年」を始めると閲覧履歴を引き継ぎます。

桜・茜・楓子の個別本文は、9月の振り返り、11月の約束、1月の共通06と個別04、3月25日からの最終章へ進みます。条件未達でも3月31日に個別未完の結末を読んで年度を終えられます。他の人物の概要は完成本文に数えていません。

## 保存

「保存」に手動20枠・オート3枠、前世代からの復元、JSON書出し・貼付読込みがあります。会話の台詞・選択肢・応答の途中や団体大会の回戦前も保存できます。

ゲーム0.3.0、schema 3、同じコンテンツ版に対応し、上限は8 MiBです。M1・M2保存は移行せず読込みを拒否し、元ファイルを保持します。M3の保存先は旧版と別です。周回プロフィールはゲーム進行とは別のschema 1ファイルに保存し、回想画面から書出し・読込み・前世代の復元ができます。プロフィールを引き継いでも能力・成績・日付・交際状態は新規開始時の値です。

ブラウザ保存の永続性は未検証です。書き出したゲームとプロフィールのJSONも手元に保管できます。

## 再ビルドと検証

```bash
python3 tools/sync_data.py
python3 tools/build_font.py
python3 tools/run_checks.py
python3 tools/build_content_ledger.py
python3 tools/export_web.py
python3 tools/package_source.py
```

Godotが別の場所なら `GODOT_BIN` に絶対パスを指定します。生成元は `data/` と原稿正本 `game/content/story/`。`game/content/master/` は手で編集しません。フォント生成にはfontToolsとNoto Sans CJK JPが必要で、OFLを同梱しています。

年間3パターンと残り21名の奥義到達は `reports/m3_playthroughs.json`、既存6系統は `reports/m2_playthroughs.json`、条件境界は `reports/m3_objective_boundaries.json`。新画面の撮影準備は `reports/capture_m3_preparation.json`、文言の推敲は `reports/system_review/review.md` に記録します。現在の制限とM4への引き継ぎは `docs/STATE.md`、操作APIと撮影手順は `game/README.md` を参照してください。


# game/README.md

# M3実装とAPI

Godot 4.7.2 / GDScript / Compatibility、ゲーム0.3.0。起動と画面操作は `../release/README.md`。24名のシステムを実装し、本文はM2のC05・C14・C24の6系統を維持する。残る21名42系統の本文はM4で制作する。

| 境界 | ファイル | 責任 |
|---|---|---|
| 入力 | `../data/`、`../tools/sync_data.py` | JSONとハッシュを生成。masterを手で編集しない |
| 本文 | `content/story/{C05,C14,C24,team}.json` | M2の64イベントの正本。話者ID・条件・選択・許可済み効果 |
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

M2のselect_route、request_friendship、advance_event、choose_event、defer_event、skill、personal_entry、support_attendanceは継続する。主要ルートの解禁は本文のある3名に限る。既存のpersonal_entryは桜の個人登録と同期する。

## 年間と評価

4/1〜翌3/31の365日。5/20個人予選、6/15団体予選、8/5個人全国、8/10団体全国、8/31夏固定、9/1引退、11/20秋冬個人、12/5秋冬団体、3/1卒業、3/31年度末評価。交流試合は4/7・7/15・11/15で、編成に応じてS/Dを決める。

6校は日数・練習履歴・学校の乱数を別に持つ。他校は独立したメニューと休養判断で育成し、学校内の課題から奥義を習得する。汐風と夕凪は兵庫、他4校は京都・愛知・福岡・神奈川で予選に出る。各地域の団体優勝校が全国へ、個人は予選上位4枠から全国へ進む初期ルール。32枠を埋める匿名選手はSUP/NPCSCH名前空間に置き、人物30名・学校6校の正本には追加しない。

Tは汐風団体だけを参照する。Pは `objective_runtime.json` の本人・学校・対象種目・対象シリーズと一致する公式記録から評価する。実勝利・獲得ゲーム・順位を区別し、未出場・欠場・控え・棄権を実勝利に変えない。C24は検証済み分析報告と選手への説明、C25は準備・連絡・分担・引継ぎと企画改善を評価する。夏は全24名を固定し、秋冬は別記録、年度末は全24名の評価と夏のPを併記する。

奥義の正本は `skill_runtime.json`。CP2・1対戦1回・1〜3得点の効果、能力補正合計20%上限を維持する。団体の支援奥義はマネージャー合計1回。C25は準備済みのゲーム間に基礎休息4へ20%を加え、最大4.8の疲労を回復する。他校の発動は所属校AIが判断する。恋愛感情・起用判断・技術指導は別状態。

高3のC02・C03・C04・C16は引退後に公式戦から外れる。進路未定でも年度を終えられる。引退後は相談、卒業後は年度末まで連絡でき、個別の卒業本文はM4で追加する。

## 回想と保存

`story.completed` に実際に読んだ本文・返答・T/Pを残し、profileに本文ハッシュ別で集める。回想の操作はゲームコマンドを送らず、日付・能力・乱数・成績を変えない。次の周回へ持ち越すのは閲覧履歴、見た奥義と結末のIDで、進行状態は新規作成する。

ゲームはschema 3 / 0.3.0 / 同一コンテンツハッシュのみ読み込む。旧schema 1・2は自動移行せず、元ファイルを保持して拒否。保存先は `table-tennis-game-m3`、上限8 MiB。手動20・auto3・quickのAPI、原子的置換、正常な前世代、破損元の保持を継続する。quickの画面操作は未実装。

プロフィールは `user://profile-m3.json`、schema 1、上限4 MiB。別コンテンツ版と原稿にない本文は拒否する。ゲーム保存の読込みでプロフィールを巻き戻さない。

非整数のfloat64は `{"$f64":"16桁の16進文字列"}` で8バイトを保持する。任意コードやVariantオブジェクトは復号しない。同じ正規化を得点ログのハッシュにも使い、保存後の整数/小数型の差で試合の記録が変わることを防ぐ。ネイティブで年間・会話・回戦前の復帰を検査する。ブラウザ実行と永続保存は未検証。

## 検査と撮影

ルートディレクトリで `python3 tools/run_checks.py` を実行する。入力整合、変換一致、本文参照、M3データ、新規文言と推敲対象の一致、import、M1、UI、M2、M3、撮影準備を別段階で記録する。

`tests/m3_bot.gd` は新規Sessionへ通常コマンドだけを送る。通常・両校全国不出場・マネージャー支援中心の3年度と、残り21名の習得・実発動を検査する。既存6系統は `m2_runner.gd` で回帰検査。条件を直接設定する境界検査は `CONDITION_TEST_ONLY` とし、年間到達とは分ける。

```bash
python3 tools/capture_m3.py --prepare-only
# X11を使える環境で司令塔が実行する
python3 tools/capture_m3.py
```

M3の撮影スクリプトは、通常コマンドで到達した11画面を390×844と1280×720で準備する。朝・登録・学校・回想・ルートに加え、試合・結果・団体回戦前・年度後半の状態を含む。準備だけの場合はPNGを作らない。記録は `reports/capture_m3_preparation.json`、実描画時は別の `reports/capture_m3_rendering.json`。M2の司令塔撮影画像と記録を上書きしない。

M4では `annual_rules.owners` が本文のある3名、`evaluation_owners` が24名である点に注意する。本文追加時に前者を広げ、各原稿の全条件・選択・結果本文・実到達を検査してから台帳をintegratedへ進める。システムやoutlineの存在だけで本文完成としない。

