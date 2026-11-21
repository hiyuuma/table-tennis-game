# Suno 生成チェックリスト（RC2 BGM・SE）

ユーザーが PC の Suno（Pro）で生成するための一覧。詳細仕様は [run17_bgm_requirements.md](run17_bgm_requirements.md)。
生成後のファイルは Muse が受け取り、ループ編集・形式変換（BGM は Ogg、SE は WAV）・ゲームへの接続・再生検証を行う。

## BGM（8曲）

Create で Instrumental を ON にし、タイトルをコード名どおりに設定して生成する。ダウンロードは WAV があれば WAV、無ければ MP3 でよい。尺は目安（ループ編集とトリミングは Muse 側で行うため、長めでも問題ない）。

| タイトル | スタイル（そのまま貼る） | 尺の目安 |
|---|---|---:|
| `BGM_TITLE` | bright acoustic instrumental, solo piano and light acoustic guitar, fresh spring morning, new school term, warm and hopeful, gentle melody, loopable, no vocals | 75–100秒 |
| `BGM_DAILY` | calm after-school instrumental, woodwinds, acoustic guitar, soft percussion, relaxed slice of life, peaceful, loopable, no vocals | 60–90秒 |
| `BGM_TRAINING` | light upbeat instrumental, crisp drums and electric bass, steady driving tempo, energetic sports practice, loopable, no vocals | 60–90秒 |
| `BGM_TALK` | quiet emotional instrumental, sparse piano and strings, lots of space and pauses, visual novel conversation background, tender and understated, loopable, no vocals | 70–100秒 |
| `BGM_MATCH` | energetic sports instrumental, driving drums and bass, clear strong beat, fast rally pace, exciting, loopable, no vocals | 65–90秒 |
| `BGM_MATCH_CLOSE` | tense instrumental, fast fine rhythms, low strings, suspenseful final-point tension, same palette as a sports match theme, loopable, no vocals | 45–70秒 |
| `BGM_REFLECT` | quiet reflective solo piano instrumental, gentle harmony, calm after a match, win or lose, peaceful, loopable, no vocals | 55–80秒 |
| `BGM_YEAR_END` | nostalgic instrumental, piano and strings, slow warm reprise of a bright school-days theme, graduation season farewell, loopable, no vocals | 80–110秒 |

## SE（6点）

Create の Sounds モードで生成する。タイトルはコード名どおり。尺は目安。

| タイトル | 内容（そのまま貼る） | 尺の目安 |
|---|---|---:|
| `SE_OK` | soft gentle UI confirmation click, very short | 0.1–0.25秒 |
| `SE_POINT` | table tennis ball strike, light ping pong hit, very short | 0.15–0.35秒 |
| `SE_SKILL_CUE` | short rising whoosh with a clear chime, special move cue | 0.35–0.7秒 |
| `SE_LEARN` | small ascending arpeggio chime, achievement unlocked | 0.45–0.8秒 |
| `SE_DAY_ADVANCE` | turning a paper page, soft swish | 0.2–0.45秒 |
| `SE_FIREWORKS` | distant fireworks bursting in the night sky, soft echo, festival | 1.5–3秒 |

## 受け渡し

- ファイル名はコード名のまま（拡張子は wav／mp3 どちらでも可）。
- 揃ったら Muse に渡す（チャットへの添付でも、置き場所の指定でも可）。
