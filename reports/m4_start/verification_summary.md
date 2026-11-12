# 第2ラン 検証結果

M2の指定3名6系統は本体・本文・自動検証を完了。全24名48系統の完成版ではない。実描画は司令塔の検収待ち。

| 検査 | 結果 | 証拠 |
|---|---|---|
| tools/run_checks.py | 全7段階PASS | checks.json、source_digest `741aea3ac467aa640e49bc1e49992d63ace3ce6941c84a71942a97aac6620a61` |
| M1回帰 | 1,886 assertions PASS | m1_tests.json / log |
| 既存UI構造・合成ポインター | 91状態437項目PASS | ui_tests.json |
| M2コア/年間/条件 | 757 assertions PASS | m2_tests.json / log |
| 年間の実到達 | 6系統、全て3/25成功エンド読了、年度終了 | m2_playthroughs.json、playthrough_RT*.json |
| 6系統の保存 | 24往復、全状態・乱数・次操作一致 | m2_playthroughs.jsonのsaves |
| T/P比較 | 3名×12状態×5場面の180表示を比較 | m2_result_variants.json。条件判定のみ |
| 原稿 | 64イベント、6 integrated /42 outline、参照・循環エラー0 | story_validation.json、content_ledger.json |
| 日本語 | yomiyasu lint/check/verify 4ファイル、指摘対応・保持理由記録 | story_review/review.md |
| フォント | 1,235要求文字、欠字0 | font_check.json。実描画とは別 |
| 撮影の状態準備 | 8主要画面+6系統、390×844、横はみ出し0 | capture_preparation.json |
| 実描画 | BLOCKED、X11接続失敗 | capture_rendering.json、screenshots/home_render.log |
| Web書出し | PASS、単一スレッド、展開合計41,339,941 bytes | web_export.json / log |
| ソース梱包 | PASS、ゲーム/data 104ファイルを検証証拠と照合、ZIP整合確認 | source_archive.json |

再現は `python3 tools/run_checks.py`。seed入力20261111。ボットは新規Sessionから行動/練習/会話/試合をコマンドで実行し、保存復帰以外の状態注入は行わない。途中の重要選択は9/10、告白/友情の約束は11/1、成功最終章は3/25。T/Pの比較と境界試験は合成状態であり、実到達に算入しない。

年度末のJSON読込みに1 ULP差を検出し、schema 2の小数を8バイトの$f64表現で保存して解消した。追加したマネ支援比較は能力100で差が出ないため、能力50の条件fixtureへ修正して再検査。上限未満で実成長が増えることを確認した。

M1 home画像は司令塔が取得した既存証拠。本ランでPNGを新たに取得したとは報告しない。ブラウザ保存永続性・HTTP実操作・実機・実負荷は未検証。音は未制作。UIスタイルスキャナーはGDScript非対応で0ファイルのため、その結果を検査PASSに使っていない。

残り21名42系統、21技能詳細/成果判定、他校4校AI、手動大会登録/交代、全文回想等、完成絵・音は未制作。全39ACの全体判定はacceptance_results.json/ docs/TRACEABILITY.mdで未完を保持する。M1総合の最終判定は司令塔。コミット待ち、push・公開なし。

7段階の検証後に、Webの本文JSONを明示的に含めるexport設定と梱包補助だけを更新した。本体GDScript・本文・dataは検証時と同一。変更したexport設定は実際の書出しとPCKの読込み（64イベント、日次から会話、schema 2）で検証し、reports/web_export.jsonのexport_inputsとweb_package_probe.logへ記録。ソース梱包ではこの1設定だけを追加証拠と照合し、未検証の本体変更は拒否する。

作業中、別作業で追加されたreports/art_samples/（ART_DIRECTION.mdを含む）とreports/screenshots/sample_*.pngを確認した。上書き・削除せず参考資料として保持・ソースZIPへ同梱する。M2本体には未統合で、当ランの生成・実描画検証の証拠には算入しない。次の素材担当はART_DIRECTION.mdを引き継ぐ。
