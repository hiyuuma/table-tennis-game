# Run 11 納品報告 — 青木桜 C05 の縦切り試作

## 実装済み

- C05の選択式おでかけ、効果の事前表示、回数と上限、結果表示、文化祭の同日連続イベント、恋人／相棒期間を統合した。共通行事3件と schema 3 → 4 の読み込み時移行を追加した。
- ADVで表情・背景・名前札・選択肢・HキーでのUI非表示を扱う。ホームに日付帯・行事・人物・週表示を追加した。計画に行き先シート、既存の保存画面に旧形式と移行結果の表示を追加した。旗・ピン・ハート・友情の印を用意した。測定したテーマ色10組のコントラスト比は最低5.80:1。 [テーマ色の測定値](run11_contrast.json)
- 人物30・対象24・48系統・53関係・固有奥義24を維持。RC1の513イベントの本文と選択肢を照合し、C05の `R_03`／`F_03` の窓・出現条件変更と、既存結末への選択別追記を確認した。到達回帰の結果は下の検査表を参照。 [原稿の比較記録](run11_story_preservation.json)
- ゲームソース、マスター、スクリプト、テスト、素材、文書、作業記録を含む変更ファイル一覧は [作業ツリー差分](run11_changes.tsv)。WebとLinuxの出力は `build/rc2/run11/` に保持。現行ゲームソースからの書き出しとLinux実行ファイル／Web PCKのGodotネイティブ起動はいずれも終了コード0。 [ビルドのサイズ・SHA-256](run11_builds.json)

## 新規イベントと試作稿

| イベントID | 種別 | content_status |
|---|---|---|
| EV_C05_DATE_R_01 | 恋愛のおでかけ1 | draft |
| EV_C05_DATE_R_02 | 恋愛のおでかけ2 | draft |
| EV_C05_DATE_F_01 | 友情のおでかけ1 | draft |
| EV_C05_DATE_F_02 | 友情のおでかけ2 | draft |
| EV_C05_LOVER_01 | 恋人期間1 | draft |
| EV_C05_LOVER_02 | 恋人期間2 | draft |
| EV_C05_LOVER_03 | 恋人期間3 | draft |
| EV_C05_BUDDY_01 | 相棒期間1 | draft |
| EV_C05_BUDDY_02 | 相棒期間2 | draft |
| EV_C05_BUDDY_03 | 相棒期間3 | draft |
| EV_SEASON_08 | 文化祭1日目 | draft |
| EV_SEASON_09 | 文化祭2日目・後夜祭 | draft |
| EV_SEASON_11 | クリスマス会 | draft |

既存513件と試作稿13件でイベント定義は526件。行き先D01〜D05の恋愛・友情各1本は定型短景の台詞パック。好みタグ `active`・`sea` は暫定値。表情5状態×2方式、既存の中立、背景5点は試作に使用した。以下は前回の試作稿に対する yomiyasu verify の記録。 [推敲記録](story_review/C05_rc2/verify.log) [素材QA](run11_art_qa.md)

```text
yomiyasu-check: executed via=verify run=20261118T115242Z-492ac55e attempt=1 final=sha256:f2d84e8daed6 mode=rewrite doc_type=script checks=lint,diff meaning_risk=0 replay=skipped
```

## 自動検査と通常コマンド到達

継承オプションなしで `python3 tools/run_checks.py` を実行した。 [全段階の実行ログ](run11_checks.log) [段階別の詳細](../checks_in_progress.json)

<!-- BEGIN RUN_CHECKS_RESULT -->
実行スナップショット `2264ea7f681795eeb07861f632565cb39c6cdc1191984ca3df1ed7b0e3e0a570`。
29段階中 14 PASS、1 FAIL。確定済みは15段階。後続段階の結果を待っている。

| 段階 | 結果 | 終了コード |
|---|---|---:|
| `input_validation_run` | PASS | 0 |
| `data_sync_check` | PASS | 0 |
| `content_ledger` | PASS | 0 |
| `story_validation` | PASS | 0 |
| `youth_validation` | PASS | 0 |
| `expression_validation` | PASS | 0 |
| `m3_data_validation` | PASS | 0 |
| `m3_text_binding` | PASS | 0 |
| `godot_import` | PASS | 0 |
| `art_validation` | PASS | 0 |
| `art_tests` | PASS | 0 |
| `m1_tests` | PASS | 0 |
| `ui_tests` | PASS | 0 |
| `pc_tests` | FAIL | 1 |
| `m2_tests` | PASS | 0 |
| `m3_tests` | RUNNING | — |
| `youth_tests` | NOT_RUN | — |
| `migration_tests` | NOT_RUN | — |
| `youth_annual_swap` | NOT_RUN | — |
| `rc2_capture_preparation` | NOT_RUN | — |
| `m4_tests` | NOT_RUN | — |
| `m4_evidence` | NOT_RUN | — |
| `m4_capture_preparation` | NOT_RUN | — |
| `m4_2_capture_preparation` | NOT_RUN | — |
| `m4_3_capture_preparation` | NOT_RUN | — |
| `m4_4_capture_preparation` | NOT_RUN | — |
| `m3_capture_preparation` | NOT_RUN | — |
| `art_capture_preparation` | NOT_RUN | — |
| `rc_capture_preparation` | NOT_RUN | — |

### C05の通常コマンド到達

| ケース | 到達・検査結果 | 通常コマンド数 |
|---|---|---:|
| `friendship` | 友情。結末 `EN_C05_F_SUCCESS_T2_P1`。 DATE 2件、BUDDY 3件、文化祭連続 Y1-10-18。 保存往復 PASS。 | 1896 |
| `no_route` | ルート未選択。結末 `EN_TEAM_NORMAL_T2_none`。 保存往復 PASS。 | 1799 |
| `romance` | 恋愛。結末 `EN_C05_R_SUCCESS_T2_P1`。 DATE 2件、LOVER 3件、文化祭連続 Y1-10-18。 保存往復 PASS。 | 1900 |
| `unready_control` | 条件未達の対照。告白イベント Y1-11-01。 | 1156 |

[個別実行ログ](youth_runner.log) [到達データ](youth_runner.json)

年間スワップ比較は4計画すべて終了し、選手・夏成績・大会・競技記録・年度・競技乱数・描画乱数のハッシュが一致。恋人期間3本も読了した。 [比較結果](annual_swap.json)

PC回帰は1920×1080で肖像幅の10アサーションが失敗した。既存テストは358px以下を期待し、Run 11のワイド表示は420pxを指定している。 [PC回帰ログ](../pc_tests.log)

420pxを上限にした個別診断では403項目が通過した。主検査のPC段階はFAILのまま保持した。 [診断ログ](run11_pc_wide_diagnostic.log)

中断前の `youth_tests` は終了コード124。試行は旧600秒枠で、現行ランナーは7200秒枠。診断で通常コマンドと日付が先へ進んだことを確認した。初回の再試行で `ui_tests` にも600秒打切りがあり、UI／PC検査を2400秒枠にした。M2の条件テストは現行の `queue_fixed` に接続した。 [中断前](run11_checks_interrupted.log) [再試行](run11_checks_first_retry.log)
<!-- END RUN_CHECKS_RESULT -->

## セーブ移行

RC1実セーブ42件を `reports/run9_start/reports/m4_capture_RT*.json` から特定した。保全台帳記載のSHA-256と42件すべて一致。 [実セーブの一覧と照合](run11_real_saves.json)

<!-- BEGIN MIGRATION_RESULT -->
個別実行は **PASS、48件**（RC1実セーブ42件＋C05合成6件）。旧状態の値と乱数、schema 4の再保存・再読込、旧バイトを保持する `.v3.bak` とSHA-256を照合した。合成保存には会話中、日次結果、試合中、保留キュー、10/17の告白条件成立、初日を含む。対応外の版・本文版を拒否し元バイトを保持する試験も通過した。 [移行試験ログ](migration_runner.log) [ケース一覧](migration_runner.json)
<!-- END MIGRATION_RESULT -->

現行ソースで30日再生をやり直した。決定的ボットが作成したRC1のC05セーブを両版で読み、day 110〜140を125通常コマンドで進めた。コマンド列のSHA-256と選手、夏成績、大会、競技記録、年度、競技／描画乱数のハッシュが一致した。 [現行ソースのRC1／RC2再生比較](run11_migration_replay_final.json)

## 実描画と環境

390×844、1280×720、1920×1080で撮影フィクスチャ19状態の構造準備を通過。RC1と同じXvfb方式で再試行し、待受ソケットを作成できずGodotは表示に接続できなかった。終了コード1、実描画PNG0枚。**実描画は司令塔へ引き継ぎ**。 [撮影対象・手順](run11_visual_handoff.md) [構造準備](captures/preparation.json) [描画ログ](captures/rendering.log)

## 設計 §(h) との照合と残件

- §h.2の画面⑨はRun 12対象。元プロンプトの移行結果確認の指定に従い、保存画面に旧形式と移行結果の表示を最小限追加した。画面全体の刷新とプロフィールschema 2はRun 12。
- §h.3の「頭部全置換」に対応する比較素材は、素材QAで先行生成された全身編集版。顔パッチ版も切替可能。既定に全身編集版を採用し、最終決定は見た目承認で行う。
- §h.4の撮影表は18状態。旧形式と移行後を別フレームにして19状態を準備した。
- §i.4の通常交流の疲労は設計値＋2に対し、RC1の `visit_C05` は＋1。既存仕様を維持したため、任意の計画で主人公疲労の一致を保証する範囲には及ばない。比較は所定の計画と競技状態に限る。 [実装判断](../../docs/DECISIONS.md)
- 保管された元プロンプト末尾には切り詰め表示がある。納品項目は再開時の発注と設計 §h.4 から照合した。

**未検証**　実描画と利用者の承認、ブラウザ内の起動・保存・操作、実機タッチ、Windows実機、端末性能。Muse Browserが起動時に環境のドメインポリシーで停止した。 [ブラウザログ](run11_browser_probe.log)

**未制作**　C05の任意個別CG、全員共通CG・残り23名分の表情と青春原稿、追加背景（D06／D08の専用背景を含む）、BGM／SE、Run 12の残り画面と音基盤、全面月間カレンダー。D10〜D12の追加は承認事項。完成原稿と最終素材の検収は後続ランで行う。
