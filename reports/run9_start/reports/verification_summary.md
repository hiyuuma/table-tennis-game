# 第6ラン M4-3の検証

現コンテンツ版 `fb6b1b728ef853ddacf08074f41224843ccfc09a2b4ceadfe168de2f08f1d90f`、ソース `effe5bf4da4b6e1a887ae71a154f9760815cf7ab8ca811e12566e618f5c9bf42`。`python3 tools/run_checks.py` の17段階すべてPASS。reports/checks.jsonに実行時刻・終了コード・ログ・対象ソースのSHA、reports/m4_3_full_checks.logに中断前11段階、m4_3_resume_checks.logにその保持と残工程の結果。ソース一致を確認し、同版の23年度は全記録を保持して実際の終章保存から再開、残る11年度は新規Sessionから実行した。M2の6年度と年間3パターン・24奥義も完了済みの同版検証を保持した。

| 検査 | 結果 | 証拠 |
|---|---|---|
| M1回帰 | 1887項目 PASS | reports/m1_tests.json |
| UI構造・合成ポインター | 903項目 PASS | reports/ui_tests.json |
| M2既存6系統 | 1369項目 PASS | reports/m2_tests.json |
| 年間3パターン・24奥義 | 1835項目 PASS | reports/m3_tests.json |
| M4の34系統・追加12年度・条件 | 32369項目 PASS | reports/m4_all_tests.json |

新5名はID順に本文・統合・通常R/Fと両校団体全国不出場R/Fの4年度・条件・yomiyasuまで完了。制作途中版の証拠はm4_3_authoring、最終版はplaythrough_RTxx_R/F、m4_all_playthroughs、m4_independent_pathsへ分けた。新T/P420表示・出場210表示は条件検査。C16の期限・進路4希望・卒業、既存C15の実対戦差分を回帰。全48系統の完成や全T/Pへの実到達を示すものではない。

撮影はprepare-only。M4-3の20、M4-2の26、M4-1の24、M3の22状態を準備し、新PNGは取得していない。Museの過去の実描画証拠は保持。フォント要求1324文字・欠字0。

Web ZIPはネイティブで実PCKを読み、収録429イベント、日次会話、保存往復を確認し、ZIP内容を生成物へSHA照合した。reports/web_export.jsonを参照。ソースZIPはrelease/table-tennis-m4-3-source.zip。game/data/toolsと検査時ソースのSHA一致、およびZIP全エントリーと原本の照合はPASS。検査時ソース一致と全エントリー照合の詳細はreports/source_archive.jsonを参照する。

環境はGodot 4.7.2.stable.official.ed1daf0bfと対応単一スレッドWebテンプレート。ブラウザは版照会のみ。ブラウザ実行・永続保存・通信断・実機・実タッチ・性能・完成音源の聴取は未実行。期限切れの専用画面通知とquick保存の画面操作は未実装。残る4名8系統、完成絵・音、PC最適化・正式native梱包は次工程。コミット待ち。

再現はrelease/README.mdとgame/README.md。C17中断記録はm4_3_restart、最終回帰の中断記録はm4_3_checks_restart。同一ソースで全体検査が中断した場合だけ `python3 tools/run_checks.py --resume` を使う。旧本文版の保存は移行せず、元を保持して拒否する。
