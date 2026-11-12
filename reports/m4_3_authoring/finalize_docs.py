"""Write final ledgers only after the current-source checks and Web export pass."""
from pathlib import Path
import json, hashlib

ROOT = Path(__file__).resolve().parents[2]
def read(name): return json.loads((ROOT/name).read_text())
def write(name, text): (ROOT/name).write_text(text.strip()+'\n')

checks = read('reports/checks.json')
assert len(checks['checks']) == 17 and all(x['status']=='PASS' for x in checks['checks'])
for name, digest in checks['source_files'].items():
    assert hashlib.sha256((ROOT/name).read_bytes()).hexdigest() == digest, name
web = read('reports/web_export.json')
assert web['status']=='PASS' and web['archive']['entries_match_export']
assert web['archive']['path']=='release/table-tennis-m4-3-web.zip'
for name, digest in web['export_inputs'].items():
    assert hashlib.sha256((ROOT/name).read_bytes()).hexdigest()==digest, name
source_report_path=ROOT/'reports/source_archive.json'
source_report=read('reports/source_archive.json') if source_report_path.exists() else {}
source_verified=(source_report.get('status')=='PASS' and source_report.get('path')=='release/table-tennis-m4-3-source.zip' and source_report.get('tested_source_digest')==checks['source_digest'] and source_report.get('runtime_matches_tested_snapshot') and source_report.get('archive_entries_match_sources'))
source_delivery=('ソースZIPはrelease/table-tennis-m4-3-source.zip。game/data/toolsと検査時ソースのSHA一致、およびZIP全エントリーと原本の照合はPASS。' if source_verified else 'ソースZIPはrelease/table-tennis-m4-3-source.zip。梱包時にgame/data/toolsを検査時のソースSHAへ結び、ZIP全エントリーを原本と照合する。')
assert read('reports/m4_evidence.json')['status']=='PASS'
assert read('reports/m4_3_preservation.json')['status']=='PASS'
production = read('reports/m4_3_authoring/production.json')
assert [x['owner_id'] for x in production] == ['C16','C17','C18','C19','C20']
version = read('game/content/master/manifest.json')['content_version']
font = read('reports/font_check.json')
people = {x['id']:x['name'] for x in read('data/characters.json')['items']}
rows = []
for item in production:
    paths = [read(f'reports/playthrough_RT{item["owner_id"][1:]}_{mode}.json') for mode in ['R','F']]
    assert all(p['content_version']==version and p['ending_read'] and p['ending']['success'] and p['final_day']==365 for p in paths)
    rows.append(f'| {item["owner_id"]} {people[item["owner_id"]]} | {item["events"]} | {paths[0]["command_count"]} / {paths[1]["command_count"]} | {paths[0]["T"]}・{paths[0]["P"]} / {paths[1]["T"]}・{paths[1]["P"]} | 両方成功・day365 |')
test_rows=[]
for label, file in [('M1回帰','m1_tests'),('UI構造・合成ポインター','ui_tests'),('M2既存6系統','m2_tests'),('年間3パターン・24奥義','m3_tests'),('M4の34系統・追加12年度・条件','m4_all_tests')]:
    result=read('reports/'+file+'.json'); assert result['status']=='PASS'
    test_rows.append(f'| {label} | {result["assertions"]}項目 PASS | reports/{file}.json |')
paths=read('reports/m4_all_playthroughs.json')
assert len(paths['paths'])==34 and len(paths['saves'])==136
independent=read('reports/m4_independent_paths.json')
assert independent['status']=='PASS' and len(independent['paths'])==12
restart = read('reports/m4_3_checks_restart/baseline.json')
reused = paths['reused_routes']
assert len(reused)==len(set(reused)) and set(reused)<=set(restart['current_route_checkpoints'])
assert restart['source_digest']==checks['source_digest']
old_checks=read('reports/m4_3_checks_restart/preserved/reports/checks_in_progress.json')['checks']
assert checks['checks'][:len(old_checks)]==old_checks
fresh_count=34-len(reused)
assert read('reports/m4_3_resume_checks_execution.json')['status']=='PASS' 

write('docs/STATE.md',f'''
# 第6ラン M4-3 最終状態

2026-11-12。C16・C17・C18・C19・C20をID順に、本文・統合・恋愛/友達の通常年度・両校全国不出場年度・条件検査・yomiyasu推敲まで1名ずつ完了した。今回の5名に未着手・未完はない。新10系統・107イベントを追加し、合計20名40/48系統・429イベント。残りC21・C22・C23・C25の4名8系統と完成絵・音は未制作であり、全体完成とは報告しない。

Codex1名が本文、annual_rules、tests、検査・撮影・配布tools、フォント、reports、台帳と最終統合を担当。委任なし。検収・コミットはMuse。開始時の第5ラン最終状態とMuse検収はreports/m4_3_start/docs/STATE.mdに保持した。コミット待ち。.git書込み・公開・push・課金・外部送信なし。

## 本文と実到達

| 人物 | イベント数 | R / F通常コマンド数 | R / Fの夏結果 | 到達 |
|---|---:|---:|---|---|
{chr(10).join(rows)}

C16は共通6・恋愛4・独立友情4・奥義2・見直し1・成功/未完の結末各2に進路と卒業を加えた23イベント。他4名は各21イベント。全稿で原プロフィール、outline、指定氏名・読み、当該relationship_idsを照合した。恋愛と友情は異なる重要選択と成功最終章を持ち、G・奥義課題・交際・夏T/P・他校所属を既存の別状態で扱う。

C16の現役共通01〜04・奥義01〜02は8月31日まで。9月1日の引退、10月以降の進路4希望、3月1日の卒業をM3の既存処理から読み、個別進路・卒業本文へ接続した。成功終章は卒業章の読了も要求する。秋冬公式戦への現役出場がなく、期限切れの現役場面が保留から開かないことを検査した。C17に登場する九葉は共有済み映像の対話。C20は高2で、今年度の引退・卒業対象にしていない。

新10系統は通常コマンドだけで成功最終章を読み、day365/year_completeへ到達した。本人奥義の習得・実発動、夏T/Pの固定を確認。reports/playthrough_RT16〜RT20_R/F.jsonに全コマンド・台詞・選択・年度状態、reports/m4_all_playthroughs.jsonにM4の34年度と136保存検査がある。M2の6年度と合わせて既存30＋新10の40系統を最終コンテンツ版で通した。中断前に完了した年度の全コマンド記録を保持した。再開時は同じコンテンツ版・ゲーム処理とテストのソースが一致する{len(reused)}系統を実際の終章直前保存から記録コマンドで年度末まで再生し、読了した章の記録・日次計画・夏結果を照合し、保存の状態・乱数の往復を確認した。残る{fresh_count}系統を新規Sessionから実行した。保存再開を新規の年度全実行へ数え替えていない。

C15〜C20は、汐風と対象校がともに夏の団体全国へ出場しないR/Fの追加12年度も成功した。新5名分は10年度。reports/m4_independent_paths.jsonとm4_Cxx_both_absent_R/F.jsonに通常登録・休養・交流コマンド、全国出場校、読了終章を残した。全国個人の出場と団体の不出場は混同しない。

新5名のT4×P3×7場面=420表示、出場6状態×7場面=210表示をCONDITION_TEST_ONLYとして別に検査した。大会・奥義・個別会話の競合、保留・重複送信・翌日再開、9月末のルート期限、12月末の見直し期限、G未達時の未完を確認。高3の進路4種とC15の実対戦差分も回帰。未到達のT/Pを実年度到達と称さない。期限切れの専用画面通知は未実装のまま。

## 最終検証

`python3 tools/run_checks.py` の17段階すべてPASS。初回ログはreports/m4_3_full_checks.log、継続ログはreports/m4_3_resume_checks.log。最終回帰中のランタイム再起動後、ソース完全一致を確認し、完了済み11段階の開始時刻・終了コード・ログを保持して `python3 tools/run_checks.py --resume` で残工程を完了した。各段階と実ソースSHAはreports/checks.json。中断・再開時刻はreports/m4_3_checks_execution.jsonとm4_3_resume_checks_execution.json。第5ランの旧本文版のPASSとは分けている。

| 検査 | 結果 | 証拠 |
|---|---|---|
{chr(10).join(test_rows)}
| 原稿・実到達・条件・推敲の結合 | 429イベント、M4の17名34年度、現版・SHA一致 | reports/story_validation.json / m4_evidence.json |
| 撮影準備 | 新20状態、旧M4 24・M4-2 26・M3 22状態 PASS | reports/capture_m4_3_preparation.jsonほか |
| フォント | 要求{font['glyphs_requested']}文字、欠字0 | reports/font_check.json |

C17の制作途中でランタイムが再起動した。完了済みC16とC17原稿・CLI記録を保持し、中断時source_filesと再開時の一致を確認した。完了報告のないC17の検査を再実行してからC18へ進んだ。中断証拠はreports/m4_3_restart、各人の制作時証拠とSHAはreports/m4_3_authoring/production.json・production_milestones.md。制作途中版の結果を最終版の結果へ書き換えていない。最終回帰のM4途中で起きた2度目の中断はreports/m4_3_checks_restartへ別保存。そこまでの21年度と、同版C20の個別検証2年度のチェックポイントを保持した。C20個別検証後の差分はgame/READMEとフォント・ライセンスのみで、ゲーム処理とテストのソースは一致。更新フォントは欠字検査・import・最終書出しへ別に結び付けた。

## 実装と推敲

ownersは20名、evaluation_ownersは24名。skill_runtime/objective_runtime、game/src全体、既存15名の本文とteam、原プロフィール・関係・outline・技能/成果、Windows/Linuxを含むexport_presets.cfgは開始時SHAと一致（reports/m4_3_preservation.json）。原データの変更はannual_rules.ownersへの5名追加だけ。masterはsync_dataで生成した。第5ランのstory_resolverの数値比較・型ガードも不変。

検証側ではC16の引退後にaway側からも通常practice_lineupで交代し、P2がnational_entryのC18/C20の条件用記録を追加した。C15の両校全国不出場ボットを新5名へ広げた。保存はゲーム0.3.0/schema 3、プロフィールschema 1、保存先を維持。M4-2を含む旧本文版の保存は元を保持して版不一致で拒否し、自動移行しない。

5稿すべてをyomiyasuのscript手順（地の文はessayも参照）で通読し、原文、修正の採否、誤字確認、lint/diff、verify、原稿SHAをreports/story_review/C16〜C20/へ保存。m4_3_index.jsonは制作順と照合記録。C17は本文変更なし、他4稿は曖昧な地の文を修正し、C18の全国個人未達を明記した。誤字脱字の追加訂正はなし。CLIを文章品質の自動合格とはしない。Cxx.pyは初稿履歴であり、完成稿へ再実行しない。

## 配布と未検証

Webはrelease/table-tennis-m4-3-web.zip（{web['archive']['bytes']:,} bytes）。実PCKをネイティブで読み、429イベント・24技能/成果・6校・日次会話・schema 3保存往復を確認した。ZIP内WebファイルのSHAを生成物と照合済み。これはブラウザ試験ではない。詳細と最終ハッシュはreports/web_export.json。

{source_delivery}梱包結果とSHAはreports/source_archive.jsonを正とし、自己参照を避けて同報告のみZIP外へ置く。旧ZIPとMuseのM3/M4-1/M4-2実描画証拠を保持した。Windows/Linuxの正式梱包は最終ラン。

新10終章を390×844/1280×720の20状態へ準備しただけで、新規PNGは取得していない。Museは `python3 tools/capture_m4.py --batch m4-3` で実描画を引き継げる。ブラウザ実行・保存永続性・実機・実タッチ・性能は未検証。完成絵・音、PC最適化は今回範囲外。

コンテンツ版 `{version}`。検査対象ソースダイジェスト `{checks['source_digest']}`。環境はdocs/ENVIRONMENT.mdとreports/environment_m4_3.json。

残り4名8系統は未制作。480/576名目枠に成功/未完本文を定義し、96枠は未制作。定義済みでも未到達T/PはUNRESOLVEDとし、到達不能と決めつけない。次は(1) Museによる新20状態の実描画検収、(2) reportsと配布ZIPの確認・コミット、(3) C21→C22→C23→C25の最終陣を人物ごとに完成させる。現在、追加の利用者判断を要する項目はない。
''')

write('docs/TASKS.md',f'''
# 第6ラン M4-3 作業台帳

Codexが執筆・実装・共有設定・最終統合、Museが検収・コミット。委任なし。

| 作業 | 状態 | 証拠・範囲 |
|---|---|---|
| C16→C17→C18→C19→C20 | 全5名完了 | reports/m4_3_authoring/production.json。人物ごとに本文・統合・4年度・条件・推敲を完了 |
| 新10系統・107イベント | 制作・実到達済 | 独立した重要選択と終章、成功/未完、T/P、出場、当該関係、奥義 |
| C16引退・進路・卒業 | 検証済 | 9月1日引退、進路4希望、3月卒業。現役場面の期限と保留、秋冬不出場 |
| 統合・保存 | 検証済 | 20 owners・24評価対象、0.3.0/schema 3と保存先を維持 |
| 既存30＋新10系統 | 現版回帰PASS | M2の6年度、M4の34年度。中断前の同版年度記録を保持し、実保存から再開 |
| 両校団体全国不出場 | 追加12年度PASS | C15〜C20のR/F。新5名分は10年度 |
| 年間3パターン・24奥義 | 現版回帰PASS | reports/m3_tests.json / m3_playthroughs.json |
| 全体検査 | 17段階PASS | reports/checks.json / m4_3_full_checks.log |
| 条件・競合・保留・期限 | PASS | 新T/P420表示・出場210表示。条件注入と実到達を分ける |
| yomiyasu | 5稿の推敲・照合完了 | reports/story_review/m4_3_index.json、各稿review.md / verify.log |
| フォント | 1324文字・欠字0 | reports/font_check.json |
| 撮影 | 準備済、実描画はMuseへ | 新20状態。旧M4 24・M4-2 26・M3 22状態も準備 |
| Web | 書出し・PCK検査・ZIP照合済 | reports/web_export.json |
| ソースZIP | {"梱包・全エントリー照合済" if source_verified else "梱包結果はsource_archive.json"} | 検査時ソースと全ZIPエントリーのSHA照合を要求 |
| 原資料・既存本文・runtime・presets | 保持確認済 | reports/m4_3_preservation.json |
| 残り4名8系統 | 未制作・範囲外 | C21・C22・C23・C25。480/576名目枠定義、96枠未制作 |
| 完成素材・音・PC最適化・正式native梱包 | 範囲外 | Windows/Linuxのプリセットと試作は保持 |
| ブラウザ・永続保存・実機・実タッチ・性能 | 未検証 | 今回実行しない |
| コミット | コミット待ち | Muse担当。.git読取専用、公開・push・課金・外部送信なし |

次の3件と全体の制限はSTATE、FR35件・AC39件はTRACEABILITY。C17の中断・再開記録はreports/m4_3_restart、最終回帰の中断・再開記録はreports/m4_3_checks_restart。
''')

old=(ROOT/'reports/m4_3_start/docs/TRACEABILITY.md').read_text()
updates={
1:('PASS','30名・対象24名・48系統・53関係・24奥義を保持。本文は20名40系統。','残り4名8系統の本文は未制作。'),
2:('PARTIAL','新5名の原関係IDを全件収録。氏名・読み・候補と成立をIDで照合。','全53関係の完成描写と残り8系統、完成素材は未制作。'),
3:('PASS','新10系統と既存30系統が現版の通常コマンドで年度終了。高3全4名の進路・卒業も確認。','残り8系統の年度到達は未制作。'),
7:('PARTIAL','新5名の大会・奥義・個別会話の競合、保留、翌日再開、期限境界を検査。','全48本文の競合は未検証。期限切れ専用画面通知は未実装。'),
9:('PASS','得点・ゲーム・団体の打切り、未実施対戦を現版で回帰。','新M4-3本文の実描画は未検証。'),
12:('PARTIAL','他校への介入拒否とAI発動を回帰。新5名の個別交流・本人Pを汐風Tから分離。','他校C21・C22・C23の個別本文は未制作。'),
14:('PASS','24奥義の条件・効果・R/F同値・通常操作の習得と実発動を回帰。新5名の技能本文を追加。','残り4名の個別奥義本文は未制作。'),
15:('PASS','新5名の通常R/Fで同じ本人奥義を習得・実発動。Gと交際は別状態。','残り4名の個別交流本文は未制作。'),
18:('PARTIAL','新5名10系統・107イベントを追加し、計40系統・429イベント。独立した重要選択と成功終章。','4名8系統は未制作。48outlineを完成本文に数えない。'),
19:('PARTIAL','ownersを統合済み20名へ。主対象・系統と交際を分離して現版40年度を確認。','残り4名の本文とルート解禁は未制作。'),
20:('PARTIAL','新5名に告白拒否、本人同意の友情見直し、個別未完を収録。条件と期限を検査。','未完全分岐の年間実到達は未検証。残り4名の本文は未制作。'),
21:('PARTIAL','C14〜C20のR/F通常年度を回帰。C15〜C20は両校団体全国不出場の追加R/Fも成功。','他校3名の本文・年間実到達は未制作。全国出場全組合せの実到達とはしない。'),
22:('PARTIAL','新5名でT4×P3×7場面=420表示を条件検査。40系統の実年度で夏固定を回帰。','全T/Pの年間実到達は未検証。残り8系統の差分は未制作。'),
24:('PARTIAL','新5名で未登録・欠場・控え・不戦・棄権・実対戦の6状態×7場面=210表示を検査。','条件検査と実到達を分離。残り8系統の差分は未制作。'),
25:('PARTIAL','480/576名目枠に成功・未完本文を定義。条件の排他と40系統の実到達を確認。','96枠未制作。定義済みでも未到達T/PはUNRESOLVED。'),
27:('PASS','高3全4名の進路・卒業・秋冬公式不出場を確認。C16の現役場面を8月31日までに限定。','全進路希望と全競技結果の組合せは実年度網羅していない。'),
28:('PARTIAL','M4の34年度で会話行・選択・応答・年度末の136保存検査を現版で実施。新10年度分は40件。','ブラウザ永続性・容量不足・再起動は未検証。quickの画面操作は未実装。'),
29:('PASS','schema 3/0.3.0・保存先・元保持の拒否方針を回帰。本文版不一致を自動移行しない。','M4-2を含む旧本文版は非互換。ブラウザ障害は未検証。'),
30:('PASS','429イベントへ履歴・既読・回想機構を適用。保存とプロフィールの回帰を実施。','ブラウザ上の永続保存は未検証。'),
31:('BLOCKED','UI構造・合成ポインターを回帰。新10終章を2サイズの20状態へ準備。','新M4-3実描画・iPhone/Android実機・実タッチは未検証。旧実描画検収は保持。'),
32:('PARTIAL','大会優先、奥義と個別会話、保留の再送と翌日再開、9月末/12月末期限を新5名で検査。','期限切れの内部理由は保持するが専用画面通知は未実装。全48系統は未検証。'),
33:('PARTIAL','既存の交流と育成の小見出し・利用不可理由・未読情報をUI回帰。新5名の本文条件を照合。','新本文の実描画と残り8系統の手掛かりは未検証・未制作。'),
34:('PARTIAL','429イベントの参照・循環・ID、新5稿のレビューSHA、現版年度証拠を照合。1324文字・欠字0。','残り8系統、全53関係の完成描写、完成素材は未制作。'),
36:('BLOCKED','UI配置を回帰し、390×844/1280×720の新20撮影状態を準備。','新M4-3の実描画・実機・実タッチは未検証。'),
}
table=[]
for line in old.splitlines():
    if not line.startswith('|'): continue
    cells=[x.strip() for x in line.strip('|').split('|')]
    if len(cells)!=5: continue
    if cells[0].startswith(('FR','AC')) and cells[0][2:].isdigit():
        index=int(cells[0][2:])
        if index in updates: cells[2:]=list(updates[index])
        table.append('| '+' | '.join(cells)+' |')
assert len(table)==74
write('docs/TRACEABILITY.md','''
# 第6ラン M4-3の要件対応

FR35件・AC39件を維持。新5名10系統、合計40/48系統。全体の未完と今回の検証を分ける。制作順はreports/m4_3_authoring/production.json。検査対象版と実行ログはreports/checks.json。条件注入は実年度到達へ算入しない。M3/M4-1/M4-2のMuse実描画検収は開始時STATEへ保存し、新M4-3の描画と区別する。

| ID | 要件 | 全体の状態 | M4-3で確認した範囲 | 残作業・制限 |
|---|---|---|---|---|
'''+ '\n'.join(table))

write('reports/verification_summary.md',f'''
# 第6ラン M4-3の検証

現コンテンツ版 `{version}`、ソース `{checks['source_digest']}`。`python3 tools/run_checks.py` の17段階すべてPASS。reports/checks.jsonに実行時刻・終了コード・ログ・対象ソースのSHA、reports/m4_3_full_checks.logに中断前11段階、m4_3_resume_checks.logにその保持と残工程の結果。ソース一致を確認し、同版の{len(reused)}年度は全記録を保持して実際の終章保存から再開、残る{fresh_count}年度は新規Sessionから実行した。M2の6年度と年間3パターン・24奥義も完了済みの同版検証を保持した。

| 検査 | 結果 | 証拠 |
|---|---|---|
{chr(10).join(test_rows)}

新5名はID順に本文・統合・通常R/Fと両校団体全国不出場R/Fの4年度・条件・yomiyasuまで完了。制作途中版の証拠はm4_3_authoring、最終版はplaythrough_RTxx_R/F、m4_all_playthroughs、m4_independent_pathsへ分けた。新T/P420表示・出場210表示は条件検査。C16の期限・進路4希望・卒業、既存C15の実対戦差分を回帰。全48系統の完成や全T/Pへの実到達を示すものではない。

撮影はprepare-only。M4-3の20、M4-2の26、M4-1の24、M3の22状態を準備し、新PNGは取得していない。Museの過去の実描画証拠は保持。フォント要求{font['glyphs_requested']}文字・欠字0。

Web ZIPはネイティブで実PCKを読み、収録429イベント、日次会話、保存往復を確認し、ZIP内容を生成物へSHA照合した。reports/web_export.jsonを参照。{source_delivery}検査時ソース一致と全エントリー照合の詳細はreports/source_archive.jsonを参照する。

環境はGodot 4.7.2.stable.official.ed1daf0bfと対応単一スレッドWebテンプレート。ブラウザは版照会のみ。ブラウザ実行・永続保存・通信断・実機・実タッチ・性能・完成音源の聴取は未実行。期限切れの専用画面通知とquick保存の画面操作は未実装。残る4名8系統、完成絵・音、PC最適化・正式native梱包は次工程。コミット待ち。

再現はrelease/README.mdとgame/README.md。C17中断記録はm4_3_restart、最終回帰の中断記録はm4_3_checks_restart。同一ソースで全体検査が中断した場合だけ `python3 tools/run_checks.py --resume` を使う。旧本文版の保存は移行せず、元を保持して拒否する。
''')
print('Final STATE, TASKS, TRACEABILITY (74 rows), verification summary written.')
