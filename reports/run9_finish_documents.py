"""Write final records only after the real full check run has completed."""
from pathlib import Path
from datetime import datetime,timezone
from collections import Counter
import json,subprocess
ROOT=Path(__file__).resolve().parents[1]
def read(p):return json.loads((ROOT/p).read_text())
def write(p,s):(ROOT/p).write_text(s)
def append_final(path,marker,body):
    p=ROOT/path;s=p.read_text();s=s.split(marker)[0];p.write_text(s.rstrip()+'\n\n'+marker+'\n\n'+body)

def main():
    checks=read('reports/checks.json');execution=read('reports/run9_checks_execution.json');trace=read('reports/run9_traceability.json');reach=read('reports/run9_ending_reachability.json')
    assert len(checks['checks'])==23 and all(x['status']=='PASS' for x in checks['checks'])
    assert execution['status']=='PASS' and execution['source_unchanged']
    assert len(execution['evidence_inheritance'])==14
    assert len(read('reports/m4_all_playthroughs.json')['reused_routes'])==35
    assert trace['status']=='FINAL_MAPPING' and trace['source_digest']==checks['source_digest']
    assert reach['status']=='PASS'
    capture=read('reports/capture_rc_preparation.json');assert capture['status']=='PASS' and len(capture['captures'])==80
    assert read('reports/capture_rc_rendering.json')['status']=='BLOCKED_ENVIRONMENT'
    assert read('reports/run9_linux_standalone.json')['status']=='PASS'
    native=read('reports/native_export.json');web=read('reports/web_export.json');assert native['status']==web['status']=='PASS'
    assertions={name:read('reports/'+name+'.json')['assertions'] for name in ['m1_tests','ui_tests','pc_tests','m2_tests','m3_tests','m4_all_tests','art_tests']}
    resolutions=dict(Counter('×'.join(map(str,x['resolution'])) for x in capture['captures']))
    files=set(subprocess.check_output(['git','diff','--name-only'],cwd=ROOT,text=True).splitlines())
    files.update(subprocess.check_output(['git','ls-files','--others','--exclude-standard'],cwd=ROOT,text=True).splitlines())
    files.discard('CODEX_RUN9_PROMPT.md')
    for p in ['reports/run9_changes.json','reports/run9_delivery.md','reports/run9_release_manifest.json','reports/source_archive.json','reports/verification_summary.md','reports/acceptance_results.json','release/SHA256SUMS-run9-rc1.txt','release/CONTENTS-run9-rc1.json']:files.add(p)
    artifacts=[p['archive'] for p in native['packages']]+[web['archive']]
    for a in artifacts:files.add(a['path'])
    files.add('release/table-tennis-run9-rc1-source.zip')
    changes={'scope':'Run 9 modified/new files relative to Git baseline. Pre-existing user instruction CODEX_RUN9_PROMPT.md excluded. Includes regenerated reports and preserved interrupted evidence.','files':sorted(files),'source_files':sorted(p for p in files if p.startswith(('game/','tools/'))),'notes':['No data, story text, image/font assets, domain/application/infrastructure changes.','No commit, push, external publication or spending.','Build/.godot outputs are disposable and not enumerated.']}
    write('reports/run9_changes.json',json.dumps(changes,ensure_ascii=False,indent=2)+'\n')
    remaining='''- 新RCの実描画/目視: 390×844・1280×720・1920×1080の80状態とLinux配布版ホーム1状態。Xvfb待受ソケット制限、新環境のImageMagick不足。FR31/AC31/AC36、FR35/AC35の視認性は未検証。司令塔へ撮影手順/一覧を引継ぎ。
- Windows実機の初回起動・保存/復帰・OS上のキー/マウス操作、DPI/解像度変更。Windows PCK検査のPASSでは代用しない。
- 実ブラウザ起動、通信断、未取得素材時、保存永続性、容量不足、再起動/移行、実通信監視。AC38はBLOCKED。
- iPhone/Android等の実機タッチ、Safariの表示/セーフエリア/縦スクロール/キーボード共存。OS入力は合成入力のPASSで代用しない。
- 基準端末で通常操作100回・日次30日・試合10件の応答/FPS/初期取得量。AC37はBLOCKED。Web無圧縮生成物105,086,622 bytes、50MB目標への圧縮/分割と実転送量検証は未実施。
- FR25/AC25: 576名目T/P枠の本文は定義済み。通常48例＋不出場20例の68枠を実到達確認したが、残る508枠は有効/不可能の分類がUNRESOLVED。未到達を不可能と断定しない。
- FR34/AC34: 対象24名の表情差分、体育館以外の背景、CG、専用奥義カットイン等の完成演出、BGM/SEは未制作。30肖像＋体育館31点と全素材制作済みを混同しない。試合/代替表示には手続き描画が残る。提供画像の生成サービス/モデル・別途利用条件の証跡は素材台帳で未提供とされ、配布条件の最終確認が未了。
- FR35/AC35: 無音/速度/文字拡大/球の動き停止は実装・論理検査済みだが、完成音源/演出と実画面での重要情報視認は未検収。表示設定は起動中のみ保持する既存方式。
- 数値バランス、学校AI、長期の人間プレイによる難易度調整は未実施。全入力列・全乱数種の直積網羅ではない。
- 公衆向けの製品リリース判定・コミットは未実施。コミットはMuse。ローカルRCの梱包と全要件/全環境の完成認証は別。
'''
    common=f'''PC配置・操作・期限通知とローカルRC1の実装を完了。全23段階PASS。フル実行の途中で再起動したため、最終再開では完了14段階を保持し、残り9段階を実行した。FR35/AC39の74項目を個別に対応付けたが、FRは31 PASS・3 PARTIAL・1 BLOCKED、ACは32 PASS・3 PARTIAL・4 BLOCKEDで、全要件PASS/全環境検収済みの完成版ではない。新RCの実撮影は0枚、司令塔への引継ぎを残す。

実装済み: ワイドの左320px肖像＋本文、最大1232px主領域、ホームの3列リンク、1920×1080への再配置、Enter/Space/Tab/矢印/Escとポインター、フォーカス保持・長押し/二重送り対策、quick保存の画面操作、保留のオート保存、試合の球の動き停止。原要件3.5/7.2/9.1・FR07/FR32・AC07/AC32/AC33を根拠に期限通知を実装し、専用画面未実装の残件を解消した。既存の日付/保留履歴から3日前予告・期限終了・理由・次の操作を表示し、新しい保存キーを追加していない。

件数: 人物30・対象24・48系統・53関係・本人固有奥義24・513イベント、production画像31（全素材台帳39）。本文・data・画像/フォント・ゲーム計算/保存の167保護ファイルが開始時SHAと一致。開始時の実セーブ42件を保持し、現版での読込み/完全往復を確認。ゲーム0.3.0/schema3・profile1・本文版 `9e74526013d080230ec523673fe95e8c8c2f9e572052bcc27886f67d688ab8d5` と保存先不変。原稿は第7ラン検収済み、画像は第8ラン検収済みの原本を維持。

検証済み: `python3 tools/run_checks.py` でフル実行を開始。最初の11PASS後の中断は `reports/run9_restart_1/` に保持して全段階を再実行した。その後の2度目の再起動時に14段階・通常41年度が完了していたため、`reports/run9_restart_2/` へ元ログ/ソース/年度/保存のSHAを保全し、既存の `--resume` で続行。最終再開は14段階保持＋9段階実行。保持理由は各段階とも同一ソース上の完了済みPASSであることを元ログと照合できたため。最終実行は `reports/run9_checks_execution.json`、全ログ/終了コードは `reports/checks.json`。ソースダイジェスト `{checks['source_digest']}`、実行前後完全一致。M1 {assertions['m1_tests']}、UI {assertions['ui_tests']}（241配置）、PC {assertions['pc_tests']}（63配置を含む）、M2 {assertions['m2_tests']}、M3 {assertions['m3_tests']}、M4 {assertions['m4_all_tests']}、素材 {assertions['art_tests']}項目PASS。本ラン通算でM2の6＋M4の42の48系統を新規Sessionから年度完走。再開時はM4完了35系統の元の年間記録と早期保存105件を保持し、実終章セーブから記録コマンドを再生して年度末と新規保存を照合。残り7年度を新規実行し、最終M4保存台帳は168件。保持した過去assertionを今回の検査数へ加算していない。C15〜C23の不出場18年度は再開後に新規実行した。C14補足2年度は本ランの2度目の再起動前に新規実行済みで、同一ソースの完了証拠を保持。合わせて他校10名の両系統20例を確認した。

撮影構造: 最終 `capture_rc_preparation.json` 80状態PASS、内訳390×844=29、1280×720=27、1920×1080=24。ホーム、C05/C14/C22/C24/C25イベント、選択、試合、記録、年度末、新周回、回想、期限。通常/大文字、必要な上端/下端を含む。旧撮影群140状態も各段階で再準備。新PNGは0で実描画/目視は未検証。旧第8ラン32PNGを新RCの検収へ転用しない。

梱包: `release/table-tennis-run9-rc1-windows.zip` を主成果物に、Linux/Web/sourceも同じ版名でrelease配下。Windows/Linuxにはexe＋PCK、README/操作/保存/未検証範囲、素材台帳/フォントライセンスを同梱。3種の実PCKで31画像の寸法/復号ピクセルSHA、30/24/48/53/24/513件、日次→会話→schema3保存往復、ZIP内容一致を確認。Linuxはビルド出力とZIP展開後の単体headless起動PASS。Windows実機とブラウザは未実行。ソースZIPの最終サイズ/SHA・全エントリー照合は自己参照を避けZIP外の `reports/source_archive.json`、4成果物は `reports/run9_release_manifest.json` と `release/SHA256SUMS-run9-rc1.txt` を正とする。

未検証・未制作・残課題:

{remaining}
詳細は `reports/run9_delivery.md`、全変更一覧は `reports/run9_changes.json`、撮影は `reports/run9_visual_handoff.md`、要件別の判断は `docs/TRACEABILITY.md`。全74項目で対象外への変更は0件。自動ゲートの完了を中間素材/未検証環境を含む製品完成と報告しない。コミット・push・公開・課金は行っていない。
'''
    append_final('docs/STATE.md','## 第9ラン RC1の最終状態（Codex終了、実描画はMuseへ）',common)
    append_final('docs/DECISIONS.md','## 第9ラン 最終ゲートの判定',f'''23段階を完了し、全段階PASS。2度目の再起動後は完了14段階を元ログSHA・全ソース一致で保持し、残り9段階を実行した。M4の35実保存再生・7新規年度・18不出場年度の結果を確認した。段階別の保持理由は `reports/run9_delivery.md`、実行記録は `reports/run9_checks_execution.json`。固定ソース `{checks['source_digest']}` を変更していない。

全74項目の最終対応表を確定。FR31 PASS/3 PARTIAL/1 BLOCKED、AC32 PASS/3 PARTIAL/4 BLOCKED、対象外扱い0。期限切れ専用通知は実装・論理検査済みとして残件を解消。80状態の構造準備と実描画0枚を分け、撮影はユーザー了承に従い司令塔へ引き継ぐ。ローカル4成果物の内容・SHA照合を完了した時点の `run9_release_manifest.json` を配布物の正本とし、全環境検収済みの完成版とは判断しない。未制作・未検証・未証明の全リストはSTATE/TRACEABILITY。コミット・push・公開・課金は実施していない。
''')
    append_final('docs/ENVIRONMENT.md','## 第9ラン 最終検証の終了',f'''`python3 tools/run_checks.py --resume` が終了し23段階PASS。14段階は同一ソース上で完了済みの本ラン証拠を保持、9段階は再開後に実行した。実行前後のソースダイジェスト `{checks['source_digest']}` は一致。元ログ・再起動・実行時刻は `reports/run9_checks_execution.json` と `reports/run9_restart_2/restart.json` を参照。

RC80状態の構造準備PASS。Xvfb待受ソケット制限とLinux撮影用ImageMagick不足による実描画/目視未実施は変わらない。Windows実機・ブラウザ・実タッチ・実端末性能は未検証。Linuxは配布ZIPから展開したexe＋PCKのheadless単体起動までPASS。全配布ファイルの版とハッシュは `reports/run9_release_manifest.json` / `release/SHA256SUMS-run9-rc1.txt`、撮影の引継ぎは `reports/run9_visual_handoff.md`。
''')
    tasks='''# 第9ラン RC1 作業台帳（最終）

CodexがUI・PC操作・期限通知・検査・梱包・共有設定と最終統合を担当。Museが撮影検収とコミットを担当。委任なし。旧台帳はreports/run9_start/docs/TASKS.mdに保持。

| 作業 | 状態 | 証拠・判断 |
|---|---|---|
| PCワイド配置・ホーム・3解像度への再配置 | 実装済み・構造PASS | ui_tests / pc_tests / capture_rc_preparation。実描画は未完 |
| キー/マウス・フォーカス/スクロール | 実装済み・合成入力PASS | pc_tests403項目。OS実操作は未検証 |
| 期限切れの専用通知 | 解消 | FR07/FR32・AC07/AC32/AC33。期限3日前/終了理由/次の操作を表示 |
| quick・保留自動保存・球の動き停止 | 実装/検査済み | schema/ゲーム計算を変更せず既存処理へ接続 |
| 本文・件数・原画・保存互換 | 維持/検証済み | 30/24/48/53/24/513、167保護ファイル、旧実セーブ42件 |
| 全23段階チェック | 23/23 PASS、最終再開は14段階保持＋9段階実行 | run9_checks_execution.json、run9_restart_1/2。フル開始後の再起動を記録 |
| 全48系統の年度到達 | 本ラン通算で48/48 PASS | M2 6＋M4 42。再開時M4 35件を実保存から再照合、7件を新規実行。条件注入を含めない |
| 他校10名の両校不出場R/F | 20/20年度PASS | m4_independent_paths + run9_independent。C14は補足2年度15検査 |
| 576名目T/P枠の到達分類 | PARTIAL | 68枠実到達、508 UNRESOLVED。本文未制作0、全有効分岐の証明未完 |
| RC撮影構造準備 | 80/80 PASS | 390=29、1280=27、1920=24。旧撮影群140状態も再準備 |
| RC/配布Linux実撮影・目視 | BLOCKED_ENVIRONMENT | PNG0。run9_visual_handoff.mdへ全対象/手順。司令塔が引継ぐ |
| Windows/Linux/Web RC・PCK照合 | PASS | native_export.json / web_export.json。Windows主成果物 |
| Linux ZIP展開後単体起動 | headless PASS | run9_linux_standalone.json。ホーム実ピクセルは未検証 |
| ソース一式・4成果物ハッシュ | 最終manifestを正とする | source_archive.json / run9_release_manifest.json。ZIP自己参照を除外 |
| FR35/AC39の74個別対応 | 対応表完了、対象外0 | FR31PASS/3PARTIAL/1BLOCKED、AC32PASS/3PARTIAL/4BLOCKED |
| Windows実機・ブラウザ・実タッチ・性能 | 未検証 | 原要件を維持。必要環境の確認はSTATE参照 |
| 表情差分・他背景・CG・専用奥義演出・BGM/SE | 未制作 | 原要件の削減なし。production31点と全素材完成を区別 |
| コミット/push/公開/課金 | 実施せず | コミットはMuse |

ローカルRCと全環境検収済みの製品完成を区別する。残課題の全リストはSTATE、検証範囲はTRACEABILITY、引継ぎはrun9_delivery.md。
'''
    write('docs/TASKS.md',tasks)
    write('reports/verification_summary.md','# 第9ラン RC1 検証結果\n\n'+common)
    retained={x['stage']:x for x in execution['evidence_inheritance']}
    stage_table='| 段階 | 結果 | 実行/保持・理由 | ログ |\n|---|---|---|---|\n'
    for x in checks['checks']:
        origin='同一ソースの本ラン完了PASSを保持。再起動で中断したため、元ログSHA/ソースをrun9_restart_2で照合' if x['name'] in retained else ('再開実行。35年度を実保存再生で照合、7新規年度＋18不出場年度＋全条件' if x['name']=='m4_tests' else '再開後に新規実行')
        stage_table+=f'| {x["name"]} | {x["status"]} | {origin} | [{x["log"]}]({Path(x["log"]).name}) |\n'

    package_table='| 成果物 | bytes | SHA-256 |\n|---|---:|---|\n'+''.join(f'| [{x["path"]}](../{x["path"]}) | {x["bytes"]:,} | `{x["sha256"]}` |\n' for x in artifacts)
    package_table+='| [release/table-tennis-run9-rc1-source.zip](../release/table-tennis-run9-rc1-source.zip) | [source_archive.json](source_archive.json)のbytes | 同ファイルのsha256（自己参照回避のためZIP外） |\n'
    source_list='\n'.join('- `'+p+'`' for p in changes['source_files'])
    delivery=f'''# 第9ラン RC1 最終納品記録

ローカルRC1を梱包した。自動23段階すべてPASS。フル実行中の2度目の再起動後は、完了14段階を同一ソースで保持し、残り9段階を実行した。FR35/AC39全74項目の対応表を確定した。新RC実描画・Linuxホーム撮影は環境制限で未完のため司令塔へ引き継ぐ。Windows実機・ブラウザ・実機タッチは未検証であり、全要件/全環境検収済みの完成版とは報告しない。コミット・push・公開・課金はしていない。

## 変更ファイルと担当

Codexが以下のソース、関連記録と最終統合を担当。全変更/新規ファイル（生成証拠・旧記録の保管を含む）は [run9_changes.json](run9_changes.json)。ユーザーが置いたCODEX_RUN9_PROMPT.mdは元からのファイルとして除外した。

{source_list}

文書: README.md、docs/STATE.md、TASKS.md、TRACEABILITY.md、DECISIONS.md、ENVIRONMENT.md、release/README.md、README-windows.md、README-linux.md。証拠: run9_*、pc_tests、ui_tests、capture_rc_*、checks/全段階ログ、annual/playthrough/条件/撮影準備の再生成、native_export、web_export、source_archive、acceptance_results、verification_summary。本文・data・原画・ゲーム計算/保存コードは変更なし。

## PC最適化と期限通知

第8ラン1280×720イベント画像の横余白を根拠に、幅700以上を左320pxの肖像と右本文の2列へ変更。上端45%とcontainは維持。主領域最大1232px、ホームは場面と計画の2列＋画面リンク3列、狭幅は縦配置。既定1280×720、1920×1080でも実ウィンドウに応じて再配置する。390×844は構造検査で折返し・スクロール・44px以上の操作領域を確認し、目視は未完とする。

Enter/Spaceで本文送り・選択、Tab/矢印で移動、Esc/戻るで前画面/確認取消。キー長押し・二重送りを防ぎ、再描画時のフォーカス/スクロールと未確定計画を保持。TextEditとOptionButtonは独自入力と競合させない。Godot合成キー/マウスで同じ状態/RNGになることを確認した。quick枠を画面へ接続し、保留時もオート保存。「球の動きを止める」は描画だけに作用する。

期限通知は原要件3.5/7.2/9.1・FR07/FR32・AC07/AC32/AC33・QA16に含まれるため実装し、対象外にはしなかった。主要ルート9/30、友情見直し12/31、有限期限の保留会話を3日前から予告し、終了後は理由と続けられる操作を専用画面へ表示。完了済み/等価再配置は除外。通知は既存保存状態の読取りだけで、新しい保存キーも本文変更もない。

## FR/ACの結果

全74行に実装・検証段階・証拠・制限・最終判断を記録。未対応行/対象外0。FR:31 PASS、3 PARTIAL（25/34/35）、1 BLOCKED（31）。AC:32 PASS、3 PARTIAL（25/34/35）、4 BLOCKED（31/36/37/38）。[TRACEABILITY](../docs/TRACEABILITY.md) / [JSON](run9_traceability.json)を正とする。PASSは各行に記した範囲の判断であり、未検証環境を含む認証ではない。

元の分岐台帳は通常48例だけを結び528枠をUNRESOLVEDとする。追加不出場20例を [補足索引](run9_ending_reachability.json) で本文SHA/読了/結末IDと結合し、68名目T/P枠を確認した。残り508枠の有効/不可能分類は未完。条件fixtureを年間到達へ数えない。

## 自動検証

開始時の最初の実行は11PASS後のpc_tests中にユーザー申告のランタイム再起動で中断。旧チェックポイント/ログを [run9_restart_1](run9_restart_1/restart.json) に保持し、ソース完全一致を確認後、`python3 tools/run_checks.py` を最初から実行した。その後、M4で35系統（M2を含め通常41年度）完了時に2度目の再起動が発生した。完了14段階のログとソース、M4の年間記録/保存証拠を [run9_restart_2](run9_restart_2/restart.json) へ保全し、既存の `run_checks.py --resume` で続行した。最終再開では14段階を保持し、M4を含む残り9段階を実行。M4では完了35系統を実終章保存から再生して照合し、残り7年度と不出場18年度、全条件検査を実行した。第8ランのPASSを継承してはいない。各保持段階の理由は、ユーザー申告の再起動で中断した同一ソースの実行で既にPASSし、元ログSHAも一致したため。実行前後のソースは `{checks['source_digest']}` で一致する。

{stage_table}

M1 {assertions['m1_tests']}、UI {assertions['ui_tests']}、PC {assertions['pc_tests']}、M2 {assertions['m2_tests']}、M3 {assertions['m3_tests']}、M4 {assertions['m4_all_tests']}、素材 {assertions['art_tests']}検査。M2の6＋M4の42で通常48年度。M4の最終保存台帳は168件で、再開時は早期保存105件を保持、35系統の年度末保存を再検査、残り7年度の28保存を新規実行した。保持したassertionは現回のM4検査数に加算していない。不出場18年度は再開後に新規実行。C14不出場R/Fは本ランの2度目の再起動前に補足2年度・15検査を完了し、同一ソースの証拠を保持。合わせて他校10名20例を確認した。保護167ファイルと開始時実セーブ42件はSHA一致/現版復元。30/24/48/53/24/513を保持。

## 描画検証の内訳

| 解像度 | RC構造準備 | 新PNG | 目視 |
|---|---:|---:|---|
| 390×844 | 29 PASS | 0 | 未実施 |
| 1280×720 | 27 PASS | 0 | 未実施 |
| 1920×1080 | 24 PASS | 0 | 未実施 |
| Linux配布版1280×720ホーム | ZIP展開後headless起動PASS | 0 | 未実施 |

RC計80状態: ホーム、C05/C14/C22/C24/C25の会話、選択、試合、記録、回想、年度末、新周回、期限。文字通常/大と必要なスクロール上下を含む。旧撮影群140状態もフル検査中に再準備した。ピクセルではなくGodot Controlの寸法/欠字検査。Xvfb待受ソケット作成不可、再起動後はImageMagick不足も確認。環境制限を回避せず、[全撮影対象と再実行手順](run9_visual_handoff.md) を司令塔へ残した。

## 成果物

{package_table}

Windowsはexe＋PCKと起動/保存/既知制限を記したREADMEを同梱。Linux/Webは従来形式、ソースは元要件・本文・素材・ツール・全証拠/記録を含む。各実PCKでproduction31画像の寸法/復号ピクセルSHA、人物30・対象24・ルート48・関係53・奥義24・イベント513、日次→会話・schema3保存往復を照合。ZIPエントリーと生成物のSHAも一致。Linux配布exeは独立にheadless起動PASS、Windows実機起動やブラウザ実行とは区別する。

ソースZIPのサイズ/SHAと全エントリー照合は [source_archive.json](source_archive.json)、4成果物の最終統合は [run9_release_manifest.json](run9_release_manifest.json)。双方をZIP外に置き、自己参照を避ける。配布先での照合用に [SHA256SUMS](../release/SHA256SUMS-run9-rc1.txt) と [内容照合](../release/CONTENTS-run9-rc1.json) も置く。最新ソースZIPは本記録を含む。

## 残課題の全リスト

{remaining}
'''
    write('reports/run9_delivery.md',delivery)
    definitions=read('data/feature_traceability.json')
    acceptance={'updated_utc':datetime.now(timezone.utc).isoformat(),'scope':'Run 9 RC1; all 35 FR and 39 AC mapped individually; scope-limited PASS and explicit PARTIAL/BLOCKED.','source_document':definitions['source_document'],'verified_source_digest':checks['source_digest'],'gates':{'automatic_23_stages':'PASS_23_STAGES_RESUMED_AFTER_RESTART_14_RETAINED_9_EXECUTED','story_routes':'48/48_CALENDAR_PASS','rc_visual':'BLOCKED_ENVIRONMENT','linux_extracted_startup':'PASS_HEADLESS_ONLY','windows_execution':'NOT_RUN','browser_execution':'NOT_RUN','device_touch':'NOT_RUN','source_archive':'SEE_reports/source_archive.json_OUTSIDE_ZIP','local_rc_integrity':'SEE_reports/run9_release_manifest.json_OUTSIDE_ZIP','overall_release':'NOT_ALL_ACCEPTANCE_CRITERIA_PASSED','commit':'NOT_REQUESTED_MUSE_OWNS_COMMIT'},'items':[{**r,'verification_status':r['status']} for r in trace['items']]}
    write('reports/acceptance_results.json',json.dumps(acceptance,ensure_ascii=False,indent=2)+'\n')
    print('Final records written',assertions,resolutions,trace['counts'])

if __name__=='__main__':main()
