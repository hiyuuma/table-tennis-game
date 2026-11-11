# Claude Code：卓球部育成ADV

このリポジトリの共通指示は次のファイルにある。開始時に必ず読む。

- AGENTS.md
- README.md
- docs/00_requirements.md
- docs/01_execution_decisions.md
- docs/02_technical_contract.md
- docs/05_delivery_and_qa.md

本ファイルをAGENTS.mdの自動読込の有無に依存しない入口とする。シナリオはdocs/03_story_and_content_guide.md、素材はdocs/04_art_audio_guide.mdを追加で読む。

入力の検査コマンドは、パックのルートで`python3 tools/validate_inputs.py`。ゲームのビルド・テストコマンドは実際に作成・実行したものをdocs/ENVIRONMENT.mdに記録する。まだ存在しないコマンドを実行済みと扱わない。

開始依頼はprompts/00_start.md、継続時はprompts/20_continue.mdに従う。長い資料をCLAUDE.mdへ全文コピーせず、要件・進捗・検証を正のファイルで管理する。

