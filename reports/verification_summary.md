# 第5ラン M4-2 検証結果

指定6名12系統・126イベントを追加。全て通常コマンドで成功終章読了と年度末へ到達し、計15名30/48系統・322イベントとなった。

| 検査 | 結果 | 証拠 |
|---|---|---|
| run_checks.py | 16段階PASS、C15再検証後の型ガードでは14段階保持・2段階更新 | checks.json / m4_2_type_guard/compatibility.json |
| M1回帰 | 1887項目 PASS | `reports/m1_tests.json` |
| UI構造・合成ポインター | 903項目 PASS | `reports/ui_tests.json` |
| M2既存6系統 | 1189項目 PASS | `reports/m2_tests.json` |
| 年間3パターン・24奥義 | 1835項目 PASS | `reports/m3_tests.json` |
| M4既存12＋新規12系統・条件 | 22970項目 PASS | `reports/m4_all_tests.json` |
| 原稿・レビュー・年度・条件 | M4の12名24年度の稿SHA/現版一致 | m4_evidence.json |
| 保存 | M4 96件、現コンテンツ版の66件を保持・30件を更新 | m4_all_playthroughs.json |
| 数値型と終章保存 | 101項目PASS、24終章保存の本文・状態/RNG往復 | m4_2_save_fix/probe.json |
| 不正な型と正常保存の同値 | 129項目PASS、24終章保存の同値を保持 | m4_2_type_guard/probe.json |
| 新6名の条件 | T/P504、出場252表示、競合・保留・期限・未完 | m4_Cxx_variants.json |
| フォント | 1316文字、欠字0 | font_check.json |
| 撮影準備 | 新26・旧M4 24・M3 22状態 | capture_m4_2_preparation.jsonほか |
| 新規実描画 | 未実施、Museへ | prepare-only |
| Web | 実PCKとZIPのSHA照合PASS | web_export.json |
| ソースZIP | 検査対象とZIP各ファイルを照合 | source_archive.json（ZIP外） |
| ブラウザ・永続保存・実機 | NOT_RUN | 利用者指定 |

| 人物 | イベント数 | R / F通常コマンド数 | R / Fの夏結果 | 到達 |
|---|---:|---:|---|---|
| C09 今津 千歌音 | 21 | 1731 / 1728 | T2・P0 / T2・P0 | 両方成功・day365 |
| C10 久寿川 すず | 21 | 1766 / 1766 | T2・P2 / T2・P2 | 両方成功・day365 |
| C11 深江 こはる | 21 | 1702 / 1700 | T2・P0 / T2・P0 | 両方成功・day365 |
| C12 桜川 ひなた | 21 | 1819 / 1819 | T2・P1 / T2・P1 | 両方成功・day365 |
| C13 武庫川 なぎさ | 21 | 1736 / 1735 | T2・P1 / T2・P1 | 両方成功・day365 |
| C15 雨宮 結衣 | 21 | 1818 / 1815 | T2・P0 / T2・P0 | 両方成功・day365 |

原稿を完成させた順序と中断再開はm4_2_authoring/production.json、m4_2_restart/、m4_2_restart2/。撮影準備で検出したC15の保存読込問題と、数値比較1行の修正・互換性証拠はm4_2_save_fix/。完了済みの影響しない検証は元のソース証拠で保持し、C15の通常/両校不出場R/F、他22終章の再生、全12名の条件を再確認した。360/576名目枠を定義、216枠未制作。未到達T/PはUNRESOLVED。残り9名18系統・完成素材は未制作。期限切れの専用通知、quick画面、性能・ブラウザ等の制限はSTATE/TRACEABILITYに保持。

コンテンツ版 `1e06806f00592b33a77ad846472b0c3ce8d8fbe8d1c0d449ff178bf39b1fb110`。ソースダイジェスト `39576dbedb38bcdf870ed68e51388a125432ccfd92651af64c2581e12663f33e`。コミット待ち、公開・push・課金・外部送信なし。
