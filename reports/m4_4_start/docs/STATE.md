# 第6ラン M4-3 最終状態

2026-11-12。C16・C17・C18・C19・C20をID順に、本文・統合・恋愛/友達の通常年度・両校全国不出場年度・条件検査・yomiyasu推敲まで1名ずつ完了した。今回の5名に未着手・未完はない。新10系統・107イベントを追加し、合計20名40/48系統・429イベント。残りC21・C22・C23・C25の4名8系統と完成絵・音は未制作であり、全体完成とは報告しない。

Codex1名が本文、annual_rules、tests、検査・撮影・配布tools、フォント、reports、台帳と最終統合を担当。委任なし。検収・コミットはMuse。開始時の第5ラン最終状態とMuse検収はreports/m4_3_start/docs/STATE.mdに保持した。コミット待ち。.git書込み・公開・push・課金・外部送信なし。

## 本文と実到達

| 人物 | イベント数 | R / F通常コマンド数 | R / Fの夏結果 | 到達 |
|---|---:|---:|---|---|
| C16 藤城 九葉 | 23 | 1772 / 1768 | T2・P1 / T2・P1 | 両方成功・day365 |
| C17 白河 まひる | 21 | 1837 / 1832 | T2・P0 / T2・P0 | 両方成功・day365 |
| C18 牧瀬 伊織 | 21 | 1787 / 1785 | T2・P0 / T2・P0 | 両方成功・day365 |
| C19 小鳥遊 芽依 | 21 | 1835 / 1831 | T2・P2 / T2・P2 | 両方成功・day365 |
| C20 鳴瀬 柚羽 | 21 | 1741 / 1739 | T2・P1 / T2・P1 | 両方成功・day365 |

C16は共通6・恋愛4・独立友情4・奥義2・見直し1・成功/未完の結末各2に進路と卒業を加えた23イベント。他4名は各21イベント。全稿で原プロフィール、outline、指定氏名・読み、当該relationship_idsを照合した。恋愛と友情は異なる重要選択と成功最終章を持ち、G・奥義課題・交際・夏T/P・他校所属を既存の別状態で扱う。

C16の現役共通01〜04・奥義01〜02は8月31日まで。9月1日の引退、10月以降の進路4希望、3月1日の卒業をM3の既存処理から読み、個別進路・卒業本文へ接続した。成功終章は卒業章の読了も要求する。秋冬公式戦への現役出場がなく、期限切れの現役場面が保留から開かないことを検査した。C17に登場する九葉は共有済み映像の対話。C20は高2で、今年度の引退・卒業対象にしていない。

新10系統は通常コマンドだけで成功最終章を読み、day365/year_completeへ到達した。本人奥義の習得・実発動、夏T/Pの固定を確認。reports/playthrough_RT16〜RT20_R/F.jsonに全コマンド・台詞・選択・年度状態、reports/m4_all_playthroughs.jsonにM4の34年度と136保存検査がある。M2の6年度と合わせて既存30＋新10の40系統を最終コンテンツ版で通した。中断前に完了した年度の全コマンド記録を保持した。再開時は同じコンテンツ版・ゲーム処理とテストのソースが一致する23系統を実際の終章直前保存から記録コマンドで年度末まで再生し、読了した章の記録・日次計画・夏結果を照合し、保存の状態・乱数の往復を確認した。残る11系統を新規Sessionから実行した。保存再開を新規の年度全実行へ数え替えていない。

C15〜C20は、汐風と対象校がともに夏の団体全国へ出場しないR/Fの追加12年度も成功した。新5名分は10年度。reports/m4_independent_paths.jsonとm4_Cxx_both_absent_R/F.jsonに通常登録・休養・交流コマンド、全国出場校、読了終章を残した。全国個人の出場と団体の不出場は混同しない。

新5名のT4×P3×7場面=420表示、出場6状態×7場面=210表示をCONDITION_TEST_ONLYとして別に検査した。大会・奥義・個別会話の競合、保留・重複送信・翌日再開、9月末のルート期限、12月末の見直し期限、G未達時の未完を確認。高3の進路4種とC15の実対戦差分も回帰。未到達のT/Pを実年度到達と称さない。期限切れの専用画面通知は未実装のまま。

## 最終検証

`python3 tools/run_checks.py` の17段階すべてPASS。初回ログはreports/m4_3_full_checks.log、継続ログはreports/m4_3_resume_checks.log。最終回帰中のランタイム再起動後、ソース完全一致を確認し、完了済み11段階の開始時刻・終了コード・ログを保持して `python3 tools/run_checks.py --resume` で残工程を完了した。各段階と実ソースSHAはreports/checks.json。中断・再開時刻はreports/m4_3_checks_execution.jsonとm4_3_resume_checks_execution.json。第5ランの旧本文版のPASSとは分けている。

| 検査 | 結果 | 証拠 |
|---|---|---|
| M1回帰 | 1887項目 PASS | reports/m1_tests.json |
| UI構造・合成ポインター | 903項目 PASS | reports/ui_tests.json |
| M2既存6系統 | 1369項目 PASS | reports/m2_tests.json |
| 年間3パターン・24奥義 | 1835項目 PASS | reports/m3_tests.json |
| M4の34系統・追加12年度・条件 | 32369項目 PASS | reports/m4_all_tests.json |
| 原稿・実到達・条件・推敲の結合 | 429イベント、M4の17名34年度、現版・SHA一致 | reports/story_validation.json / m4_evidence.json |
| 撮影準備 | 新20状態、旧M4 24・M4-2 26・M3 22状態 PASS | reports/capture_m4_3_preparation.jsonほか |
| フォント | 要求1324文字、欠字0 | reports/font_check.json |

C17の制作途中でランタイムが再起動した。完了済みC16とC17原稿・CLI記録を保持し、中断時source_filesと再開時の一致を確認した。完了報告のないC17の検査を再実行してからC18へ進んだ。中断証拠はreports/m4_3_restart、各人の制作時証拠とSHAはreports/m4_3_authoring/production.json・production_milestones.md。制作途中版の結果を最終版の結果へ書き換えていない。最終回帰のM4途中で起きた2度目の中断はreports/m4_3_checks_restartへ別保存。そこまでの21年度と、同版C20の個別検証2年度のチェックポイントを保持した。C20個別検証後の差分はgame/READMEとフォント・ライセンスのみで、ゲーム処理とテストのソースは一致。更新フォントは欠字検査・import・最終書出しへ別に結び付けた。

## 実装と推敲

ownersは20名、evaluation_ownersは24名。skill_runtime/objective_runtime、game/src全体、既存15名の本文とteam、原プロフィール・関係・outline・技能/成果、Windows/Linuxを含むexport_presets.cfgは開始時SHAと一致（reports/m4_3_preservation.json）。原データの変更はannual_rules.ownersへの5名追加だけ。masterはsync_dataで生成した。第5ランのstory_resolverの数値比較・型ガードも不変。

検証側ではC16の引退後にaway側からも通常practice_lineupで交代し、P2がnational_entryのC18/C20の条件用記録を追加した。C15の両校全国不出場ボットを新5名へ広げた。保存はゲーム0.3.0/schema 3、プロフィールschema 1、保存先を維持。M4-2を含む旧本文版の保存は元を保持して版不一致で拒否し、自動移行しない。

5稿すべてをyomiyasuのscript手順（地の文はessayも参照）で通読し、原文、修正の採否、誤字確認、lint/diff、verify、原稿SHAをreports/story_review/C16〜C20/へ保存。m4_3_index.jsonは制作順と照合記録。C17は本文変更なし、他4稿は曖昧な地の文を修正し、C18の全国個人未達を明記した。誤字脱字の追加訂正はなし。CLIを文章品質の自動合格とはしない。Cxx.pyは初稿履歴であり、完成稿へ再実行しない。

## 配布と未検証

Webはrelease/table-tennis-m4-3-web.zip（11,299,582 bytes）。実PCKをネイティブで読み、429イベント・24技能/成果・6校・日次会話・schema 3保存往復を確認した。ZIP内WebファイルのSHAを生成物と照合済み。これはブラウザ試験ではない。詳細と最終ハッシュはreports/web_export.json。

ソースZIPはrelease/table-tennis-m4-3-source.zip。game/data/toolsと検査時ソースのSHA一致、およびZIP全エントリーと原本の照合はPASS。梱包結果とSHAはreports/source_archive.jsonを正とし、自己参照を避けて同報告のみZIP外へ置く。旧ZIPとMuseのM3/M4-1/M4-2実描画証拠を保持した。Windows/Linuxの正式梱包は最終ラン。

新10終章を390×844/1280×720の20状態へ準備しただけで、新規PNGは取得していない。Museは `python3 tools/capture_m4.py --batch m4-3` で実描画を引き継げる。ブラウザ実行・保存永続性・実機・実タッチ・性能は未検証。完成絵・音、PC最適化は今回範囲外。

コンテンツ版 `fb6b1b728ef853ddacf08074f41224843ccfc09a2b4ceadfe168de2f08f1d90f`。検査対象ソースダイジェスト `effe5bf4da4b6e1a887ae71a154f9760815cf7ab8ca811e12566e618f5c9bf42`。環境はdocs/ENVIRONMENT.mdとreports/environment_m4_3.json。

残り4名8系統は未制作。480/576名目枠に成功/未完本文を定義し、96枠は未制作。定義済みでも未到達T/PはUNRESOLVEDとし、到達不能と決めつけない。次は(1) Museによる新20状態の実描画検収、(2) reportsと配布ZIPの確認・コミット、(3) C21→C22→C23→C25の最終陣を人物ごとに完成させる。現在、追加の利用者判断を要する項目はない。

## 司令塔検収記録（2026-11-13、Muse、第6ラン）

- `tools/run_checks.py` を司令塔が独立に再実行。途中でランタイム再起動により中断したが、チェックポイント（ソースハッシュ照合つき）から `--resume` で継続し、17段階すべてPASSを確認（前半11段階は同一ツリーに対する自らの実行結果、後半6段階は再開時に新規実行。M4 32,369項目、フォント要求1,324文字・欠字0を含む）。
- 実描画：`tools/capture_m4.py --batch m4-3` を司令塔が実描画で実行し、新規10系統のイベント画面20状態すべて PASS。C16（藤城九葉）の卒業後シーンが正しく表示されることを目視確認。M4-3実描画は PASS に繰り上げる。
- M4-3ゲート：PASS として検収完了（全体では40/48系統・429イベント）。残工程は本文最終陣（C21・C22・C23・C25）、素材フェーズ、最終ラン。ブラウザ実行・保存永続性は未検証のまま（実行方式は Windows exe が主成果物）。
