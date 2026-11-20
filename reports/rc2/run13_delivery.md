# Run 13 納品報告

## 実施内容

- 390×844 の M4 恋愛最終章4件で、登場アニメーション後に立ち絵が左へはみ出す問題を修正した（`09d2901`）。
- 対象6名の新規個別イベント60本と共有行事5本を追加した（`c54f701`、`024903c`、`a1b20af`）。`bf64ead` で `EV_C04_LOVER_03` を526字に調整した。

## 新規イベント65本

| 人物 | おでかけ（恋愛・友情） | 恋人期 | 相棒期 |
|---|---|---|---|
| C02 御影 澪 | `EV_C02_DATE_R_01`、`EV_C02_DATE_R_02`、`EV_C02_DATE_F_01`、`EV_C02_DATE_F_02` | `EV_C02_LOVER_01`、`EV_C02_LOVER_02`、`EV_C02_LOVER_03` | `EV_C02_BUDDY_01`、`EV_C02_BUDDY_02`、`EV_C02_BUDDY_03` |
| C03 芦屋 めぐみ | `EV_C03_DATE_R_01`、`EV_C03_DATE_R_02`、`EV_C03_DATE_F_01`、`EV_C03_DATE_F_02` | `EV_C03_LOVER_01`、`EV_C03_LOVER_02`、`EV_C03_LOVER_03` | `EV_C03_BUDDY_01`、`EV_C03_BUDDY_02`、`EV_C03_BUDDY_03` |
| C04 香枦園 琴子 | `EV_C04_DATE_R_01`、`EV_C04_DATE_R_02`、`EV_C04_DATE_F_01`、`EV_C04_DATE_F_02` | `EV_C04_LOVER_01`、`EV_C04_LOVER_02`、`EV_C04_LOVER_03` | `EV_C04_BUDDY_01`、`EV_C04_BUDDY_02`、`EV_C04_BUDDY_03` |
| C06 魚崎 つむぎ | `EV_C06_DATE_R_01`、`EV_C06_DATE_R_02`、`EV_C06_DATE_F_01`、`EV_C06_DATE_F_02` | `EV_C06_LOVER_01`、`EV_C06_LOVER_02`、`EV_C06_LOVER_03` | `EV_C06_BUDDY_01`、`EV_C06_BUDDY_02`、`EV_C06_BUDDY_03` |
| C07 姫島 莉緒 | `EV_C07_DATE_R_01`、`EV_C07_DATE_R_02`、`EV_C07_DATE_F_01`、`EV_C07_DATE_F_02` | `EV_C07_LOVER_01`、`EV_C07_LOVER_02`、`EV_C07_LOVER_03` | `EV_C07_BUDDY_01`、`EV_C07_BUDDY_02`、`EV_C07_BUDDY_03` |
| C08 千船 ひより | `EV_C08_DATE_R_01`、`EV_C08_DATE_R_02`、`EV_C08_DATE_F_01`、`EV_C08_DATE_F_02` | `EV_C08_LOVER_01`、`EV_C08_LOVER_02`、`EV_C08_LOVER_03` | `EV_C08_BUDDY_01`、`EV_C08_BUDDY_02`、`EV_C08_BUDDY_03` |

共有行事は `EV_SEASON_01`、`EV_SEASON_02`、`EV_SEASON_03`、`EV_SEASON_04`、`EV_SEASON_05`。

## 検証

- `m4_capture_preparation`、`m4_2`、`m4_3`、`m4_4` は既存の再試験で全て PASS。第4回再開では再実行せず、旧結果を含む `checks.json` の代わりに正本の再試験証跡を参照した。 [m4_retry.json](run13_verification/m4_retry.json)

- `validate_story.py` は PASS（591 events、0 errors）。`validate_youth.py` は PASS（青春マスター・発動日・競技処理との分離）。`sync_data.py --check` は CHECK PASS（21ファイル）。C02・C03 の修正後に実行した。 [content_checks.log](run13_verification/content_checks.log)・[story_validation.json](../story_validation.json)

### C02・C03 の初回試験と修正

再現試験は到達25/25、終了コード1。C02・C03 の恋愛・友情の各パスで、デート加算2件と保存の検査1件が失敗した。 [ログ](run13_verification/youth_C02_C03_baseline.log)・[JSON](run13_verification/youth_C02_C03_baseline.json)

- C02 恋愛の両デートの実加算とプレビューは、絆3.0・信頼3.0・好意5.0で一致した。年間上限は30・30・36。実行前のおでかけ由来の累計は1回目が0・0・0、2回目が3・3・5で、関係値100の上限も含めて切り捨てはなかった。Godot の辞書比較が浮動小数点数と整数を区別するため、ランナーを上限込みの数値比較に変更した。
- C02 恋愛は交際成立済みで `ending_read=true`。3回目の外出（D04）に C05 専用の `OUT_D04_romance` が記録され、所有者不一致により `Save.decode` が「青春記録が不整合です。」を返した。診断用の保存データで当該イベントIDだけを空にすると復号に成功した。本体は短編の所有者がおでかけ相手と一致する場合にだけ紐づけるよう修正した（`1490b3d`）。 [診断ログ](run13_verification/youth_C02_romance_diagnostic.log)

### 修正後の到達検証

Godot 4.7.2 のヘッドレス実行で、各ペアを1本ずつ実行した。各人物の恋愛・友情を新規開始から年度末まで通常コマンドで進め、イベントの読了日、デートのプレビューと適用値、終章読了、保存のエンコード・デコードを確認した。各ペアの25本には共有行事5本を含む。

| ペア | 結果 | 到達 | 終了コード | 証跡 | 節目コミット |
|---|---|---|---|---|---|
| C02・C03 | PASS | 25/25 | 0 | [ログ](run13_verification/youth_C02_C03.log)・[JSON](run13_verification/youth_C02_C03.json) | `57c4f20` |
| C04・C06 | PASS | 25/25 | 0 | [ログ](run13_verification/youth_C04_C06.log)・[JSON](run13_verification/youth_C04_C06.json) | `28bb4eb` |
| C07・C08 | PASS | 25/25 | 0 | [ログ](run13_verification/youth_C07_C08.log)・[JSON](run13_verification/youth_C07_C08.json) | `ce0a7de` |

3ペアの和集合は65/65本で、全12パスで終章読了、成功結末、保存の復号、プレビューと適用値の一致を確認した。C02・C03 は修正前後で4パスの対象イベント読了日と結末データが一致した。

## 時期表現

新規65本の季節語・相対時期表現を発動窓と照合した。クリスマス会の片付けは12月25日以降、年始の目標交換は1月3日以降。七夕の短冊は7月4日、夏休み前の打ち上げは7月18日に発動する。対象6名の既存 R_03／F_03 の台詞と選択後の返答も確認し、10月17日への前倒しと矛盾する月・季節や相対日付の指定は見つからなかった。

## 推敲

既存の [7グループの抽出原文](run13_verification/review/) と yomiyasu の小説モード（`--doc-type essay`）のログを使用した。error と warn は各0件、INFO は11件。発話・描写の間と、人物の予想や判断の違いを表す否定を残すと判断し、本文の変更は0件。行ごとの判断と理由を各ログに追記した（`63f5389`）。

- C02 L3・L66、C03 L3・L10、C04 L3。 [C02](run13_verification/yomiyasu_C02.log)・[C03](run13_verification/yomiyasu_C03.log)・[C04](run13_verification/yomiyasu_C04.log)
- C06 L21・L65、C07 L79、C08 L99、行事 L17・L33。 [C06](run13_verification/yomiyasu_C06.log)・[C07](run13_verification/yomiyasu_C07.log)・[C08](run13_verification/yomiyasu_C08.log)・[行事](run13_verification/yomiyasu_season.log)


## 検証範囲と残件

- 65本の到達・保存に未達はない。到達証跡は固定シードによる各ルート1パス。全選択肢・全成績分岐、実機タッチ、ブラウザ上の描画・保存永続性、RC2全体の回帰試験は今回の未検証範囲。
- 通常のおでかけ専用短編は現行データでは C05 向け。新規6名には今回の固有デート本文があり、以後の通常のおでかけは関係値と履歴を処理する。
- 対象6名の既存 R_03／F_03 は現行データで11月1日開始。今回は前倒しを想定した文面を照合し、現行日程で到達を確認した。
