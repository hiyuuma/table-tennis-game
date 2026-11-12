# 第4ラン M4-1 最終状態

2026-11-12。C02・C03・C04・C06・C07・C08をID順に、本文・統合・恋愛/友達の年間到達・yomiyasu推敲まで1名ずつ完了した。新規12系統・132イベントを追加し、合計9名18/48系統・196イベント。今回範囲の未着手・未完はない。全48系統の完成版ではない。

実装・執筆・共有APIと最終統合はCodex、検収・コミットはMuse。担当は新6原稿、annual_rules、story_resolverの条件参照、検査・梱包tools、tests、reports、フォント収録、docs。委任なし。中断前の作業ツリーと証拠を継承した。途中記録は `reports/m4_authoring/production_milestones.md`。

## 本文と実到達

| 人物 | イベント数 | R / Fの通常コマンド数 | R / Fの夏結果 | 到達 |
|---|---:|---:|---|---|
| C02 御影 澪 | 23 | 1805 / 1800 | T2・P0 / T2・P0 | 両方成功・年度終了 |
| C03 芦屋 めぐみ | 23 | 1777 / 1775 | T2・P2 / T2・P2 | 両方成功・年度終了 |
| C04 香枦園 琴子 | 23 | 1791 / 1789 | T2・P1 / T2・P1 | 両方成功・年度終了 |
| C06 魚崎 つむぎ | 21 | 1812 / 1812 | T2・P2 / T2・P2 | 両方成功・年度終了 |
| C07 姫島 莉緒 | 21 | 1797 / 1794 | T2・P2 / T2・P2 | 両方成功・年度終了 |
| C08 千船 ひより | 21 | 1825 / 1824 | T2・P2 / T2・P2 | 両方成功・年度終了 |

各名に共通6章、恋愛4章、独立した友達4章、奥義2章、見直し1章、成功/未完の結末各2本。高3の3名は進路・卒業を1章ずつ追加。dataの原プロフィール・outline・指定氏名を正とし、人物IDで結合。新6名の原relationship_idsは全件、重複を除き18関係を収録した。

12系統とも通常コマンドのみの年度記録があり、3月25日に成功最終章を読了、3月31日の後にday=365/year_completeへ到達。本人奥義の習得・実発動、夏T/P凍結も確認。実操作・台詞・重要選択・学生状態は `reports/playthrough_RTxx_R/F.json`、一覧は `reports/m4_all_playthroughs.json`。全12記録の本文SHAと最終コンテンツ版が一致する。

C02/C03/C04は9月1日に引退し秋冬の公式出場がない。進路・卒業本文を読んで成功終章へ進む。Rの年度末希望はC02/C04が進学、C03が競技継続。Fは未定のまま卒業しても成功する。合否や進路の実現を確約しない。現役の共通01〜04・奥義01〜02は8月31日までで、現役練習の場面を引退後へ繰り越さない。

## 最終検証と中断からの再開

`tools/run_checks.py` の15段階すべてPASS。終了コード・ログ・出所・対象ハッシュは `reports/checks.json`。

| 検査 | 結果 | 証拠 |
|---|---|---|
| M1回帰 | 1887項目 PASS | `reports/m1_tests.json` |
| UI構造・合成ポインター | 901項目 PASS | `reports/ui_tests.json` |
| M2既存6系統 | 973項目 PASS | `reports/m2_tests.json` |
| M3年間3パターン・24奥義 | 1835項目 PASS | `reports/m3_tests.json` |
| M4新規12系統・条件差分 | 11352項目 PASS | `reports/m4_all_tests.json` |
| 本文・証拠の結合 | 196イベント、6稿、12年度、現版SHA一致 | `reports/story_validation.json` / `m4_evidence.json` |
| 撮影準備 | M4 24状態、M3 22状態 PASS | `reports/capture_m4_preparation.json` / `capture_m3_preparation.json` |
| フォント | 要求1291文字、欠字0 | `reports/font_check.json` |

先11段階の成功後に再中断したため、実ログと現コンテンツ版のM2/M3結果を `reports/m4_resume/` へ保持して再利用した。変更は再開用の検査ハーネス2ファイルと撮影補助の型指定1行だけで、本体・data・本文は不変。再開用スクリプトのGodot importは再実行し、撮影補助は修正後の実行で確認。再開時に取得したソースSHAを、過去の実行時に取得したハッシュと偽ってはいない。出所とこの制限はbaseline.jsonおよびchecks.jsonのresult_origin/source_provenanceへ明記した。

完走済みで現版に一致する経路は、実際の終章直前の保存から記録済みコマンドを年度末まで再生し、結末・全読了章・365日の操作計画を照合。未完の経路は新規Sessionから実行した。年度経路や条件状態を捏造して補完していない。段階別は `reports/checks_in_progress.json`、経路別は `reports/m4_resume/route_RTxx.json` に保存。再中断時はソース不変を確認する `python3 tools/run_checks.py --resume` で再開できる。通常の全再実行は引数なし。

新12系統の会話行・選択肢・返答・年度末、計48保存検査の証拠を保持。うち39件は現コンテンツ版、9件は原稿SHAが同じ制作途中の全体版で実施した会話保存検査を引き継いだ。各保存のsource_content_version/reused_fromで区別し、全48回を今回新規に実行したとはしない。各年度末はネイティブ保存で全状態・乱数を照合。会話行・返答の保存では復帰後の次操作も確認した。報告JSONの小数を完全一致で扱った再開検査の失敗はdecimal_comparison_*へ保持し、離散的な日々の操作記録の照合とネイティブ保存の完全一致へ分けて修正した。

T4×P3×7場面=504表示、出場6状態×7場面=252表示、高3の進路4種×4場面=48表示は、合法な合成結果から自動評価する条件検査。大会・奥義・個別会話の同日競合、保留と再送、翌日再開、9月末のルート期限、12月末の見直し期限、高3の8月末期限、G未達の未完も検査。`reports/m4_Cxx_variants.json` にCONDITION_TEST_ONLYと明記し、実到達に算入しない。期限切れで再開しないことと内部の理由記録を確認したが、専用の画面通知は未実装。

既存6系統の6年度、年間3パターン（通常・両校全国不出場・支援中心）、全24奥義を回帰。M3の追加21名の奥義経路はowners増加で抜けないよう固定し、引退後/卒業後の交流は実訪問と会話読了または連絡記録で確認。全24名の夏・年度末評価、6校の365日、団体途中の保存復帰も維持した。

人物別の初回/再開途中ログにはfixtureや検査コードの修正前の失敗が残る。最終判定は `reports/m4_all_tests.json` と `reports/checks.json`。C06の休日断定を除去する前の記録は `reports/m4_authoring/C06_before_date_correction/`。

## 実装・保存・推敲

ownersはC02/C03/C04/C05/C06/C07/C08/C14/C24、evaluation_ownersは全24名。skill_runtime/objective_runtimeを再利用し、G・奥義課題・交際・T/P・他校所属を分離。ランタイム変更はstory_resolverへの学生状態の読取条件1行のみ。進路・卒業の更新はM3の既存処理を使う。

ゲーム0.3.0/schema 3、プロフィールschema 1、保存先を維持。旧schemaと異なるコンテンツ版は元を保持して拒否。本文追加で版が変わるため第3ラン保存も版不一致となり、自動移行はしない。

全6稿をyomiyasuのscript/essay手順で通読・推敲。採否、誤字修正の有無、lint/diff、原文・最終稿の実データとverifyを `reports/story_review/Cxx/` に保存。一覧は `reports/story_review/m4_index.json`。CLIの実行・SHA一致を文章品質の自動合格とは扱わない。M3画面202文字列は本文を変えず、条件参照追加による行移動を `reports/system_review/m4_rebind/` で再照合した。

M2のC05/C14/C24/team、原人物・関係・outline・技能・成果基準、既存技能/成果runtime、素材方向の12ファイルは開始時SHAと一致（m4_preservation.json）。30名・24対象・48系統・53関係・24奥義の分母は維持。

## 描画・配布と残作業

M3の22状態の実描画はMuse検収済み（`reports/m4_start/STATE.md` と既存capture_m3_rendering.json）。今回の24状態は新12終章の実到達保存から390×844/1280×720へ配置したprepare-only。新規PNGは取得していない。Museは `python3 tools/capture_m4.py` で実描画を引き継ぐ。ブラウザ実行・保存永続性・実機・実タッチ・性能は未検証。

Webは `release/table-tennis-m4-1-web.zip`（11,141,718 bytes）、ソースは `release/table-tennis-m4-1-source.zip`。旧ZIPは保持。Web ZIP内ファイルと、実PCKの196イベント・24技能/成果・6校・日次会話・schema 3往復をネイティブ確認。ブラウザ試験ではない。ソースは検査対象のgame/data/toolsとZIP各ファイルを照合。最終SHAと結果は `reports/web_export.json` / `reports/source_archive.json`（後者は自己参照回避でZIP外）。

コンテンツ版 `43866d0c0f5f7db670d3face26d052480d1a8d05c4659be984a95d383400fe4b`。検査対象ソースダイジェスト `b5a4bdb9800d203a78dc869a6359f480f07f63aed06cbc9ab8c30af431a82108`。環境は `docs/ENVIRONMENT.md` / `reports/environment_m4.json`。

未制作は15名30系統（C09、C10、C11、C12、C13、C15、C16、C17、C18、C19、C20、C21、C22、C23、C25）。C16には個別進路・卒業も必要。次ランも1名ずつ本文・統合・R/F年度・条件・yomiyasu照合を完了して進める。現在18/48系統、216/576名目枠の本文定義。残る360枠は未制作。定義済みの未到達T/PはUNRESOLVED。C16追加時はvalidate_storyとPCK probeの高3章の期待値も更新する。

新6名は完成しており再生成しない。reports/m4_authoring/Cxx.pyは初稿作成履歴で、最終稿を上書きするため再実行しない。完成絵・音・PC最適化は範囲外。素材方向は `reports/art_samples/ART_DIRECTION.md`。全FR/ACの未完はTRACEABILITYとacceptance_resultsへ残す。

コミット待ち。.git書込み・公開・push・課金・外部送信なし。CODEX_RUN4_PROMPT.mdとrun4.logを保持。

## 司令塔検収記録（2026-11-12、Muse、第4ラン＋実行方式の試作）

- `tools/run_checks.py` を司令塔が再実行し、15段階すべてPASS（exit 0）を独立に確認（M4 11,352項目、M2 973、M3 1,835、UI 901含む）。
- 実描画：`tools/capture_m4.py` を Xvfb/X11 実描画で司令塔が実行し、新規12系統のイベント画面24状態（12系統×390×844／1280×720）すべて PASS（reports/capture_m4_rendering.json、reports/screenshots_m4/）。RT02_R の卒業後連絡シーンを目視確認。M4実描画は PASS に繰り上げる。
- 実行方式の試作：export_presets.cfg に Windows Desktop と Linux のプリセットを追加し、両形式の書き出しに成功。**書き出した Linux 実バイナリを Xvfb で単体起動し、ホーム画面が描画されることを実撮影で確認**（reports/native_linux_boot_1280x720.png）。音声は検証環境にデバイスがなくダミードライバへ落ちたが起動に影響なし。Windows exe は PE32+ x86-64 として生成を確認（このVMでは実行不可、ユーザーの Windows PC での起動が初確認になる）。試作バイナリは build/ 配下（table-tennis-m4-1-windows.zip / -linux.zip）に保持し、正式同梱は最終ラン。
- 既知の表示上の課題：ホーム画面の小見出しが「3人の物語」のまま（本文統合が9名になった現在は古い）。次ランで統合済み人数に連動させるか中立な文言へ直す。
- M4-1ゲート：PASS として検収完了（全体では18/48系統）。ブラウザ実行・保存永続性は未検証のまま（実ホスティング時に検証）。
