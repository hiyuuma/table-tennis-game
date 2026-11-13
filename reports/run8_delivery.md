# 第8ラン 素材組込み・納品記録

本番立ち絵30名と体育館1枚の組込み、およびWeb/Windows/Linux試作の書き出しは完了。**実描画の撮影・目視検収はBLOCKED_ENVIRONMENTで未完**。新画像の画面PNGは0枚であり、第8ラン全体の検収PASSとはしない。コミット・push・公衆公開・課金は行っていない。

## 表示と素材台帳

`art_resources.gd` がC01〜C30をIDで解決し、GodotのTexture2Dを読み込む。原PNGは変更せず、lossless・mipmap・線形補間で縮小する。キャッシュは4テクスチャまで。存在しないID・欠落・読込不可・非テクスチャはnullを返し、既存の手続き描画へ戻る。

会話は現在のspeaker_idへ追従し、地の文・選択肢は従来のevent.owner_idを保つ。原画上端から高さ45%（1120×1008）を切り出し、縦横比を維持して高さ220の肖像領域へcontain。ホームは従来どおりC05固定、体育館を中央cover、右前面に同じ上半身をcontainする。提供素材はRGBの不透明な紙地付き画像で、透過化・新規画像生成はしていない。試合は従来の手続き描画と最小高さ220を維持。小見出しは「交流と育成」へ変更。

台帳は39項目：production 31（立ち絵30＋背景1）、fallback 4、fallback_and_match_placeholder 2、match_placeholder 1、既存フォント1。productionにはid、人物ID（背景以外）、path、Muse画像生成パイプラインとART_DIRECTION.mdを参照するmethod、created=2026-11-13、原本SHA・寸法を記録した。提供時点以前の生成費・生成モデル・権利条件は推測していない。

## 自動検査

最終ソースに対する `python3 tools/run_checks.py --reuse-unchanged-gameplay` は **21/21段階PASS**（今回実行18、証拠を照合して保持3）。実行前後のソースSHA一致もPASS。確定結果は `reports/checks.json` と `reports/run8_checks_execution.json`。最終ソースダイジェストは `80a1cb6c4f4e4026a13537cb9300cc22bc09e4913ee6b4d5af0d21766ade7d42`。

| 段階 | 結果 | 出所 |
|---|---|---|
| `input_validation_run` | PASS | 今回実行 |
| `data_sync_check` | PASS | 今回実行 |
| `content_ledger` | PASS | 今回実行 |
| `story_validation` | PASS | 今回実行 |
| `m3_data_validation` | PASS | 今回実行 |
| `m3_text_binding` | PASS | 今回実行 |
| `godot_import` | PASS | 今回実行 |
| `art_validation` | PASS | 今回実行 |
| `art_tests` | PASS | 今回実行 |
| `m1_tests` | PASS | 今回実行 |
| `ui_tests` | PASS | 今回実行 |
| `m2_tests` | PASS | 第7ラン実行をSHA照合して保持 |
| `m3_tests` | PASS | 第7ラン実行をSHA照合して保持 |
| `m4_tests` | PASS | 第7ラン実行をSHA照合して保持 |
| `m4_evidence` | PASS | 今回実行 |
| `m4_capture_preparation` | PASS | 今回実行 |
| `m4_2_capture_preparation` | PASS | 今回実行 |
| `m4_3_capture_preparation` | PASS | 今回実行 |
| `m4_4_capture_preparation` | PASS | 今回実行 |
| `m3_capture_preparation` | PASS | 今回実行 |
| `art_capture_preparation` | PASS | 今回実行 |

新規3段階は `art_validation`（台帳/原本/import/フォント）、`art_tests`（Godot読込みとフォールバック108項目）、`art_capture_preparation`（32状態の配置準備）。M1は1,887項目、UIは903項目。現行本文/UIから抽出した1,326文字の欠字0。旧フォント生成時の1,336文字とは集計対象が異なり、フォント本体のSHAは不変。

M2/M3/M4の3段階だけは第7ランの実行結果を保持。開始時checks・ログ・証拠を `reports/run8_start/` に保全し、ゲーム依存29ファイル、年間証拠246ファイル、コンテンツ版を照合した。元の時刻・実行コマンド・ソースSHAとNOT re-executedの区分を `reports/run8_gameplay_reuse.json` に残す。年度検証のassertionを今回新規実行した数へ加算しない。全48系統の到達証拠と年間検証は保持され、証拠結合検査を再実行する。

保護対象123ファイルと供給PNG31枚は開始時SHAと一致（`reports/run8_preservation.json`）。人物30、対象24、48系統、53関係、固有奥義24、513イベントを維持。実データディレクトリは `game/content/`（`game/data/` は存在しない）。`data/`、本文、シナリオテスト期待値は変更していない。ゲーム0.3.0/schema 3・プロフィールschema 1・コンテンツ版 `9e74526013d080230ec523673fe95e8c8c2f9e572052bcc27886f67d688ab8d5` を維持し、素材追加によるセーブ版変更なし。

## 実描画

390×844と1280×720で、C01・C05（汐風）、C14（夕凪）、C16（花篝）、C18（翠嶺）、C20（筑海）、C22（星鳳）、C24、C26、C28の10名×2＝20イベント画面、ホーム2、フォールバック8、共用courtの試合モード2、合計32状態を準備。試合モード2件は部品検査で、試合画面全体の撮影ではない。既存の原稿行を使うUI fixtureであり、実年間到達へ数えない。

実描画コマンドは試行したが、Xvfbが待受ソケットを作成できずGodotがX11/Waylandへ接続できない。PNG 0枚・顔の欠け/はみ出し/文字化けの目視はNOT_RUN。収録字形・配置の構造検査を目視合格へ置換せず、過去のMuse撮影も新素材の証拠へ流用しない。対象・ログ・再開方法は `reports/run8_visual_review.md`。描画可能な環境で `python3 tools/capture_art.py` を実行し、PNGの目視検収と記録を更新する。

## 書き出し

| 成果物 | bytes | SHA256 |
|---|---:|---|
| `release/table-tennis-run8-web.zip` | 71,360,294 | 23d6ddb5b4a3a9dec7d77fb9524340f97e88ea3e7d542f0ef435110a16aa6ce9 |
| `build/table-tennis-run8-windows.zip` | 98,963,853 | 27208d2790607cfd74266f8579eb5108e8fdc359fd733030483950b05c65f38f |
| `build/table-tennis-run8-linux.zip` | 89,441,091 | 205879e8f4c9723d019c988b91112e3e53ae166e58a0d9645bc01e40517d7869 |

ソースZIPは `release/table-tennis-run8-source.zip`。最終docs・証拠・checkpointを含める。確定した成否・サイズ・SHA・全エントリー照合は自己参照を避けてZIP外の `reports/source_archive.json` を正とする。

Web生成物合計は105,079,922 bytes（圧縮前ファイルの合計）。3種類の実PCKすべてで31画像の寸法・復号ピクセルSHA・台帳SHA、513イベント・24技能/成果・6校、実日次操作→会話・schema 3保存往復を確認。Web/Windows/LinuxのZIP内ファイルは生成物のSHAと一致。Linuxの出力exeは3フレームのheadless起動PASS。Windows exeの実行、ブラウザ実行・永続保存、描画・実機・タッチ・性能試験ではない。

初回Linuxパッケージ検査ではrelease exeへ外部 `--script` を渡して120秒でタイムアウトした。releaseのhelp/起動診断でスクリプトが実行されないことを確認し、PCK検査はGodot本体、exeは独立した起動検査へ修正した。失敗ログは `reports/run8_native_revision/`、最終PASSは `reports/native_export.json`。途中のcourt高さ修正と修正前の21段階PASSは `reports/run8_layout_revision/` へ保全。

## 変更ファイル

以下は本ラン開始時から変更/追加したgame・toolsの全53ファイル。提供PNG31枚は別表の扱いで、原本内容は変更していない。

| パス | 区分 |
|---|---|
| `game/assets/ASSET_MANIFEST.json` | 更新 |
| `game/assets/backgrounds/gym.png.import` | 追加 |
| `game/assets/portraits/C01.png.import` | 追加 |
| `game/assets/portraits/C02.png.import` | 追加 |
| `game/assets/portraits/C03.png.import` | 追加 |
| `game/assets/portraits/C04.png.import` | 追加 |
| `game/assets/portraits/C05.png.import` | 追加 |
| `game/assets/portraits/C06.png.import` | 追加 |
| `game/assets/portraits/C07.png.import` | 追加 |
| `game/assets/portraits/C08.png.import` | 追加 |
| `game/assets/portraits/C09.png.import` | 追加 |
| `game/assets/portraits/C10.png.import` | 追加 |
| `game/assets/portraits/C11.png.import` | 追加 |
| `game/assets/portraits/C12.png.import` | 追加 |
| `game/assets/portraits/C13.png.import` | 追加 |
| `game/assets/portraits/C14.png.import` | 追加 |
| `game/assets/portraits/C15.png.import` | 追加 |
| `game/assets/portraits/C16.png.import` | 追加 |
| `game/assets/portraits/C17.png.import` | 追加 |
| `game/assets/portraits/C18.png.import` | 追加 |
| `game/assets/portraits/C19.png.import` | 追加 |
| `game/assets/portraits/C20.png.import` | 追加 |
| `game/assets/portraits/C21.png.import` | 追加 |
| `game/assets/portraits/C22.png.import` | 追加 |
| `game/assets/portraits/C23.png.import` | 追加 |
| `game/assets/portraits/C24.png.import` | 追加 |
| `game/assets/portraits/C25.png.import` | 追加 |
| `game/assets/portraits/C26.png.import` | 追加 |
| `game/assets/portraits/C27.png.import` | 追加 |
| `game/assets/portraits/C28.png.import` | 追加 |
| `game/assets/portraits/C29.png.import` | 追加 |
| `game/assets/portraits/C30.png.import` | 追加 |
| `game/export_presets.cfg` | 更新 |
| `game/src/ui/art_resources.gd` | 追加 |
| `game/src/ui/art_resources.gd.uid` | 追加 |
| `game/src/ui/court_view.gd` | 更新 |
| `game/src/ui/main.gd` | 更新 |
| `game/src/ui/story_portrait.gd` | 更新 |
| `game/src/ui/story_screen.gd` | 更新 |
| `game/tests/art_runner.gd` | 追加 |
| `game/tests/art_runner.gd.uid` | 追加 |
| `game/tests/capture_art.gd` | 追加 |
| `game/tests/capture_art.gd.uid` | 追加 |
| `game/tests/capture_m4.gd` | 更新 |
| `game/tests/ui_runner.gd` | 更新 |
| `tools/capture_art.py` | 追加 |
| `tools/export_native.py` | 追加 |
| `tools/export_web.py` | 更新 |
| `tools/godot_pck_probe.gd` | 更新 |
| `tools/package_source.py` | 更新 |
| `tools/reuse_gameplay_checks.py` | 追加 |
| `tools/run_checks.py` | 更新 |
| `tools/validate_art.py` | 追加 |

提供素材：`game/assets/portraits/C01.png`〜`C30.png` の30枚と `game/assets/backgrounds/gym.png`。全31パス・SHAは `reports/run8_preservation.json` のsupplied_imagesと `ASSET_MANIFEST.json` にある。

文書：`README.md`、`release/README.md`、`docs/STATE.md`、`docs/TASKS.md`、`docs/TRACEABILITY.md`、`docs/DECISIONS.md`、`docs/ENVIRONMENT.md`。生成証拠：`reports/checks*.json`、`art_*.json/log`、`capture_art_*.json/log`、`screenshots_run8/`、`run8_*.json/md/log`、`system_review/ui_text.json`・`source_binding.json`、`web_export.*`・`web_package_probe.log`、`native_export.json`、`windows_*.log`・`linux_*.log`、`source_archive.json`、保全用 `run8_start/`・`run8_layout_revision/`・`run8_native_revision/`。全変更パスの機械可読一覧は `reports/run8_changes.json` に記録する。利用者配置済みの `CODEX_RUN8_PROMPT.md` は変更していない。

## 残課題

- 第8ラン必須の実描画・目視検収は未完。`reports/checks_in_progress.json` に未完範囲と再開先を残す。
- Windows実機、ブラウザ/永続保存、スマートフォン・タッチ・性能は未検証。初期取得50MB目標への圧縮・分割は未実施で、実通信量も未測定。
- 表情差分、追加背景、奥義/イベントCG、BGM・SEは未制作。今回の基本立ち絵30＋体育館をそれらの完成へ数えない。正式RC・全FR/AC検収は最終ラン。
- 既存の年度末ホーム `game/src/ui/home_screen.gd:12` に「残り21人の物語は制作を続けます」という古い説明が残る。今回指定の小見出しとは別箇所で、範囲外のため未変更。最終ランのUI文言整理へ引き継ぐ。
