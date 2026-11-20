# Run 14 納品報告

## 実施内容

- C09〜C14の恋愛・友情の固有おでかけ各2本、恋人・相棒期間各3本を執筆し、個別60本と共有5本を収録した。恋人・相棒期間の36本は各501〜532字。各ルートで重要選択2件の返答と終章差分を用意した。
- 桐谷 茜には夕凪高校の制服、主将の責任、汐風と異なる帰路、学校間の連絡と私的な交流の区別を描いた。共有の修学旅行は汐風の二年生で描いた。
- おでかけは絆＋3・信頼＋3、恋愛のみ好意＋5で、おでかけの回数と上限に算入。恋人期・相棒期は絆＋4・信頼＋4、恋人期のみ好意＋4。選択の追加効果は終章の台詞を決めるフラグ。起用・奥義・試合、T／P／G の保存は既存の共通処理を使用した。
- CG01（春の就任）と CG05（新体制）を ImageGen で制作して、各共有イベントに割り当てた。PNGの外観・寸法・ハッシュと、Godotのアセット読込を確認した。会話フォントも再生成し、原稿の全字形が収録されていることを確認した。 [CG](run14_verification/cg_asset_checks.log)・[フォント](run14_verification/font_check.log)

## 新規イベント65本

| 人物 | おでかけ（恋愛・友情） | 恋人期 | 相棒期 |
|---|---|---|---|
| C09 今津 千歌音 | `EV_C09_DATE_R_01`、`EV_C09_DATE_R_02`、`EV_C09_DATE_F_01`、`EV_C09_DATE_F_02` | `EV_C09_LOVER_01`、`EV_C09_LOVER_02`、`EV_C09_LOVER_03` | `EV_C09_BUDDY_01`、`EV_C09_BUDDY_02`、`EV_C09_BUDDY_03` |
| C10 久寿川 すず | `EV_C10_DATE_R_01`、`EV_C10_DATE_R_02`、`EV_C10_DATE_F_01`、`EV_C10_DATE_F_02` | `EV_C10_LOVER_01`、`EV_C10_LOVER_02`、`EV_C10_LOVER_03` | `EV_C10_BUDDY_01`、`EV_C10_BUDDY_02`、`EV_C10_BUDDY_03` |
| C11 深江 こはる | `EV_C11_DATE_R_01`、`EV_C11_DATE_R_02`、`EV_C11_DATE_F_01`、`EV_C11_DATE_F_02` | `EV_C11_LOVER_01`、`EV_C11_LOVER_02`、`EV_C11_LOVER_03` | `EV_C11_BUDDY_01`、`EV_C11_BUDDY_02`、`EV_C11_BUDDY_03` |
| C12 桜川 ひなた | `EV_C12_DATE_R_01`、`EV_C12_DATE_R_02`、`EV_C12_DATE_F_01`、`EV_C12_DATE_F_02` | `EV_C12_LOVER_01`、`EV_C12_LOVER_02`、`EV_C12_LOVER_03` | `EV_C12_BUDDY_01`、`EV_C12_BUDDY_02`、`EV_C12_BUDDY_03` |
| C13 武庫川 なぎさ | `EV_C13_DATE_R_01`、`EV_C13_DATE_R_02`、`EV_C13_DATE_F_01`、`EV_C13_DATE_F_02` | `EV_C13_LOVER_01`、`EV_C13_LOVER_02`、`EV_C13_LOVER_03` | `EV_C13_BUDDY_01`、`EV_C13_BUDDY_02`、`EV_C13_BUDDY_03` |
| C14 桐谷 茜 | `EV_C14_DATE_R_01`、`EV_C14_DATE_R_02`、`EV_C14_DATE_F_01`、`EV_C14_DATE_F_02` | `EV_C14_LOVER_01`、`EV_C14_LOVER_02`、`EV_C14_LOVER_03` | `EV_C14_BUDDY_01`、`EV_C14_BUDDY_02`、`EV_C14_BUDDY_03` |

| 共有ID | 発動日 | 場面 |
|---|---|---|
| `EV_YOUTH_CALENDAR_INTRO` | Y1-04-01 | 体育館の予定表 |
| `EV_SEASON_06` | Y1-08-22 | 夏祭り・花火 |
| `NEWTEAM_START` | Y1-09-05 | 新体制の始まり |
| `EV_SEASON_07` | Y1-09-26 | 体育祭 |
| `EV_SEASON_10` | Y1-11-05 | 京都の修学旅行 |

## 検証

- `validate_story.py` は PASS（656 events、0 errors）。`validate_youth.py` は PASS（青春マスター、発動窓、競技処理との分離）。`sync_data.py --check` は CHECK PASS（21ファイル）。 [静的検査ログ](run14_verification/content_checks.log)・[原稿検証JSON](../story_validation.json)
- 初回の起動では共有原稿とマニフェストのハッシュがずれていた。データ同期後に同じ試験を実行して解消した。短編所有者と数値比較は Run 13 で確定した修正を使用した。 [起動診断](run14_verification/preflight_diagnostic.log)

### 通常コマンドでの到達検証

Godot 4.7.2 のヘッドレスで、ペアごとにフォアグラウンドで順に実行した。各人物の恋愛・友情を新規開始から年度末まで進め、読了日、デートの数値プレビューと適用値、成功結末、保存復号を確認した。各ペアの25本には同じ共有5本を含む。

```bash
godot --headless --path game --script res://tests/youth_runner.gd -- --run14 C09 C10
godot --headless --path game --script res://tests/youth_runner.gd -- --run14 C11 C12
godot --headless --path game --script res://tests/youth_runner.gd -- --run14 C13 C14
```

| ペア | 結果 | 到達 | 終了コード | 証跡 | 節目コミット |
|---|---|---|---|---|---|
| C09・C10 | PASS | 25/25 | 0 | [ログ](run14_verification/youth_C09_C10.log)・[JSON](run14_verification/youth_C09_C10.json) | `ef2c208` |
| C11・C12 | PASS | 25/25 | 0 | [ログ](run14_verification/youth_C11_C12.log)・[JSON](run14_verification/youth_C11_C12.json) | `bb815b8` |
| C13・C14 | PASS | 25/25 | 0 | [ログ](run14_verification/youth_C13_C14.log)・[JSON](run14_verification/youth_C13_C14.json) | `286616c` |

3ペアの和集合は65/65本。全12パスで成功結末の読了、保存復号、固有おでかけの事前表示と実加算の一致を確認した。全読了日を最終稿の発動窓へ再照合した。 [集計ログ](run14_verification/outcome_checks.log)

C09・C10の通年試験は、読了条件を登録した時点のスナップショットで実行した。その後は文面の推敲と共有イベントの挿入差分・CG指定を反映し、発動条件と効果は同じ。C11・C12の当該本文と共有イベントは最終稿で実行し、C13・C14は最終コンテンツ版で実行した。

## 時期表現

新規65本の本文・返答・差分の季節語と相対時期を発動窓に照合した。クリスマス会への言及は12月25日以降、初詣への言及は1月3日以降、ホワイトデーの返礼は3月14日以降。夏祭りは全国大会の後、夏結果固定の前に発動する。既存の R_03／F_03 の12件も10月17日以降へ前倒しした場合の台詞を確認した。到達試験は現行の11月1日開始で行った。 [全件の照合記録](run14_verification/timing.md)

## 推敲

人物ごとと共有の計7グループに本文・選択肢・差分を抽出し、ローカルの yomiyasu の小説モード（`--doc-type essay`）で lint した。初回は error・warn 各0件、INFO 10件。読点5件と名詞句1件を修正し、話題が移る間や文意を担う否定の4件を残した。候補ごとの理由をログに記録し、最終稿を再 lint した。 [最終稿の抽出](run14_verification/review/)

- [C09](run14_verification/yomiyasu_C09.log)・[C10](run14_verification/yomiyasu_C10.log)・[C11](run14_verification/yomiyasu_C11.log)・[C12](run14_verification/yomiyasu_C12.log)・[C13](run14_verification/yomiyasu_C13.log)・[C14](run14_verification/yomiyasu_C14.log)・[共有5本](run14_verification/yomiyasu_season.log)

## 検証範囲と残件

- 到達証跡は固定シードの各ルート1パス。全選択肢・全成績分岐、猶予日と保証日の全ケース、既存セーブからの移行、Windows実機・ブラウザ・実機タッチ、RC2全体の回帰は今回の未検証範囲。
- 保存復号は試験に使った当該コンテンツ版で確認した。既存のRC2は版一致を必須とし、別版のRC2セーブの互換化は今回の範囲外。
- 新規CGは画像を目視し、既存のゲーム内ローダーでテクスチャとして読み込めることをヘッドレスで確認した。実画面での構図、字形の表示、素材の配布条件は未確認。体育祭・修学旅行などの場面では既存背景を使用した。
- 夏祭りのおでかけ相手別挿入は今回対象の6名分。ほか18名の夏祭り挿入と、固有イベントの後に使う通常のおでかけ短編の追加は残件。
