"""Finalize M4 handoff from actual evidence, after checks and Web export succeed."""
from pathlib import Path
import datetime, hashlib, json
ROOT=Path(__file__).resolve().parents[2]
def read(p): return json.loads((ROOT/p).read_text())
def write(p,text): (ROOT/p).write_text(text.rstrip()+'\n')
def dump(p,data): write(p,json.dumps(data,ensure_ascii=False,indent=2))

checks=read('reports/checks.json')
assert len(checks['checks'])==15 and all(x['status']=='PASS' for x in checks['checks'])
assert read('reports/m4_evidence.json')['status']=='PASS'
web=read('reports/web_export.json'); assert web['status']=='PASS'
version=read('game/content/master/manifest.json')['content_version']
stats={n:read('reports/'+n+'.json') for n in ['m1_tests','ui_tests','m2_tests','m3_tests','m4_all_tests']}
for n in ['m2_tests','m3_tests','m4_all_tests']: assert stats[n]['status']=='PASS' and stats[n]['content_version']==version
plays=read('reports/m4_all_playthroughs.json'); paths=plays['paths']
assert len(paths)==12 and all(x['status']=='PASS' for x in paths)
assert len(plays['saves'])==48
old_saves=sum(x.get('source_content_version',version)!=version for x in plays['saves'])
for n,total in [('capture_m4_preparation',24),('capture_m3_preparation',22)]:
 d=read('reports/'+n+'.json');assert d['status']=='PASS' and len(d['captures'])==total
owners=['C02','C03','C04','C06','C07','C08']
chars={x['id']:x for x in read('data/characters.json')['items']}
dump('reports/m4_regression_progress.json',{'status':'PASS','updated_utc':checks['timestamp_utc'],'passed_stages_observed':[x['name'] for x in checks['checks']],'current_stage':None,'remaining':[],'final_evidence':'reports/checks.json','source_digest':checks['source_digest']})
milestone='reports/m4_authoring/production_milestones.md'
if not (ROOT/milestone).exists():
 text=(ROOT/'docs/STATE.md').read_text()
 write(milestone,'# 人物別完了と中断・再開の記録\n\n最終判定はreports/checks.json。以下は途中の記録。\n\n'+text[text.index('## 第4ラン途中記録：C02完了'):])

accept=read('reports/m4_start/acceptance_results.json')
accept['updated_utc']=datetime.datetime.now(datetime.timezone.utc).isoformat()
accept['scope']='M4-1 six new owners / twelve routes; total 18 of 48 authored; recorded M1-M3 regression retained across restart; M4 rendering/browser not run'
accept['gates']={'M4_1_requested_automatic_scope':'PASS','M3_requested_automatic_scope':'PASS_REGRESSION','M3_visual_acceptance':'PASS_MUSE_2026_11_12','M4_visual_acceptance':'AWAITING_MUSE_PREPARED_ONLY','full_48_story_routes':'NOT_PRODUCED_30_REMAIN','browser_execution':'NOT_RUN','browser_save_persistence':'NOT_RUN','web_export':'PASS','source_archive':'SEE_reports/source_archive.json_OUTSIDE_ZIP','commit':'PENDING_MUSE_READ_ONLY_GIT'}
changes={
1:('原30名・対象24名・48系統・53関係・24奥義を保持。本文は9名18系統。','本文完成数18/48。残り15名30系統は未制作。'),
2:('新6名それぞれの原relationship_idsを全て本文へ収録。ID結合と要求字形を照合。','残り30系統、全53関係の描写、完成素材は未制作。M3実描画はMuse検収済、M4は準備のみ。'),
3:('新規12系統が通常コマンドで365日完走。高3の3名は進路・卒業本文も読了。','C16の個別本文は未制作。全48系統の年間到達は未完。'),
7:('新6名の大会・奥義・個別会話の競合、保留、翌日再開、期限境界を検査。','全48本文と場所・遠方予定の競合は未検証。期限切れ専用の画面通知は未実装。'),
9:('得点・ゲーム・団体の打切りと未実施対戦の回帰を実施。','M3実描画はMuse検収済。M4本文の実描画は未検証。'),
12:('他校への操作介入拒否と学校AIを回帰。新本文の他校関係も相談・連絡として分離。','他校9名の個別本文は次ラン以降。'),
14:('24奥義の条件・効果・R/F同値、通常操作による習得と発動を回帰。新6名の奥義本文も読了。','15名の固有奥義本文は未制作。'),
15:('新6名のR/F各年度で同一の本人奥義を習得・実発動。G・奥義課題・交際を独立保持。','本文のない15名の交流脚本は次ラン以降。'),
16:('C24/C25の職務成果と支援奥義を年間3パターンを含めて回帰。','C25の個別本文は未制作。仕事は共通の段階処理。'),
18:('新132イベント・12系統を追加し、計196イベント・18系統。各系統に固有の重要選択と成功終章。','15名30系統の本文は未制作。48outlineを本文に数えない。'),
19:('統合済み9名をownersへ登録。ルート明示選択と交際成立を分けて12年度確認。','残り15名の本文追加とルート解禁は次ラン以降。'),
20:('新6名に告白の返答、同意による友情への見直し、成功条件を満たさない未完本文を用意。','残り15名の本文は未制作。新規12年度は成功経路。未完と期限は条件検査。'),
21:('C14のR/Fと両校全国不出場の年間パターンを回帰。','他校9名の恋愛・友情本文と到達確認は次ラン以降。'),
22:('新6名でT4×P3×7場面の504表示を合法な条件状態で検査。実年度では夏凍結を確認。','残り30系統のT/P差分は未制作。全T/Pへの年間実到達を検証したとはしない。'),
24:('新6名で未登録・欠場・控え・不戦・棄権・実対戦の6状態×7場面、252表示を検査。','残り30系統の出場区分別本文は未制作。条件検査と実到達を区別。'),
25:('216/576名目枠の成功・未完本文を定義。成功/未完の排他と実到達18系統を記録。','360名目枠は本文未制作。未到達のT/P枠はUNRESOLVEDであり、不可能とは扱わない。'),
27:('C02/C03/C04の6年度で引退・進路・卒業・成功終章を確認。Rは進学/競技、Fは進路未定。','高3のC16は個別の恋愛・友情・進路・卒業本文が未制作。'),
28:('新12系統の会話行・選択肢・返答・年度末、計48保存検査を記録。各保存の実施版を明記。','ブラウザ永続性・容量不足・再起動は未検証。quickの画面操作は未実装。'),
29:('schema 3/0.3.0の保持・拒否方針を維持し回帰。本文版不一致は元を保持して拒否。','第3ラン保存もコンテンツ版不一致。自動移行なし。ブラウザ障害は未検証。'),
30:('196イベントへ既存の履歴・既読・回想機構を適用。M3プロフィール回帰と新規保存検査を確認。','ブラウザ上の永続保存は未検証。'),
31:('183状態・901項目のUI構造回帰、新12成功終章×2サイズの撮影準備を実施。','M3実描画はMuse検収済。M4実描画、iPhone/Android、ブラウザ、実タッチは未検証。'),
32:('新6名で大会→奥義の優先、重複保留、翌日再開、選択・見直し・高3期限を検査。','全48系統の競合は未検証。期限切れは再開せず内部理由を残すが専用画面通知は未実装。'),
33:('既存の条件表示を維持し、高3の8月末期限と進路/卒業前提を操作文書へ記載。','M4本文の実描画と残り30系統の手掛かりは未検証・未制作。'),
34:('196イベントの参照・循環・IDと6原稿のレビューSHAを検査。要求1291文字の欠字0。','残り30本文、全53関係の全文収録、完成素材は未制作。字体包含は実描画の代替ではない。'),
}
extra=['reports/checks.json','reports/m4_all_tests.json','reports/m4_all_playthroughs.json','reports/m4_evidence.json','reports/content_ledger.json','reports/ending_ledger.json','reports/story_validation.json','reports/story_review/m4_index.json','reports/m4_preservation.json','reports/capture_m4_preparation.json','reports/m4_resume/baseline.json']
for item in accept['items']:
 num=int(item['id'][2:]);item['m4_scope_status']='PASS_WITH_RECORDED_LIMITS'
 item['m4_verified_scope']='M1/M2/M3の現本文版の回帰結果を保持。'+item.get('m3_verified_scope','')
 if num in changes:item['m4_verified_scope'],item['remaining_or_limits']=changes[num]
 if item['id']=='AC36':
  item['m4_verified_scope']='既存UI構造と390×844/1280×720の撮影状態を準備。'
  item['remaining_or_limits']='M3実描画はMuse検収済。M4実描画・実タッチ・実機の色識別は未検証。'
 if item['id'] in ['AC37','AC38']:
  item['m4_scope_status']='NOT_RUN';item['m4_verified_scope']='今回の範囲外。従来の未検証を維持。'
 item['evidence_files']=list(dict.fromkeys(item.get('evidence_files',[])+extra))
accept['verified_source_digest']=checks['source_digest'];dump('reports/acceptance_results.json',accept)
trace=['# 第4ラン M4-1の要件対応','','FR35件・AC39件を維持。新6名12系統を追加し、計18/48系統。要件全体の状態と今回の範囲を分ける。M3最終とMuse検収はreports/m4_start/STATE.md。実到達はm4_all_playthroughs.json、注入条件はm4_Cxx_variants.json、検査再開の出所はm4_resume/baseline.json。','','| ID | 要件 | 全体の状態 | M4で確認した範囲 | 残作業・制限 |','|---|---|---|---|---|']
for item in accept['items']:trace.append('| '+' | '.join(str(item.get(k,'')).replace('|','／').replace('\n',' ') for k in ['id','requirement','verification_status','m4_verified_scope','remaining_or_limits'])+' |')
write('docs/TRACEABILITY.md','\n'.join(trace))

table=['| 人物 | イベント数 | R / Fの通常コマンド数 | R / Fの夏結果 | 到達 |','|---|---:|---:|---|---|']
for owner in owners:
 pair=[next(x for x in paths if x['route_id']=='RT'+owner[1:]+'_'+mode) for mode in ['R','F']]
 table.append('| '+owner+' '+chars[owner]['name']+' | '+str(23 if owner in owners[:3] else 21)+' | '+' / '.join(str(int(x['command_count'])) for x in pair)+' | '+' / '.join(x['ending']['T']+'・'+x['ending']['P'] for x in pair)+' | 両方成功・年度終了 |')
route_table='\n'.join(table)
test_rows='\n'.join('| '+label+' | '+str(stats[name]['assertions'])+'項目 PASS | `reports/'+name+'.json` |' for name,label in [('m1_tests','M1回帰'),('ui_tests','UI構造・合成ポインター'),('m2_tests','M2既存6系統'),('m3_tests','M3年間3パターン・24奥義'),('m4_all_tests','M4新規12系統・条件差分')])
remaining='C09、C10、C11、C12、C13、C15、C16、C17、C18、C19、C20、C21、C22、C23、C25'
state=f'''# 第4ラン M4-1 最終状態

2026-11-12。C02・C03・C04・C06・C07・C08をID順に、本文・統合・恋愛/友達の年間到達・yomiyasu推敲まで1名ずつ完了した。新規12系統・132イベントを追加し、合計9名18/48系統・196イベント。今回範囲の未着手・未完はない。全48系統の完成版ではない。

実装・執筆・共有APIと最終統合はCodex、検収・コミットはMuse。担当は新6原稿、annual_rules、story_resolverの条件参照、検査・梱包tools、tests、reports、フォント収録、docs。委任なし。中断前の作業ツリーと証拠を継承した。途中記録は `reports/m4_authoring/production_milestones.md`。

## 本文と実到達

{route_table}

各名に共通6章、恋愛4章、独立した友達4章、奥義2章、見直し1章、成功/未完の結末各2本。高3の3名は進路・卒業を1章ずつ追加。dataの原プロフィール・outline・指定氏名を正とし、人物IDで結合。新6名の原relationship_idsは全件、重複を除き18関係を収録した。

12系統とも通常コマンドのみの年度記録があり、3月25日に成功最終章を読了、3月31日の後にday=365/year_completeへ到達。本人奥義の習得・実発動、夏T/P凍結も確認。実操作・台詞・重要選択・学生状態は `reports/playthrough_RTxx_R/F.json`、一覧は `reports/m4_all_playthroughs.json`。全12記録の本文SHAと最終コンテンツ版が一致する。

C02/C03/C04は9月1日に引退し秋冬の公式出場がない。進路・卒業本文を読んで成功終章へ進む。Rの年度末希望はC02/C04が進学、C03が競技継続。Fは未定のまま卒業しても成功する。合否や進路の実現を確約しない。現役の共通01〜04・奥義01〜02は8月31日までで、現役練習の場面を引退後へ繰り越さない。

## 最終検証と中断からの再開

`tools/run_checks.py` の15段階すべてPASS。終了コード・ログ・出所・対象ハッシュは `reports/checks.json`。

| 検査 | 結果 | 証拠 |
|---|---|---|
{test_rows}
| 本文・証拠の結合 | 196イベント、6稿、12年度、現版SHA一致 | `reports/story_validation.json` / `m4_evidence.json` |
| 撮影準備 | M4 24状態、M3 22状態 PASS | `reports/capture_m4_preparation.json` / `capture_m3_preparation.json` |
| フォント | 要求1291文字、欠字0 | `reports/font_check.json` |

先11段階の成功後に再中断したため、実ログと現コンテンツ版のM2/M3結果を `reports/m4_resume/` へ保持して再利用した。変更は再開用の検査ハーネス2ファイルと撮影補助の型指定1行だけで、本体・data・本文は不変。再開用スクリプトのGodot importは再実行し、撮影補助は修正後の実行で確認。再開時に取得したソースSHAを、過去の実行時に取得したハッシュと偽ってはいない。出所とこの制限はbaseline.jsonおよびchecks.jsonのresult_origin/source_provenanceへ明記した。

完走済みで現版に一致する経路は、実際の終章直前の保存から記録済みコマンドを年度末まで再生し、結末・全読了章・365日の操作計画を照合。未完の経路は新規Sessionから実行した。年度経路や条件状態を捏造して補完していない。段階別は `reports/checks_in_progress.json`、経路別は `reports/m4_resume/route_RTxx.json` に保存。再中断時はソース不変を確認する `python3 tools/run_checks.py --resume` で再開できる。通常の全再実行は引数なし。

新12系統の会話行・選択肢・返答・年度末、計48保存検査の証拠を保持。うち{48-old_saves}件は現コンテンツ版、{old_saves}件は原稿SHAが同じ制作途中の全体版で実施した会話保存検査を引き継いだ。各保存のsource_content_version/reused_fromで区別し、全48回を今回新規に実行したとはしない。各年度末はネイティブ保存で全状態・乱数を照合。会話行・返答の保存では復帰後の次操作も確認した。報告JSONの小数を完全一致で扱った再開検査の失敗はdecimal_comparison_*へ保持し、離散的な日々の操作記録の照合とネイティブ保存の完全一致へ分けて修正した。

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

Webは `release/table-tennis-m4-1-web.zip`（{web['archive']['bytes']:,} bytes）、ソースは `release/table-tennis-m4-1-source.zip`。旧ZIPは保持。Web ZIP内ファイルと、実PCKの196イベント・24技能/成果・6校・日次会話・schema 3往復をネイティブ確認。ブラウザ試験ではない。ソースは検査対象のgame/data/toolsとZIP各ファイルを照合。最終SHAと結果は `reports/web_export.json` / `reports/source_archive.json`（後者は自己参照回避でZIP外）。

コンテンツ版 `{version}`。検査対象ソースダイジェスト `{checks['source_digest']}`。環境は `docs/ENVIRONMENT.md` / `reports/environment_m4.json`。

未制作は15名30系統（{remaining}）。C16には個別進路・卒業も必要。次ランも1名ずつ本文・統合・R/F年度・条件・yomiyasu照合を完了して進める。現在18/48系統、216/576名目枠の本文定義。残る360枠は未制作。定義済みの未到達T/PはUNRESOLVED。C16追加時はvalidate_storyとPCK probeの高3章の期待値も更新する。

新6名は完成しており再生成しない。reports/m4_authoring/Cxx.pyは初稿作成履歴で、最終稿を上書きするため再実行しない。完成絵・音・PC最適化は範囲外。素材方向は `reports/art_samples/ART_DIRECTION.md`。全FR/ACの未完はTRACEABILITYとacceptance_resultsへ残す。

コミット待ち。.git書込み・公開・push・課金・外部送信なし。CODEX_RUN4_PROMPT.mdとrun4.logを保持。
'''
write('docs/STATE.md',state)

write('docs/TASKS.md','''# 第4ラン M4-1 作業台帳

実装・執筆・共有API・統合はCodex、検収・コミットはMuse。委任なし。人物別完了と中断の履歴はreports/m4_authoring/production_milestones.md。

| 作業 | 状態 | 証拠・範囲 |
|---|---|---|
| C02→C03→C04→C06→C07→C08 | 全6名完了 | 人物ごとに本文・統合・R/F365日・推敲を終えて次へ。132イベント追加 |
| 独立した恋愛/友達12系統 | 制作・実到達検証済 | 共通、重要選択、成功/未完、奥義、見直し、T/P・出場・関係差分 |
| 高3の3名 | 制作・検証済 | 引退期限、進路・卒業本文、未定でも成功、秋冬公式出場なし |
| 統合・保存 | 検証済 | 9 owners、24評価対象、student読取。schema 3を維持 |
| 新12年度 | 検証済 | m4_all_playthroughs、全て現版day365・成功終章読了 |
| 保存 | 証拠48件 | 制作時の会話検査と最新年度末確認を実施版ごとに明記。STATE参照 |
| 条件・競合・期限 | 検証済 | T/P504・出場252・進路48表示。条件注入は実到達と区別 |
| M1/M2/M3回帰 | PASSを保持 | 既存6系統、年間3パターン、24奥義、UI183状態 |
| 全体検査・再開 | 15段階PASS | checks.json。段階と経路を保存し、ソース一致時に--resume |
| yomiyasu | 全6稿実施・照合済 | 原文/最終稿/CLI/採否/verify、story_review/m4_index.json |
| 撮影 | 準備済・Museへ | M4 24状態、M3回帰22状態。M4実描画は未実施 |
| Web・ソース | M4-1名で梱包 | 最終SHAとZIP照合はweb_export/source_archive.json |
| 残り15名30系統 | 未着手・範囲外 | 18/48系統、216/576名目枠定義。360枠未制作 |
| 完成素材・音・PC最適化 | 範囲外・未制作/未実施 | ART_DIRECTIONを保持 |
| ブラウザ・永続保存・実機 | 未検証 | 今回実行しない |
| コミット | コミット待ち | Muse担当。.git読取り専用、公開・push・課金・外部送信なし |

最終件数・未実装・期限通知の制限はSTATEとTRACEABILITY。M3実描画はMuse検収済みで、M4の撮影準備とは区別する。
''')
decisions=(ROOT/'docs/DECISIONS.md').read_text().split('## 第4ラン途中記録：C02完了')[0].split('## 第4ラン M4-1の実装判断')[0].rstrip()
decisions+='''

## 第4ラン M4-1の実装判断

- RUN4-01: 指定6名をID順に1名ずつ完成。初稿・推敲・統合・通常R/F年度を終えて次へ進む。途中記録はproduction_milestonesへ保持。
- RUN4-02: 人物別JSONを既存契約へ追加し、原プロフィール・outline・relationship_idsを正とする。M2原稿と技能/成果runtimeを変更しない。初稿作成補助は再生成用ではない。
- RUN4-03: student条件で既存year.studentsを読む。状態更新やschemaを増やさず進路・卒業へ接続。高3の成功終章は卒業章読了も必要。
- RUN4-04: 高3の現役共通01〜04・奥義01〜02は8/31まで。以後は相談・進路・卒業・連絡。希望4差分は合否や実現を断言しない。
- RUN4-05: 本文統合順にownersを増やし最終9名、評価は24名。48系統・576名目枠を減らさない。
- RUN4-06: 通常コマンド実到達とCONDITION_TEST_ONLYを分ける。新6名をM3の奥義回帰対象から除外しない。
- RUN4-07: schema 3/0.3.0、プロフィールschema 1と保存先を維持。本文版が違う第3ラン保存は元を保持して拒否。推測移行なし。
- RUN4-08: yomiyasuの原文/最終稿/CLI/採否/verifyをSHAで結ぶ。C06の休日断定を除去して再推敲・R/F再検証。画面202文字列は本文不変、ソース行移動だけ再照合。
- RUN4-09: 利用者指定に従い実描画・ブラウザ・永続保存は実行しない。実到達保存から24状態を準備しMuseへ。M3実描画検収は保持。
- RUN4-10: 再中断後は実ログとユーザー確認済みの11段階を再利用。再開時SHAを過去の実行時ハッシュと称さず出所を記録。テストハーネス変更後のimportを再検査。本体・data・本文は不変。
- RUN4-11: 現版の完走済み経路は実保存から記録コマンドを年度末へ再生して照合。会話保存の既存証拠は元のcontent_versionを保持。報告JSONの小数完全一致とネイティブ保存の完全一致を混同しない。段階/経路のチェックポイントを永続ファイルへ置く。
- RUN4-12: Web/ソースをM4-1名で旧版を残して梱包しハッシュ照合。コミット待ち。公開・push・課金・外部送信・Git書込みなし。
'''
write('docs/DECISIONS.md',decisions)
write('reports/verification_summary.md',f'''# 第4ラン M4-1 検証結果

指定6名12系統を制作・統合・推敲し、全て通常コマンドで365日と成功最終章へ到達。本文は計18/48系統・196イベント。

| 検査 | 結果 | 証拠 |
|---|---|---|
| tools/run_checks.py | 15段階全PASS | checks.json。再利用した実ログの出所を明記 |
{test_rows}
| 新規保存 | 48件の証拠、現版{48-old_saves}件・原稿同一の制作途中版{old_saves}件 | m4_all_playthroughs.json saves |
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

{route_table}

実年度は新規Sessionと通常コマンド、保存復帰のみ。再中断後は現版完走済みの実保存から記録コマンドを再生し、未完の経路を新規実行。過去の会話保存検査を現版で新規実行したとはせず、各実施版を記録。先11段階の実ログ・結果と再開時ソースSHAの出所はm4_resume/baseline.json。最終の検査対象SHAはchecks.json。

216/576名目枠の本文を定義。未到達のT/PはUNRESOLVED、残り360枠は未制作。残り15名30系統、完成絵・音、PC最適化、実機/ブラウザ/性能は今後の範囲。期限切れ保留は再開せず内部理由を保持するが、専用画面通知は未実装。

初回fixtureと再開照合の修正前失敗は開発履歴として保持。最終判定はchecks.jsonとm4_all_tests.json。schema 3/0.3.0とプロフィールschema 1を維持し、異なる本文版は元を保持して拒否する。

コンテンツ版 `{version}`。ソースダイジェスト `{checks['source_digest']}`。全再実行は `python3 tools/run_checks.py`、同ソースでの再開は `--resume`。Web/ソースはexport_web.py/package_source.py。コミット待ち、公開・push・課金・外部送信なし。
''')
print('Final M4 documents and 74 acceptance rows updated from actual evidence.')
