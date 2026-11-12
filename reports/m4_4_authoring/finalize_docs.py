"""Finalize Run 7 ledgers only after current-version checks and both packages pass.

Run package_source.py again after this script so that the delivered ZIP includes
the finalized ledgers. This script never edits manuscripts or game/data/tools.
"""
from pathlib import Path
import hashlib
import json
import re

ROOT = Path(__file__).resolve().parents[2]


def read(path):
    return json.loads((ROOT / path).read_text())


def main():
    version = read('game/content/master/manifest.json')['content_version']
    checks = read('reports/checks.json')
    final = read('reports/m4_4_all_48_routes.json')
    invocation = read('reports/m4_4_checks_execution.json')
    continuation = read('reports/m4_4_resume_checks_execution.json')
    restart = read('reports/m4_4_checks_restart/restart.json')
    capacity = read('reports/m4_4_capacity_resume_execution.json')
    restart_2 = read('reports/m4_4_checks_restart_2/restart.json')
    last_run = read('reports/m4_4_final_resume_execution.json')
    restart_3 = read('reports/m4_4_checks_restart_3/restart.json')
    partial_proof = read('reports/m4_4_checks_restart_3/compatibility.json')
    completed_run = read('reports/m4_4_checkpoint_resume_execution.json')
    compatibility = read('reports/m4_4_timeout_change/compatibility.json')
    web = read('reports/web_export.json')
    archive = read('reports/source_archive.json')
    production = read('reports/m4_4_authoring/production.json')
    assert len(checks['checks']) == 18 and all(x['status'] == 'PASS' for x in checks['checks'])
    assert read('reports/m4_4_final_ledger/refresh.json')['status'] == 'PASS'
    assert read('reports/m3_system_ledger.json')['content_version'] == version
    assert read('reports/content_ledger.json')['integrated_routes'] == 48
    assert read('reports/ending_ledger.json')['authored_slots'] == 576
    assert final['status'] == 'PASS' and final['content_version'] == version and final['route_count'] == 48
    assert invocation['status'] == 'INTERRUPTED' and invocation['content_version'] == version
    assert continuation['status'] == 'STOPPED_FOR_TIMEOUT_CAPACITY_ADJUSTMENT' and continuation['content_version'] == version
    assert capacity['status'] == 'INTERRUPTED' and capacity['content_version'] == version
    assert last_run['status'] == 'INTERRUPTED' and last_run['content_version'] == version
    assert completed_run['status'] == 'PASS' and completed_run['content_version'] == version
    assert restart_2['status'] == 'SOURCE_MATCH_CONFIRMED' and restart_2['content_version'] == version
    assert invocation['source_files_at_start'] == continuation['source_files_at_start'] == restart['source_files'] == compatibility['before_source_files']
    assert compatibility['status'] == 'PASS' and compatibility['changed_files'] == ['tools/run_checks.py']
    assert capacity['source_files_at_start'] == restart_2['source_files'] == last_run['source_files_at_start'] == restart_3['source_files'] == partial_proof['before_source_files'] == compatibility['after_source_files']
    assert partial_proof['status'] == 'PASS' and partial_proof['changed_files'] == ['tools/m4_checkpoint_resume.gd', 'tools/run_checks.py']
    assert partial_proof['after_source_files'] == completed_run['source_files_at_start'] == checks['source_files']
    assert len(restart_3['preserved_route_ids']) == 42 and len(restart_3['completed_independent_paths']) == 17
    assert restart_3['remaining_independent_paths'] == ['C23:friendship']
    assert len(continuation['preserved_stages']) == 11
    assert len(restart_2['preserved_stages']) == 11 and len(restart_2['preserved_route_ids']) == 42
    assert len(restart_2['completed_independent_paths']) == 5
    assert web['status'] == 'PASS' and web['archive']['path'] == 'release/table-tennis-m4-4-web.zip'
    assert web['archive']['entries_match_export'] and web['package_content_probe']['status'] == 'PASS'
    assert archive['status'] == 'PASS' and archive['path'] == 'release/table-tennis-m4-4-source.zip'
    assert archive['tested_source_digest'] == checks['source_digest']
    assert archive['runtime_matches_tested_snapshot'] and archive['archive_entries_match_sources']
    assert [x['owner_id'] for x in production] == ['C21', 'C22', 'C23', 'C25']
    assert all(x['status'] == 'PASS' for x in production)
    for item in production:
        assert hashlib.sha256((ROOT / f"game/content/story/{item['owner_id']}.json").read_bytes()).hexdigest() == item['manuscript_sha256']
    tests = {name: read('reports/' + name + '.json') for name in ['m1_tests', 'ui_tests', 'm2_tests', 'm3_tests', 'm4_all_tests']}
    assert all(x['status'] == 'PASS' for x in tests.values())
    assert all(tests[name]['content_version'] == version for name in ['m2_tests', 'm3_tests', 'm4_all_tests'])
    assert tests['m4_all_tests']['retained_independent_years'] == 17
    assert tests['m4_all_tests']['executed_independent_years'] == ['C23:friendship']
    assert len(tests['m4_all_tests']['condition_owners']) == 21
    paths = read('reports/m4_all_playthroughs.json')
    assert len(paths['paths']) == 42 and len(paths['saves']) == 168
    assert sorted(paths['reused_routes']) == sorted(x['route_id'] for x in paths['paths']), 'All 42 finished calendars must be retained and replayed after the capacity adjustment'
    absent = read('reports/m4_independent_paths.json')
    assert absent['content_version'] == version and len(absent['paths']) == 18
    font = read('reports/font_check.json')
    capture_counts = {}
    for suffix in ['m4', 'm4_2', 'm4_3', 'm4_4', 'm3']:
        capture = read(f'reports/capture_{suffix}_preparation.json')
        assert capture['status'] == 'PASS' and capture['content_version'] == version
        capture_counts[suffix] = len(capture['captures'])
    assert capture_counts == {'m4': 24, 'm4_2': 26, 'm4_3': 20, 'm4_4': 16, 'm3': 22}
    names = {x['id']: x['name'] for x in read('data/characters.json')['items']}
    route_table = []
    for item in production:
        owner = item['owner_id']
        route_paths = [read(f'reports/playthrough_RT{owner[1:]}_{mode}.json') for mode in ['R', 'F']]
        route_table.append(f"| {owner} {names[owner]} | 21 | " + ' / '.join(str(p['command_count']) for p in route_paths)
                           + ' | ' + ' / '.join(f"{p['ending']['T']}・{p['ending']['P']}" for p in route_paths) + ' | 両方成功・day365 |')
    test_table = '\n'.join(f"| {label} | {tests[name]['assertions']:,}項目 PASS | reports/{name}.json |" for name, label in [
        ('m1_tests', 'M1回帰'), ('ui_tests', 'UI構造・合成ポインター'), ('m2_tests', 'M2既存6系統'),
        ('m3_tests', '年間3パターン・24奥義'), ('m4_all_tests', 'M4の42系統・追加18年度・条件')])
    state = f'''# 第7ラン M4-4 最終状態

2026-11-13指示。C21→C22→C23→C25をID順に、本文・統合・通常コマンドの恋愛/友達年度・条件検査・yomiyasu推敲まで1名ずつ完了した。4名に未着手・未完はない。新8系統・84イベントを追加し、対象24名・全48系統の本文が揃った。合計513イベント。完成素材と最終ランのPC最適化・FR/AC全件対応・リリース候補は残工程であり、ゲーム全体の完成とは報告しない。

Codex1名が本文、annual_rules、tests、検査・撮影・配布tools、フォント、reports、台帳と最終統合を担当。委任なし。検収・コミットはMuse。第6ラン最終状態とMuse検収は `reports/m4_4_start/docs/STATE.md` に保持した。**コミット待ち**。.git書込み・公開・push・課金・外部送信なし。実行時刻は環境時計のUTC値を改変せず記録した（依頼日と環境の日付が異なる）。

## 本文と実到達

| 人物 | イベント数 | R / F通常コマンド数 | R / Fの夏結果 | 到達 |
|---|---:|---:|---|---|
{chr(10).join(route_table)}

4名とも共通6・恋愛4・独立友情4・奥義2・見直し1・成功/未完の結末各2、計21イベント。原プロフィール・outline・指定氏名と読み・当該relationship_idsを照合した。主人公は高校2年生の学生コーチ、高瀬一毅。友情には恋愛とは異なる重要選択と成功最終章がある。G・奥義課題・交際・夏T/P・他校所属は既存の別状態を使う。

C21は相棒との対話と自分の希望、C22は過去の憧れと現在の本人への向き合い、C23は冗談の奥にある怖さと本人が選ぶ戦い方、C25は頼まれ事の分担と自分の企画を描いた。C23の氏名「蓮花」と奥義名「蓮華の変奏」は原データの字形を保つ。C22/C23は汐風T、星鳳の団体出場、本人の個人戦P、特定相手との実対戦を分ける。C25は競技出場を作らず、準備・連絡・分担・引継ぎ・企画改善の実行記録からPを評価する。年度後半の物語上の企画を夏のPへさかのぼって加算しない。

最終コンテンツ版でM2の6系統とM4の42系統、全48系統が成功最終章を読了してday365/year_completeへ到達した。M2の6年度は最初の全体検査で完了。M4の40年度はランタイム再起動後に新規Sessionから通常コマンドだけで完了し、C25の2年度は人物別検証で同版・同ゲーム処理/テストにより完了していた。検証時間枠の調整後は、完了済みM4の42系統すべてについて実際の終章直前保存から記録コマンドを年度末まで再生し、読了章・日次計画・夏結果・状態と乱数の保存往復を照合した。三度目の再起動後は、この再生済みの42系統・168保存のPASS記録をハッシュ照合して保持した。年度全体や保存再生をもう一度実行したとは報告しない。旧版の成功結果や条件注入を年度到達へ代入していない。`reports/m4_4_all_48_routes.json` は48件それぞれの版・原稿SHA・年度証拠SHA・実際に読んだ成功最終章の本文を照合する。M4の保持した会話保存には出所と当時の版を残した。

C15〜C23は、汐風と対象校がともに夏の団体全国へ出場しない方針でもR/Fの追加18年度を完走した。新3名分は6年度。通常登録・休養・交流コマンドと初期seedだけを使い、能力や結果は注入していない。`reports/m4_independent_paths.json` と `m4_Cxx_both_absent_R/F.json` に全国出場校、全コマンド、読了終章を記録。個人全国出場と団体不出場を区別した。

新4名のT4×P3×7場面=336表示、選手3名の出場6区分×7場面=126表示、C25の仕事6状態×7場面=42表示をCONDITION_TEST_ONLYとして検査。C22/C23は各7場面で対戦4状態と星鳳団体出場2状態も確認した。同日大会・奥義・個別会話の優先、保留の再送・翌日再開、9月末のルート期限、12月末の見直し期限、G未達時の未完も検査した。既存の高3進路4種とC15の数値比較・型ガードを含む対戦差分の回帰を維持。条件検査はその状態への年間実到達とは分ける。

## 最終検証

`python3 tools/run_checks.py` の18段階すべてPASS。最初の実行はM4段階でランタイム再起動により中断した。完了済み11段階と現ツリーのgame/data/toolsの全SHA一致を確認し、`--resume` で続行した。その後、通常48系統の記録と不出場4年度が揃った時点で、残る年度の実測所要時間がM4段階の旧2時間上限を超えると分かったため、証拠を保全して計画停止した（実行セッションexit 130）。

M4段階の上限を3時間へ変更し、証拠付きの再開口を追加した。この時点の変更は `tools/run_checks.py` だけ。18段階の標準コマンド定義と実行・合否判定関数のAST、その他すべてのソースSHAが一致することを `reports/m4_4_timeout_change/compatibility.json` で照合し、`--resume-after-timeout-change` で再開した。この実行も42系統の保存再生と不出場5年度の完了後にランタイム再起動で中断した。現ツリーとチェックポイントの全SHA一致を確認して証拠を `reports/m4_4_checks_restart_2/` に保全し、追加のソース変更をせず `--resume` で再開した。

三度目のランタイム再起動は42系統の保存再生と不出場17年度の完了後だった。`reports/m4_4_checks_restart_3/` に元証拠を保存し、ソースSHA一致を確認した。完了済み年度を繰り返さず続けるため、`tools/run_checks.py` に `--resume-completed-m4` を追加し、`tools/m4_checkpoint_resume.gd` から既存M4検証器を継承した。変更はこの2ファイルだけで、ゲーム・data・既存テストのソースは全ファイル不変。標準18段階と実行・合否判定関数のAST一致、保持する証拠のSHA、Godot構文検査をcompatibility.jsonに記録した。再開処理は42系統・168保存・追加17年度の版、原稿、コマンド、日次記録、成功結果とソースを照合して引き継ぎ、C23友達の最後の1年度と全21名の条件検査を既存関数で実行した。

完了済み11段階は元の開始時刻・終了コード・ログ・ソース出所を保持。本文、ゲーム処理、既存の年度・条件検査関数、dataは不変。計画停止前の不出場4年度、二度目の中断前の5年度、三度目の中断前の17年度をそれぞれ別保存した。以前の段階内再確認を別の到達経路へ加算していない。最終再開で実行したassertion数と、保持した過去のPASS件数も分ける。

初回は `reports/m4_4_checks_execution.json`、一度目の再起動後は `m4_4_resume_checks_execution.json`、時間枠調整後は `m4_4_capacity_resume_execution.json`、二度目の再起動後は `m4_4_final_resume_execution.json`、三度目の再起動後から完了までは `m4_4_checkpoint_resume_execution.json`。元証拠は `m4_4_checks_restart/`、`m4_4_timeout_change/`、`m4_4_checks_restart_2/`、`m4_4_checks_restart_3/`。ログは各実行記録のlog欄、最終の全段階とソースは `reports/checks.json`。最終実行の開始・終了ソースSHAは一致した。

C25の人物別検証後に変わったゲーム側ファイルはフォント・ライセンスとgame/READMEであり、ゲーム処理とテストのSHAは一致した。更新フォントは最終版のimport・欠字検査・書出しで別に検証。保存からの再生を、新しい年度全体の再実行へ数え替えていない。

| 検査 | 結果 | 証拠 |
|---|---|---|
{test_table}
| 全48系統の現版到達・読了本文 | 48/48 PASS | reports/m4_4_all_48_routes.json |
| 原稿・実到達・条件・推敲の結合 | 513イベント、M4の21名42系統、現版・SHA一致 | reports/story_validation.json / m4_evidence.json |
| 撮影準備 | 新16状態、旧M4 24・M4-2 26・M4-3 20・M3 22状態 PASS | reports/capture_m4_4_preparation.jsonほか |
| フォント | 要求{font['glyphs_requested']:,}文字、欠字0 | reports/font_check.json |

M4のassertion数は最終再開中に実行した証拠照合、残り1年度、全21名の条件検査の数。保持した42系統・168保存・追加17年度の過去のassertionを新たに実行した数へ足していない。

各人の制作途中版の実行記録は `reports/m4_4_authoring/Cxx/` に固定保存した。制作順、当時の版、原稿SHA、検査結果は `production.json` と `production_milestones.md` に記録。途中版の証拠を最終版へ書き換えていない。

年度検証完了後、本文・結末・M3システム台帳を最終版の証拠から再集計し、本文整合も再確認した。元台帳と更新記録は `reports/m4_4_final_ledger/`。検査途中に作られた旧版のシステム台帳を配布用の最終状態へ残さない。

## 統合と推敲

owners・evaluation_ownersは全24名。原データの変更はannual_rules.ownersへの4名追加のみ。masterはsync_dataで生成。人物30・48系統・53関係・本人固有奥義24種を維持した。skill_runtime/objective_runtime、game/src全体、既存20名の本文とteam、元プロフィール・関係・outline・技能/成果、Windows/Linuxを含むexport_presets.cfgは開始時SHAと一致（`reports/m4_4_preservation.json`）。共有APIと保存領域の追加なし。第5ランstory_resolverの数値比較・型ガードも不変。

検証側はC21〜C23の両校団体不出場年度、C22/C23の対戦・所属校差分、C25の仕事コマンドを追加した。C25の交流試合は選手C05を起用し、本人は支援役。条件検査も実際に得た仕事記録から条件用状態を構成し、選手の勝利を代用しない。保存はゲーム0.3.0/schema 3、プロフィールschema 1、同じ保存先を維持。M4-3を含む旧本文版は版不一致として元を保持して拒否し、自動移行しない。

新4稿すべてをyomiyasuのscript手順で推敲し、地の文にはessayの指針も参照した。原文、全稿の採否・誤字確認、lint/diff、verify、原稿SHAを `reports/story_review/C21・C22・C23・C25/` に保存。索引は `m4_4_index.json`。C21は指示先、C22は助詞、C23は困っている主体、C25は夏の実績と3月の試行の区別を明確にした。短い主題直後の不要な読点も個別に修正。条件・台詞順・効果は維持した。CLIを文章品質の自動合格とはしない。Cxx.pyは初稿履歴であり、完成稿へ再実行しない。

## 配布と引き継ぎ

Webは `release/table-tennis-m4-4-web.zip`（{web['archive']['bytes']:,} bytes）。実PCKをネイティブで読み、24 owners・513イベント・24技能/成果・6校・日次会話・schema 3保存往復を確認した。ZIP内のWebファイルと生成物のSHA一致もPASS。これはブラウザ試験ではない。最終ハッシュは `reports/web_export.json`。

ソースは `release/table-tennis-m4-4-source.zip`。game/data/toolsと検査時ソースのSHA一致、および全ZIPエントリーと原本の照合はPASS。最終台帳を含めて再梱包し、結果・サイズ・SHAは `reports/source_archive.json` を正とする。自己参照を避けて同報告自体はZIP外。旧ZIPと過去のMuse実描画証拠は保持した。Windows/Linuxの正式なネイティブ梱包は最終ラン。

新8終章を390×844と1280×720の16状態へ準備した。今回PNGは取得していない。Museは `python3 tools/capture_m4.py --batch m4-4` で実描画を引き継げる。過去のM4-3までの実描画検収を新本文の実描画済みとして扱わない。ブラウザ実行・保存永続性・実機・実タッチ・性能は未検証。

コンテンツ版 `{version}`。検査対象ソースダイジェスト `{checks['source_digest']}`。環境は `docs/ENVIRONMENT.md` と `reports/environment_m4_4.json`。

576/576名目枠に成功/未完本文を定義し、本文未制作枠は0。定義済みでも未到達T/PはUNRESOLVEDとし、到達不能とは決めつけない。48系統の年度到達を全T/P組合せの到達とは数え替えない。

残工程は、(1) Museによる新16状態の実描画検収と成果物確認・コミット、(2) 素材フェーズの完成絵・音の制作と組込み、(3) 最終ランのPC最適化、FR35件・AC39件の全件対応と未検証項目の整理、Windowsを主成果物とするリリース候補の正式梱包。quickの画面操作、期限切れ専用通知、実機/性能等の残件はTRACEABILITYを参照。追加の利用者判断を要する項目はない。
'''
    (ROOT / 'docs/STATE.md').write_text(state)
    tasks = f'''# 第7ラン M4-4 作業台帳

Codexが執筆・実装・共有設定・最終統合、Museが検収・コミット。委任なし。制作時の節目はreports/m4_4_authoring/production_milestones.mdに保持。

| 作業 | 状態 | 証拠・範囲 |
|---|---|---|
| C21→C22→C23→C25 | 全4名完了 | production.json。1名ずつ本文・統合・年度・条件・推敲を完了 |
| 新8系統・84イベント | 制作・実到達済 | 共通、独立した恋愛/友情、奥義、成功/未完、T/P、当該関係 |
| 全24名・48系統・513イベント | 本文完成 | 576/576名目枠定義。未到達T/PはUNRESOLVED |
| 統合・保存 | 検証済 | 24 owners・24評価対象、0.3.0/schema 3・保存先を維持 |
| 既存40＋新8系統 | 最終版で48/48 PASS | m4_4_all_48_routes.json。同版の全年度記録を保持。M4の42系統は実保存再生済みのチェックポイントを照合して引継ぎ |
| 両校団体全国不出場 | 追加18年度PASS | C15〜C23のR/F。今回追加は6年度 |
| 年間3パターン・24奥義 | 最終版回帰PASS | m3_tests.json / m3_playthroughs.json |
| 全体検査 | 18段階PASS | checks.json。11完了段階、M4の42系統・168保存・追加17年度を証拠照合して保持。残り1年度と全21名の条件を既存関数で実行し、後続6段階も完了 |
| 条件・競合・保留・期限 | PASS | 新T/P336表示、出場126表示、職務42表示、対戦・所属校差分。実到達と分離 |
| yomiyasu | 4稿の推敲・照合完了 | story_review/m4_4_index.json、各review.md / verify.log |
| フォント | {font['glyphs_requested']:,}文字・欠字0 | font_check.json |
| 撮影 | 新16状態の準備済、実描画はMuseへ | capture_m4_4_preparation.json。既存92状態も準備 |
| Web | 書出し・PCK検査・ZIP照合済 | web_export.json |
| ソースZIP | 梱包・原本照合済 | source_archive.json。最終台帳を含めて再梱包・全件SHA照合 |
| 原資料・既存本文・runtime・presets | 保持確認済 | m4_4_preservation.json |
| 完成絵・音の制作と組込み | 素材フェーズ | 今回範囲外 |
| PC最適化・FR/AC全件対応・RC・正式native梱包 | 最終ラン | Windows/Linuxプリセット保持。Windowsが主成果物 |
| ブラウザ・永続保存・実機・実タッチ・性能 | 未検証 | 今回実行しない |
| コミット | コミット待ち | Muse担当。.git読取専用、公開・push・課金・外部送信なし |

全体の制限はSTATE、FR35件・AC39件の要件別残件はTRACEABILITYを参照。本文完成とゲーム全体のリリース完了を分ける。
'''
    (ROOT / 'docs/TASKS.md').write_text(tasks)
    update_traceability(font['glyphs_requested'])
    decisions = ROOT / 'docs/DECISIONS.md'
    text = decisions.read_text()
    marker = '\n## 第7ラン M4-4の最終判断\n'
    if marker in text:
        text = text.split(marker)[0]
    text += marker + f'''
- RUN7-01: C21→C22→C23→C25を1名ずつ、本文・統合・R/F年度・条件・yomiyasuまで完了した。制作途中版の証拠と原稿SHAはproduction.jsonと各人の固定保存へ残す。
- RUN7-02: ownersをC02〜C25の全24名へ統合。新84イベントで総数513、本文48/48、名目枠576/576。検査の分母を削減せず、未到達T/PはUNRESOLVEDとする。
- RUN7-03: game/src・skill_runtime/objective_runtime・第5ランの数値比較と型ガードを変更しない。G・奥義課題・交際・夏T/P・他校所属は既存状態で分離。保存0.3.0/schema 3・profile 1・保存先を維持し旧本文版は元を保持して拒否。
- RUN7-04: C22/C23では学校の団体出場と本人の個人P、特定相手との実対戦を別に読む。C22のP1全国8強の条件用大会段階も検査用fixtureへ反映。実年度到達と条件注入を混同しない。
- RUN7-05: C25は通常のorganization_work/analysis_workとsupport_ownerを使用し、本人を選手にしない。競技出場区分の代わりに職務6状態を検査。取消・部分実施・振返り前を完成仕事へ数えない。年度後半の物語Gで夏Pを書き換えない。
- RUN7-06: 4稿とも原文、全候補の採否、誤字確認、CLI、verify、最終SHAを保存。初稿スクリプトは完成稿へ再実行しない。yomiyasuの候補件数を品質点数としない。
- RUN7-07: 全18段階PASS。初回中断後の11完了段階と全48系統の年度記録を保持。M4の時間枠をtools/run_checks.pyだけで3時間へ調整し、ソース・標準18コマンド・判定関数ASTを照合した。二度目の再起動後は同一ソースで続行。三度目は42系統の実保存再生・168保存・追加17年度まで完了していたため、元証拠をm4_4_checks_restart_3へ保存した。ドライバーの専用再開口とtools/m4_checkpoint_resume.gdで完成済み記録をハッシュ照合して引き継ぎ、既存検査関数により残りC23友達の1年度と全21名の条件検査を実行。ゲーム・data・既存テストのソースは不変。保持した検査を新規assertion数へ加算しない。全48系統の成功終章本文、年間3パターン・24奥義を結合し、m4_4_all_48_routes.jsonを索引とする。完了実行はm4_4_checkpoint_resume_execution.json。
- RUN7-08: 新8終章×2サイズの16状態はprepare-only。実描画はMuseへ。ブラウザ・永続保存は利用者指定で実行しない。過去の実描画検収は新原稿の証拠へ転用しない。
- RUN7-09: Webの実PCKをネイティブで検査し、ZIP内SHAを生成物と照合。ソースZIPも検査時game/data/toolsと一致し全エントリーを原本照合。最終台帳を含め再梱包する。最終ハッシュはweb_export.json/source_archive.jsonを正とし、後者は自己参照を避けZIP外。コミット待ち。
- RUN7-10: 本文48系統の完成と、素材フェーズ、最終ランのPC最適化・FR/AC全件対応・Windows主成果物のリリース候補梱包を切り分ける。完成素材の制作、正式native梱包は今回行わない。

最終コンテンツ版 `{version}`、検査ソース `{checks['source_digest']}`。詳細な実行件数と制限はSTATEを正とする。
'''
    decisions.write_text(text)
    environment = ROOT / 'docs/ENVIRONMENT.md'
    environment_text = environment.read_text()
    environment_marker = '\n第7ラン最終確認: '
    if environment_marker in environment_text:
        environment_text = environment_text.split(environment_marker)[0]
    environment_text += environment_marker + '中断前の11完了段階とソースSHAを保持し、最終の `run_checks.py --resume-completed-m4` で全18段階PASS。M4段階の時間枠変更と三度のランタイム再起動の証拠・出所はSTATEに記録した。42系統・168保存・追加17年度の完了記録を照合して保持し、残り1年度と全21名の条件検査を既存関数で実行した。Web書出し、実PCKのネイティブ読込み・保存往復、ZIP内SHA照合はPASS。新16状態を含む108状態はheadlessの準備までで、新しいPNGは取得していない。ブラウザ実行・保存永続性は未検証。Windows/Linuxプリセットを保持し、正式なネイティブ梱包は最終ラン。コミット待ち。\n'
    environment.write_text(environment_text)
    print('Final ledgers written after verified checks and packages; repackage source to include them.')


def update_traceability(glyphs):
    baseline = (ROOT / 'reports/m4_4_start/docs/TRACEABILITY.md').read_text()
    rows = {}
    for line in baseline.splitlines():
        if re.match(r'\| (FR|AC)\d{2} \|', line):
            cells = [x.strip() for x in line.split('|')[1:-1]]
            assert len(cells) == 5
            rows[cells[0]] = cells
    assert len(rows) == 74
    replacements = {
        1: ('PASS', '30名・対象24名・48系統・53関係・24奥義を保持。本文24名48系統・513イベント。', '本文の未制作は0。完成素材は別工程。'),
        2: ('PARTIAL', '新4名の原関係IDを全件収録。全所有者の当該関係参照を検査し、氏名・読み・候補と成立をIDで照合。', '全53関係の描写品質の最終検収と完成素材は後続工程。'),
        3: ('PASS', '最終版の48系統が通常コマンドでday365/year_complete。高3全4名の進路・卒業も回帰。', '全乱数種や全分岐組合せの網羅ではない。'),
        7: ('PARTIAL', '新4名の大会・奥義・個別会話の競合、保留・翌日再開・期限境界を検査し、既存分も回帰。', '期限切れ専用画面通知は未実装。全イベント組合せの競合網羅ではない。'),
        9: ('PASS', '得点・ゲーム・団体の打切り、未実施対戦を最終版で回帰。', '新M4-4本文の実描画は未検証。'),
        12: ('PARTIAL', '他校への介入拒否とAI発動を回帰。他校全10名のR/F本文を統合し、本人P・自校T・所属校団体出場を分離。', '全演出と実機操作の確認は後続工程。'),
        14: ('PASS', '24奥義の条件・効果・R/F同値・通常操作の習得と実発動を回帰。全24名に技能本文。', '完成した奥義演出素材は未制作。'),
        15: ('PASS', '新4名の通常R/Fで同じ本人奥義を習得・実発動。Gと交際は別状態。既存分も回帰。', '全ルート条件の直積網羅ではない。'),
        16: ('PASS', 'C24/C25の職務成果と支援奥義を回帰。C25のR/Fでは通常仕事コマンドでP2、競技出場なしを確認。', '仕事は既存の段階処理。本文は職務Pと年度後半Gを区別。'),
        18: ('PASS', '新4名8系統・84イベントを追加し、24名48系統・513イベント。独立した重要選択・関係変化・成功最終章を制作し到達。', '文章の最終検収と完成絵・音の組込みは後続工程。'),
        19: ('PASS', 'ownersを全24名へ。主対象・系統・交際を別状態とし、最終版48年度で確認。', '全選択順の直積網羅ではない。'),
        20: ('PARTIAL', '新4名に告白拒否、本人同意の友情見直し、個別未完を収録。条件と期限を検査。既存分も回帰。', '未完・見直し全分岐の年間実到達は未網羅。'),
        21: ('PARTIAL', '他校C14〜C23のR/F通常年度を回帰。C15〜C23は両校団体全国不出場の追加R/F18年度も成功。', '全国出場・不出場の全組合せの実年度網羅ではない。'),
        22: ('PARTIAL', '新4名でT4×P3×7場面=336表示を条件検査。全48系統の実年度で夏固定を回帰。', '全T/P組合せの年間実到達は未網羅。'),
        24: ('PARTIAL', '新選手3名で出場6区分×7場面=126表示、C25で職務6状態×7場面=42表示。対戦/所属校差分も検査。', '条件検査と実到達を分離。全状態への実年度到達は未網羅。'),
        25: ('PARTIAL', '576/576名目枠に成功/未完本文を定義。未制作0。条件の排他と全48系統の成功終章実到達を確認。', '未到達T/PはUNRESOLVED。全組合せが実現可能とは主張しない。'),
        28: ('PARTIAL', 'M4の42年度で会話行・選択・応答・年度末の168保存検査を実施。新8年度分は32件。M2/M3も回帰。', 'ブラウザ永続性・容量不足・再起動は未検証。quickの画面操作は未実装。'),
        29: ('PASS', 'schema 3/0.3.0・保存先・元保持の拒否方針を回帰。本文版不一致を自動移行しない。', 'M4-3を含む旧本文版は非互換。ブラウザ障害は未検証。'),
        30: ('PASS', '513イベントへ履歴・既読・回想機構を適用。保存とプロフィールの回帰を実施。', 'ブラウザ上の永続保存は未検証。'),
        31: ('BLOCKED', 'UI構造・合成ポインターを回帰。新8終章を2サイズの16状態へ準備。', '新M4-4実描画・実機・実タッチは未検証。旧Muse実描画検収を保持。'),
        32: ('PARTIAL', '大会優先、奥義と個別会話、保留の再送と翌日再開、9月末/12月末期限を新4名で検査。既存分も回帰。', '期限切れの内部理由は保持するが専用画面通知は未実装。'),
        33: ('PARTIAL', '既存の小見出し・利用不可理由・未読情報をUI回帰。全24名の本文条件を照合。', '新本文の実描画と次の手掛かりの最終操作確認は未検証。'),
        34: ('PARTIAL', f'513イベントの参照・循環・ID、新4稿の推敲SHA、現版48年度の成功本文を照合。{glyphs}文字・欠字0。', '全53関係の描写品質の最終検収と完成素材は後続工程。'),
    }
    for number, values in replacements.items():
        for prefix in ['FR', 'AC']:
            rows[f'{prefix}{number:02}'][2:] = values
    rows['AC36'][3:] = ['UI配置を回帰し、390×844/1280×720の新16撮影状態を準備。', '新M4-4の実描画・実機・実タッチは未検証。']
    intro = '''# 第7ラン M4-4の要件対応

FR35件・AC39件と要件文を維持。本文は新4名8系統を加え、全24名48系統・513イベント。全体の未完と今回の検証を分ける。制作順はreports/m4_4_authoring/production.json、最終検査はchecks.json、全48系統の現版成功読了はm4_4_all_48_routes.json。条件注入を実年度到達へ算入しない。過去のMuse実描画検収は開始時STATEへ保存し、新M4-4の描画と区別する。

以下のPASSは記載した実装と検査範囲の判定。素材、PC最適化、FR/AC全件の最終対応とリリース候補の検収は後続工程。本文の追加によって未検証の実機・ブラウザ・性能等をPASSへ変更しない。

| ID | 要件 | 全体の状態 | M4-4で確認した範囲 | 残作業・制限 |
|---|---|---|---|---|
'''
    output = intro + '\n'.join('| ' + ' | '.join(row) + ' |' for row in rows.values()) + '\n'
    (ROOT / 'docs/TRACEABILITY.md').write_text(output)


if __name__ == '__main__':
    main()
