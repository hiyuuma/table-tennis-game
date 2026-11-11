# 第1ランの最終状態

更新: 2026-11-11 UTC。実装・共有API・検証・統合責任者はCodex。全ファイルを単独で担当し、委任・マージ待ちはない。対象はM0とM1。公衆公開・push・新規支出は行っていない。

## ゲート判定

| 段階・条件 | 結果 | 証拠と限界 |
|---|---|---|
| M0 入力数・ID・環境の利用可否 | PASS（完了） | 人物30、対象24、48系統、53関係、24奥義所有者、24成果基準。`reports/input_validation.json`、`reports/environment.json` |
| M1 独立入力と1週間の日次、二重実行防止 | PASS | 日次前後全状態、コマンド再送・古いrevision、7日分の合法操作、合成ポインター操作 |
| M1 デュース・3ゲーム先取・声援CP | PASS | 得点・サーブ・第5ゲーム境界、CP不足・対象・間隔・効果期限・重複・タイムアウト |
| M1 決定性と保存復帰 | PASS | seed 4351の同一コマンドを1/4/100件単位で送信、17得点後のJSON復元、全状態とハッシュ一致。追加12seedも確認 |
| M1 T/P・出場状態の記録分離 | PASS（記録API） | 合成した合法根拠によるT/P独立性と8/31固定の検査。24名の人物別成果判定器・年間到達の検査ではない |
| M1 最小UIとWeb生成 | 実装済み・構造検査PASS | 日本語5画面＋部員・保存、仮図形素材。UI91状態/437 assertions、単一スレッドWeb書出しexit 0 |
| M1 動作画面の目視証拠 | BLOCKED | ブラウザポリシー・HTTP待受・X11の制限で実描画を確認できない |
| **M1総合** | **保留** | 計算上のゲートは満たした。docs/05が要求する動作画面の目視証拠が未取得のため、M1全項目完了とはしない |
| M2 | 未着手 | M1総合ゲート通過前なので、任意のM2下準備へ進んでいない |

## 実ファイルと実装範囲

- `game/project.godot`、`game/export_presets.cfg`、`game/scenes/main.tscn`: Godot 4.7.2 / GDScript / Compatibility / Web単一スレッド。
- `tools/sync_data.py`、`game/content/master/`: `data/`を正として12個の生成JSONへ変換。ハッシュと再生成一致を検証。氏名で結合しない。365日カレンダーと48系統の参照・連絡経路の下地を含む。
- `game/src/domain/`: 状態、日次、成長、Park-Miller乱数、得点・サーブ、CP、T/P記録を分割。24名のG・奥義課題・交際状態と夏のT/P、秋冬記録は別領域。コーチの指導効果は恋愛状態を参照しない。
- `game/src/application/game_session.gd`: ID・日付・revision付き原子的コマンド。無効入力は元状態を保持し、連打・再送は重複適用しない。
- `game/src/infrastructure/`: マスター読込み、保存状態の型・範囲・ID・版検証、2MB上限、手動20枠/auto3枠/quick API、前世代・破損元の保持、全精度JSON。
- `game/src/ui/`: ホーム、主人公行動、チーム練習、試合、結果、部員、保存。休日2行動＋夜、12名の個別重点・休養、7日予約・前日複製、声援選択中の停止、通常/2倍/4倍/残り自動計算。文字拡大、縦スクロール。打球を直接操作しない。
- 4/1〜4/7のみプレイ可能。最終日に青木桜C05と桐谷茜C14の練習試合。実際の対戦者だけに記録し、練習試合をT/Pへ算入しない。7日完了後は保存・部員確認・新規開始ができる。
- `game/src/ui/court_view.gd`、`game/assets/ASSET_MANIFEST.json`: 体育館・卓球台・2名をコードで描く仮素材。画面にも仮素材と表示。正式人物絵に算入しない。
- `game/assets/fonts/ClubSans.otf`、`LICENSE.txt`: 日本語フォントとOFL。文言/正データの字形包含を確認。
- `game/README.md`: コマンドAPI、状態境界、T/P記録APIの範囲、後続変更の契約。
- `release/table-tennis-m1-web.zip`、`release/README.md`: 配布候補と操作説明。`tools/package_source.py`でソース・証拠を `release/table-tennis-m1-source.zip` に梱包済み。ゲーム・データ・試験・素材72ファイルの検証済み版との一致、およびZIP整合性はPASS。公開はしていない。

## 検証済み

`python3 tools/run_checks.py` は入力検査、生成物一致、Godot import、コア試験、UI試験を順に実行し全PASS。コアは10分類・**1,884 assertions / failures 0**、UIは**91状態・437 assertions / failures 0**。詳細は `reports/m1_tests.log`・`.json`、`reports/ui_tests.log`・`.json`、`reports/checks.json`。

UIは360×800、390×844、430×932、1280×720、844×390を標準文字と拡大文字で検査。SubViewportの実Controlに合成ポインター入力を送り、7日と試合・声援を操作した。本文16相当以上・操作域44相当以上・横あふれなしを構造検査した。これはブラウザ画面や実タッチの検査ではない。

テスト済みソースのハッシュ集約は `81ce14d82986530e7edb492a4143533e99f74457b80f6aa95ff10298e90a6601`。コミットが作れないため `reports/checks.json` のファイル別SHA256で版を特定する。最終梱包はゲーム・データ・試験・素材がこの版から変わっていないことを照合し、`reports/source_archive.json`へ記録する。後から更新したのは文書・環境確認・梱包手順で、テスト済みゲームロジックは変更していない。

Web書出しはPASS、exit 0。展開ファイル合計40,716,239 bytes、Web ZIP 10,839,179 bytes、SHA256 `6e7fe445e26a961c054201649d6d2561b36739b5f02fa0608597e1cefe069349`。`reports/web_export.json`に本体コマンド・テンプレート・各ファイルの版を記録した。

字形欠落0、フォント再生成2回のSHA256一致、テーマ色8組の最低コントラスト5.32以上を確認。`reports/font_check.json`、`font_reproducibility.log`、`contrast_check.json`。UIスキルのスキャナーはGDScript非対応で対象0ファイルだったので、`ui_style_scan.log`を合格証拠には使わない。

## 未検証・阻害要因

実描画・字形の目視・スクリーンショット、HTTP経由のWeb起動、ブラウザ保存の永続性と再起動、Webでの外部JSON入出力、容量不足、iPhone/Androidの実タッチ・セーフエリア・キーボード、ブラウザ速度差、FPS・応答時間・オフライン通信検査は未実施。`docs/ENVIRONMENT.md`に実測した制約とコマンドを記載した。

ブラウザは `Hatch WebGL domain policy is required for browser startup` でexit 13、HTTP待受は `Operation not permitted`、X11表示も不可。環境制約を迂回していない。import/exportにTCP待受エラーが残るが、最終スクリプトコンパイルエラーは0。実行したロジック検査で既知の失敗はない。実描画の不具合が無いとはまだ判定できない。

**ローカルコミット未実施**: `git add -- .gitignore` が `.git/index.lock: Read-only file system` でexit 128。本実行環境では `.git` が読み取り専用。Gitメタデータを迂回せず、ソースとログを保存して終了する。pushはしていない。書込みを許された通常のシェルから次を実行する（本ランでは未実行）:

```bash
git add -- .
git commit -m "Implement M0 environment checks and M1 Godot training match prototype"
```

## 未制作・未実装

完成シナリオ0系統、固有最終章0本。入力の48件のoutlineを完成本文として数えない。384イベント設計単位、全48系統、告白・友情の選択と成立、24固有奥義の習得/発動、全24成果目標の自動判定、他校の年間AI、マネ支援、公式大会/団体/ダブルス/オーダー、4月〜翌3月の実進行、引退・卒業、回想・周回・既読、イベント優先/保留/期限は後続。quick保存はAPIのみ。正式な30名絵・24名立ち絵と6表情以上・背景CG・24奥義絵・BGM/SEは未制作。

M1にあるC05との短い練習振り返りは操作用の小規模共通行動であり、完成した個別物語ではない。48系統の構造検査、夏のT/Pへ直接投入した合成根拠、空のイベント保存領域を、年間実到達や会話保存の検証と混同しない。

## 次に実行する3件

1. 描画とHTTPが許可された環境で `release/README.md` に従いWebを起動し、5主要画面と狭幅のスクリーンショット、7日＋声援＋保存復帰を記録する。担当: 次回Codex、対象: `game/src/ui/`、`reports/`。M1総合ゲートの残証拠を埋める。
2. ブラウザ保存の再起動・外部JSON往復・破損時復元を確認し、結果を台帳へ反映する。書込み可能なGit環境で上記ローカルコミットも完了する。担当: 統合責任者、対象: `game/src/infrastructure/`、`docs/`、`reports/`、`.git`。
3. M1総合PASS後、C05・C14・C24を対象にM2のイベント形式、各恋愛/友情、他校・マネの成果判定と奥義を実装する。担当: 次回統合責任者、対象: `data/`、`game/content/story/`（未作成）、domain。全24名・48系統等の核は維持する。

新しい仕様決定を求める保留事項はない。必要なのは実描画・Git書込みが許可された実行環境での残検証とコミットである。
