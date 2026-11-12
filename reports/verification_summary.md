# 第4ラン M4-1 検証結果

指定6名12系統を制作・統合・推敲し、全て通常コマンドで365日と成功最終章へ到達。本文は計18/48系統・196イベント。

| 検査 | 結果 | 証拠 |
|---|---|---|
| tools/run_checks.py | 15段階全PASS | checks.json。再利用した実ログの出所を明記 |
| M1回帰 | 1887項目 PASS | `reports/m1_tests.json` |
| UI構造・合成ポインター | 901項目 PASS | `reports/ui_tests.json` |
| M2既存6系統 | 973項目 PASS | `reports/m2_tests.json` |
| M3年間3パターン・24奥義 | 1835項目 PASS | `reports/m3_tests.json` |
| M4新規12系統・条件差分 | 11352項目 PASS | `reports/m4_all_tests.json` |
| 新規保存 | 48件の証拠、現版39件・原稿同一の制作途中版9件 | m4_all_playthroughs.json saves |
| 条件表示 | T/P504・出場252・進路48 | m4_Cxx_variants.json、CONDITION_TEST_ONLY |
| 原稿・レビュー・経路 | 全6稿のSHAと現版12年度が一致 | m4_evidence.json、story_review/m4_index.json |
| 既存原本 | 12ファイル不変 | m4_preservation.json |
| フォント | 1291文字、欠字0 | font_check.json |
| 撮影準備 | M4 24状態、M3 22状態 PASS | capture_m4_preparation.json / capture_m3_preparation.json |
| M4実描画 | 未実施、Museへ | prepare-only、新規PNGなし |
| M3実描画 | Muse検収済 | m4_start/STATE.md、capture_m3_rendering.json |
| Web | PASS、196イベントの実PCKをネイティブ確認 | web_export.json、web_package_probe.log |
| ソースZIP | 検査対象とZIP各ファイルを照合 | source_archive.json、自己参照回避でZIP外 |
| ブラウザ・永続保存 | NOT_RUN | 利用者の指定どおり未検証 |

| 人物 | イベント数 | R / Fの通常コマンド数 | R / Fの夏結果 | 到達 |
|---|---:|---:|---|---|
| C02 御影 澪 | 23 | 1805 / 1800 | T2・P0 / T2・P0 | 両方成功・年度終了 |
| C03 芦屋 めぐみ | 23 | 1777 / 1775 | T2・P2 / T2・P2 | 両方成功・年度終了 |
| C04 香枦園 琴子 | 23 | 1791 / 1789 | T2・P1 / T2・P1 | 両方成功・年度終了 |
| C06 魚崎 つむぎ | 21 | 1812 / 1812 | T2・P2 / T2・P2 | 両方成功・年度終了 |
| C07 姫島 莉緒 | 21 | 1797 / 1794 | T2・P2 / T2・P2 | 両方成功・年度終了 |
| C08 千船 ひより | 21 | 1825 / 1824 | T2・P2 / T2・P2 | 両方成功・年度終了 |

実年度は新規Sessionと通常コマンド、保存復帰のみ。再中断後は現版完走済みの実保存から記録コマンドを再生し、未完の経路を新規実行。過去の会話保存検査を現版で新規実行したとはせず、各実施版を記録。先11段階の実ログ・結果と再開時ソースSHAの出所はm4_resume/baseline.json。最終の検査対象SHAはchecks.json。

216/576名目枠の本文を定義。未到達のT/PはUNRESOLVED、残り360枠は未制作。残り15名30系統、完成絵・音、PC最適化、実機/ブラウザ/性能は今後の範囲。期限切れ保留は再開せず内部理由を保持するが、専用画面通知は未実装。

初回fixtureと再開照合の修正前失敗は開発履歴として保持。最終判定はchecks.jsonとm4_all_tests.json。schema 3/0.3.0とプロフィールschema 1を維持し、異なる本文版は元を保持して拒否する。

コンテンツ版 `43866d0c0f5f7db670d3face26d052480d1a8d05c4659be984a95d383400fe4b`。ソースダイジェスト `b5a4bdb9800d203a78dc869a6359f480f07f63aed06cbc9ab8c30af431a82108`。全再実行は `python3 tools/run_checks.py`、同ソースでの再開は `--resume`。Web/ソースはexport_web.py/package_source.py。コミット待ち、公開・push・課金・外部送信なし。
