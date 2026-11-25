#!/usr/bin/env python3
"""Suno 生成 WAV を RC2 の要件（run17_bgm_requirements.md）に合わせて加工する。

BGM: 先頭無音を除き、目標尺へ切り、末尾に冒頭をクロスフェードして継ぎ目のない
ループにする。音量は loudnorm 実測に基づく一律ゲインで -16 LUFS 目安に揃える。
SE: 発音開始点から目標尺だけ切り出し、短いフェードを付ける。
出力: BGM は Ogg Vorbis 44.1kHz ステレオ、SE は WAV 44.1kHz 16bit。
"""
import json
import re
import subprocess
import sys
import wave
from array import array
from pathlib import Path

DL = Path.home() / "workspace/browser_downloads/node-session-cab7611e-9096-46e9-ac0b-a437d3410119"
OUT = Path.home() / "workspace/table-tennis-game/game/assets/audio"
WORK = Path.home() / "workspace/table-tennis-game/build/audio_work"
OUT.mkdir(parents=True, exist_ok=True)
WORK.mkdir(parents=True, exist_ok=True)

SRC = {
    "BGM_TITLE": "browser-download-20261125T043719.509211102Z-0-BGM_TITLE.wav",
    "BGM_DAILY": "browser-download-20261125T044004.010001614Z-3-BGM_DAILY.wav",
    "BGM_TRAINING": "browser-download-20261125T044226.276786741Z-5-BGM_TRAINING.wav",
    "BGM_TALK": "browser-download-20261125T044443.198313228Z-7-BGM_TALK.wav",
    "BGM_MATCH": "browser-download-20261125T044650.383434265Z-9-BGM_MATCH.wav",
    "BGM_MATCH_CLOSE": "browser-download-20261125T044900.701805522Z-10-BGM_MATCH_CLOSE.wav",
    "BGM_REFLECT": "browser-download-20261125T045116.643473237Z-11-BGM_REFLECT.wav",
    "BGM_YEAR_END": "browser-download-20261125T045334.958262854Z-12-BGM_YEAR_END.wav",
    "SE_OK": "browser-download-20261125T045541.345661730Z-13-SE_OK.wav",
    "SE_POINT": "browser-download-20261125T045719.012188615Z-14-SE_POINT.wav",
    "SE_SKILL_CUE": "browser-download-20261125T045900.413885105Z-15-SE_SKILL_CUE.wav",
    "SE_LEARN": "browser-download-20261125T050039.576528033Z-16-SE_LEARN.wav",
    "SE_DAY_ADVANCE": "browser-download-20261125T050216.409527334Z-17-SE_DAY_ADVANCE.wav",
    "SE_FIREWORKS": "browser-download-20261125T050410.084071009Z-18-SE_FIREWORKS.wav",
}

# BGM: 最終ループ長 L（要件の範囲内）。None は素材長そのまま（範囲内のとき）。
BGM_LEN = {
    "BGM_TITLE": None,       # 89s, 範囲 75-100
    "BGM_DAILY": 88.0,       # 範囲 60-90
    "BGM_TRAINING": 88.0,    # 範囲 60-90
    "BGM_TALK": 98.0,        # 範囲 70-100
    "BGM_MATCH": 76.0,       # 素材 40s を連結して作る。範囲 65-90
    "BGM_MATCH_CLOSE": 68.0, # 範囲 45-70
    "BGM_REFLECT": 78.0,     # 範囲 55-80
    "BGM_YEAR_END": 108.0,   # 範囲 80-110
}
SE_LEN = {
    "SE_OK": 0.22, "SE_POINT": 0.30, "SE_SKILL_CUE": 0.60,
    "SE_LEARN": 0.75, "SE_DAY_ADVANCE": 0.40, "SE_FIREWORKS": 2.5,
}
X = 2.0  # ループ用クロスフェード秒


def run(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        print("FAILED:", " ".join(cmd[:4]), "...", r.stderr[-500:])
        sys.exit(1)
    return r


def duration(path):
    r = run(["ffprobe", "-v", "error", "-show_entries", "format=duration",
             "-of", "csv=p=0", str(path)])
    return float(r.stdout.strip())


def onset(path):
    """先頭無音の終わり（発音開始点）。先頭が無音でなければ 0。

    silencedetect の最初の silence_start が 0 付近のときだけ、その
    silence_end を開始点とする（途中の無音区間を誤検出しない）。
    """
    r = subprocess.run(["ffmpeg", "-i", str(path), "-af",
                        "silencedetect=noise=-45dB:d=0.05", "-f", "null", "-"],
                       capture_output=True, text=True)
    starts = re.findall(r"silence_start: ([\d.]+)", r.stderr)
    ends = re.findall(r"silence_end: ([\d.]+)", r.stderr)
    if starts and ends and float(starts[0]) <= 0.05:
        return float(ends[0])
    return 0.0


def loudness_i(path):
    r = subprocess.run(["ffmpeg", "-i", str(path), "-af",
                        "loudnorm=print_format=json", "-f", "null", "-"],
                       capture_output=True, text=True)
    m = re.search(r'"input_i" : "(-?[\d.]+)"', r.stderr)
    return float(m.group(1)) if m else None


def loudest_window(path, width=2.5):
    """PCM WAV を読み、RMS 最大の width 秒窓の開始点を返す。"""
    w = wave.open(str(path), "rb")
    n, ch, sw, fr = w.getnframes(), w.getnchannels(), w.getsampwidth(), w.getframerate()
    raw = w.readframes(n)
    w.close()
    a = array("h")
    a.frombytes(raw)
    if ch == 2:
        a = array("h", [int((a[i] + a[i + 1]) / 2) for i in range(0, len(a) - 1, 2)])
    step = fr // 4
    win = int(fr * width)
    best, best_e = 0.0, -1.0
    s = 0.0
    sq = [float(x) * float(x) for x in a]
    import itertools
    prefix = [0.0]
    for v in sq:
        prefix.append(prefix[-1] + v)
    i = 0
    while i + win < len(a):
        e = (prefix[i + win] - prefix[i]) / win
        if e > best_e:
            best_e, best = e, i
        i += step
    return best / fr


def make_bgm(name, src):
    start = onset(src)
    total = duration(src) - start
    L = BGM_LEN[name]
    if L is None:
        L = min(total, 98.0)
    work = WORK / f"{name}_src.wav"
    if name == "BGM_MATCH":
        # 40 秒素材を 2 連結（2 秒クロスフェード）して長さを作る
        run(["ffmpeg", "-y", "-v", "error", "-i", str(src), "-i", str(src),
             "-filter_complex", "[0][1]acrossfade=d=2:c1=tri:c2=tri[out]",
             "-map", "[out]", str(work)])
        start = onset(work)
    else:
        work = src
    li = loudness_i(work)
    gain = 0.0
    if li is not None:
        gain = max(-6.0, min(6.0, -16.0 - li))
    fc = (
        f"[0:a]atrim=start={start}:duration={L + X},asetpts=N/SR/TB[src];"
        f"[src]asplit=3[s1][s2][s3];"
        f"[s1]atrim=0:{L - X},asetpts=N/SR/TB[a];"
        f"[s2]atrim={L - X}:{L},asetpts=N/SR/TB,afade=t=out:st=0:d={X}[b];"
        f"[s3]atrim=0:{X},asetpts=N/SR/TB,afade=t=in:st=0:d={X}[h];"
        f"[b][h]amix=inputs=2:duration=first:dropout_transition=0,asetpts=N/SR/TB[seg];"
        f"[a][seg]concat=n=2:v=0:a=1,volume={gain:.2f}dB[out]"
    )
    out = OUT / f"{name}.ogg"
    run(["ffmpeg", "-y", "-v", "error", "-i", str(work), "-filter_complex", fc,
         "-map", "[out]", "-ar", "44100", "-ac", "2", "-c:a", "libvorbis",
         "-q:a", "6", str(out)])
    return out


def make_se(name, src):
    if name == "SE_FIREWORKS":
        start = loudest_window(src, SE_LEN[name])
    else:
        start = max(0.0, onset(src) - 0.01)
    L = SE_LEN[name]
    out = OUT / f"{name}.wav"
    fc = (f"atrim=start={start}:duration={L},asetpts=N/SR/TB,"
          f"afade=t=in:st=0:d=0.005,afade=t=out:st={L - min(0.08, L / 3):.3f}:d={min(0.08, L / 3):.3f}")
    run(["ffmpeg", "-y", "-v", "error", "-i", str(src), "-af", fc,
         "-ar", "44100", "-ac", "2", "-c:a", "pcm_s16le", str(out)])
    return out


report = {}
for name, fname in SRC.items():
    src = DL / fname
    assert src.exists(), src
    out = make_bgm(name, src) if name.startswith("BGM") else make_se(name, src)
    report[name] = {"src_sec": round(duration(src), 2), "out_sec": round(duration(out), 2),
                    "file": out.name}
    print(name, report[name])
print(json.dumps(report, indent=1))
