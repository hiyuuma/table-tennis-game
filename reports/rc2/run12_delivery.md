# Run 12 納品報告

対象は [RC2台帳のRun 12](../../docs/RC2_LEDGER.md) と [発注書](codex-run12-prompt.md)。実装の主コミットは `b345c83`、固定実行ボタンの最終修正は `7a5b3f5`。

## 実装

- ADVは全イベント共通の全画面表示。背景のcover・切替フェード、切り抜き優先の立ち絵、最大3名の配置と発話者の明度、入退場と120msの表情切替を追加。桜には提供済みの基本＋5表情を使用。
- 画面下端に名前・本文・送り待ちを表示し、選択肢を中央に配置。文字送り、オート、既読のみ／全てのスキップ、既読つきバックログ、UI非表示、保存・読込と設定への導線を追加。
- タイトルに保存枠の概要と各入口、ホームに週・月カレンダー、計画に行動と練習の独立入力および固定の実行ボタン、試合に得点帯と奥義カットインを追加。既存の打球計算と声援のコマンドを使用。
- ギャラリーは既読プロフィールから回想を組み立て、通常のADV基盤で再生。CGのロックと全画面閲覧、人物と音楽のタブを用意。
- BGMとSEのバス、BGM切替フェード、音量・ミュート設定の永続化を追加。音源は設計のID名で `game/assets/audio/` に配置する接続とした。
- Schema 3→4移行は候補を検証後、元ファイルと `.v3.bak` のSHA-256を照合してから保存を切り替える。読み戻したRC1の状態・スナップショットを既存の移行契約で扱う。

全画面ADVへの変更と廃止した旧幅仕様は [DESIGN_V2 §e.6 / §e.12](../../docs/DESIGN_V2.md#e6--adv会話) に差分メモを記載。立ち絵は会話順の直近3名を基本に配置する。対話中の除外・登場指定を加えるデータ変更は今回の範囲外。既存フォントを新しい画面文言と送りマーカーに合わせて再サブセット化した。

## m3の切り分け

`godot --headless --path game --script res://tests/m3_runner.gd -- --pattern=normal` を通常年度、seed 20261111で実行。修正前は、プロフィールの検証・ネイティブ保存・完全復元の3件がFAIL。原稿本文1行の後に桜の差し込みが入る `EV_SEASON_08`、`EV_SEASON_09`、`EV_SEASON_11` の3記録が検証エラーになった。ゲーム状態の年間保存は成功した。再現ログは [修正前](run12_m3_before.log)。

`Story.rendered_lines()` が追加する原稿定義済みの差し込みを `Profile.valid_lines()` が照合できなかった。回想の本文検証に差し込みの候補を追加し、成績差分まで一致する場合に受け入れるよう修正した。同じ再現コマンドで **PASS 21件**。 [修正後ログ](run12_verification/m3_normal_after.log)

通し検査の `m3_tests` も **1,835件PASS**。 [M3全件ログ](run12_verification/m3_tests.log)

## 検証状況

- 先行スイートは全段階完了前に実装へ進んだため、先行フェーズの29段階完走条件は未達。途中結果は [先行ログ](run12_preflight_checks.json)。この時点の FAIL は本文台帳のソース結合と、提供された切り抜き6枚が素材台帳未登録だったことによるファイル一覧の不一致。統合後に台帳を更新し再試験。
- PC個別は **PASS 463件**。旧パネル幅の2検査を、ビューポート全面、下端メッセージ、cover、中央選択肢の4検査へ置換。 [最終版PCログ](run12_verification/pc_tests.log)
- **実描画PASS 30枚**。1920×1080、1280×720、390×844それぞれで夕の体育館＋桜（照れ・喜び）、3人配置、中央選択肢、バックログ、タイトル・ホーム・計画・試合・ギャラリーを撮影。全PNGの寸法とSHA-256を確認した。 [撮影一覧](captures_run12/rendering.json)
- **ADV操作と設定の個別検査PASS 14件**。通常起動、文字送り、オート、未読のスキップ制限、バックログ、UI非表示、保存画面からの復帰、回想の状態不変、設定と音声バスをヘッドレスで確認。 [操作ログ](run12_verification/ui_probe.log)
- **移行個別PASS 48ケース**。うちRC1の実保存42件、残り6件は冒頭・会話・試合・保留等の条件。変換前のSHA-256、`.v3.bak`、変換後の保存再読込を照合した。 [移行ログ](run12_verification/migration.log) [ケース詳細](run12_verification/migration.json)
- **youth個別PASS**。通常コマンドで桜の恋愛（1,900コマンド）、友情（1,896）、ルート未選択（1,799）が年度末に到達。恋人・相棒期間を各3本、恋愛・友情のおでかけ固有イベントを各2本読了。未達条件の対照ケースは11月1日の告白イベントまで到達。 [youthログ](run12_verification/youth.log) [到達記録](run12_verification/youth.json)

追加操作検査で、同一フレームの再描画時に固定実行ボタンの親を再度取り外すエラーを再現した。参照を解放予約と同時に消去する修正を統合した。固定ボタンから会話へ進む操作と全スキップを含む19件が、修正版の独立環境でエラーなしでPASSした。 [操作ログ](run12_verification/ui_footer_probe.log)

起動時のソースは `e25e9f2`。M3の実行中に、検証済みの固定ボタン修正1行を統合した。M3までの工程は修正前、以降は修正後。ドメインとデータに差分はない。変更直前の段階・ソースハッシュと独立検査結果を保存した。 [変更直前のチェックポイント](run12_verification/checks_before_footer.json)

## 通し検査

2026-11-19 17:20 JST に全29段階が完走。**25 PASS / 4 FAIL**。続行コマンドは python3 tools/run_checks.py --resume。再開時に game、data、tools の各ファイルのSHA-256がチェックポイントと一致した。完了済み20段階の結果を引き継ぎ、残り9段階を実行した。 [最終結果](../checks.json) [継続発注書](codex-run12-resume-prompt.md) [第2回再開ログ](run12_checks_resume2.log)

m4_tests は **40,250件PASS**。通常年度42経路中30件は保存済みの最終章から年度末まで再照合し、12件は現行ソースと実行時ハッシュが異なる旧証跡しかなかったため、年度を通して実行した。両校全国不出場の18経路と条件検査も実行した。m4_evidence は M2 と M4 の記録を現行本文と照合し、48系統の年度末読了を確認した。 [M4ログ](../m4_tests.log) [全48系統の照合](../m4_4_all_48_routes.json)

撮影準備7段階のうちM4の4段階は、各バッチ先頭の恋愛最終章で390×844の立ち絵が画面幅を越えたためFAIL。影響したケースはRT02_R・RT09_R・RT16_R・RT21_R。同じ保存を使ったヘッドレス診断で、登場アニメーション完了後に左端が -139.4 px へ移動する挙動を確認した。レイアウト確定前の position.x を移動先の計算に使っており、演出簡略時は画面内に収まる。今回は検証結果を確定し、この表示不具合は未修正として記録した。 [M4準備ログ](../capture_m4_preparation.log) [M4-2準備ログ](../capture_m4_2_preparation.log) [M4-3準備ログ](../capture_m4_3_preparation.log) [M4-4準備ログ](../capture_m4_4_preparation.log) [座標の診断ログ](run12_verification/cast_bounds_probe.log)

撮影準備はヘッドレスの構造検査。実描画の証跡は上の検証状況に記載した30枚。M4完走時に afb61a5 を作成し、証跡照合と撮影準備を終えて d572a70 に最終出力を収録した。

| 段階 | 結果 | 出所 |
|---|---|---|
| input_validation_run | PASS（終了コード 0） | 既存チェックポイント |
| data_sync_check | PASS（終了コード 0） | 既存チェックポイント |
| content_ledger | PASS（終了コード 0） | 既存チェックポイント |
| story_validation | PASS（終了コード 0） | 既存チェックポイント |
| youth_validation | PASS（終了コード 0） | 既存チェックポイント |
| expression_validation | PASS（終了コード 0） | 既存チェックポイント |
| m3_data_validation | PASS（終了コード 0） | 既存チェックポイント |
| m3_text_binding | PASS（終了コード 0） | 既存チェックポイント |
| godot_import | PASS（終了コード 0） | 既存チェックポイント |
| art_validation | PASS（終了コード 0） | 既存チェックポイント |
| art_tests | PASS（終了コード 0） | 既存チェックポイント |
| m1_tests | PASS（終了コード 0） | 既存チェックポイント |
| ui_tests | PASS（終了コード 0） | 既存チェックポイント |
| pc_tests | PASS（終了コード 0） | 既存チェックポイント |
| m2_tests | PASS（終了コード 0） | 既存チェックポイント |
| m3_tests | PASS（終了コード 0） | 既存チェックポイント |
| youth_tests | PASS（終了コード 0） | 既存チェックポイント |
| migration_tests | PASS（終了コード 0） | 既存チェックポイント |
| youth_annual_swap | PASS（終了コード 0） | 既存チェックポイント |
| rc2_capture_preparation | PASS（終了コード 0） | 既存チェックポイント |
| m4_tests | PASS（終了コード 0） | 第2回再開で実行 |
| m4_evidence | PASS（終了コード 0） | 第2回再開で実行 |
| m4_capture_preparation | FAIL（終了コード 1） | 第2回再開で実行 |
| m4_2_capture_preparation | FAIL（終了コード 1） | 第2回再開で実行 |
| m4_3_capture_preparation | FAIL（終了コード 1） | 第2回再開で実行 |
| m4_4_capture_preparation | FAIL（終了コード 1） | 第2回再開で実行 |
| m3_capture_preparation | PASS（終了コード 0） | 第2回再開で実行 |
| art_capture_preparation | PASS（終了コード 0） | 第2回再開で実行 |
| rc_capture_preparation | PASS（終了コード 0） | 第2回再開で実行 |

## 残工程

Run 13〜16のシナリオ量産、切り抜きが揃うまでの他人物フォールバック、Run 17の共通CG・完成音源・奥義別モチーフ。音量のUIとバスは検査対象に含めるが、音源を入れた状態の聴取とクロスフェードの確認は素材統合時に必要。Web配布ビルド、Windows実機とスマートフォン実機の操作はこの報告の検証対象外。
