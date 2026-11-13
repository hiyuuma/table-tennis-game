# 第9ラン RC1 最終納品記録

ローカルRC1を梱包した。自動23段階すべてPASS。フル実行中の2度目の再起動後は、完了14段階を同一ソースで保持し、残り9段階を実行した。FR35/AC39全74項目の対応表を確定した。新RC実描画・Linuxホーム撮影は環境制限で未完のため司令塔へ引き継ぐ。Windows実機・ブラウザ・実機タッチは未検証であり、全要件/全環境検収済みの完成版とは報告しない。コミット・push・公開・課金はしていない。

## 変更ファイルと担当

Codexが以下のソース、関連記録と最終統合を担当。全変更/新規ファイル（生成証拠・旧記録の保管を含む）は [run9_changes.json](run9_changes.json)。ユーザーが置いたCODEX_RUN9_PROMPT.mdは元からのファイルとして除外した。

- `game/README.md`
- `game/project.godot`
- `game/src/ui/deadline_screen.gd`
- `game/src/ui/deadline_screen.gd.uid`
- `game/src/ui/home_screen.gd`
- `game/src/ui/main.gd`
- `game/src/ui/match_screen.gd`
- `game/src/ui/records_screen.gd`
- `game/src/ui/story_screen.gd`
- `game/tests/capture_rc.gd`
- `game/tests/capture_rc.gd.uid`
- `game/tests/pc_runner.gd`
- `game/tests/pc_runner.gd.uid`
- `game/tests/ui_runner.gd`
- `tools/capture_linux.py`
- `tools/capture_rc.py`
- `tools/export_native.py`
- `tools/export_web.py`
- `tools/finalize_rc.py`
- `tools/godot_pck_probe.gd`
- `tools/package_source.py`
- `tools/run_checks.py`

文書: README.md、docs/STATE.md、TASKS.md、TRACEABILITY.md、DECISIONS.md、ENVIRONMENT.md、release/README.md、README-windows.md、README-linux.md。証拠: run9_*、pc_tests、ui_tests、capture_rc_*、checks/全段階ログ、annual/playthrough/条件/撮影準備の再生成、native_export、web_export、source_archive、acceptance_results、verification_summary。本文・data・原画・ゲーム計算/保存コードは変更なし。

## PC最適化と期限通知

第8ラン1280×720イベント画像の横余白を根拠に、幅700以上を左320pxの肖像と右本文の2列へ変更。上端45%とcontainは維持。主領域最大1232px、ホームは場面と計画の2列＋画面リンク3列、狭幅は縦配置。既定1280×720、1920×1080でも実ウィンドウに応じて再配置する。390×844は構造検査で折返し・スクロール・44px以上の操作領域を確認し、目視は未完とする。

Enter/Spaceで本文送り・選択、Tab/矢印で移動、Esc/戻るで前画面/確認取消。キー長押し・二重送りを防ぎ、再描画時のフォーカス/スクロールと未確定計画を保持。TextEditとOptionButtonは独自入力と競合させない。Godot合成キー/マウスで同じ状態/RNGになることを確認した。quick枠を画面へ接続し、保留時もオート保存。「球の動きを止める」は描画だけに作用する。

期限通知は原要件3.5/7.2/9.1・FR07/FR32・AC07/AC32/AC33・QA16に含まれるため実装し、対象外にはしなかった。主要ルート9/30、友情見直し12/31、有限期限の保留会話を3日前から予告し、終了後は理由と続けられる操作を専用画面へ表示。完了済み/等価再配置は除外。通知は既存保存状態の読取りだけで、新しい保存キーも本文変更もない。

## FR/ACの結果

全74行に実装・検証段階・証拠・制限・最終判断を記録。未対応行/対象外0。FR:31 PASS、3 PARTIAL（25/34/35）、1 BLOCKED（31）。AC:32 PASS、3 PARTIAL（25/34/35）、4 BLOCKED（31/36/37/38）。[TRACEABILITY](../docs/TRACEABILITY.md) / [JSON](run9_traceability.json)を正とする。PASSは各行に記した範囲の判断であり、未検証環境を含む認証ではない。

元の分岐台帳は通常48例だけを結び528枠をUNRESOLVEDとする。追加不出場20例を [補足索引](run9_ending_reachability.json) で本文SHA/読了/結末IDと結合し、68名目T/P枠を確認した。残り508枠の有効/不可能分類は未完。条件fixtureを年間到達へ数えない。

## 自動検証

開始時の最初の実行は11PASS後のpc_tests中にユーザー申告のランタイム再起動で中断。旧チェックポイント/ログを [run9_restart_1](run9_restart_1/restart.json) に保持し、ソース完全一致を確認後、`python3 tools/run_checks.py` を最初から実行した。その後、M4で35系統（M2を含め通常41年度）完了時に2度目の再起動が発生した。完了14段階のログとソース、M4の年間記録/保存証拠を [run9_restart_2](run9_restart_2/restart.json) へ保全し、既存の `run_checks.py --resume` で続行した。最終再開では14段階を保持し、M4を含む残り9段階を実行。M4では完了35系統を実終章保存から再生して照合し、残り7年度と不出場18年度、全条件検査を実行した。第8ランのPASSを継承してはいない。各保持段階の理由は、ユーザー申告の再起動で中断した同一ソースの実行で既にPASSし、元ログSHAも一致したため。実行前後のソースは `cb3952a94c2a15835dadb7878b42511fa01d7f51c5ed28810f21bc0720c6416b` で一致する。

| 段階 | 結果 | 実行/保持・理由 | ログ |
|---|---|---|---|
| input_validation_run | PASS | 同一ソースの本ラン完了PASSを保持。再起動で中断したため、元ログSHA/ソースをrun9_restart_2で照合 | [reports/input_validation_run.log](input_validation_run.log) |
| data_sync_check | PASS | 同一ソースの本ラン完了PASSを保持。再起動で中断したため、元ログSHA/ソースをrun9_restart_2で照合 | [reports/data_sync_check.log](data_sync_check.log) |
| content_ledger | PASS | 同一ソースの本ラン完了PASSを保持。再起動で中断したため、元ログSHA/ソースをrun9_restart_2で照合 | [reports/content_ledger.log](content_ledger.log) |
| story_validation | PASS | 同一ソースの本ラン完了PASSを保持。再起動で中断したため、元ログSHA/ソースをrun9_restart_2で照合 | [reports/story_validation.log](story_validation.log) |
| m3_data_validation | PASS | 同一ソースの本ラン完了PASSを保持。再起動で中断したため、元ログSHA/ソースをrun9_restart_2で照合 | [reports/m3_data_validation.log](m3_data_validation.log) |
| m3_text_binding | PASS | 同一ソースの本ラン完了PASSを保持。再起動で中断したため、元ログSHA/ソースをrun9_restart_2で照合 | [reports/m3_text_binding.log](m3_text_binding.log) |
| godot_import | PASS | 同一ソースの本ラン完了PASSを保持。再起動で中断したため、元ログSHA/ソースをrun9_restart_2で照合 | [reports/godot_import.log](godot_import.log) |
| art_validation | PASS | 同一ソースの本ラン完了PASSを保持。再起動で中断したため、元ログSHA/ソースをrun9_restart_2で照合 | [reports/art_validation.log](art_validation.log) |
| art_tests | PASS | 同一ソースの本ラン完了PASSを保持。再起動で中断したため、元ログSHA/ソースをrun9_restart_2で照合 | [reports/art_tests.log](art_tests.log) |
| m1_tests | PASS | 同一ソースの本ラン完了PASSを保持。再起動で中断したため、元ログSHA/ソースをrun9_restart_2で照合 | [reports/m1_tests.log](m1_tests.log) |
| ui_tests | PASS | 同一ソースの本ラン完了PASSを保持。再起動で中断したため、元ログSHA/ソースをrun9_restart_2で照合 | [reports/ui_tests.log](ui_tests.log) |
| pc_tests | PASS | 同一ソースの本ラン完了PASSを保持。再起動で中断したため、元ログSHA/ソースをrun9_restart_2で照合 | [reports/pc_tests.log](pc_tests.log) |
| m2_tests | PASS | 同一ソースの本ラン完了PASSを保持。再起動で中断したため、元ログSHA/ソースをrun9_restart_2で照合 | [reports/m2_tests.log](m2_tests.log) |
| m3_tests | PASS | 同一ソースの本ラン完了PASSを保持。再起動で中断したため、元ログSHA/ソースをrun9_restart_2で照合 | [reports/m3_tests.log](m3_tests.log) |
| m4_tests | PASS | 再開実行。35年度を実保存再生で照合、7新規年度＋18不出場年度＋全条件 | [reports/m4_tests.log](m4_tests.log) |
| m4_evidence | PASS | 再開後に新規実行 | [reports/m4_evidence.log](m4_evidence.log) |
| m4_capture_preparation | PASS | 再開後に新規実行 | [reports/m4_capture_preparation.log](m4_capture_preparation.log) |
| m4_2_capture_preparation | PASS | 再開後に新規実行 | [reports/m4_2_capture_preparation.log](m4_2_capture_preparation.log) |
| m4_3_capture_preparation | PASS | 再開後に新規実行 | [reports/m4_3_capture_preparation.log](m4_3_capture_preparation.log) |
| m4_4_capture_preparation | PASS | 再開後に新規実行 | [reports/m4_4_capture_preparation.log](m4_4_capture_preparation.log) |
| m3_capture_preparation | PASS | 再開後に新規実行 | [reports/m3_capture_preparation.log](m3_capture_preparation.log) |
| art_capture_preparation | PASS | 再開後に新規実行 | [reports/art_capture_preparation.log](art_capture_preparation.log) |
| rc_capture_preparation | PASS | 再開後に新規実行 | [reports/rc_capture_preparation.log](rc_capture_preparation.log) |


M1 1887、UI 1131、PC 403、M2 1513、M3 1835、M4 40368、素材 108検査。M2の6＋M4の42で通常48年度。M4の最終保存台帳は168件で、再開時は早期保存105件を保持、35系統の年度末保存を再検査、残り7年度の28保存を新規実行した。保持したassertionは現回のM4検査数に加算していない。不出場18年度は再開後に新規実行。C14不出場R/Fは本ランの2度目の再起動前に補足2年度・15検査を完了し、同一ソースの証拠を保持。合わせて他校10名20例を確認した。保護167ファイルと開始時実セーブ42件はSHA一致/現版復元。30/24/48/53/24/513を保持。

## 描画検証の内訳

| 解像度 | RC構造準備 | 新PNG | 目視 |
|---|---:|---:|---|
| 390×844 | 29 PASS | 0 | 未実施 |
| 1280×720 | 27 PASS | 0 | 未実施 |
| 1920×1080 | 24 PASS | 0 | 未実施 |
| Linux配布版1280×720ホーム | ZIP展開後headless起動PASS | 0 | 未実施 |

RC計80状態: ホーム、C05/C14/C22/C24/C25の会話、選択、試合、記録、回想、年度末、新周回、期限。文字通常/大と必要なスクロール上下を含む。旧撮影群140状態もフル検査中に再準備した。ピクセルではなくGodot Controlの寸法/欠字検査。Xvfb待受ソケット作成不可、再起動後はImageMagick不足も確認。環境制限を回避せず、[全撮影対象と再実行手順](run9_visual_handoff.md) を司令塔へ残した。

## 成果物

| 成果物 | bytes | SHA-256 |
|---|---:|---|
| [release/table-tennis-run9-rc1-windows.zip](../release/table-tennis-run9-rc1-windows.zip) | 98,972,027 | `0d267946b708d5c04e30407ddf62caa73b9724e64b0fac28610b70bcdb470270` |
| [release/table-tennis-run9-rc1-linux.zip](../release/table-tennis-run9-rc1-linux.zip) | 89,449,287 | `8c304c5953656bce46200c95d186751ecd910f74c5b38b3561492545b562d9ac` |
| [release/table-tennis-run9-rc1-web.zip](../release/table-tennis-run9-rc1-web.zip) | 71,367,773 | `f3bd782026e575a1dc31212e1f930c8f6f9e57f709233908bc6d869611b7c9b2` |
| [release/table-tennis-run9-rc1-source.zip](../release/table-tennis-run9-rc1-source.zip) | [source_archive.json](source_archive.json)のbytes | 同ファイルのsha256（自己参照回避のためZIP外） |


Windowsはexe＋PCKと起動/保存/既知制限を記したREADMEを同梱。Linux/Webは従来形式、ソースは元要件・本文・素材・ツール・全証拠/記録を含む。各実PCKでproduction31画像の寸法/復号ピクセルSHA、人物30・対象24・ルート48・関係53・奥義24・イベント513、日次→会話・schema3保存往復を照合。ZIPエントリーと生成物のSHAも一致。Linux配布exeは独立にheadless起動PASS、Windows実機起動やブラウザ実行とは区別する。

ソースZIPのサイズ/SHAと全エントリー照合は [source_archive.json](source_archive.json)、4成果物の最終統合は [run9_release_manifest.json](run9_release_manifest.json)。双方をZIP外に置き、自己参照を避ける。配布先での照合用に [SHA256SUMS](../release/SHA256SUMS-run9-rc1.txt) と [内容照合](../release/CONTENTS-run9-rc1.json) も置く。最新ソースZIPは本記録を含む。

## 残課題の全リスト

- 新RCの実描画/目視: 390×844・1280×720・1920×1080の80状態とLinux配布版ホーム1状態。Xvfb待受ソケット制限、新環境のImageMagick不足。FR31/AC31/AC36、FR35/AC35の視認性は未検証。司令塔へ撮影手順/一覧を引継ぎ。
- Windows実機の初回起動・保存/復帰・OS上のキー/マウス操作、DPI/解像度変更。Windows PCK検査のPASSでは代用しない。
- 実ブラウザ起動、通信断、未取得素材時、保存永続性、容量不足、再起動/移行、実通信監視。AC38はBLOCKED。
- iPhone/Android等の実機タッチ、Safariの表示/セーフエリア/縦スクロール/キーボード共存。OS入力は合成入力のPASSで代用しない。
- 基準端末で通常操作100回・日次30日・試合10件の応答/FPS/初期取得量。AC37はBLOCKED。Web無圧縮生成物105,086,622 bytes、50MB目標への圧縮/分割と実転送量検証は未実施。
- FR25/AC25: 576名目T/P枠の本文は定義済み。通常48例＋不出場20例の68枠を実到達確認したが、残る508枠は有効/不可能の分類がUNRESOLVED。未到達を不可能と断定しない。
- FR34/AC34: 対象24名の表情差分、体育館以外の背景、CG、専用奥義カットイン等の完成演出、BGM/SEは未制作。30肖像＋体育館31点と全素材制作済みを混同しない。試合/代替表示には手続き描画が残る。提供画像の生成サービス/モデル・別途利用条件の証跡は素材台帳で未提供とされ、配布条件の最終確認が未了。
- FR35/AC35: 無音/速度/文字拡大/球の動き停止は実装・論理検査済みだが、完成音源/演出と実画面での重要情報視認は未検収。表示設定は起動中のみ保持する既存方式。
- 数値バランス、学校AI、長期の人間プレイによる難易度調整は未実施。全入力列・全乱数種の直積網羅ではない。
- 公衆向けの製品リリース判定・コミットは未実施。コミットはMuse。ローカルRCの梱包と全要件/全環境の完成認証は別。

