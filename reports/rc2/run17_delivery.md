# Run 17 素材統合 納品記録

## 素材登録と表示

`game/assets/ASSET_MANIFEST_V2.json` が v2 の登録先。ファイル一覧は `python3 tools/art/catalog_v2.py` で更新し、場面ごとの指定は同ファイルで管理する。Godot の `ArtResources` が ID から素材を解決する。v1 へは `game/project.godot` の `presentation/use_v2_art=false` で復帰できる。v1 と、以前から共有イベントに割り当てられていた CG は保持した。

| 素材 | 実ファイル数 | 接続先 |
|---|---:|---|
| 立ち絵 | 406 | C01〜C30の基本絵と衣装差分を登録。ADV は衣装 ID と人物 ID で解決し、同一フォルダ構成の `portraits/cutout/` を優先する |
| 表情 | 250 | C02〜C25の標準10状態と C02 の正面10状態。制服・正面制服それぞれの対応する全身絵を使う。C01の表情差分は現物なし |
| 背景 | 12 | ADV の背景 ID、行き先のサムネイル、ホーム、大会の会場表示。部室は `EV_C11_END_F`、合宿体育館は `MEET_1`、県／全国会場は大会 ID で指定 |
| CG | 12 | 8点を既存イベントに割り当て。4点はマニフェストに保留理由を記録 |

立ち絵は発注書の414点に対して8点、CG は14点に対して2点の差がある。ファイルの一覧と登録内容は v2 マニフェストで照合できる。未特定の8点と2点は、素材 ID と原画を受領してから追加できる。

## 衣装と表情

- 制服を基本とし、合同練習は練習着、花火は浴衣、体育祭はジャージを使用。個別のおでかけは季節別私服を選ぶ。新体制は正面制服がある人物にその原画を使う。
- 表情用 PNG は顔パッチを備えたレイヤーデータではなく、制服・ポーズを含む全身絵。私服・浴衣・ジャージ・練習着では各衣装のニュートラルを使用する。C02の正面差分10点は正面制服に適用する。
- 他衣装の表情展開には、該当衣装・人物・ポーズに合わせた全身差分か、共通の顔パーツと配置・境界の情報が必要。原画の改変はしていない。新規差分の制作範囲は司令塔判断。

## CG のイベント割り当て

| CG | 場面 |
|---|---|
| `CG01` | 春の就任 `EV_YOUTH_CALENDAR_INTRO` |
| `CG02` | 合同練習 `EV_SEASON_02` |
| `CG05` | 新体制 `NEWTEAM_START` |
| `CG_COMMON_01` | 新入部員の歓迎 `EV_SEASON_01` |
| `CG_SAMPLE_FESTIVAL` | 夏祭り・花火 `EV_SEASON_06` |
| `CG_COMMON_03` | 文化祭1日目 `EV_SEASON_08` |
| `CG_COMMON_04` | クリスマス会 `EV_SEASON_11` |
| `CG_COMMON_06` | 澪の卒業後の連絡 `EV_C02_GRADUATION_01` の回顧イラスト |

`CG_COMMON_02`（合宿の夕食）、`CG_COMMON_05`（全国での集合写真）、`CG_SAMPLE_GYM_SUNSET`（夕方のラリー）、`CG_SAMPLE_NATIONAL_FINAL`（澪の全国決勝）は、現行シナリオに一致する場面・参加条件がないため表示割り当てを保留。CG画面とギャラリーでは画面内に全体が収まるように表示し、イベント閲覧履歴でCGを解放する。

## BGM・SE

[音声素材要件](run17_bgm_requirements.md) にBGM8曲、SE6点の場面・音色・長さ・ループ・ファイル仕様を記載。場面・状態・イベントのBGMと、操作・イベント開始のSEを `game/assets/AUDIO_CUES.json` から指定する。音源は司令塔の別工程。素材なしの起動と指定の解決を検証対象に含める。

## 検証

- 静的3種 PASS。[`validate_story`](run17_verification/validate_story.log) は773件・エラー0、[`validate_youth`](run17_verification/validate_youth.log) と [`sync_data --check`](run17_verification/sync_data.log) も PASS。
- 素材一覧照合 PASS。 [カタログ検査](run17_verification/catalog_v2.log)
- 原稿と進行マスターに差分はなく、従来の `reports/checks.json` は維持。Run 13〜16.5 の通年検証は再実行していない。
- [実描画30枚の一覧と矩形・画像ハッシュ](run17_verification/rendering.json) と [実行ログ](run17_verification/capture.log)。Linux/Xvfb の実描画を 1280×720 と 390×844 で確認。タイトル、ホーム、計画、練習、能力、結果、大会、ギャラリー、設定、試合、ADVを含む。
- ADV は [春の就任直後の会話](run17_verification/ADV_spring_dialogue_390x844.png) と [夕景・3人・表情・メッセージ窓](run17_verification/ADV_ensemble_1280x720.png) を確認。3人の矩形は通常演出の移動完了後と演出簡略時の両サイズでビューポート内に収まった。 [390×844 の3人表示](run17_verification/ADV_ensemble_390x844.png)
- CG01 は一毅、顧問、部員の位置関係を、CG05 は書類を受け渡す手元と左右の人物を確認。390×844 は上下に余白を置いて構図全体を表示する。「会話に戻る」の押下で両CGとも会話表示に戻った。 [CG01 1280×720](run17_verification/CG01_spring_1280x720.png)・[CG01 390×844](run17_verification/CG01_spring_390x844.png)・[CG05 1280×720](run17_verification/CG05_new_team_1280x720.png)・[CG05 390×844](run17_verification/CG05_new_team_390x844.png)
- [30名の基準切り抜き一覧](run17_verification/cutouts_base_review.png) で輪郭を目視確認した。
- [指定2サイズのUIランナー](run17_verification/ui_runner.log) は61レイアウト・453項目 PASS。春のCGと会話を通過してから、日次と試合の操作を検査するようランナーを更新した。従来の8サイズ指定は360秒で時間切れ。 [実行記録](run17_verification/ui_runner_all_sizes_timeout.log)
- [旧素材ランナー](run17_verification/legacy_art_runner.log) は125項目 PASS。[原画台帳・字形検査](run17_verification/validate_art.log) も PASS、欠字0。
- isnet-anime で立ち絵406点・表情250点の計656点を原寸のRGBA PNGとして生成。モデルの透過率と形式の自動検査は要確認0件。基準30点と、衣装・ポーズ・表情から選んだ16点を目視で確認した。全差分の細部までの個別目視は未実施。 [全点の検査](run17_verification/cutouts.json)・[衣装・表情の目視サンプル](run17_verification/cutouts_costume_review.png)
- Godot 4.7.2で原画680点・切り抜き656点をインポートし、各 `.import` をコミット。v2 の素材解決、CGのイベント制限と解放、衣装の表示、無音時のキュー、v1への切り戻しを検査し、1,725項目 PASS。 [インポート](run17_verification/import_cutouts.log)・[素材ランナー](run17_verification/art_runner.log)・[最終照合](run17_verification/delivery_inventory.log)

## 残件と範囲

- 発注書との差は、着手時に存在した立ち絵の `.import` 8件とCGの `.import` 2件の件数に一致する。納品数はPNG原画だけを計上した。CG 4点の場面割り当てと他衣装の表情制作は司令塔判断に残した。
- 音源は未制作。音質、ループ接続、実機での音量は音源納入後の検証範囲。Web書き出し、ブラウザ描画と実機タッチは今回未検証。

## 再現コマンド

以下はリポジトリのルートで実行する。切り抜きは既存の出力を再利用する。元画像と派生画像の一覧・品質検査だけを再実行する場合は `cutout_v2.py --check` を使う。

```sh
OMP_NUM_THREADS=2 ~/workspace/.venv-tools/bin/python tools/art/cutout_v2.py
godot --headless --path game --editor --import
godot --headless --path game --script res://tests/run17_art_runner.gd -- res://../reports/rc2/run17_verification/art_runner.json
XDG_DATA_HOME="$(mktemp -d)" LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a -s '-screen 0 1280x900x24' godot --path game --display-driver x11 --audio-driver Dummy --script res://tests/capture_run17.gd
```
