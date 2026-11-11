# M2の撮影状態

`home_390x844.png` は司令塔が第1ランで取得した実描画の証拠（OpenGL/Mesa llvmpipe）。M2の画像へ読み替えない。

このサンドボックスでは `xvfb-run -a <Godot絶対パス> --path game --display-driver x11 --audio-driver Dummy --resolution 390x844 -s res://tests/capture_screens.gd` がX11接続失敗で終了した。`home_render.log` と `../capture_rendering.json` に保存。最初の計画画面の直接試行も同じエラー。環境制約の迂回は行っていない。

`*_390x844_preparation.json` は本体APIで状態を作り、headless SubViewportで配置した結果。PNGではなく、実描画の証拠にも数えない。主要画面8種と6系統のイベント計14状態、横はみ出し0。各JSONに送信した全コマンド、到達日、コンテンツハッシュ、状態ハッシュを含む。

司令塔が表示可能な環境で一括取得するコマンド:

```bash
GODOT_BIN=/absolute/path/to/godot python3 tools/capture_m2.py
```

個別のイベント例:

```bash
xvfb-run -a /absolute/path/to/godot --path game --display-driver x11 --audio-driver Dummy --resolution 390x844 -s res://tests/capture_screens.gd -- --screen=event --route=RT14_F --line=1
```

routeはRT05_R/RT05_F/RT14_R/RT14_F/RT24_R/RT24_F。screenはhome/actions/training/match/result/members/records/routes/event/ending。`--event=EV_C24_R_03`等で特定イベント、`--line=1`で次の台詞、`--output-dir=/absolute/path`で保存先を指定できる。初期seedから通常のカレンダー・行動・練習・会話・試合のコマンドを送り、撮影対象へ進めるため数十秒かかる場合がある。

M1総合判定は残り主要画面の画像を確認する司令塔の検収で行う。

`sample_*.png` は作業中に別作業から追加された参考画像。当ランで撮影したものとはせず、今回の実描画PASSには算入していない。元ファイルを保持する。
