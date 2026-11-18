# Run 11 C05の撮影引継ぎ

`tools/capture_rc2_proto.py --prepare-only` はGodotのControl配置を19状態で検査する。実描画は同じスクリプトを引数なしで実行し、`reports/rc2/captures/` のPNGと `rendering.json` を確認する。撮影に使う状態は検証用フィクスチャ。通常コマンドだけの到達証拠は別に記録する。

この環境の描画起動ではX11とWaylandへの接続に失敗した。Xvfbの待受ソケットが作れず、PNGは0枚。配置準備の判定で実描画や目視を代用していない。

| 解像度 | 対象 |
|---|---|
| 390×844 | 表情6枚、10月16日のホーム、行き先シート、外出結果、LOVER_02、旧形式と移行後の保存画面 |
| 1280×720 | SHYのADV、ホーム、計画、LOVER_02、行き先シート |
| 1920×1080 | ホームとSHYのADV |

表情方式は `game/assets/ASSET_MANIFEST.json` の `preferred_expression_method` を一か所で選ぶ。既定の全身編集方法と `face_patch` は同じC05論理IDに対応する。試作で使用した15ファイルの素材QAと方式比較は、先行素材作業の記録を参照する。

Museの撮影と目視後に、表情方式、画風とUI、個別CG、行き先拡張、月間カレンダーの密度について利用者の判断を記録する。見た目の承認待ちの間はRun 11のまま扱う。

## 再開後の撮影試行（2026-11-18）

RC1と同じ `xvfb-run -a -s "-screen 0 1920x1080x24"` 方式で `python3 tools/capture_rc2_proto.py` を実行した。終了コード1。Xvfbのソケット作成エラーと、GodotのX11およびWayland接続失敗を `captures/xvfb.log` と `captures/rendering.log` に記録した。PNGは0枚。実描画は司令塔へ引き継ぐ。

X11が利用できる環境で、リポジトリ直下から以下を実行する。撮影用の旧形式セーブは `XDG_DATA_HOME` を分けて作成する。

```sh
export XDG_DATA_HOME="$(mktemp -d /tmp/table-tennis-run11-capture.XXXXXX)"
godot --headless --path game --editor --import
python3 tools/capture_rc2_proto.py
```

| 解像度 | PNGの名前（末尾に解像度が付く） |
|---|---|
| 390×844 | `adv_NEUTRAL`、`adv_JOY`、`adv_FRUSTRATED`、`adv_UNCERTAIN`、`adv_SHY`、`adv_FOCUSED`、`home`、`outing_sheet`、`outing_result`、`lover_02`、`save_legacy`、`save_migrated` |
| 1280×720 | `adv_SHY`、`home`、`planning`、`lover_02`、`outing_sheet` |
| 1920×1080 | `home`、`adv_SHY` |

成功時は `reports/rc2/captures/rendering.json` の状態別ハッシュとPNG19枚を照合する。設計表の18状態に対して、セーブ画面は旧形式と移行後の2枚を用意する。10月16日の予告、行き先の効果、外出後の残回数、夕方の体育館、移行表示と6表情を実寸で確認する。
