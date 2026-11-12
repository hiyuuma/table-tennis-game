"""Write M4-2 handoff only from completed current-version evidence."""
from pathlib import Path
import datetime,hashlib,json,subprocess
ROOT=Path(__file__).resolve().parents[2]
def read(p):return json.loads((ROOT/p).read_text())
def write(p,s):(ROOT/p).write_text(s.rstrip()+'\n')
def dump(p,v):write(p,json.dumps(v,ensure_ascii=False,indent=2))
def sha(p):return hashlib.sha256((ROOT/p).read_bytes()).hexdigest()
owners=['C09','C10','C11','C12','C13','C15']
checks=read('reports/checks.json')
assert len(checks['checks'])==16 and all(x['status']=='PASS' for x in checks['checks'])
compat=read('reports/m4_2_type_guard/compatibility.json')
assert compat['status']=='PASS' and checks['source_files']==compat['after_source_files']
preserved_checks=read('reports/m4_2_type_guard/checks.json')
assert compat['before_source_files']==preserved_checks['source_files']
assert preserved_checks['source_files']==read('reports/m4_2_save_fix/compatibility.json')['after_source_files']
retained=[x for x in checks['checks'] if x.get('compatibility_evidence')=='reports/m4_2_type_guard/compatibility.json']
assert len(retained)==14
for item in retained:
 original_item=next(x for x in preserved_checks['checks'] if x['name']==item['name'])
 assert item['prior_verification']==original_item,'Preserve completed stage records and their original source provenance'
version=read('game/content/master/manifest.json')['content_version']
production=read('reports/m4_2_authoring/production.json')
assert [x['owner_id'] for x in production]==owners
for item in production:assert item['manuscript_sha256']==sha('game/content/story/'+item['owner_id']+'.json')
stats={k:read('reports/'+k+'.json') for k in ['m1_tests','ui_tests','m2_tests','m3_tests','m4_all_tests']}
for k in ['m2_tests','m3_tests','m4_all_tests']:assert stats[k]['status']=='PASS' and stats[k]['content_version']==version
plays=read('reports/m4_all_playthroughs.json')
assert len(plays['paths'])==24 and all(p['status']=='PASS' for p in plays['paths'])
assert set(plays['reused_routes'])=={'RT'+o[1:]+'_'+m for o in ['C02','C03','C04','C06','C07','C08','C09','C10','C11','C12','C13'] for m in ['R','F']}
assert len(plays['saves'])==96 and all(s['status']=='PASS' and s['source_content_version']==version for s in plays['saves'])
assert read('reports/m4_evidence.json')['status']=='PASS'
independent=read('reports/m4_independent_paths.json')
assert independent['status']=='PASS' and len(independent['paths'])==2 and independent['content_version']==version
for item in independent['paths']:
 assert item['status']=='PASS' and item['day']==365 and 'SCH_SHIOKAZE' not in item['national_schools'] and 'SCH_A' not in item['national_schools']
assert read('reports/content_ledger.json')['integrated_routes']==30
assert read('reports/story_validation.json')['status']=='PASS'
for name,n in [('capture_m4_preparation',24),('capture_m4_2_preparation',26),('capture_m3_preparation',22)]:
 d=read('reports/'+name+'.json');assert d['status']=='PASS' and len(d['captures'])==n
assert not list((ROOT/'reports/screenshots_m4_2').rglob('*.png')),'New rendering is delegated to Muse; this run is prepare-only'
web=read('reports/web_export.json');assert web['status']=='PASS'
font=read('reports/font_check.json');assert font['status']=='PASS' and not font['missing_glyphs']
original=read('reports/m4_2_start/preservation.json')
preserved={n:{'before':h,'after':sha(n),'unchanged':h==sha(n)} for n,h in original.items() if n!='data/annual_rules.json'}
assert all(x['unchanged'] for x in preserved.values())
before=read('reports/m4_2_start/annual_rules_before.json');after=read('data/annual_rules.json')
before['items'][0]['owners']=after['items'][0]['owners']
assert before==after,'Only annual_rules.owners may change'
runtime_changed=subprocess.check_output(['git','diff','--name-only','--','game/src/domain','game/src/application','game/src/infrastructure'],cwd=ROOT,text=True).splitlines()
assert runtime_changed==['game/src/domain/story_resolver.gd'],'Only the read-only actual-encounter story fact is added'
dump('reports/m4_2_preservation.json',{'status':'PASS','files':preserved,'authorized_change':'data/annual_rules.json owners only; generated masters derive from data','runtime_domain_changes':runtime_changed,'runtime_change_scope':'read-only encounter.Cxx.Cxx fact derived from existing match records; no save state or skill/objective algorithms changed','export_presets_unchanged':True})
chars={x['id']:x for x in read('data/characters.json')['items']}
table=['| 人物 | イベント数 | R / F通常コマンド数 | R / Fの夏結果 | 到達 |','|---|---:|---:|---|---|']
for o in owners:
 pair=[next(p for p in plays['paths'] if p['route_id']=='RT'+o[1:]+'_'+m) for m in ['R','F']]
 table.append('| '+o+' '+chars[o]['name']+' | 21 | '+' / '.join(str(int(x['command_count'])) for x in pair)+' | '+' / '.join(x['ending']['T']+'・'+x['ending']['P'] for x in pair)+' | 両方成功・day365 |')
route_table='\n'.join(table)
test_rows='\n'.join('| '+label+' | '+str(stats[k]['assertions'])+'項目 PASS | `reports/'+k+'.json` |' for k,label in [('m1_tests','M1回帰'),('ui_tests','UI構造・合成ポインター'),('m2_tests','M2既存6系統'),('m3_tests','年間3パターン・24奥義'),('m4_all_tests','M4既存12＋新規12系統・条件')])
remaining='C16・C17・C18・C19・C20・C21・C22・C23・C25'
scope={
1:('30名・対象24名・48系統・53関係・24奥義を保持。本文は15名30系統。','残り9名18系統の本文は未制作。'),
2:('新6名の原関係IDを全件収録。指定氏名・読み・候補ペアをIDで照合。','全53関係の完成描写と残り18系統、完成素材は未制作。'),
3:('新12系統と既存18系統が現版の通常コマンドで年度終了。高3の進路・卒業回帰も維持。','C16の個別本文と全48系統の到達は未完。'),
7:('新6名の大会・奥義・個別会話の競合、保留、翌日再開、期限境界を検査。','全48本文の競合は未検証。期限切れの専用画面通知は未実装。'),
9:('得点・ゲーム・団体の打切り、未実施対戦を現版で回帰。','新M4-2本文の実描画は未検証。'),
12:('他校への操作介入拒否とAI発動を回帰。C15の個別交流は所属校から分離。','残り他校8名の個別本文は未制作。'),
14:('24奥義の条件・効果・R/F同値・通常操作の習得と実発動を回帰。新6名の技能本文を追加。','残り9名の個別奥義本文は未制作。'),
15:('新6名のR/Fそれぞれで同じ本人奥義を習得・実発動。Gと交際は別状態。','残り9名の個別交流本文は未制作。'),
16:('C24/C25の職務成果と支援奥義を年間3パターンを含めて回帰。','C25の個別本文は未制作。仕事は既存の段階処理。'),
18:('新6名12系統・126イベントを追加し、計30系統・322イベント。独立した重要選択と成功終章。','9名18系統は未制作。48outlineを本文完成に数えない。'),
19:('ownersを統合済み15名に更新。主対象・系統と交際状態を分離して現版30年度確認。','残り9名の本文とルート解禁は未制作。'),
20:('新6名に告白拒否、本人同意の友情への見直し、個別未完を収録。条件と期限を検査。','未完の全分岐への年間実到達は未検証。残り9名の本文は未制作。'),
21:('C14の年間回帰とC15のR/F通常年度に加え、両校全国不出場でもC15のR/F成功終章へ到達。','他校8名の本文・年間実到達は未制作。全国出場の全組合せを実到達したとはしない。'),
22:('新6名でT4×P3×7場面=504表示を条件検査。30系統の実年度で夏固定を回帰。','全T/Pへの年間実到達は未検証。残り18系統の差分は未制作。'),
24:('新6名で未登録・欠場・控え・不戦・棄権・実対戦の6状態×7場面=252表示を検査。','条件検査と実到達を分離。残り18系統の差分は未制作。'),
25:('360/576名目枠に成功・未完本文を定義。条件の排他と30系統の実到達を確認。','216枠未制作。定義済みでも未到達のT/PはUNRESOLVED。'),
27:('C02/C03/C04の進路・卒業・秋冬公式不出場を回帰。C12の琴子は夏以後に引退扱い。','C16の個別恋愛・友情・進路・卒業本文は未制作。'),
28:('M4の24年度で会話行・選択・応答・年度末の96保存検査を現版で実施。新規12年度分は48件。','ブラウザ永続性・容量不足・再起動は未検証。quickの画面操作は未実装。'),
29:('schema 3/0.3.0・保存先・元保持の拒否方針を回帰。本文版不一致を自動移行しない。','M4-1を含む旧本文版は非互換。ブラウザ障害は未検証。'),
30:('322イベントへ履歴・既読・回想機構を適用。保存とプロフィールの回帰を実施。','ブラウザ上の永続保存は未検証。'),
31:('UI構造・合成ポインターを回帰し、新12終章とホームを2サイズで準備。','新M4-2実描画・iPhone/Android実機・実タッチは未検証。'),
32:('大会優先、奥義と個別会話、保留の再送、翌日再開、9月末/12月末期限を新6名で検査。','期限切れは内部理由を保持するが専用画面通知は未実装。全48系統は未検証。'),
33:('ホームの固定人数を「交流と育成」へ修正。中立文言の存在と旧文言の不在をUI検査。','新本文の実描画と残り18系統の手掛かりは未検証・未制作。'),
34:('322イベントの参照・循環・ID、新6稿のレビューSHA、現版年度証拠を照合。欠字0。','残り18本文、全53関係の完成描写、完成素材は未制作。'),
}
accept=read('reports/m4_2_start/reports/acceptance_results.json')
accept['updated_utc']=datetime.datetime.now(datetime.timezone.utc).isoformat()
accept['scope']='M4-2 six new owners/twelve routes; 30/48 authored; current-version M1-M4 regression; prepare-only; no browser execution'
accept['gates']={'M4_2_requested_automatic_scope':'PASS','M4_1_Muse_acceptance':'PRESERVED_2026_11_12','M4_2_visual_acceptance':'PREPARED_ONLY_AWAITING_MUSE','full_48_story_routes':'NOT_PRODUCED_18_REMAIN','browser_execution':'NOT_RUN','browser_save_persistence':'NOT_RUN','web_export':'PASS','source_archive':'SEE_reports/source_archive.json_OUTSIDE_ZIP','commit':'PENDING_MUSE_READ_ONLY_GIT'}
for item in accept['items']:
 num=int(item['id'][2:]);item['m4_2_scope_status']='PASS_WITH_RECORDED_LIMITS'
 item['m4_2_verified_scope']='現コンテンツ版でM1〜M3回帰を再実行。'+item.get('m3_verified_scope','')
 if num in scope:item['m4_2_verified_scope'],item['remaining_or_limits']=scope[num]
 if num==36:item['m4_2_verified_scope'],item['remaining_or_limits']='UI配置と390×844/1280×720の撮影状態を準備。','新M4-2の実描画・実機・実タッチは未検証。'
 if num in [37,38]:item['m4_2_scope_status']='NOT_RUN';item['m4_2_verified_scope']='今回範囲外。従来の未検証を維持。'
 item['evidence_files']=list(dict.fromkeys(item['evidence_files']+['reports/checks.json','reports/m4_all_playthroughs.json','reports/m4_evidence.json','reports/story_review/m4_2_index.json','reports/m4_2_preservation.json','reports/capture_m4_2_preparation.json']))
accept['verified_source_digest']=checks['source_digest'];dump('reports/acceptance_results.json',accept)
trace=['# 第5ラン M4-2の要件対応','','FR35件・AC39件を維持。新6名12系統、合計30/48系統。全体の未完と今回の検証を分ける。原稿の制作順はreports/m4_2_authoring/production.json。条件注入は実年度到達に算入しない。','','| ID | 要件 | 全体の状態 | M4-2で確認した範囲 | 残作業・制限 |','|---|---|---|---|---|']
for item in accept['items']:trace.append('| '+' | '.join(str(item.get(k,'')).replace('|','／').replace('\n',' ') for k in ['id','requirement','verification_status','m4_2_verified_scope','remaining_or_limits'])+' |')
write('docs/TRACEABILITY.md','\n'.join(trace))
old=(ROOT/'reports/m4_2_start/docs/STATE.md').read_text()
muse=old[old.index('## 司令塔検収記録'):]
state=f'''# 第5ラン M4-2 最終状態

2026-11-12。C09・C10・C11・C12・C13・C15をID順に、本文・統合・恋愛/友達の通常年度到達・yomiyasu推敲まで1名ずつ完了した。新12系統・126イベントを追加し、合計15名30/48系統・322イベント。今回6名の未着手・未完はない。残り9名18系統は未制作であり、全体完成とは報告しない。

執筆・実装・共有APIと最終統合の責任者はCodex1名、委任なし。検収・コミットはMuse。担当は新6原稿、annual_rules、検査・撮影・配布tools、tests、ホーム小見出し、フォント、reports、台帳。開始時の第4ラン最終＋Muse検収はreports/m4_2_start/docs/STATE.md。

## 本文と実到達

{route_table}

各名21イベント（共通6、恋愛4、独立友情4、奥義2、見直し1、成功/未完の結末各2）。全6稿で原プロフィール・outline・指定氏名と全relationship_idsを照合。人物IDで結合し、G・奥義課題・交際・夏T/P・他校所属を分離した。C09/C11はゲーム獲得と実勝利、C12/C13はダブルスの実登録と候補、C15は夕凪の個人成果と汐風のTを分ける。

新12系統は通常コマンドのみで成功最終章を読み、day365/year_completeに到達。本人奥義の習得・実発動、夏T/P固定を確認した。reports/playthrough_RTxx_R/F.jsonに全コマンド・台詞・選択・年度状態、m4_all_playthroughs.jsonに集計と96保存検査。現コンテンツ版でM2の6年度とM4の24年度を通し、計30系統を確認。その後のC15保存読込修正では、C15の通常R/Fと追加R/Fを再実行。他22系統は実際の終章直前保存から記録済みコマンドを再生し、年度末・全文履歴・日次計画・夏固定を照合した。会話3段階の66保存は元証拠を保持し、22年度末とC15の8保存を更新した。修正前の全実行はreports/m4_2_save_fix/checks.jsonとreports/m4_2_save_fix/m4_all_playthroughs.jsonに保持している。

新6名のT4×P3×7場面=504表示、出場6状態×7場面=252表示はCONDITION_TEST_ONLY。大会・奥義・会話の競合、保留・再送・翌日再開、9月末のルート期限、12月末の見直し期限、G未達の未完を検査。旧高3の進路4種・引退期限も回帰。未到達の全T/Pを実到達と称さない。期限切れの専用画面通知は未実装のまま。

C15は追加で、両校が夏の団体全国へ出場しないR/F各年度も通常コマンドで成功終章とday365へ到達した。記録はreports/m4_independent_paths.jsonとm4_C15_both_absent_R/F.json。莉緒との実対戦4状態×7場面=28差分は別の条件検査。個別試合の勝者を読み、総勝数・不戦・同じペアの相棒を実対戦へ変換しないことと、読取で状態・乱数を変更しないことを確認した。

## 最終検証

tools/run_checks.pyの16段階すべてPASS。06:30 UTCに引数なしで開始し、14段階PASS後の撮影準備中にランタイムが再起動した。同一ソースの--resumeで未完2段階を継続した際、C15終章保存の読込み不一致を検出。勝者の整数がJSON読込みでfloatになると配列内判定から外れるため、story_resolverの1行を数値の等値比較へ修正した。原稿・schema・保存先は不変。

修正前後の全ソースを比較し、ゲーム側の変更がこの1行に限定されること、encounter条件を使う本文がC15だけであること、24実終章保存の本文・状態・乱数の往復と数値型互換を101項目で確認した（reports/m4_2_save_fix/compatibility.json、probe.json）。その証拠に結び付けた `python3 tools/run_checks.py --resume-after-encounter-fix` で、影響しない11段階を元の開始時刻・終了コード・ソースSHAとともに保持。文言結合、import、M4の再検証、原稿・証拠結合、M4-2撮影準備の5段階を実行した。M4はC15の4年度、他22終章の再生、全12名の条件を検査。実ログはreports/m4_2_after_save_fix_checks.log、最終結果はreports/checks.json。過去の実行時SHAを修正後のSHAへ置き換えていない。

最後に同じ1行へ数値型ガードを加え、文字列・bool・null・配列・辞書を例外なく除外した。正常な数値の判定と24実終章保存が変わらないことを129項目で確認（reports/m4_2_type_guard/）。正常状態の年度・条件・撮影準備を作り直さず、`--resume-after-type-guard` でその14段階の元証拠を保持し、文言とソースの再結合・importを更新した。各段階のprior_verificationに直前の証拠を残し、2つの互換性報告でソースSHAを連結している。

| 検査 | 結果 | 証拠 |
|---|---|---|
{test_rows}
| 原稿・条件・実到達結合 | 322イベント・M4の12名24年度、SHA/現版一致 | reports/story_validation.json / m4_evidence.json |
| 撮影準備 | 新26状態、旧M4 24状態、M3 22状態 PASS | reports/capture_m4_2_preparation.jsonほか |
| フォント | 要求{font['glyphs_requested']}文字、欠字0 | reports/font_check.json |

C12のF年度中にもランタイム再起動があった。完了済みC09〜C11とC12原稿・推敲・R証拠を保持し、C12の検査を再実行してからC13へ進んだ。この1回目の再開時の観測SHAを過去の実行時SHAと称さない（reports/m4_2_restart/baseline.json）。最終検査へ過去版のPASSを代入していない。2回目は実行時から保存した同一ソースの14段階を継承している。制作時の記録はreports/m4_2_authoring/production.jsonとproduction_milestones.md。

C15の最初の検査では、通常R/Fと両校全国不出場R/Fの4年度は完走したが、競合を合成した検査用状態に夕凪の練習日数がなく、奥義イベントの優先確認が1件失敗した。学校所属に応じて既存の課題条件を満たす検査用状態へ修正し、条件のみの再確認は1,846項目PASS。その後、最終の全体検査でも年度と条件を再実行した。最初の失敗と修正後ログはreports/m4_2_authoring/C15_condition_fix/へ保持し、C15の完了判定には最終m4_all_tests.jsonを使う。

## 実装と推敲

ownersは15名、evaluation_ownersは24名。skill_runtime/objective_runtimeを再利用し再実装なし。domain変更はstory_resolverの読取条件encounter.Cxx.Cxxのみ。既存の実対戦記録から勝利/敗戦/両方/未対戦を導き、集計勝数や不戦から特定相手との勝利を推測しない。状態・乱数・保存項目を追加変更しない。ホームの「3人の物語」を「交流と育成 · 絵は仮素材」へ変更し、UI検査へ追加。本文の人数が増えても古くならない。画面202文字列は保持し、新小見出し1件を加えてソースと再照合（reports/system_review/m4_2_rebind/）。

ゲーム0.3.0/schema 3、プロフィールschema 1、保存先を維持。本文版が変わるため、M4-1を含む旧版の保存は元を保持して拒否し、自動移行しない。

新6稿すべてをyomiyasuのscript/essayで通読・推敲。原文、変更の採否、誤字修正の有無、lint/diff、最終稿verifyとSHAをreports/story_review/Cxx/へ保存。m4_2_index.jsonに制作順と稿ハッシュ。CLI実行を文章品質の自動合格とはしない。完成稿は再生成しない。reports/m4_2_authoring/Cxx.pyは初稿の履歴。

原人物・関係・outline・技能/成果・既存9名の本文・team・Windows/Linuxを含むexport_presets.cfgは開始時SHAと一致（reports/m4_2_preservation.json）。annual_rulesのownersだけを原データで追加し、masterはsync_dataで変換。30名・24対象・48系統・53関係・24奥義の分母を保持した。

## 配布と引継ぎ

Webはrelease/table-tennis-m4-2-web.zip（{web['archive']['bytes']:,} bytes）、ソースはrelease/table-tennis-m4-2-source.zip。旧ZIPを保持。Web内ファイルのSHAと実PCKの322イベント・24技能/成果・6校・日次会話・schema 3保存往復をネイティブ確認。ブラウザ試験ではない。ソースZIPの実行コード・検査・データ・素材は検査時のSHAと照合。台帳・説明書は検査後に更新し、ZIP各ファイルを梱包時の原本とSHA照合した。最終値はreports/source_archive.jsonへ置く（自己参照回避でZIP外）。

新12終章とホームを390×844/1280×720へ準備しただけで、新規PNGは取得していない。Museは `python3 tools/capture_m4.py --batch m4-2` で実描画を引き継げる。M3/M4-1のMuse実描画検収は保持。ブラウザ実行・保存永続性・実機・実タッチ・性能は未検証。Windows/Linuxの正式梱包は最終ラン。

コンテンツ版 `{version}`。検査対象ソースダイジェスト `{checks['source_digest']}`。環境はdocs/ENVIRONMENT.mdとreports/environment_m4_2.json。

残りは{remaining}の9名18系統。C16には進路・卒業本文も必要。現在360/576名目枠に本文を定義、216枠未制作。定義済みでも未到達T/PはUNRESOLVED。次ランも1名ずつ本文・統合・R/F通常年度・条件・推敲を完了する。完成絵・音・PC最適化は範囲外。

コミット待ち。.git書込み・公開・push・課金・外部送信なし。CODEX_RUN5_PROMPT.md、run5.logを保持。

次の作業は、(1) Museが新12終章とホームの実描画を検収、(2) Museがreportsと配布ZIPを確認してコミット、(3) 次ラン担当がC16から残り9名を1名ずつ制作、の順。C16では既存の高3処理を再利用して個別の進路・卒業まで用意する。現時点で利用者に追加判断を求める項目はない。

## 以前の司令塔検収（履歴）

以下は第4ラン時点の記録。旧小見出しの課題は本ランで修正済み。

{muse}
'''
write('docs/STATE.md',state)
write('docs/TASKS.md',f'''# 第5ラン M4-2 作業台帳

Codexが執筆・実装・共有API・最終統合、Museが検収・コミット。委任なし。

| 作業 | 状態 | 証拠・範囲 |
|---|---|---|
| C09→C10→C11→C12→C13→C15 | 全6名完了 | production.json。各名の本文・統合・R/F年度・推敲後に次へ |
| 新12系統・126イベント | 制作・実到達済 | 重要選択、成功/未完、T/P・出場、関係、奥義 |
| 統合・保存 | 検証済 | 15 owners、24評価対象、schema 3/0.3.0を維持 |
| 既存18系統・年間3パターン・24奥義 | 現版回帰PASS | m2/m3/m4_all_tests |
| 全体検査 | 16段階PASS | checks.json。C15再検証後、数値型ガードの互換性証拠により14段階保持・2段階更新 |
| 条件・競合・期限 | PASS | 新T/P504、出場252表示。注入状態は実到達と分ける |
| yomiyasu | 6稿の通読・推敲・照合完了 | story_review/m4_2_index.json、各稿review.md/verify.log |
| ホーム小見出し | 修正・構造検査済 | 人数に依存しない文言。旧文言不在も検査 |
| 撮影 | 準備済・実描画はMuseへ | 新26状態、旧M4 24・M3 22状態を準備 |
| Web・ソースZIP | 更新・SHA照合 | web_export/source_archive.json |
| 残り9名18系統 | 未制作・範囲外 | {remaining}。360/576枠本文定義、216枠未制作 |
| 完成素材・音・PC最適化・正式native梱包 | 範囲外 | 既存Windows/Linuxプリセット保持 |
| ブラウザ・永続保存・実機 | 未検証 | 今回実行しない |
| コミット | コミット待ち | Muse担当。.git読取専用、公開等なし |

制限と全FR/ACはSTATE・TRACEABILITYを参照。制作時中断はm4_2_restartに記録。
''')
p=ROOT/'docs/DECISIONS.md';previous=p.read_text()
if '## 第5ラン M4-2の最終判断' in previous:previous=previous.split('## 第5ラン M4-2の最終判断')[0]
write('docs/DECISIONS.md',previous+'''

## 第5ラン M4-2の最終判断

- RUN5-01: C09→C10→C11→C12→C13→C15の順で各人の本文・R/F年度・条件・推敲を完了。途中記録と原稿SHAを保持し、再起動後も完成稿は作り直さない。
- RUN5-02: 原プロフィール・outline・全関係IDを正とする。G・奥義課題・交際・夏T/P・他校所属を既存状態で分離。新保存領域や技能/成果の再実装なし。
- RUN5-03: 統合済みownersを15名へ。検査とPCK期待値は制作数に追従し、48系統・576名目枠を減らさない。
- RUN5-04: ホームの固定人数を中立な文言へ変更。UI存在/旧文言不在を検査し、2サイズで準備。描画・ブラウザは利用者指定どおり実行しない。
- RUN5-05: 通常コマンドの年度と注入条件を別証拠にする。未知/未統合の明示対象は検査開始時に拒否し、空対象の成功を防ぐ。
- RUN5-06: 各稿の初稿・最終稿・採否・CLI・verifyをSHAで結ぶ。制作スクリプトは履歴で、推敲後の原稿へ再実行しない。
- RUN5-07: 最終検査は現版で開始し、撮影準備中の再起動後は同一ソースの14段階を保持して再開。C15の保存読込不一致を検出し、数値比較1行を修正。24終章保存の101項目検査と変更範囲のSHA照合を根拠に、影響しない11段階を保持して残る5段階を再検証し全16段階PASS。C15の4年度は再実行、他22系統は記録済み終章から再生。元の全年度・保存・実行時SHAは修正前証拠として保持する。
- RUN5-08: 旧版を保持してM4-2のWeb/ソースZIPを作成。Windows/Linuxプリセット保持、正式native梱包は最終ラン。全配布ファイルのSHAを照合、コミット待ち。
- RUN5-09: C15の莉緒との実対戦差分に必要なencounter読取条件だけを追加。既存の個別対戦記録を集計し、保存領域や技能・成果評価を作り直さない。両校全国不出場の追加R/Fも通常コマンドで検証する。
- RUN5-10: 勝者の比較は数値型に限定してから0/1と等値比較する。JSON由来のfloatを認め、非数値は例外なく除外。101項目の読込互換と、129項目の型ガード・24終章保存で確認。正常状態の既存年度証拠を保持し、変更と互換性を別のSHA付き報告へ残す。
''')
write('reports/verification_summary.md',f'''# 第5ラン M4-2 検証結果

指定6名12系統・126イベントを追加。全て通常コマンドで成功終章読了と年度末へ到達し、計15名30/48系統・322イベントとなった。

| 検査 | 結果 | 証拠 |
|---|---|---|
| run_checks.py | 16段階PASS、C15再検証後の型ガードでは14段階保持・2段階更新 | checks.json / m4_2_type_guard/compatibility.json |
{test_rows}
| 原稿・レビュー・年度・条件 | M4の12名24年度の稿SHA/現版一致 | m4_evidence.json |
| 保存 | M4 96件、現コンテンツ版の66件を保持・30件を更新 | m4_all_playthroughs.json |
| 数値型と終章保存 | 101項目PASS、24終章保存の本文・状態/RNG往復 | m4_2_save_fix/probe.json |
| 不正な型と正常保存の同値 | 129項目PASS、24終章保存の同値を保持 | m4_2_type_guard/probe.json |
| 新6名の条件 | T/P504、出場252表示、競合・保留・期限・未完 | m4_Cxx_variants.json |
| フォント | {font['glyphs_requested']}文字、欠字0 | font_check.json |
| 撮影準備 | 新26・旧M4 24・M3 22状態 | capture_m4_2_preparation.jsonほか |
| 新規実描画 | 未実施、Museへ | prepare-only |
| Web | 実PCKとZIPのSHA照合PASS | web_export.json |
| ソースZIP | 検査対象とZIP各ファイルを照合 | source_archive.json（ZIP外） |
| ブラウザ・永続保存・実機 | NOT_RUN | 利用者指定 |

{route_table}

原稿を完成させた順序と中断再開はm4_2_authoring/production.json、m4_2_restart/、m4_2_restart2/。撮影準備で検出したC15の保存読込問題と、数値比較1行の修正・互換性証拠はm4_2_save_fix/。完了済みの影響しない検証は元のソース証拠で保持し、C15の通常/両校不出場R/F、他22終章の再生、全12名の条件を再確認した。360/576名目枠を定義、216枠未制作。未到達T/PはUNRESOLVED。残り9名18系統・完成素材は未制作。期限切れの専用通知、quick画面、性能・ブラウザ等の制限はSTATE/TRACEABILITYに保持。

コンテンツ版 `{version}`。ソースダイジェスト `{checks['source_digest']}`。コミット待ち、公開・push・課金・外部送信なし。
''')
dump('reports/m4_2_completion.json',{'status':'PASS','completed_owners':owners,'integrated_routes':30,'required_routes':48,'events':322,'content_version':version,'source_digest':checks['source_digest'],'checks':len(checks['checks']),'browser':'NOT_RUN','rendering':'PREPARED_ONLY','commit':'PENDING_MUSE','source_archive_report':'reports/source_archive.json (outside ZIP)'})
print('M4-2 final documentation written from current PASS evidence')
