# 実行環境（第1ラン最終）

確認日: 2026-11-11 UTC。利用者の事前確認とは別に実行した。初回は `reports/environment_initial.json`、最終確認は `reports/environment.json`。入力検査はゲーム試験と区別する。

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
