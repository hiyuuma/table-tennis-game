# Run 15 納品報告

## 実施内容

- 個別60本と共有5本を収録した。各対象の恋愛・友情に固有おでかけ各2本、恋人・相棒期間各3本がある。期間本文36本は505〜580字。各ルートの重要選択2件に返答と終章差分を置いた。
- C19・C20の初回外出は、同じ遠方枠のC18に倣い、通話のD09にした。翠嶺の芽依は感覚の言語化、筑海の柚羽は映像の編集や共有を中心に描いた。恋愛と友情は別の会話と約束を持ち、起用・奥義・勝敗の処理は共通。
- 夏祭りのC15〜C20に恋愛・友情の挿入を各1本、計12分岐追加した。兵庫・京都の対象は現地、愛知・福岡の対象は動画・音声・通話で合流する。
- 初詣とバレンタインの対象者挿入はC05とC15〜C20に収録した。
- おでかけ案内はルート選択後の初回週末。年度アルバムは3月30日に当該周回で読んだイベントの日付・題名を表示し、回想に保存する。アルバムより先に結末を提示しないよう、従来3月25日以降に開いていた結末の提示を3月30日以降にした。結末の条件式と効果は従来どおり。

## イベントID一覧

- 雨宮 結衣（C15） `EV_C15_DATE_R_01`、`EV_C15_DATE_R_02`、`EV_C15_LOVER_01`、`EV_C15_LOVER_02`、`EV_C15_LOVER_03`、`EV_C15_DATE_F_01`、`EV_C15_DATE_F_02`、`EV_C15_BUDDY_01`、`EV_C15_BUDDY_02`、`EV_C15_BUDDY_03`
- 藤城 九葉（C16） `EV_C16_DATE_R_01`、`EV_C16_DATE_R_02`、`EV_C16_LOVER_01`、`EV_C16_LOVER_02`、`EV_C16_LOVER_03`、`EV_C16_DATE_F_01`、`EV_C16_DATE_F_02`、`EV_C16_BUDDY_01`、`EV_C16_BUDDY_02`、`EV_C16_BUDDY_03`
- 白河 まひる（C17） `EV_C17_DATE_R_01`、`EV_C17_DATE_R_02`、`EV_C17_LOVER_01`、`EV_C17_LOVER_02`、`EV_C17_LOVER_03`、`EV_C17_DATE_F_01`、`EV_C17_DATE_F_02`、`EV_C17_BUDDY_01`、`EV_C17_BUDDY_02`、`EV_C17_BUDDY_03`
- 牧瀬 伊織（C18） `EV_C18_DATE_R_01`、`EV_C18_DATE_R_02`、`EV_C18_LOVER_01`、`EV_C18_LOVER_02`、`EV_C18_LOVER_03`、`EV_C18_DATE_F_01`、`EV_C18_DATE_F_02`、`EV_C18_BUDDY_01`、`EV_C18_BUDDY_02`、`EV_C18_BUDDY_03`
- 小鳥遊 芽依（C19） `EV_C19_DATE_R_01`、`EV_C19_DATE_R_02`、`EV_C19_LOVER_01`、`EV_C19_LOVER_02`、`EV_C19_LOVER_03`、`EV_C19_DATE_F_01`、`EV_C19_DATE_F_02`、`EV_C19_BUDDY_01`、`EV_C19_BUDDY_02`、`EV_C19_BUDDY_03`
- 鳴瀬 柚羽（C20） `EV_C20_DATE_R_01`、`EV_C20_DATE_R_02`、`EV_C20_LOVER_01`、`EV_C20_LOVER_02`、`EV_C20_LOVER_03`、`EV_C20_DATE_F_01`、`EV_C20_DATE_F_02`、`EV_C20_BUDDY_01`、`EV_C20_BUDDY_02`、`EV_C20_BUDDY_03`
- 共有5本 `EV_SEASON_12`、`EV_SEASON_13`、`EV_SEASON_14`、`EV_YOUTH_OUTING_INTRO`、`ALBUM_YEAR`
- 夏祭り `EV_SEASON_06` の `cameos.C15`、`cameos.C16`、`cameos.C17`、`cameos.C18`、`cameos.C19`、`cameos.C20` にそれぞれ `romance`・`friendship`。

## 静的検証とフォント

- `validate_story.py` は721件・エラー0、`validate_youth.py` と `sync_data.py --check` はPASS。 [静的検証](run15_verification/content_checks.log)
- 会話フォントを再生成し、1,486字形・欠字0を確認した。 [フォント検査](run15_verification/font_check.log)

## 到達検証

Godot 4.7.2のヘッドレスを1組ずつフォアグラウンドで実行した。各組の4経路で、ルートに応じた個別5本と共有5本を確認した。25件は組内のイベントIDの和集合。各経路は初期状態から公開コマンドで年度末まで進めた。

| 組 | 到達 | 夏祭り挿入 | 証跡 |
|---|---:|---|---|
| C15・C16 | PASS 25/25 | 4経路で一致 | [ログ](run15_verification/youth_C15_C16.log)・[JSON](run15_verification/youth_C15_C16.json) |
| C17・C18 | PASS 25/25 | 4経路で一致 | [ログ](run15_verification/youth_C17_C18.log)・[JSON](run15_verification/youth_C17_C18.json) |
| C19・C20 | PASS 25/25 | 4経路で一致 | [ログ](run15_verification/youth_C19_C20.log)・[JSON](run15_verification/youth_C19_C20.json) |

```bash
godot --headless --path game --script res://tests/youth_runner.gd -- --run15 C15 C16
godot --headless --path game --script res://tests/youth_runner.gd -- --run15 C17 C18
godot --headless --path game --script res://tests/youth_runner.gd -- --run15 C19 C20
```

各経路で、外出効果の事前表示と実際の適用、案内の曜日、アルバムの件数と結末より前の順序、年度末セーブの復号、回想プロフィールの検証を確認した。夏祭りは対象者と先に外出した12経路で、実際の読了記録に入った挿入を原稿と照合した。初回の挿入比較は後続の結果差分を含む行末を比較していたため、基礎本文の直後で照合するようランナーを修正した。 [診断](run15_verification/preflight_diagnostic.log)

通年試験で使用した原稿版は3組とも同一。アルバムの一覧を読了記録から組み立てる補強は、通年試験で使われなかった同日連鎖を再現する短い検査で確認した。文化祭の読了が履歴配列に無い場合の掲載順、回想プロフィールでの照合、初回の一覧の保持がPASS。 [同日連鎖の検証](run15_verification/album_fixture.log)

## 時期照合と推敲

- 65本と夏祭り12分岐の本文・返答・差分を発動窓と突き合わせた。既収録40本は、C15〜C18のクリスマスの日付指定、C18の放課後指定、C16の卒業前提だけを修正した。 [時期照合](run15_verification/timing.md)・[イベント別索引](run15_verification/timing_index.md)
- yomiyasuの小説モード（`--doc-type essay`）を7グループで実行し、初回の候補ごとに採否を記録した。エラー0・WARN 1・INFO 36。新規本文で読点の削除を9件採用し、話題の切り替えや登場人物の口調を担う候補は残した。再lintはエラー0・WARN 1・INFO 27。 [抽出原稿と最終稿](run15_verification/review/)
- [C15](run15_verification/yomiyasu_C15.log)・[C16](run15_verification/yomiyasu_C16.log)・[C17](run15_verification/yomiyasu_C17.log)・[C18](run15_verification/yomiyasu_C18.log)・[C19](run15_verification/yomiyasu_C19.log)・[C20](run15_verification/yomiyasu_C20.log)・[共有](run15_verification/yomiyasu_season.log)

## 未完・未検証範囲

- 年度末の体育館は既存背景を使用した。卒業期のCG06は未制作で、このイベントにCGを割り当てていない。
- 到達は固定シードの恋愛・友情各1経路。別の選択肢、全成績分岐、猶予日・保証日の全条件、既存セーブの移行、実際の画面表示とブラウザ操作、RC2全体の回帰は未検証。
- Run 13・14は既存検収結果を引き継いだ。
