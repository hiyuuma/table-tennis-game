# 第2ラン M2 最終状態

M2の指定範囲（3名6系統）の本体・本文・自動検証を完了。実描画の検収は司令塔待ち。**コミット待ち**。.git読取り専用の確認を引き継ぎ、commit・push・公開は行っていない。実装・共有API変更・最終統合の責任者はCodex。CODEX_RUN2_PROMPT.mdとrun2.logは保持した。

## 検証版

- Godot 4.7.2、ゲーム0.2.0、保存schema 2。
- 最終チェック実行時刻（環境のUTC時計）: `2026-11-11T22:58:31.139599+00:00`。
- ソースdigest: `741aea3ac467aa640e49bc1e49992d63ace3ce6941c84a71942a97aac6620a61`（game/data/toolsのファイル別SHAはreports/checks.json）。
- コンテンツ版: `045a7ea43c760361fc38019d4c31883f761fd7f5eb0f620f3db6f43513c40341`。
- 旧M1の状態記録はreports/m1_state_at_m2_start.md、旧M1 ZIPも保持。

## M2ゲート

| 条件 | 判定 | 証拠 |
|---|---|---|
| イベント条件・効果・優先・保留、人物別原稿 | PASS | story_resolver、64イベント、reports/story_validation.json。未知参照・前提循環0 |
| 主要ルート・告白・友情見直しの分離 | PASS | 5/1〜9/30、1人1系統、12/31同意の境界。reports/m2_tests.json |
| 3名の恋愛・友情6系統の本文と独立した重要選択・結末 | PASS | reports/content_ledger.json、story_review/review.md、playthrough_RT*.json |
| 365日の実プレイ到達・読了、結末後の年度終了 | PASS | reports/m2_playthroughs.json。新規Sessionへ通常コマンドのみ、6系統とも3/25読了・3/31後にyear_complete |
| 共通交流と奥義習得・実発動 | PASS（3名） | 各共通6・奥義2。SK05/14/24の課題・条件・所有者・同性能、実カレンダー試合のskill_history |
| T/Pの自動判定・途中と最終差分 | PASS（3名） | RP05/14の個人順位、RP24の職務成果。180表示条件の合法な合成状態比較、reports/m2_result_variants.json |
| 他校・マネ成果の分離 | PASS（最小実装） | 夕凪の独立育成・学校別大会・AI奥義。楓子の検証/説明/試行、育成補助と支援。競技成績なし |
| 結末解決 | PASS（6系統） | 成功6・未完6・通常1。reports/ending_ledger.jsonで72枠の本文定義と実到達6経路を区別 |
| ネイティブ保存と既存コアの維持 | PASS | 24保存往復（6×台詞/選択肢/応答/年度末）、乱数・全状態・次操作一致。M1 1,886項目 |
| yomiyasuの推敲・記録・最終照合 | 実施済 | 原稿4ファイル。lint候補10→7、全てinfo。採否・誤字修正・ハッシュ一致をreports/story_reviewへ保持 |
| tools/run_checks.py全段階 | PASS | 入力・同期・原稿・import・M1・UI・M2の7段階。M2 757項目、失敗0 |
| 撮影スクリプトの状態指定と正規遷移 | PASS | 主要8画面+6代表イベント、通常コマンドのみ、390×844配置、横はみ出し0。capture_preparation.json |
| M2実描画のPNG取得 | BLOCKED | Xvfb/X11でもDisplayServer作成失敗。capture_rendering.json、screenshots/home_render.log。迂回なし |

T/P比較は**条件判定の検査**。合成した合法順位・職務成果から自動評価し、Tだけ/Pだけを変更した文を比較した。180年度の到達証拠には数えない。全576名目枠のうち本文定義は72、残り504は未制作。未試行の到達可否を不可と断定していない。

## 実装済み・検証済み

青木桜C05、桐谷茜C14、黒柳楓子C24の計6系統を統合。各21イベント+通常年度末1の64件。独立した友情の重要選択と成功最終章を持つ。恋愛と友情で奥義性能を変えない。既存のannual_service / skill_service / story_resolverとruntimeデータを継続して完成させた。

年間は5月個人、6月県団体、8月全国・夏固定、11月交流/秋冬、1月終盤、3月結末まで進む。公式大会は32枠の自動進行、団体3勝打切り。匿名補助選手はSUP名前空間で、原要件の人物30・対象24・48系統・53関係・本人固有奥義24の正本を削減していない。

保存schema 2は年間・物語を追加。十進JSONでの1 ULP差を実測して、小数を$f64の8バイト表現で保持するよう修正。上限8 MiB、最大往復検査値1,539,755 bytes。旧schema 1は推測移行せず保持・拒否。M1とは別の保存先を使用する。

日本語フォントは原稿を含む1,235文字の集合を検査し、欠字0。既存UIの5サイズ・文字拡大91状態437項目、追加14状態の配置はPASS。これは実描画・実タッチの検証とは別。

## 未検証・未制作

- 実描画: M1 home_390x844.pngは司令塔が取得済みの証拠。M2の新規PNGと残り主要画面は本サンドボックスでBLOCKED。司令塔が同じcapture_screens.gdで代替撮影する。
- M1総合判定: コアPASSと司令塔のホーム画像、今回14状態の準備結果を検収材料として整理済み。**最終判定は司令塔**。ここではPASSへ繰り上げない。
- ブラウザの保存永続性、HTTPでのWeb実操作、iPhone/Android実機、実負荷・描画速度は未検証。Webの出力成功で代替しない。
- **残り21名42系統は本文未制作**。21技能の詳細、21成果自動評価、他4校の固有年間AI、手動大会登録・オーダー・交代などはM3。通常進行の夏P評価範囲は3名で、残り21名はnull。
- 完成絵・表情・CG・音、全文回想・既読スキップ・周回プロフィールは未制作。図形の仮絵を完成素材と数えない。
- 高3の引退状態は実装したが、4名の個別ルート・進路・卒業本文は未制作。全53関係の本文収録も未完。

## 再現・成果物

`python3 tools/run_checks.py`、`python3 tools/capture_m2.py --prepare-only`、`python3 tools/build_content_ledger.py`。初期入力seedは20261111（Park-Millerの保存初期状態20261112）。実行引数・全コマンド・選択・読了本文をreportsへ保存した。

表示可能な環境では `GODOT_BIN=/absolute/path/to/godot python3 tools/capture_m2.py`。個別指定はgame/README.md、撮影範囲はreports/screenshots/README.md。

ローカル成果物: release/table-tennis-m2-web.zip（10,971,091 bytes）、release/table-tennis-m2-source.zip。ハッシュと照合結果はreports/web_export.json、reports/source_archive.json。ブラウザ実行と公開は行っていない。

## M3への具体的な3件

1. dataの原プロフィール・outlineを保ち、残る21名の本文/技能/成果評価を人物別に追加する。担当範囲はgame/content/story、data/*runtime、reports/content_ledger。まず3役割を小分けに統合し、48系統全体の完走ボットへ広げる。
2. 大会の手動登録・オーダー・欠員/交代と他校4校の進行、引退後交流/卒業を拡張する。年間のT/P凍結・所属分離・コマンド原子性・乱数・保存を維持し、双方全国不出場などの実到達経路を追加する。
3. 司令塔の実描画検収後、全文回想/既読スキップ/プロフィール、完成素材とモバイル実機をM3/M4へ接続する。ブラウザ保存永続性は対象環境で別検証し、未確認をPASSにしない。

ユーザーの追加決定が必要な事項はない。全変更の所有者はCodex、作業ツリーは司令塔のコミット待ち。

7段階の検証後に、Webの本文JSONを明示的に含めるexport設定と梱包補助だけを更新した。本体GDScript・本文・dataは検証時と同一。変更したexport設定は実際の書出しとPCKの読込み（64イベント、日次から会話、schema 2）で検証し、reports/web_export.jsonのexport_inputsとweb_package_probe.logへ記録。ソース梱包ではこの1設定だけを追加証拠と照合し、未検証の本体変更は拒否する。

作業中、別作業で追加されたreports/art_samples/（ART_DIRECTION.mdを含む）とreports/screenshots/sample_*.pngを確認した。上書き・削除せず参考資料として保持・ソースZIPへ同梱する。M2本体には未統合で、当ランの生成・実描画検証の証拠には算入しない。次の素材担当はART_DIRECTION.mdを引き継ぐ。

## 司令塔検収記録（2026-11-12、Muse）

- `tools/run_checks.py` を司令塔が再実行し、7段階すべてPASS（exit 0）を独立に確認。
- 実描画：`tools/capture_m2.py` を Xvfb/X11 実描画で司令塔が実行し、主要8画面＋イベント6画面すべて PASS（reports/capture_rendering.json、PNG 14枚）。イベント画面の本文・選択肢・仮素材注記まで描画を確認。よって M2_rendering は PASS に繰り上げ、M1_visual の不足分（主要画面）もここで充足。
- M1総合判定：コア＋実描画の材料が揃ったため司令塔判定で PASS とする。ただしブラウザ保存の永続性は未検証のまま最終ランへ持ち越す（Web出力の成功で代替しない）。
- M2ゲート：PASS（3名6系統）として検収完了。残り21名42系統の本文、残り21奥義・成果評価の全員分は M3／本文ランへ。
