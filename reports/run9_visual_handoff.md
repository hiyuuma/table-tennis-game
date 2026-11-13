# 第9ラン RC1 撮影・目視検収の引継ぎ

現環境ではXvfbが待受ソケットを作成できず、X11へ接続できない。再起動後はImageMagick `import` も未配置で、Linux撮影ツールは前提不足で停止した。新RCの実撮影0枚・目視未実施。構造準備80状態のPASSを実描画PASSへ置き換えない。第8ランの32状態目視PASSは旧UIの履歴として保持し、今回の検収に流用しない。ユーザーの第9ラン指示に従い環境制限の回避は試みず、司令塔へ撮影を引き継ぐ。

ソース/版の正は `reports/checks.json` / `reports/run9_release_manifest.json`。原画・本文・セーブ版は不変。最終ソースZIPを展開し、Godot 4.7.2と同版templatesを用いる。`reports/capture_rc_preparation.json` と各 `*_preparation.json` はheadlessで得たノード配置・状態SHAであり画像ではない。

## 実行手順

1. X11/Xvfbが利用できるLinux環境でリポジトリルートを開く。`GODOT_BIN` に4.7.2実行ファイルを指定する。
2. `python3 tools/capture_rc.py --prepare-only` を実行し80状態を再準備する。
3. `python3 tools/capture_rc.py` を実行する。1920×1080×24のXvfb内でGodotの実フレームを取得し、対象ごとに390×844、1280×720、1920×1080へ変更する。出力は `reports/screenshots_run9/*.png` と `reports/capture_rc_rendering.json`。PNG寸法・SHA、欠字/はみ出しの自動結果を記録する。
4. `python3 tools/capture_linux.py` を実行する。配布Linux ZIPを `build/run9-standalone-linux/` へ展開し、同梱exe＋PCKだけで起動。1280×720のホームをImageMagick `import` で撮影し `linux_package_1280x720.png` と `run9_linux_capture.json` へ記録する。事前にImageMagickを用意する。エディタ起動の画像で代用しない。
5. 下表の全PNGを原寸で目視し、人物同定・顔/髪の欠け・文字化け・本文の折返し・肖像と本文の間隔・選択肢・下端ボタン・スクロール後の情報を確認する。構造試験で扱えない背景/肖像の実描画を必ず見る。
6. `reports/run9_visual_review.md` を作り、80状態＋Linux1状態を1件ずつPASS/FAIL、画像SHA、レビュー担当、日時、気づきと修正を記録する。撮影成功だけで目視PASSとしない。失敗画像は保持する。
7. UIを修正した場合は変更したソースで検査・再撮影・全成果物梱包・ハッシュ照合をやり直す。ソースを変えず証拠/文書のみ更新した場合でもソースZIPと配布manifestを更新する。コミットはMuse。

## 撮影以外の未検証項目

Windows実機の初回起動/保存/復帰・OSキー操作・DPI拡大、ブラウザ起動/通信断/永続保存/容量不足/再起動、実機タッチ（iPhone Safari等のセーフエリア・縦スクロール・キーボードとの共存）を確認する。PC操作はEnter/Spaceの本文送りと選択、Tab/矢印移動、Escで戻る/モーダル取消、マウス選択、quick保存。描画の「球の動きを止める」と文字大も確認する。

性能は基準端末/OS/ブラウザ/ビルド・初回/キャッシュを特定し、通常操作100回、日次30日、試合10件を計測する。95%応答200ms・日次1秒・30fps・初期取得50MBの目標に対する実測と未達理由を記録する。headlessの実行時間を端末性能の代用にしない。

## 対象の由来

ホームは新規Session。C05/C14/C22/C24/C25の会話は通常コマンドで本人発話へ進行。選択はC05 COMMON04、試合は通常開始後4得点。記録/年度末/回想は開始時の実セーブRT22_Rを通常コマンドで続行した状態、周回はプロフィールのみ継承。期限画面だけはC16の期限切れ保留を使う `CONDITION_TEST_ONLY` で、年間到達の証拠に数えない。長い画面は上端と下端を別撮影する。

| 対象PNG（reports/screenshots_run9/） | 解像度 | 文字 | スクロール | 出典 | 実描画/目視 |
|---|---|---|---|---|---|
| home_390x844.png | 390×844 | 通常 | 0 | new Session | 未実施 |
| home_390x844_bottom.png | 390×844 | 通常 | 399 | new Session | 未実施 |
| home_390x844_large.png | 390×844 | 大 | 0 | new Session | 未実施 |
| home_390x844_large_bottom.png | 390×844 | 大 | 517 | new Session | 未実施 |
| home_1280x720.png | 1280×720 | 通常 | 0 | new Session | 未実施 |
| home_1280x720_large.png | 1280×720 | 大 | 0 | new Session | 未実施 |
| home_1280x720_large_bottom.png | 1280×720 | 大 | 69 | new Session | 未実施 |
| home_1920x1080.png | 1920×1080 | 通常 | 0 | new Session | 未実施 |
| home_1920x1080_large.png | 1920×1080 | 大 | 0 | new Session | 未実施 |
| event_C05_390x844.png | 390×844 | 通常 | 0 | calendar_commands_only; first authored speaking line of C05 | 未実施 |
| event_C05_1280x720.png | 1280×720 | 通常 | 0 | calendar_commands_only; first authored speaking line of C05 | 未実施 |
| event_C05_1920x1080.png | 1920×1080 | 通常 | 0 | calendar_commands_only; first authored speaking line of C05 | 未実施 |
| event_C14_390x844.png | 390×844 | 通常 | 0 | calendar_commands_only; first authored speaking line of C14 | 未実施 |
| event_C14_1280x720.png | 1280×720 | 通常 | 0 | calendar_commands_only; first authored speaking line of C14 | 未実施 |
| event_C14_1920x1080.png | 1920×1080 | 通常 | 0 | calendar_commands_only; first authored speaking line of C14 | 未実施 |
| event_C22_390x844.png | 390×844 | 通常 | 0 | calendar_commands_only; first authored speaking line of C22 | 未実施 |
| event_C22_390x844_large.png | 390×844 | 大 | 0 | calendar_commands_only; first authored speaking line of C22 | 未実施 |
| event_C22_1280x720.png | 1280×720 | 通常 | 0 | calendar_commands_only; first authored speaking line of C22 | 未実施 |
| event_C22_1280x720_large.png | 1280×720 | 大 | 0 | calendar_commands_only; first authored speaking line of C22 | 未実施 |
| event_C22_1920x1080.png | 1920×1080 | 通常 | 0 | calendar_commands_only; first authored speaking line of C22 | 未実施 |
| event_C22_1920x1080_large.png | 1920×1080 | 大 | 0 | calendar_commands_only; first authored speaking line of C22 | 未実施 |
| event_C24_390x844.png | 390×844 | 通常 | 0 | calendar_commands_only; first authored speaking line of C24 | 未実施 |
| event_C24_1280x720.png | 1280×720 | 通常 | 0 | calendar_commands_only; first authored speaking line of C24 | 未実施 |
| event_C24_1920x1080.png | 1920×1080 | 通常 | 0 | calendar_commands_only; first authored speaking line of C24 | 未実施 |
| event_C25_390x844.png | 390×844 | 通常 | 0 | calendar_commands_only; first authored speaking line of C25 | 未実施 |
| event_C25_1280x720.png | 1280×720 | 通常 | 0 | calendar_commands_only; first authored speaking line of C25 | 未実施 |
| event_C25_1920x1080.png | 1920×1080 | 通常 | 0 | calendar_commands_only; first authored speaking line of C25 | 未実施 |
| match_390x844.png | 390×844 | 通常 | 0 | calendar_commands_only; four scored points | 未実施 |
| match_390x844_bottom.png | 390×844 | 通常 | 223 | calendar_commands_only; four scored points | 未実施 |
| match_390x844_large.png | 390×844 | 大 | 0 | calendar_commands_only; four scored points | 未実施 |
| match_390x844_large_bottom.png | 390×844 | 大 | 330 | calendar_commands_only; four scored points | 未実施 |
| match_1280x720.png | 1280×720 | 通常 | 0 | calendar_commands_only; four scored points | 未実施 |
| match_1280x720_bottom.png | 1280×720 | 通常 | 333 | calendar_commands_only; four scored points | 未実施 |
| match_1280x720_large.png | 1280×720 | 大 | 0 | calendar_commands_only; four scored points | 未実施 |
| match_1280x720_large_bottom.png | 1280×720 | 大 | 404 | calendar_commands_only; four scored points | 未実施 |
| match_1920x1080.png | 1920×1080 | 通常 | 0 | calendar_commands_only; four scored points | 未実施 |
| match_1920x1080_large.png | 1920×1080 | 大 | 0 | calendar_commands_only; four scored points | 未実施 |
| match_1920x1080_large_bottom.png | 1920×1080 | 大 | 44 | calendar_commands_only; four scored points | 未実施 |
| choices_390x844.png | 390×844 | 通常 | 0 | calendar_commands_only; common chapter choice | 未実施 |
| choices_1280x720.png | 1280×720 | 通常 | 0 | calendar_commands_only; common chapter choice | 未実施 |
| choices_1920x1080.png | 1920×1080 | 通常 | 0 | calendar_commands_only; common chapter choice | 未実施 |
| records_390x844.png | 390×844 | 通常 | 0 | real prior final-chapter save: reports/run9_start/reports/m4_capture_RT22_R.json | 未実施 |
| records_390x844_bottom.png | 390×844 | 通常 | 10407 | real prior final-chapter save: reports/run9_start/reports/m4_capture_RT22_R.json | 未実施 |
| records_390x844_large.png | 390×844 | 大 | 0 | real prior final-chapter save: reports/run9_start/reports/m4_capture_RT22_R.json | 未実施 |
| records_390x844_large_bottom.png | 390×844 | 大 | 11417 | real prior final-chapter save: reports/run9_start/reports/m4_capture_RT22_R.json | 未実施 |
| records_1280x720.png | 1280×720 | 通常 | 0 | real prior final-chapter save: reports/run9_start/reports/m4_capture_RT22_R.json | 未実施 |
| records_1280x720_bottom.png | 1280×720 | 通常 | 10337 | real prior final-chapter save: reports/run9_start/reports/m4_capture_RT22_R.json | 未実施 |
| records_1280x720_large.png | 1280×720 | 大 | 0 | real prior final-chapter save: reports/run9_start/reports/m4_capture_RT22_R.json | 未実施 |
| records_1280x720_large_bottom.png | 1280×720 | 大 | 11260 | real prior final-chapter save: reports/run9_start/reports/m4_capture_RT22_R.json | 未実施 |
| records_1920x1080.png | 1920×1080 | 通常 | 0 | real prior final-chapter save: reports/run9_start/reports/m4_capture_RT22_R.json | 未実施 |
| records_1920x1080_bottom.png | 1920×1080 | 通常 | 9977 | real prior final-chapter save: reports/run9_start/reports/m4_capture_RT22_R.json | 未実施 |
| records_1920x1080_large.png | 1920×1080 | 大 | 0 | real prior final-chapter save: reports/run9_start/reports/m4_capture_RT22_R.json | 未実施 |
| records_1920x1080_large_bottom.png | 1920×1080 | 大 | 10900 | real prior final-chapter save: reports/run9_start/reports/m4_capture_RT22_R.json | 未実施 |
| year_complete_390x844.png | 390×844 | 通常 | 0 | actual final-chapter save replay through public commands to day365 | 未実施 |
| year_complete_390x844_bottom.png | 390×844 | 通常 | 124 | actual final-chapter save replay through public commands to day365 | 未実施 |
| year_complete_1280x720.png | 1280×720 | 通常 | 0 | actual final-chapter save replay through public commands to day365 | 未実施 |
| year_complete_1280x720_bottom.png | 1280×720 | 通常 | 174 | actual final-chapter save replay through public commands to day365 | 未実施 |
| year_complete_1920x1080.png | 1920×1080 | 通常 | 0 | actual final-chapter save replay through public commands to day365 | 未実施 |
| recollections_390x844.png | 390×844 | 通常 | 0 | read profile from actual completed story | 未実施 |
| recollections_390x844_bottom.png | 390×844 | 通常 | 1289 | read profile from actual completed story | 未実施 |
| recollections_390x844_large.png | 390×844 | 大 | 0 | read profile from actual completed story | 未実施 |
| recollections_390x844_large_bottom.png | 390×844 | 大 | 1472 | read profile from actual completed story | 未実施 |
| recollections_1280x720.png | 1280×720 | 通常 | 0 | read profile from actual completed story | 未実施 |
| recollections_1280x720_bottom.png | 1280×720 | 通常 | 1081 | read profile from actual completed story | 未実施 |
| recollections_1280x720_large.png | 1280×720 | 大 | 0 | read profile from actual completed story | 未実施 |
| recollections_1280x720_large_bottom.png | 1280×720 | 大 | 1226 | read profile from actual completed story | 未実施 |
| recollections_1920x1080.png | 1920×1080 | 通常 | 0 | read profile from actual completed story | 未実施 |
| recollections_1920x1080_bottom.png | 1920×1080 | 通常 | 721 | read profile from actual completed story | 未実施 |
| recollections_1920x1080_large.png | 1920×1080 | 大 | 0 | read profile from actual completed story | 未実施 |
| recollections_1920x1080_large_bottom.png | 1920×1080 | 大 | 866 | read profile from actual completed story | 未実施 |
| new_year_390x844.png | 390×844 | 通常 | 0 | new Session with viewing profile only | 未実施 |
| new_year_390x844_bottom.png | 390×844 | 通常 | 399 | new Session with viewing profile only | 未実施 |
| new_year_1280x720.png | 1280×720 | 通常 | 0 | new Session with viewing profile only | 未実施 |
| new_year_1920x1080.png | 1920×1080 | 通常 | 0 | new Session with viewing profile only | 未実施 |
| deadlines_390x844.png | 390×844 | 通常 | 0 | CONDITION_TEST_ONLY: expired deferred event; not calendar reachability | 未実施 |
| deadlines_390x844_large.png | 390×844 | 大 | 0 | CONDITION_TEST_ONLY: expired deferred event; not calendar reachability | 未実施 |
| deadlines_1280x720.png | 1280×720 | 通常 | 0 | CONDITION_TEST_ONLY: expired deferred event; not calendar reachability | 未実施 |
| deadlines_1280x720_large.png | 1280×720 | 大 | 0 | CONDITION_TEST_ONLY: expired deferred event; not calendar reachability | 未実施 |
| deadlines_1920x1080.png | 1920×1080 | 通常 | 0 | CONDITION_TEST_ONLY: expired deferred event; not calendar reachability | 未実施 |
| deadlines_1920x1080_large.png | 1920×1080 | 大 | 0 | CONDITION_TEST_ONLY: expired deferred event; not calendar reachability | 未実施 |
| linux_package_1280x720.png | 1280×720 | 通常 | 初期 | 配布Linux exe＋PCKの単体起動 | 未実施 |

全80状態（各画面の通常/大文字と、必要時の上端/下端を含む）＋Linux配布版1状態。正確な状態・座標・出力名は準備JSONを正とする。実撮影失敗ログ: `reports/capture_rc_rendering.log` / `run9_capture_xvfb.log`。Linuxの結果は `reports/run9_linux_capture.json`（ImageMagick不足で停止。Xvfbログは未生成）。
