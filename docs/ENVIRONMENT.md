# 実行環境と各ランの確認記録

以下の最初の表は第1ランの記録。最新は末尾「第9ラン RC1の環境確認」と `reports/environment_run9.json` を参照する。第1ランの確認日: 2026-11-11 UTC。利用者の事前確認とは別に実行した。初回は `reports/environment_initial.json`、当ランの最終確認は `reports/environment.json`。入力検査はゲーム試験と区別する。

| 対象 | 観測結果 | 証拠・確認方法 |
|---|---|---|
| OS / CPU / RAM | Linux 7.0.0-44 x86_64、4コア、MemTotal 8,124,900 kB | `python3 tools/probe_environment.py` |
| Godot実体 | `/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64` | `--version`: `4.7.2.stable.official.ed1daf0bf`、exit 0 |
| ヘッドレス | 利用可能、`HEADLESS_OK`、exit 0 | 同本体 `--headless --path game --script res://tests/environment_probe.gd` |
| レンダラー | Compatibility / GL Compatibility、Web単一スレッド | `game/project.godot`、`game/export_presets.cfg` |
| Web templates | 最終時点で4種のWeb ZIPが存在し、ZIP整合検査PASS | `~/.local/share/godot/export_templates/4.7.2.stable/`。初回は未配置だったが、作業中に導入完了を確認 |
| 実際の使用テンプレート | `web_nothreads_release.zip`、版 `4.7.2.stable` | SHA256 `d3ee2f08cef0cf3cf6678a6355a92a8db48ccdd35cbd2e8bfd5f0e8a0b4032a0` |
| Godot import | exit 0、GDScriptコンパイルエラーなし | `reports/godot_import.log`。エディターのTCP待受は環境制限でエラー（下記） |
| ゲーム試験 | コア10分類・1,884 assertions PASS、UI 437 assertions PASS | `python3 tools/run_checks.py`、`reports/checks.json` |
| Web書出し | PASS、exit 0、HTML/JS/WASM/PCKを生成 | `python3 tools/export_web.py`、`reports/web_export.log`・`.json` |
| Web配布候補 | 40,716,239 bytes（展開ファイル合計）、ZIP 10,839,179 bytes | `release/table-tennis-m1-web.zip`。実通信量・読込時間は未測定 |
| ブラウザ本体 | `/opt/meta-chromium/chrome`、Muse Browser 157.0.8103.77 | `--version`、exit 0 |
| ブラウザ起動 | BLOCKED。必要なHatch WebGL domain policyがなくexit 13 | `node tools/probe_browser.mjs`、`reports/browser_probe.json`。ページ操作・スクリーンショット未実施 |
| 自動操作ライブラリ | Playwrightローカル配置あり | `/opt/hatch/skills/spaces/ts-runtime/dist/node_modules/playwright`。利用可能なブラウザは起動できなかった |
| HTTP待受 | BLOCKED。127.0.0.1へのbindが `Operation not permitted` | `tools/probe_environment.py` のsocket能力検査。WebのHTTP配信は未実施 |
| ネイティブ実描画 | BLOCKED。GPUデバイスなし、X11/Wayland表示に接続できず | `reports/native_render_initial.log`。`xvfb-run`経由も成功せず、画像証拠なし |
| iPhone / Android | 未検証。Linuxにxcrun / iOS Simulatorなし、実機なし | 狭幅SubViewportは実機の代わりに数えない |
| 保存 | Godotのローカルファイル往復・前世代・破損保持はPASS | WebのIndexedDB永続性、ブラウザ再起動、容量不足は未検証 |
| Node / Python | Node v24.22.1 / Python3使用可 | 環境プローブ・検査スクリプトを実行 |
| 日本語フォント | Noto Sans CJK JP Regularのsubset、fontTools 4.46.0 | `tools/build_font.py`、`reports/font_check.json`。要求字形の欠落0、OFL同梱、実表示は未検証 |
| 絵・音 | Godot図形の仮素材、音は未制作・未試聴 | `game/assets/ASSET_MANIFEST.json`。画像生成ツールは本ランで未使用 |
| Git | main、コミットなし。ローカルcommit BLOCKED | `git add -- .gitignore` exit 128、`.git/index.lock: Read-only file system`。`reports/git_commit.log` |

入力検査 `python3 tools/validate_inputs.py`: exit 0 / passed。人物30、対象24（自校12・他校10・マネ2）、学校6、関係53、ルート48、奥義所有者24、成果基準24、FR35、AC39。ゲーム試験は別の `game/tests/` で実施した。

再現コマンド（プロジェクトルート）:

```bash
python3 tools/probe_environment.py
python3 tools/validate_inputs.py
python3 tools/sync_data.py --check
python3 tools/run_checks.py
node tools/probe_browser.mjs
python3 tools/export_web.py
python3 tools/package_source.py
```

`GODOT_BIN`で本体の絶対パスを変更できる。版確認、import、テスト、exportの実引数と終了コードは各JSON・ログに保存する。Web presetは `variant/thread_support=false`。公式の[Web書出し説明](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)も確認した。公開・pushは実施していない。

import/exportではエディター補助機能のTCP作成エラー（`_sock == -1` / `err != OK`）が記録された。これを無かったことにはせず、スクリプトのimport成功・成果物生成成功と分けて扱う。最初のimportログには修正前のコンパイルエラーも残る。最終判定は `reports/godot_import.log` と `reports/checks.json` による。

開始直後、シェル起動前に `/tmp/.git: No space left on device` が2回発生（exit 101）。後続の呼出は成功し、最終確認で空き容量154,540,634,112 bytesを観測した。原因は未特定。環境ファイルの削除、ブラウザポリシー変更、Git制限の迂回は行っていない。

## 第2ランの更新（2026-11-12）

上表は第1ランの履歴。本ランも同じ絶対パスのGodot 4.7.2を使用し、schema 2 / 0.2.0を検証した。ゲーム・原稿の最新の試験版は `reports/checks.json` のsource_digestとファイルハッシュで特定する。M1コアは1,886 assertions、UI91状態437 assertions。M2の現在の件数は `reports/m2_tests.json`、ネイティブ保存24往復と6年度は `reports/m2_playthroughs.json` を参照。

- `python3 tools/capture_m2.py` のXvfb/X11実描画はexit 1。X11 Display is not available / Unable to create DisplayServer。`reports/capture_rendering.json` と `reports/screenshots/home_render.log`。迂回なし。
- 司令塔が取得済みの `reports/screenshots/home_390x844.png` はM1の実描画証拠として保持。本ランでは新しい実描画画像は取得していない。
- `python3 tools/capture_m2.py --prepare-only` は14状態を390×844で準備。通常コマンド経路とControl横境界を確認。画像・実タッチ・ブラウザ操作の代替証拠にはしない。
- 本文をフォントの収録対象へ加え、ClubSans M2として1,235文字を要求し、欠字0。出力607,948 bytes。要求字形の包含確認であり実描画の目視とは別。
- UIスタイルスキャナーは実行したがGDScriptは対象外で0ファイル。`reports/ui_style_scan_m2.log`。静的検査PASSの根拠にせず、Godotの配置検査を記録する。
- ブラウザ永続保存はユーザーの指示どおり引き続き未検証。実機・音の聴取も未検証/未制作。
- .git読取り専用はユーザーが確認済み。本ランはコミットを再試行せず、コミット待ち。push・公開なし。run2.logを保持し、ローカル作業ログとしてignore。
- Web/ソースのM2出力・サイズ・ハッシュは `reports/web_export.json` / `reports/source_archive.json`。M1 ZIPは前ランの成果物として保持する。

## 第3ランの確認（2026-11-12）

最新の実体確認は `reports/environment_m3.json`。Godotの絶対パスは同じで、`--version` は4.7.2.stable.official.ed1daf0bf。実行ファイルSHA256は `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`。使用する単一スレッドreleaseテンプレートは4.7.2.stable、SHA256は `d3ee2f08cef0cf3cf6678a6355a92a8db48ccdd35cbd2e8bfd5f0e8a0b4032a0` で、ZIP整合を再確認した。

ブラウザは `/opt/meta-chromium/chrome --version` のみ実行し、Muse Browser 157.0.8103.77を確認した。利用者の指示どおりブラウザ実行・保存永続性は検証していない。X11の実撮影も試みず、`python3 tools/capture_m3.py --prepare-only` で状態を用意した。22状態の構造検査を画像・実タッチの証拠として扱わない。

M2の司令塔検収記録とPNGは `reports/m3_start/STATE.md`、`reports/m3_start/capture_rendering.json`、既存 `reports/screenshots/` に保持した。M3の証拠は `reports/screenshots_m3/` と `reports/capture_m3_preparation.json` に分けた。UIスキャナーはGDScript対象外で0ファイルのため、実行ログを保持するだけとし、画面品質のPASSには使わない。

日本語フォントはClubSans M3へ再生成し、1,237文字の要求に対して欠字0、609,096 bytes。字形の包含確認で、実描画の目視とは別である。ゲームは0.3.0 / schema 3、周回プロフィールは別schema 1。ネイティブの保存結果はM3試験へ記録する。

最終の集約検査は `reports/checks.json`、Web出力とソースZIPは `reports/web_export.json` / `reports/source_archive.json` で特定する。.gitの書込みは試行せず、コミット待ち。公開・push・新規支出・外部送信は行っていない。

## 第4ランの確認（2026-11-12）

`reports/environment_m4.json` でGodot 4.7.2の実体、版、単一スレッドWebテンプレートの版とハッシュ、ブラウザ本体の版を再確認した。実行ファイルとテンプレートのハッシュは第3ランと同一。ブラウザは `--version` のみで、ゲーム実行・保存永続性は未検証。

第3ランの22状態の実描画はMuseが検収済み。その記録を `reports/m4_start/STATE.md` と `reports/m4_start/capture_m3_rendering.json` に保持する。第4ランは利用者の指示どおり `capture_m4.py --prepare-only` と `capture_m3.py --prepare-only` までとし、新規本文の実描画はMuseへ引き継ぐ。画像取得、ブラウザ起動、実タッチ試験は実行しない。

全原稿に合わせてClubSans M4を生成。要求1,291文字、欠字0、639,960 bytes、SHA256は `ff5bf7be8f98ff8945e18735fb2117c202b9685cb2a51c748ef347406e328c60`。これは字形の収録確認であり、実画面の見え方の検査ではない。

保存は既存のゲーム0.3.0 / schema 3、プロフィールschema 1を維持。今回の本文追加でコンテンツ版は変わるため、第3ラン保存も版不一致として元を保持して拒否する。移行は追加しない。M4-1のWeb・ソースZIPは旧版を残して別名で出力し、最終値は `reports/web_export.json` / `reports/source_archive.json` を参照する。コミット待ち。

## 第5ラン M4-2の環境確認

`reports/environment_m4_2.json` に実行ファイル・テンプレート・ブラウザの実測版とSHA256を記録した。Godotは `/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`、4.7.2.stable.official.ed1daf0bf。Webは同版の `web_nothreads_release.zip` を使用し、上記第3・4ランと実体ハッシュが一致する。

ブラウザはMuse Browser 157.0.8103.77の版確認のみ。利用者指定によりゲーム実行・保存永続性は検証しない。撮影は `python3 tools/capture_m4.py --prepare-only --batch m4-2` で新12終章とホームの状態を準備し、実描画はMuseへ引き継ぐ。旧M3・M4-1実描画の司令塔検収は開始時STATEに保存している。

Windows Desktop／Linuxプリセットは司令塔が追加した状態を保持する。正式なネイティブ書出しの梱包は最終ラン。本ランの新しい配布物はM4-2のWebとソースZIPで、公開・外部送信は行わない。保存schema 3、ゲーム0.3.0、プロフィールschema 1、保存先を維持する。

`app-ui-design`のUIスキャナーはGDScriptを対象にできず0ファイル（reports/ui_style_scan_m4_2.log）。0指摘を検査合格とは扱わず、GodotのUI runnerとprepare-onlyの証拠を使う。ホーム小見出しは「交流と育成 · 絵は仮素材」に変更した。実機・実タッチ・ピクセル表示は今回未検証。

M4-2原稿全体の字体をClubSans M4-2へ収録。要求1316文字、欠字0、657,228 bytes、SHA256 `7d8aaf6f9dcef972358b100bb94f62653d4a54c5908138354ef977b68f5b742a`。これは字形の包含確認で、実描画検査ではない。

## 第6ラン M4-3の環境確認

reports/environment_m4_3.jsonで実体・版・ハッシュを再確認。Godot 4.7.2.stable.official.ed1daf0bf、同版web_nothreads_release.zip、ブラウザはMuse Browser 157.0.8103.77の版確認のみ。ゲーム実行・保存永続性は利用者指定で未検証。撮影はprepare-onlyまで、Windows/Linuxプリセット保持、保存schema 3と保存先は維持。コミット待ち。

第6ラン最終確認: `run_checks.py --resume` で同一ソースの11完了段階を保持し、全17段階PASS。Web書出しと実PCKのネイティブ読込み・保存往復はPASS（reports/web_export.json）。新20状態はheadlessの準備まででPNGなし。ブラウザ実行・保存永続性は未検証。

## 第7ラン M4-4の環境確認

reports/environment_m4_4.jsonに実体と版を記録。Godot 4.7.2.stable.official.ed1daf0bf、同版の単一スレッドWebテンプレート、Muse Browser 157.0.8103.77を確認。ブラウザは--versionのみで、ゲーム実行・保存永続性は利用者指定により未検証。撮影はprepare-onlyまで。Windows/Linuxプリセットとschema 3・保存先を維持する。作業日表示は依頼の2026-11-13、実行記録は環境時計のUTC値をそのまま保存する（開始時は2026-11-12を返した）。

第7ランの全本文をClubSans M4-4へ収録。要求1,336文字、欠字0、668,552 bytes、SHA256 `285287f898c2aec061407a42935c960be56e8c05b71afef294eab3f0109c83e7`。字形の包含確認であり、実描画の検収ではない。

第7ラン最終確認: 中断前の11完了段階とソースSHAを保持し、最終の `run_checks.py --resume-completed-m4` で全18段階PASS。M4段階の時間枠変更と三度のランタイム再起動の証拠・出所はSTATEに記録した。42系統・168保存・追加17年度の完了記録を照合して保持し、残り1年度と全21名の条件検査を既存関数で実行した。Web書出し、実PCKのネイティブ読込み・保存往復、ZIP内SHA照合はPASS。新16状態を含む108状態はheadlessの準備までで、新しいPNGは取得していない。ブラウザ実行・保存永続性は未検証。Windows/Linuxプリセットを保持し、正式なネイティブ梱包は最終ラン。コミット待ち。

## 第8ランの環境確認

reports/environment_run8.jsonにGodot 4.7.2.stable.official.ed1daf0bfの実体とSHA、Web/Windows/Linux release templatesの実在・版・SHAを記録。Muse Browser 157.0.8103.77は版のみ確認。xcrun/iOS Simulatorなし。xvfb-runでネイティブ描画を試したがXvfbが待受ソケットを作成できず、GodotがX11/Waylandへ接続できない（reports/run8_render_probe.log、run8_xvfb.log）。構造検査と実描画を分け、回避や権限変更は行わない。


第8ラン終了: 最終checks 21 PASS（18を実行、3は開始時証拠とソース依存のSHA照合付き保持）。実行前後ソース不変。31画像のGodot復号検査と32状態のheadless配置準備PASS。Xvfb実描画は待受ソケット作成不可でBLOCKED_ENVIRONMENT、新PNG 0。再開は `python3 tools/capture_art.py`。実機・ブラウザ実行・保存永続性は未検証。

Web/Windows/Linuxを4.7.2 templatesで再書出し。各PCKをGodot本体で読み、31画像ピクセルSHAと日次/保存往復を確認した。Linuxの出力exeは `--headless --quit-after 3` で起動PASS。release exeは外部 `--script` 検査に対応しなかったため初回が120秒でタイムアウトし、PCK検査とexe起動を分離した（run8_linux_probe_diagnostic.json、run8_native_revision/）。Windows exe実行はNOT_RUN。書出し時のeditor listenソケット診断は各ログに保存し、成功したPCK検査・終了コードと区別する。正式な画面描画・性能・RC検収の合格とはしない。

## 第9ラン RC1の環境確認

Godotは `/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`、`4.7.2.stable.official.ed1daf0bf`。実体・Windows/Linux/Web release templatesの版とSHAを `reports/environment_run9.json` に記録した。Muse Browser 157.0.8103.77はversion-onlyで、ゲームは未実行。xcrun/iOS Simulatorなし。実行日時は環境時計のUTCをそのまま記録する。

ユーザー申告のランタイム再起動により最初のフル検査が11段階PASS後のpc_testsで中断。ソースハッシュの完全一致を確認し、旧ログ/チェックポイントを `reports/run9_restart_1/` に保存した。継承フラグなしで全23段階を再実行し、前後のソースを別記録で照合する。最終結果は `reports/run9_checks_execution.json` / `checks.json`。

`python3 tools/capture_rc.py` はXvfbソケット作成不可で `BLOCKED_ENVIRONMENT`、新PNG0。ソース変更なしを記録した。再起動後の `tools/capture_linux.py` ではImageMagick `import` が見つからないことも確認した。配布Linux ZIPを展開したexe＋PCKの3フレームheadless起動は `reports/run9_linux_standalone.json` に記録し、ホームの実ピクセル撮影とは区別する。撮影手順と80状態＋配布Linux1状態の一覧は `reports/run9_visual_handoff.md`。権限変更・環境制限の回避は行っていない。

テーマ色の静的コントラストは8組すべて4.5:1以上、最小5.3277:1（run9_contrast.json）。UIスキャナーはGDScriptを対象にできず0ファイルのため検査合格と呼ばない。Godotの構造検査・欠字検査と、未実施の実画面目視を分ける。

Windows/Linux/Webを同版templatesから出力し、各PCKの31画像・件数・保存をネイティブGodotで検査。Linux配布exe起動PASS。Windows実機起動、ブラウザ/永続保存/通信断、実機タッチ、基準端末の応答/FPSは未検証。Web生成物の圧縮前合計は105,086,622 bytesで、50MB目標の実通信量達成とはしない。

## 第9ラン 2度目のランタイム再起動

フル再実行は14段階PASS・M4通常35年度完了時に再び中断。実行プロセス消失を確認し、同一ソースとログSHAを照合したうえで `python3 tools/run_checks.py --resume` を実行中。最終検査は14段階保持＋9段階実行、M4は35実保存から再生照合＋残り7新規年度＋18不出場年度となる。元証拠は `reports/run9_restart_2/restart.json`、現実行は `reports/run9_checks_execution.json`。ゲーム・data・toolsのダイジェストは `cb3952a94c2a15835dadb7878b42511fa01d7f51c5ed28810f21bc0720c6416b` で不変。描画環境の制約は変わらず、再度の回避試行はせず既存の撮影引継ぎを採る。

## 第9ラン 最終検証の終了

`python3 tools/run_checks.py --resume` が終了し23段階PASS。14段階は同一ソース上で完了済みの本ラン証拠を保持、9段階は再開後に実行した。実行前後のソースダイジェスト `cb3952a94c2a15835dadb7878b42511fa01d7f51c5ed28810f21bc0720c6416b` は一致。元ログ・再起動・実行時刻は `reports/run9_checks_execution.json` と `reports/run9_restart_2/restart.json` を参照。

RC80状態の構造準備PASS。Xvfb待受ソケット制限とLinux撮影用ImageMagick不足による実描画/目視未実施は変わらない。Windows実機・ブラウザ・実タッチ・実端末性能は未検証。Linuxは配布ZIPから展開したexe＋PCKのheadless単体起動までPASS。全配布ファイルの版とハッシュは `reports/run9_release_manifest.json` / `release/SHA256SUMS-run9-rc1.txt`、撮影の引継ぎは `reports/run9_visual_handoff.md`。

## Run 11 RC2試作

Godot 4.7.2.stable.official.ed1daf0bf、Web単一スレッド・Linux・Windowsの4.7.2.stableテンプレートの実体、Muse Browser 157.0.8103.81の版を確認した。実行ファイルとテンプレートのパス・サイズ・SHA-256は `reports/rc2/run11_environment.json`。Xvfbは待受ソケット作成不可。GodotはX11およびWaylandの表示に接続できず、ブラウザ用のローカル待受もEPERM。xcrun未配置。撮影の構造準備と実描画の結果は `reports/rc2/run11_visual_handoff.md` に記録した。

復旧時にテンプレート配置済みのローカルユーザーデータを指定し、現行ゲームソースをWeb／Linuxへ再書き出しした。両出力のネイティブヘッドレス起動結果と成果物ハッシュは `reports/rc2/run11_builds.json`。Xvfb再試行の描画終了コードは1で、PNGは0枚。引継ぎ手順と現行構造準備19状態のパスを `reports/rc2/run11_visual_handoff.md` に記載した。

### Run 12（2026-11-19）

- Godot `/home/hatch/.local/bin/godot`、`4.7.2.stable.official.ed1daf0bf`。エクスポートテンプレート `~/.local/share/godot/export_templates/4.7.2.stable/` に Web 単一スレッド、Linux x86_64、Windows x86_64 の release テンプレートを確認。
- 描画検証は Xvfb / X11、Compatibility、Mesa llvmpipe、Dummy オーディオ。1920×1080、1280×720、390×844 の Godot ビューポートを使用。
- ブラウザ実行ファイルは Playwright 付属 Chrome for Testing `158.0.8127.18` を確認。Run 12 の PNG はネイティブ描画。

### Run 12 第2回再開（2026-11-19）

- ヘッドレス試験に使用した実体は /home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64。版は 4.7.2.stable.official.ed1daf0bf。Web単一スレッド、Linux x86_64、Windows x86_64 の release テンプレートの実在を再確認。
- Muse Browser 157.0.8103.81 と Playwright 付属 Chrome for Testing 158.0.8127.18 の版を確認。ブラウザのゲーム操作は未検証。 [最終結果](../reports/checks.json)

### Run 13 第4回再開（到達検証）

ヘッドレス試験は `/home/hatch/.local/bin/godot`（実体 `/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`）、`4.7.2.stable.official.ed1daf0bf` を使用。 `~/.local/share/godot/export_templates/4.7.2.stable/` で同版の Web 単一スレッド・Linux x86_64・Windows x86_64 の release テンプレートの実在を確認。 `/opt/meta-chromium/chrome --version` は Muse Browser 157.0.8103.81。今回はブラウザの版確認まで。

### Run 14（シナリオ到達検証）

Godot は `/home/hatch/.local/bin/godot`、実体は `/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`、版は `4.7.2.stable.official.ed1daf0bf`。同版のエクスポートテンプレート `web_nothreads_release.zip`、`linux_release.x86_64`、`windows_release_x86_64.exe` と、`/opt/meta-chromium/chrome` の Muse Browser 157.0.8103.81 を確認した。

## Run 15 到達検証

`/home/hatch/.local/bin/godot`（実体 `/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`）のバージョンは `4.7.2.stable.official.ed1daf0bf`。同版の `web_nothreads_release.zip`、`linux_release.x86_64`、`windows_release_x86_64.exe` を確認した。`/opt/meta-chromium/chrome --version` の結果は Muse Browser 157.0.8103.81。到達検証は Godot のヘッドレス実行で、Web エクスポートとブラウザ上の操作は対象外。

## RC2 Run 16

ヘッドレス到達検証は /home/hatch/.local/bin/godot（実体 /home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64）、4.7.2.stable.official.ed1daf0bf。4.7.2.stable の Web 単一スレッド、Linux x86_64、Windows x86_64 の release テンプレートは実在を確認。Muse Browser 157.0.8103.81 は版を確認した。

## RC2 Run 16.5

到達検証は `/home/hatch/.local/bin/godot`（実体は `/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`）、版は `4.7.2.stable.official.ed1daf0bf`。同版のWeb単一スレッド・Linux x86_64・Windows x86_64のreleaseテンプレートの実在と、Muse Browser 157.0.8103.81の版を確認した。

## Run 17 — 素材統合

- Godot 実体は `/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`、版は `4.7.2.stable.official.ed1daf0bf`。同版の Web・Linux・Windows export templates の配置を確認した。
- ブラウザ実行ファイルは `~/.cache/ms-playwright/chromium-1254/chrome-linux64/chrome`、版は Chrome for Testing 158.0.8127.18。Run 17 の画面検証は Linux の Xvfb／Compatibility レンダラーを使用する。
- 切り抜き処理は `~/workspace/.venv-tools/bin/python`、rembg 2.0.87、ONNX Runtime 1.32.0、CPU、isnet-anime。取得ファイルの MD5 は rembg に設定された `6f184e756bb3bd901c8849220a83e38e` と一致した。

## Run 18

- Godot は `/home/hatch/.local/bin/godot`（実体 `/home/hatch/.local/opt/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`）、`4.7.2.stable.official.ed1daf0bf`。同版の `web_nothreads_release.zip` と `windows_release_x86_64.exe` を使用。
- Linux 7.0.0-44-generic 上でヘッドレス検査と Xvfb 実描画を実施。描画は Compatibility／OpenGL 4.5／Mesa 25.2.8 llvmpipe、音声は Dummy。キャプチャは1920×1080、1280×720、390×844。
- ブラウザは `/home/hatch/.cache/ms-playwright/chromium-1254/chrome-linux64/chrome`、Google Chrome for Testing 158.0.8127.18。Playwright 1.65.2、loopback HTTP、WebGL 2.0で検査。ブラウザと書き出しのログは `reports/rc2/run18_verification/`。Windows実機とスマートフォン実機は未検証。

## RC3 確認環境

- Godot は `/home/hatch/.local/bin/godot`、`4.7.2.stable.official.ed1daf0bf`。同版の `web_nothreads_release.zip` と `windows_release_x86_64.exe` を使用。
- 実描画は Linux、Xvfb、Mesa 25.2.8 llvmpipe（Compatibility、OpenGL 4.5）。
- Web確認には Chrome for Testing 158.0.8127.18 と Playwright 1.65.2 を使用。 [RC3 検証台帳](../reports/rc3/VERIFICATION.md)

## RC3の再検証環境

Godotは `/home/hatch/.local/bin/godot` から `4.7.2.stable.official.ed1daf0bf` を実行した。テンプレートは `~/.local/share/godot/export_templates/4.7.2.stable/` の `web_nothreads_release.zip` と `windows_release_x86_64.exe` を確認した。Linux／Xvfbでネイティブ描画、Chrome for Testing 158でWebのタイトルと会話を検証した。実行結果と証拠は [RC3検証台帳](../reports/rc3/VERIFICATION.md) を参照。
