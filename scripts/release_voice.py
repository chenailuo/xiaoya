"""Offline inventory by default. --render-s0 stages paid Azure synthesis outside shipping assets."""
import argparse
import array
import csv
import hashlib
import io
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import urllib.request
import wave
from xml.sax.saxutils import escape

from build_adventure_voice import lines
from theater import speech

app = speech.app
root = app.parent
stage = app/'build/release_voice'
audio = app/'assets/audio'
movies = json.loads((app/'assets/movies/episodes.json').read_text())
effects = {'book/miss','studio/pop','studio/thump','studio/slide','studio/tap','studio/steam'}


def inventory():
    with (root/'content/v1/scripts/tts_utterances.csv').open() as f:
        scripts = {str(Path(r['rel_path']).relative_to('audio').with_suffix('')):r['text']
                   for r in csv.DictReader(f)}
    scripts.update({'prompts/touch_nose':'Touch your nose!', 'prompts/touch_eye':'Touch your eye!',
        'prompts/your_nose':'Now, touch your nose!', 'prompts/hello':'Hello!',
        'prompts/bear':'Bear!', 'prompts/nice_try':'Nice try!', 'prompts/say_with_me':'Say it with me!',
        'rewards/you_are_great':"You're great!", 'rewards/so_brave':'So brave!'})
    mia = (app/'lib/features/mia/prompts.dart').read_text()
    for group, data in [('adventures',lines),('studio',speech.studio_lines()),
                        ('mia',json.loads(mia[mia.index('{'):mia.rindex('}')+1]))]:
        scripts.update({group+'/'+k:v for k,v in data.items()})
    result = {}
    for path in sorted(audio.glob('*/*.wav')):
        key = str(path.relative_to(audio).with_suffix(''))
        if key in effects or key.startswith('songs/'):
            continue
        if key.startswith('book/'):
            stem = path.stem
            text = stem[-1].upper() if stem.startswith('letter_') else stem.replace('_',' ')
            result[key] = {'x ray':'X-ray','yo yo':'yo-yo'}.get(text,text)
        else:
            result[key] = scripts[key]
    return result


def synthesize(text, region, key):
    line = escape(text)
    if len(text)==1 and text.isalpha():
        line = f'<say-as interpret-as="characters">{line}</say-as>'
    body = ('<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="en-US">'
            '<voice name="en-US-JennyNeural"><prosody rate="-15%">'+line+'</prosody></voice></speak>').encode()
    dest = stage/(hashlib.sha256(body).hexdigest()+'.wav')
    if dest.exists():
        return dest
    request = urllib.request.Request(
        f'https://{region}.tts.speech.microsoft.com/cognitiveservices/v1', data=body,
        headers={'Ocp-Apim-Subscription-Key':key,'Content-Type':'application/ssml+xml',
                 'X-Microsoft-OutputFormat':'riff-24khz-16bit-mono-pcm','User-Agent':'XiaoyaBuild'})
    with urllib.request.urlopen(request, timeout=45) as response:
        data=response.read()
    with wave.open(io.BytesIO(data)) as f:
        if f.getparams()[:3]!=(1,2,24000) or f.getnframes()<2400 or not any(f.readframes(f.getnframes())):
            raise ValueError('Invalid audio: '+text)
    dest.write_bytes(data)
    return dest


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--render-s0', action='store_true', help='use a confirmed paid S0 resource')
    args = parser.parse_args()
    clips=inventory()
    cues={f"{m['id']}/{i}":line for m in movies for i,(_,line) in enumerate(m['lines'])}
    texts=sorted(set(clips.values()) | set(cues.values()))
    stage.mkdir(exist_ok=True,parents=True)
    (stage/'inventory.json').write_text(json.dumps(dict(clips=clips,movie_lines=cues),indent=2))
    print(len(clips),'clips,',len(cues),'movie lines,',len(texts),'unique utterances,',sum(map(len,texts)),'text characters')
    if not args.render_s0:
        return
    region=os.getenv('SPEECH_REGION','')
    key=os.getenv('SPEECH_KEY')
    if not key or not re.fullmatch('[a-z0-9]+',region):
        raise SystemExit('Set SPEECH_KEY and SPEECH_REGION locally for S0.')
    paths={text:synthesize(text,region,key) for text in texts}
    work=stage/'xiaoya_l0'
    for stem,text in clips.items():
        dest=work/'assets/audio'/(stem+'.wav')
        dest.parent.mkdir(exist_ok=True,parents=True)
        shutil.copyfile(paths[text],dest)
    def samples(text):
        with wave.open(str(paths[text])) as f:
            return array.array('h',f.readframes(f.getnframes()))
    out=work/'build/theater'
    out.mkdir(exist_ok=True,parents=True)
    for movie in movies:
        speech.episode_audio(movie,samples,out)
    shutil.copytree(app/'build/music', work/'build/music', dirs_exist_ok=True,ignore=shutil.ignore_patterns('*.dat'))
    subprocess.run(['/usr/bin/python3',str(root/'scripts/theater/chants.py')],cwd=work,check=True)
    shutil.copytree(app/'assets/images/scenes',work/'assets/images/scenes',dirs_exist_ok=True)
    (work/'assets/movies').mkdir(exist_ok=True,parents=True)
    shutil.copyfile(app/'assets/movies/episodes.json',work/'assets/movies/episodes.json')
    subprocess.run(['swiftc','-swift-version','5','-O',*sorted((root/'scripts/theater').glob('*.swift')),'-o',out/'film'],check=True)
    subprocess.run([out/'film','update','all'],cwd=stage,check=True)
    print('Review staged clips, songs and movies in',work/'assets')

if __name__=='__main__':
    main()
