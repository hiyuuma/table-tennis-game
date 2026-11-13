"""Generate the per-item RC review from unchanged requirement definitions.
This is a report-authoring helper, not an automatic acceptance test.
"""
from pathlib import Path
from datetime import datetime, timezone
import argparse, json
from collections import Counter

ROOT=Path(__file__).resolve().parents[1]
D='game/src/domain/'
U='game/src/ui/'
I='game/src/infrastructure/'
A='game/src/application/game_session.gd'
R='reports/'
items={}
def add(n, implementation, checks, evidence, proven, limits='', status='PASS', judgment='実装・記載範囲の検証を完了。要件を維持する。'):
    items[n]=dict(implementation=implementation,checks=checks.split(),evidence=evidence,proven_scope=proven,limitations=limits or '全入力列・全乱数種の直積網羅ではない。',status=status,judgment=judgment)

add(1,['data/characters.json',I+'master_data.gd'],'input_validation_run data_sync_check m3_data_validation',
    [R+'input_validation.json',R+'run9_preservation.json'],
    'C01〜C30の30名、C02〜C25の24対象（自校12・他校10・マネ2）。48系統・53関係・24奥義・513イベントを維持。','人物・本文・画像とゲーム計算/保存コード167ファイルを開始時SHAと照合。')
add(2,['data/characters.json','data/relationships.json',I+'master_data.gd',D+'story_resolver.gd'],'input_validation_run story_validation art_validation m4_evidence',
    [R+'input_validation.json',R+'story_validation.json',R+'art_validation.json',R+'run9_preservation.json','docs/STATE.md'],
    '指定氏名・読み・字形とr01〜r53の参照を検査。人物IDで結合し、候補関係を初期成立扱いしない。第7ラン原稿検収後の本文SHA不変。','新レイアウトの字形目視は撮影引継ぎ。フォント収録とテキスト検査は自動実行。')
add(3,[D+'annual_service.gd',D+'daily_resolver.gd',D+'game_state.gd'],'m2_tests m3_tests m4_tests m4_evidence',
    [R+'m2_playthroughs.json',R+'m3_playthroughs.json',R+'m4_all_playthroughs.json',R+'m4_4_all_48_routes.json'],
    '4/1の新規Sessionから365日を通常コマンドで進行。大会・夏固定・引退・卒業・年度末一回の終章を確認。')
add(4,[U+'planning_screen.gd',A,D+'daily_resolver.gd'],'m1_tests ui_tests pc_tests',
    [R+'m1_tests.json',R+'ui_tests.json',R+'pc_tests.json'],
    '行動と練習の別入力、未確定拒否、日次トランザクション重複排除。画面を戻っても未確定入力を保持。','PC合成入力とGodot headless検査。実タッチはAC31に残す。')
add(5,[U+'planning_screen.gd',D+'training_resolver.gd',A],'m1_tests ui_tests',
    [R+'m1_tests.json',R+'ui_tests.json'],
    '12名の個別重点・負荷・休養・週予約と再利用。対象別の更新と日次編集を確認。')
add(6,[D+'training_resolver.gd',D+'match_simulator.gd','data/balance_defaults.json'],'m1_tests m3_tests',
    [R+'m1_tests.json',R+'m3_tests.json'],
    '能力・疲労・体調・戦型補正、成長上限と負荷、本人練習日数・活動不可者の除外を検査。','初期数値バランス。人間の長期プレイによる難易度評価は未実施。')
add(7,[D+'daily_resolver.gd',D+'story_resolver.gd',U+'planning_screen.gd',U+'deadline_screen.gd'],'m1_tests m2_tests m4_tests pc_tests',
    [R+'m1_tests.json',R+'m2_tests.json',R+'m4_all_tests.json',R+'pc_tests.json'],
    '場所・予定・欠員・優先処理と拒否理由、保留・再開、3日前予告と期限切れ専用通知。期限終了後も日次/交流へ戻れる。','固定イベントの全組合せ総当たりではない。期限画面の実描画は引継ぎ。',judgment='従来の期限通知未実装を今回解消。FR07/FR32・AC07/AC32/AC33に含め、対象外にはしない。')
add(8,[D+'match_simulator.gd',D+'match_rules.gd',U+'match_screen.gd'],'m1_tests m3_tests',
    [R+'m1_tests.json',R+'m3_tests.json'],
    '打球は能力・状態・相性・保存乱数から自動解決。声援なしでも終局し、得点理由をログ表示。','物理的な球のラリー再現は仕様に含めない。ゲームロジックと演出を分離。')
add(9,[D+'match_rules.gd',D+'tournament_service.gd'],'m1_tests m3_tests',
    [R+'m1_tests.json',R+'m3_tests.json'],
    '10対10からの2点差、3ゲーム先取、団体3勝打切り、残り対戦の未実施扱いを境界検査。')
add(10,[D+'tournament_service.gd',D+'annual_service.gd',U+'annual_screen.gd'],'m1_tests m3_tests ui_tests',
    [R+'m1_tests.json',R+'m3_tests.json',R+'ui_tests.json'],
    '団体5〜12名登録、重複S拒否、合法なS/D兼任、ペア・欠員・活動不可・交代・棄権、個人登録を検査。')
add(11,[D+'cheer_resolver.gd',A,U+'match_screen.gd'],'m1_tests ui_tests pc_tests',
    [R+'m1_tests.json',R+'ui_tests.json',R+'pc_tests.json'],
    'CP0〜5、得点間、対象・間隔・タイムアウトと使用回数、拒否時の無消費、重複コマンドを検査。','本作はラリー操作入力を持たず、声援の受付は得点間。実機操作はAC31に残す。')
add(12,[D+'cheer_resolver.gd',D+'skill_service.gd',D+'story_resolver.gd'],'m1_tests m3_tests m4_tests',
    [R+'m1_tests.json',R+'m3_tests.json',R+'m4_all_playthroughs.json'],
    '声援の操作対象は汐風のみ。他校へ介入を拒否し、他校AI奥義と交流・独立R/F進行を保持。')
add(13,[D+'seeded_rng.gd',D+'match_simulator.gd',A,I+'save_repository.gd'],'m1_tests m3_tests pc_tests',
    [R+'m1_tests.json',R+'m3_tests.json',R+'pc_tests.json'],
    '通常/高速/スキップ・保存復帰で同じ状態/乱数と次の結果。PCのマウス/キーも同じ入力で同一状態。','ブラウザ実行時の保存復帰はAC38に残す。')
add(14,['data/skills.json','data/skill_runtime.json',D+'skill_service.gd'],'input_validation_run m1_tests m3_tests m4_tests',
    [R+'input_validation.json',R+'m3_playthroughs.json',R+'m4_all_playthroughs.json'],
    '24名各本人固有1種、効果・発動条件・費用/回数/支援上限。通常年度の習得/発動証拠を照合。','専用カットイン等の完成演出素材は未制作。ロジックの判定と分ける。')
add(15,[D+'skill_service.gd',D+'progression_service.gd',D+'story_resolver.gd'],'m1_tests m3_tests m4_tests',
    [R+'m1_tests.json',R+'m3_playthroughs.json',R+'m4_all_playthroughs.json'],
    '絆・信頼・固有課題から習得。恋愛/友情/未固定を条件比較し同じ性能。G・奥義課題・交際を別保存。')
add(16,[D+'objective_service.gd',D+'result_ledger.gd',D+'skill_service.gd'],'m2_tests m3_tests m4_tests',
    [R+'m2_result_variants.json',R+'m3_annual_manager.json',R+'playthrough_RT25_R.json',R+'playthrough_RT25_F.json'],
    'C24/C25の職務Pを仕事記録から評価し勝利数と分離。支援奥義の上限と非選手の公式不出場を確認。')
add(17,[D+'annual_service.gd',D+'tournament_service.gd',U+'annual_screen.gd'],'m3_tests m4_tests',
    [R+'m3_playthroughs.json',R+'m3_annual_normal.json',R+'m4_independent_paths.json'],
    '全6校の独立日次、他5校の育成・休養・奥義・登録・5地域予選・全国・秋冬。公開情報で確認可能。')
add(18,['game/content/story',D+'story_resolver.gd',U+'route_screen.gd'],'story_validation m2_tests m4_tests m4_evidence',
    [R+'m4_4_all_48_routes.json',R+'m2_playthroughs.json',R+'m4_all_playthroughs.json',R+'run9_preservation.json','docs/STATE.md'],
    '24名×独立R/Fの48系統、513イベント。固有重要選択・関係変化・成功終章へ通常年度で到達。第7ラン原稿検収済み本文を保持。','全T/P枠の到達判定はFR25に残す。48件のoutlineを本文完成の証拠にしない。')
add(19,[D+'story_resolver.gd',U+'route_screen.gd',D+'game_state.gd'],'m2_tests m4_tests pc_tests',
    [R+'m2_tests.json',R+'m4_all_tests.json',R+'pc_tests.json'],
    '主対象1名・系統を確認して確定し自動変更なし。恋愛選択と交際acceptedは別状態。9/30期限も検査。')
add(20,[D+'story_resolver.gd','game/content/story',U+'route_screen.gd'],'m2_tests m4_tests pc_tests',
    [R+'m2_tests.json',R+'m4_all_tests.json',R+'pc_tests.json'],
    '告白拒否・本人同意と友情条件・12/31見直し期限・個別未完終章を条件検査。無条件の友情クリアや年途中終了なし。','未完・見直しの全入力列を年間完走したわけではない。条件注入試験を通常到達証拠へ算入しない。')
add(21,[D+'annual_service.gd',D+'story_resolver.gd','game/content/story'],'m2_tests m3_tests m4_tests m4_evidence',
    [R+'m4_independent_paths.json',R+'run9_independent/result.json',R+'run9_independent/m4_independent_paths.json',R+'m4_4_all_48_routes.json'],
    '他校10名C14〜C23のR/F全20例で汐風・対象校とも団体全国不出場の通常年度を完走。C14両系統を本ラン補足実行。','通常登録・休養・訪問と初期seedによる到達。全国出場/不出場の全登録/乱数組合せの網羅ではない。')
add(22,[D+'result_ledger.gd',D+'story_resolver.gd','game/content/story'],'m2_tests m4_tests',
    [R+'m2_result_variants.json',R+'m4_all_tests.json',R+'m4_all_playthroughs.json'],
    'T4×P3の夏振り返り・秋・終章を含む7場面差分を条件比較。実年度では夏T/P固定と秋冬別保存。自校T/本人P/所属校を分離。','条件の組合せ検査と各T/Pの通常年度到達は別。未到達枠はUNRESOLVEDのまま。')
add(23,['data/objective_runtime.json',D+'objective_service.gd',U+'route_screen.gd'],'m3_tests ui_tests',
    [R+'m3_objective_boundaries.json',R+'m3_tests.json',R+'ui_tests.json'],
    '24名の種目・閾値を事前表示。境界直前/到達/超過、P2優先、公式成績・マネ職務からPを再計算。')
add(24,[D+'result_ledger.gd',D+'tournament_service.gd',D+'story_resolver.gd'],'m2_tests m4_tests',
    [R+'m2_result_variants.json',R+'m4_all_tests.json'],
    '未出場・実戦0勝・不戦勝・棄権・通常敗退等6区分とマネ職務6状態を本文選択へ反映。未実施の勝敗を捏造しない。','全区分を通常年度で発生させた証拠ではなく、条件試験を含む。')
add(25,[D+'story_resolver.gd','game/content/story','tools/build_content_ledger.py','tools/validate_m4.py'],'content_ledger story_validation m2_tests m4_tests m4_evidence',
    [R+'ending_ledger.json',R+'run9_ending_reachability.json',R+'m4_4_all_48_routes.json',R+'m2_result_variants.json',R+'m4_all_tests.json'],
    '576名目枠に成功/未完本文を定義。48系統と追加20年度のT/P実到達証拠を別索引で照合。未定義本文0。',
    '元台帳の48例に追加年度を結び付け、68名目T/P枠を確認。残る508枠は到達可能/不可能がUNRESOLVED。全有効分岐の証明ではない。','PARTIAL',
    '全枠の有効/不可能分類を要件として維持。今回48到達例をもって全分岐検収とはしない。未確定枠の証明が残る。')
add(26,[D+'annual_service.gd',D+'result_ledger.gd'],'m2_tests m3_tests m4_tests',
    [R+'m3_annual_both_absent.json',R+'m3_annual_normal.json',R+'m4_independent_paths.json'],
    '夏予選・全国敗退後も年度末まで継続。8月末のT/Pを保持し秋冬・年度最終評価を別保存。')
add(27,[D+'annual_service.gd',D+'story_resolver.gd',U+'annual_screen.gd'],'m3_tests m4_tests',
    [R+'m3_tests.json',R+'m3_annual_both_absent.json',R+'m4_all_playthroughs.json'],
    'C02/C03/C04/C16の引退・進路・卒業、公式主力除外と交流/実績/固有ルートの存続。C16現役限定場面の期限も確認。','進路希望と全競技成績の全組合せの通常年度網羅ではない。')
add(28,[I+'save_repository.gd',I+'state_validator.gd',U+'records_screen.gd',A],'m1_tests m2_tests m3_tests m4_tests pc_tests',
    [R+'m1_tests.json',R+'m2_playthroughs.json',R+'m4_all_playthroughs.json',R+'pc_tests.json',R+'run9_preservation.json'],
    '朝・得点間・会話行/選択/応答・ルート/年度末の全状態とRNGを保存復元。20手動/3自動/quick、JSON書出し読込み。開始時実セーブ42件の互換を再検査。','schema3 / game0.3.0 / profile1 / 本文版/保存先を維持。ブラウザ永続性・容量不足・再起動は未検証（AC38）。')
add(29,[I+'save_repository.gd',I+'state_validator.gd',I+'m2_state_validator.gd',I+'m3_state_validator.gd',U+'records_screen.gd'],'m1_tests m2_tests m3_tests pc_tests',
    [R+'m1_tests.json',R+'m2_tests.json',R+'m3_tests.json',R+'pc_tests.json'],
    '破損・型不正・不正ID・版不一致を理由付き拒否。元ファイルと正常世代を保持し、JSONをコード実行しない。','本ラン前の現行本文版セーブは互換。過去の本文版不一致を自動変換しない既存仕様は保持。ブラウザ障害は未検証。')
add(30,[D+'profile_service.gd',I+'profile_repository.gd',U+'records_screen.gd'],'m2_tests m3_tests rc_capture_preparation',
    [R+'m3_tests.json',R+'capture_rc_preparation.json',R+'m3_playthroughs.json'],
    '履歴・既読のみスキップ（選択で停止）・回想、プロフィール独立保存、新規周回は閲覧情報だけ継承。回想前後の状態/RNG不変。','新RCの回想/周回の実描画は未検証。通常年度から撮影状態を準備済み。')
add(31,[U+'main.gd',U+'planning_screen.gd',U+'match_screen.gd',U+'records_screen.gd'],'ui_tests pc_tests rc_capture_preparation',
    [R+'ui_tests.json',R+'pc_tests.json',R+'capture_rc_preparation.json',R+'capture_rc_rendering.json',R+'run9_visual_handoff.md'],
    '幅360〜430とPCのGodot配置・主要44px以上・合成クリック/キーを検査。390/1280/1920の80撮影状態を準備。',
    'Xvfbの待受ソケット作成不可。新RCの実描画と実機タッチ/OSキーボードは未検証。旧32PNGは新RC検収に流用しない。','BLOCKED',
    '対象外にしない。司令塔が80状態の撮影/目視を実施し、実機タッチで全主要操作を確認する。')
add(32,[D+'story_resolver.gd',D+'daily_resolver.gd',U+'deadline_screen.gd',U+'main.gd'],'m2_tests m4_tests pc_tests',
    [R+'m2_tests.json',R+'m4_all_tests.json',R+'pc_tests.json'],
    '大会・奥義・個別会話の優先/保留/繰越、保留操作の自動保存。期限3日前の告知と終了後の専用画面を追加。完了済/等価再配置は除外し通知重複なし。',
    '日付・pending_events・story.deferralsの既存保存状態から読み取り専用で生成。通知を閉じても理由は消えない。',judgment='AC32「最終期限に黙って消さない」を実装で解決。専用画面通知を未実装のまま先送りしない。')
add(33,[U+'route_screen.gd',U+'match_screen.gd',U+'planning_screen.gd',U+'deadline_screen.gd'],'ui_tests pc_tests m1_tests',
    [R+'ui_tests.json',R+'pc_tests.json',R+'m1_tests.json'],
    'CP/絆/予定/目標の不足理由と次の操作、期限後の再開不能理由を表示。未読終章本文や未到達の会話題名を通知へ露出しない。','Godotノードの内容・配置検査。実描画の視認性はAC36へ残す。')
add(34,['tools/validate_inputs.py','tools/validate_story.py','tools/validate_art.py','tools/validate_m4.py','game/assets/ASSET_MANIFEST.json'],'input_validation_run story_validation art_validation art_tests m4_evidence',
    [R+'input_validation.json',R+'story_validation.json',R+'art_validation.json',R+'art_tests.json',R+'m4_4_all_48_routes.json',R+'run9_preservation.json'],
    '現統合データのID/参照/循環/53関係・旧名・欠字検査、production31画像とGodot復号ピクセル照合PASS。原稿検収済み本文保持。',
    '全素材要件の表情差分・体育館以外の背景・CG・奥義カットイン・BGM/SEは未制作。508分岐の到達分類も未完。提供画像の生成サービス/モデル・別途利用条件の証跡は台帳上未提供。','PARTIAL',
    '既存素材の参照欠落0と全素材制作済みを区別。原要件9.3の制作範囲を削除せず、未制作を残課題として記録。')
add(35,[U+'records_screen.gd',U+'match_screen.gd',U+'court_view.gd',A],'m1_tests m3_tests pc_tests rc_capture_preparation',
    [R+'m1_tests.json',R+'m3_tests.json',R+'pc_tests.json',R+'capture_rc_preparation.json',R+'capture_rc_rendering.json'],
    '無音でも得点/奥義ログ/会話/選択をテキスト表示。球の動きを止める設定を追加し状態/RNG不変、速度/スキップ同値、文字拡大配置を検査。',
    '新設定の実描画と実機での重要情報視認は未検証。完成音源/専用演出素材は未制作。設定は起動中のみ保持。','PARTIAL',
    '演出簡略の操作は実装済み。最終視認性を司令塔の撮影で確認する。素材未制作を完成扱いしない。')

add(36,[U+'ui_theme.gd',U+'main.gd',U+'story_screen.gd'],'ui_tests pc_tests rc_capture_preparation art_validation',
    [R+'ui_tests.json',R+'pc_tests.json',R+'capture_rc_preparation.json',R+'run9_contrast.json',R+'capture_rc_rendering.json',R+'run9_visual_handoff.md'],
    '本文16px以上、主要操作44px以上、通常/大文字、スクロール範囲・戻る・色以外のラベルを構造検査。テーマ文字コントラスト最小5.32:1。',
    '新RC80状態のピクセル・顔の欠け・画面端・OS拡大率と実機表示は未検証。GDScript非対応のUIスキャナー0ファイルをPASSにはしない。','BLOCKED',
    'NFR01を維持し、撮影と目視・実機確認を司令塔へ引き継ぐ。')
add(37,['game/project.godot',U+'main.gd','tools/export_web.py'],'art_validation',
    [R+'environment_run9.json',R+'web_export.json',R+'run9_visual_handoff.md'],
    'Godot/テンプレート/OS/ブラウザversion-onlyと配布容量を記録。フレーム描画と処理ロジックを分離。',
    '基準スマートフォン・ブラウザで100操作/30日/10試合の応答、30fps、初回/キャッシュ取得量は未測定。Web無圧縮生成物は50MB目標超。','BLOCKED',
    'NFR02/NFR03の測定を要件として維持。基準端末を決めて実測し、容量圧縮/分割の必要性を判断。数値目標達成とは報告しない。')
add(38,[U+'art_resources.gd',I+'save_repository.gd','game/export_presets.cfg'],'art_tests m1_tests',
    [R+'art_tests.json',R+'native_export.json',R+'web_export.json',R+'environment_run9.json'],
    'ネイティブ版は必要データ/31画像をPCK内に同梱。画像の欠落/不正型/読込不可で代替を選ぶ処理を検査。',
    'ブラウザの通信切断・未取得素材・IndexedDB永続保存・容量不足/再起動は未検証。','BLOCKED',
    'NFR04とWeb保存保証は対象外に変更しない。実ブラウザで通信断と保存復帰を確認する。')
add(39,[A,I+'master_data.gd',I+'save_repository.gd','game/export_presets.cfg'],'m1_tests m2_tests m3_tests m4_tests',
    [R+'run9_network_audit.json',R+'m2_playthroughs.json',R+'m3_playthroughs.json',R+'m4_all_playthroughs.json'],
    'ゲームにアカウント/個人情報登録/LLM API設定なし。外部通信APIのソース監査とローカル年度/保存試験。',
    'ブラウザの実通信監視は未実施。起動資産の取得以外の通信コードがないことは静的確認。')

def main():
    parser=argparse.ArgumentParser();parser.add_argument('--final',action='store_true');opt=parser.parse_args()
    definitions=json.loads((ROOT/'data/feature_traceability.json').read_text())['items']
    checkdoc=json.loads((ROOT/'reports/checks.json').read_text())
    if opt.final:
        assert len(checkdoc['checks'])==23 and all(x['status']=='PASS' for x in checkdoc['checks'])
        assert json.loads((ROOT/'reports/run9_independent/result.json').read_text())['status']=='PASS'
        reach=json.loads((ROOT/'reports/run9_ending_reachability.json').read_text()); assert reach['status']=='PASS' and reach['unique_success_TP_slots_reached']==68 and reach['unresolved_slots']==508
    rows=[]
    for definition in definitions:
        n=int(definition['id'][2:]);row=dict(items[n]);row.update(id=definition['id'],requirement=definition.get('requirement_text',definition.get('then')),source='docs/00_requirements.md '+definition['source_section'],release='run9-rc1')
        rows.append(row)
    counts={kind:dict(Counter(r['status'] for r in rows if r['id'].startswith(kind))) for kind in ['FR','AC']}
    result=dict(status='FINAL_MAPPING' if opt.final else 'DRAFT_PENDING_FULL_CHECKS',timestamp_utc=datetime.now(timezone.utc).isoformat(),release='run9-rc1',counts=counts,source_digest=checkdoc['source_digest'] if opt.final else None,items=rows,
        note='PASSは記載した実装/検証範囲。原要件全体のリリース認証ではない。条件試験、実年度到達、構造準備、実描画を分ける。原定義JSONのnot_run_game_not_implementedは初期定義であり実行結果は本書。')
    (ROOT/'reports/run9_traceability.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')
    if not opt.final: print('Draft mapping',counts);return
    for row in rows:
        for path in row['implementation']+row['evidence']: assert (ROOT/path).exists(),(row['id'],path)
    def link(path): return f'[{path}](../{path})'
    intro='''# 第9ラン RC1：FR35件・AC39件の最終対応表

全74項目を個別対応した。未対応行・対象外扱いは0件。原要件の充足と、対応表の完成を区別する。PASSは表に記した検証範囲の判断、PARTIALは未制作/未証明を含むもの、BLOCKEDは必要環境がないため最終確認できないもの。Windows実起動、ブラウザ、実タッチ、新RCの実描画を自動検査のPASSで代用しない。

今回の入力は `data/feature_traceability.json` のFR35・AC39を改変せず使用した。同ファイルの初期 `verification_status` は定義時の記録で、実行結果ではない。機械可読な対応表は [run9_traceability.json](../reports/run9_traceability.json)。旧表は [第9ラン開始時の保存](../reports/run9_start/docs/TRACEABILITY.md) に保持した。

期限通知は原要件3.5/7.2/9.1、FR07/FR32、AC07/AC32/AC33、QA16に含まれると判断し実装した。ホーム/日次結果の告知から専用画面へ移動し、3日前予告・期限終了・理由・次の操作を表示する。主要ルート9/30、友情見直し12/31、有限期限の保留会話が対象。既存の日付/保留履歴を読み取り、本文・保存キーは変えない。完了済み/等価再配置は除外。最終判断は [DECISIONS](DECISIONS.md) に記録した。

''' + f'判定内訳: FR {counts["FR"]}、AC {counts["AC"]}。全項目の検証対象ビルドは `run9-rc1`、ソースダイジェスト `{checkdoc["source_digest"]}`。23段階PASS（再開時に完了14段階を同一ソース・ログSHA照合で保持し、残り9段階を実行）の [checks.json](../reports/checks.json) と [実行記録](../reports/run9_checks_execution.json) に束縛する。成果物別SHAは [release manifest](../reports/run9_release_manifest.json)。\n\n' + '''到達証拠は本ラン通算で通常コマンドによる48年度。再起動前のM4完了35系統は実セーブから記録コマンドを再生して照合し、残り7系統を新規年度で実行した。段階ごとの保持理由は [最終報告](../reports/run9_delivery.md) と [中断証拠](../reports/run9_restart_2/restart.json) を参照。T/P・未出場等の条件注入試験は追加の年間到達へ算入しない。第7ランの原稿検収・第8ランの旧32状態目視は歴史的証拠として保持し、新RCの80撮影状態の目視を代替しない。撮影は [引継ぎ](../reports/run9_visual_handoff.md) に残した。

'''
    text=[intro]
    for kind in ['FR','AC']:
        text += [f'## {kind} 個別対応\n\n','| ID・要件 | 判定 | 実装箇所 | 検証段階・証拠 | 確認した範囲 | 残件・最終判断 |\n','|---|---|---|---|---|---|\n']
        for r in rows:
            if not r['id'].startswith(kind):continue
            text.append('| '+ ' | '.join([r['id']+' '+r['requirement'],r['status'],'<br>'.join(link(p) for p in r['implementation']),', '.join('`'+c+'`' for c in r['checks'])+'<br>'+'<br>'.join(link(p) for p in r['evidence']),r['proven_scope'],r['limitations']+' '+r['judgment']])+' |\n')
        text.append('\n')
    (ROOT/'docs/TRACEABILITY.md').write_text(''.join(text).rstrip()+'\n')
    print('Final mapping',counts)

if __name__=='__main__':main()
