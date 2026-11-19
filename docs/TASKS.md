# 第9ラン RC1 作業台帳（最終）

CodexがUI・PC操作・期限通知・検査・梱包・共有設定と最終統合を担当。Museが撮影検収とコミットを担当。委任なし。旧台帳はreports/run9_start/docs/TASKS.mdに保持。

| 作業 | 状態 | 証拠・判断 |
|---|---|---|
| PCワイド配置・ホーム・3解像度への再配置 | 実装済み・構造PASS | ui_tests / pc_tests / capture_rc_preparation。実描画は未完 |
| キー/マウス・フォーカス/スクロール | 実装済み・合成入力PASS | pc_tests403項目。OS実操作は未検証 |
| 期限切れの専用通知 | 解消 | FR07/FR32・AC07/AC32/AC33。期限3日前/終了理由/次の操作を表示 |
| quick・保留自動保存・球の動き停止 | 実装/検査済み | schema/ゲーム計算を変更せず既存処理へ接続 |
| 本文・件数・原画・保存互換 | 維持/検証済み | 30/24/48/53/24/513、167保護ファイル、旧実セーブ42件 |
| 全23段階チェック | 23/23 PASS、最終再開は14段階保持＋9段階実行 | run9_checks_execution.json、run9_restart_1/2。フル開始後の再起動を記録 |
| 全48系統の年度到達 | 本ラン通算で48/48 PASS | M2 6＋M4 42。再開時M4 35件を実保存から再照合、7件を新規実行。条件注入を含めない |
| 他校10名の両校不出場R/F | 20/20年度PASS | m4_independent_paths + run9_independent。C14は補足2年度15検査 |
| 576名目T/P枠の到達分類 | PARTIAL | 68枠実到達、508 UNRESOLVED。本文未制作0、全有効分岐の証明未完 |
| RC撮影構造準備 | 80/80 PASS | 390=29、1280=27、1920=24。旧撮影群140状態も再準備 |
| RC/配布Linux実撮影・目視 | BLOCKED_ENVIRONMENT | PNG0。run9_visual_handoff.mdへ全対象/手順。司令塔が引継ぐ |
| Windows/Linux/Web RC・PCK照合 | PASS | native_export.json / web_export.json。Windows主成果物 |
| Linux ZIP展開後単体起動 | headless PASS | run9_linux_standalone.json。ホーム実ピクセルは未検証 |
| ソース一式・4成果物ハッシュ | 最終manifestを正とする | source_archive.json / run9_release_manifest.json。ZIP自己参照を除外 |
| FR35/AC39の74個別対応 | 対応表完了、対象外0 | FR31PASS/3PARTIAL/1BLOCKED、AC32PASS/3PARTIAL/4BLOCKED |
| Windows実機・ブラウザ・実タッチ・性能 | 未検証 | 原要件を維持。必要環境の確認はSTATE参照 |
| 表情差分・他背景・CG・専用奥義演出・BGM/SE | 未制作 | 原要件の削減なし。production31点と全素材完成を区別 |
| コミット/push/公開/課金 | 実施せず | コミットはMuse |

ローカルRCと全環境検収済みの製品完成を区別する。残課題の全リストはSTATE、検証範囲はTRACEABILITY、引継ぎはrun9_delivery.md。

## Run 11 RC2 C05

| 項目 | 状態 |
|---|---|
| 青春マスター・固定行事・おでかけ・恋人／相棒期間 | C05の試作を統合 |
| schema 3 → 4 | 実装。保全済みRC1実セーブと合成状態を別々に検査 |
| 3画面の構造準備 | 390×844、1280×720、1920×1080 |
| 実描画と目視 | Xvfb環境で起動不可。Museの撮影・目視待ち |
| 見た目承認／Run 12 | ゲート保留 |
| 最終ゲームソースの再書き出し | Web／Linuxとヘッドレス起動を確認。ブラウザ内は未検証 |
| 自動検査 | 継承なしの段階別結果は `reports/rc2/run11_delivery.md` |

### Run 12 — 先行検証

Codex担当。PCの肖像幅検査を全画面・背景・下端メッセージ・中央選択肢へ置換。回想検証で本文と成績差分の間に入る原稿定義済みの差し込みを照合する。

### Run 12 — 画面基盤と保存の統合

全画面ADVと回想再生、タイトル、月・週カレンダー、行動と練習の統合画面、試合の得点帯、ギャラリー、設定と音チャンネルを統合。旧保存は変換候補の検証後に退避し、元データと退避のSHA-256を照合する。3解像度撮影と通し検査を継続。

### Run 12 — 検証中

ソース b345c83 で実描画と回帰を実行中。通常年度m3の3件を再現し、修正後21件PASS。PC個別463件PASS。残る通し検査・個別到達・証拠の確定は reports/rc2/run12_delivery.md に集約。

### Run 12 — 個別検証確定

最新実装は7a5b3f5。3解像度30枚、移行48件、youth年度、PC 463件・UI 1,131件、追加操作19件がPASS。通し検査は開始時ソースe25e9f2からM3実行中に固定実行ボタンの参照解放を1行修正し、影響するUIとPCを最終版で再検証。段階の出所と次の検証は reports/rc2/run12_delivery.md を参照。

### Run 12 — M4完走時のチェックポイント

m4_testsはPASS。証跡を先にコミットし、その後に m4_evidence と撮影準備7段階を実行する。 [M4ログ](../reports/m4_tests.log)

### Run 12 — 最終スイートと納品報告の確定

Run 12の証跡照合と撮影準備を含む最終スイートは25 PASS / 4 FAIL。納品報告を確定した。M4の撮影準備4段階で検出した390×844の立ち絵座標の修正・対象検査は未完。次の計画はRun 13〜16のシナリオ量産、Run 17の素材統合、Run 18の検収・梱包。 [RC2台帳](RC2_LEDGER.md)


## RC2 C05 制服立ち絵

Codex担当のC05制服立ち絵の生成・指定先へのコピー・ファイル照合が完了。 [C05_uniform_codex.png](../reports/rc2/redesign/C05_uniform_codex.png)


## RC2 海沿いの通学路背景

Codex担当の通学路背景の生成・指定先へのコピー・ファイル照合が完了。 [BG_SCHOOLROAD_codex.png](../reports/rc2/redesign/BG_SCHOOLROAD_codex.png)


## RC2 C05 制服立ち絵候補

Codex担当のC05制服立ち絵候補1点の生成と指定先へのコピーは完了。元PNGとのバイト一致を確認した。 [確認用 PNG](../reports/rc2/redesign/C05_uniform_images26.png)

## RC2 C02〜C04 立ち絵更新

Codex担当の C02 制服・競技服、C03 制服、C04 制服の生成と指定先へのコピーが完了。


## RC2立ち絵4点（2026-11-19）

C05の競技服、C06の制服と競技服、C07の制服の制作・配置を完了。ゲーム内での読み込みと表示確認は未実施。

## RC2 C03・C04・C07競技服とC08制服

指定4点の画像生成、配置、目視確認を完了。ゲーム内での表示確認は未実施。


## RC2 立ち絵4点（2026-11-19）

C08_SPORT、C09_UNIFORM、C09_SPORT、C10_UNIFORM の制作・配置・ファイル検証が完了。ゲーム内表示の確認は未実施。


## RC2 C10競技服・C11制服と競技服・C12制服（2026-11-19）

指定4点の生成・配置・ファイル確認が完了。ゲーム内での読み込みと表示の確認は未実施。

## RC2 立ち絵追加

- 依頼分4枚の生成、指定先へのコピー、目視とPNG整合性の確認を完了。ゲーム内表示と配布条件は未確認。


## 2026-11-19 夕凪高校の立ち絵

C14・C15の立ち絵を制服、卓球ウェアの順に1点ずつ生成・配置し、4点の寸法とファイルサイズを確認した。

## RC2 花篝の立ち絵 C16・C17

- 制作・配置済み。C16とC17の各 `_UNIFORM.png`・`_SPORT.png` を `game/assets/v2/portraits/` に保存。
- ゲーム内表示は未検証。

## 2026-11-19 C18・C19 立ち絵

C18・C19 の立ち絵4点の生成・配置は完了。ゲーム内表示は未確認。


## 2026-11-19 C20・C21 立ち絵

C20・C21の `_UNIFORM.png` と `_SPORT.png` は制作・配置済み。ゲーム内の表示確認は未実施。

## 2026-11-19 C22・C23 立ち絵

C22・C23の `_UNIFORM.png` と `_SPORT.png` は制作・配置済み。ゲーム内表示は未確認。


### RC2立ち絵4点

指定の立ち絵4点の生成・配置・PNGの読み込み確認を完了した。ゲーム内表示は未検証。

### RC2 立ち絵4点（2026-11-19）

- 配置・画像確認済み。対象は `C28_DEFAULT.png`、`C29_DEFAULT.png`、`C30_DEFAULT.png`、`C27_SPORT.png`。
- 未検証。Godotでのゲーム内表示。

## 2026-11-19 背景4点

- 制作・保存・画像確認済み。BG_SHIOKAZE_GYM、BG_SHIOKAZE_GYM_EVENING、BG_CLUBROOM、BG_CLASSROOM。
- ゲーム実行時の表示と配布条件は未確認。

## 2026-11-19 通学路・市民体育館・自宅居間・合宿体育館

制作・保存・画像確認済み。対象は BG_SCHOOLROAD、BG_COMMUNITY_HALL、BG_HOME_LIVING、BG_CAMP_GYM。ゲーム内表示は未検証。

## 2026-11-19 遠征宿・県大会・全国大会・春の校門

制作・保存・画像確認済み。対象は BG_INN_LOUNGE、BG_PREF_ARENA、BG_NATIONAL_ARENA、BG_SCHOOLGATE_SPRING。ゲーム内表示は未検証。

## 2026-11-19 C05・C06の競技立ち絵

C05・C06の競技立ち絵のロゴ除去、指定先への保存、画像確認を完了した。Godotでの表示は未検証。
