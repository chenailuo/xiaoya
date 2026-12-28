"""Build the offline development voice from the picture book vocabulary on macOS."""
from pathlib import Path
import re
import math
import struct
import subprocess
import tempfile
import wave

root = Path(__file__).resolve().parents[1] / "xiaoya_l0"
out = root / "assets/audio/book"
out.mkdir(exist_ok=True)
source = (root / "lib/core/picture_book.dart").read_text()
words = set(re.findall(r"'([A-Za-z -]+)'\s*:", source))
words.update(["Great job", "Well done", "Nice work", "Listen and tap", "Tap a picture", "Try again"])
def save(path, frames, rate):
    with wave.open(str(path), "wb") as f:
        f.setparams((1, 2, rate, 0, "NONE", ""))
        f.writeframes(frames)

with tempfile.TemporaryDirectory() as folder:
    for word in sorted(words):
        stem = 'letter_' + word.lower() if len(word)==1 else re.sub('[ -]', '_', word.lower())
        target = out / (stem+'.wav')
        if target.exists():
            continue
        path = Path(folder)/(stem+'.wav')
        text = {"I":"Eye", "X-ray":"X ray"}.get(word,word)
        subprocess.run(["say", "-v", "Samantha", "-r", "132", "-o", str(path), "--data-format=LEI16@22050", text + "!"],check=True)
        with wave.open(str(path)) as f:
            data = f.readframes(f.getnframes())
        if len(data)<4000:
            raise ValueError(word)
        save(target,data,24500)
# Short, soft falling feedback sound. No music.
save(out/'miss.wav', b''.join(struct.pack('<h',int(7600 * math.sin(math.pi*i/6000)**2 * math.sin(2*math.pi*(380-105*i/6000)*i/22050))) for i in range(6000)),22050)
print(len(words), "spoken clips")
