"""Mix the three locally generated instrumental beds with existing word prompts.
Run with macOS /usr/bin/python3 (audioop), from xiaoya_l0. The app uses
the exported WAV and JSON only. Original Sound takes stay in build/music.
"""
import audioop
import wave
import json
from pathlib import Path

rate = 24000
def read(path, speed=1):
    with wave.open(str(path)) as f:
        data=f.readframes(f.getnframes())
        if f.getnchannels()==2:
            data=audioop.tomono(data,2,.5,.5)
        return audioop.ratecv(data,2,1,int(f.getframerate()*speed),rate,None)[0]

out = Path('assets/audio/songs')
out.mkdir(exist_ok=True,parents=True)
songs=[]
def mix(name, bed, lines):
    raw=read('build/music/music-24s-'+bed+'.wav')
    music=bytearray(audioop.mul(raw,2,min(950/audioop.rms(raw,2),9000/audioop.max(raw,2))))
    cues=[]
    for i,(time,clip,words,pic) in enumerate(lines):
        vocal=read('assets/audio/'+clip+'.wav',[1,.98,1.04,1][i%4])
        vocal=audioop.mul(vocal,2,21000/audioop.max(vocal,2))
        start=int(time*rate)*2
        end=start+len(vocal)
        if end > len(music) or (i+1<len(lines) and end>int(lines[i+1][0]*rate)*2):
            raise ValueError(f'Overlapping cue: {name} {words}')
        music[start:end]=audioop.add(bytes(music[start:end]),vocal,2)
        cues.append([round(time*1000),words,pic])
    for n in range(50):
        pos=len(music)-480*(50-n)
        music[pos:pos+480]=audioop.mul(bytes(music[pos:pos+480]),2,1-n/50)
    with wave.open(str(out/(name+'.wav')),'wb') as f:
        f.setparams((1,2,rate,0,'NONE',''))
        f.writeframes(music)
    songs.append(dict(id=name,lines=cues))

mix('jump','22185cee57b6',[(t,'adventures/'+w,'I can '+w+'!',p) for t,w,p in [
 (1,'wave','👋'),(3,'wave','👋'),(5,'jump','🐇'),(7,'jump','🐇'),(9,'fly','🐦'),(11,'fly','🐦'),
 (13,'spin','🌀'),(15,'dance','💃'),(17,'dance','💃'),(19,'jump','🐇'),(21,'wave','👋')]])
count=[(.7,'studio/count',"Let's count the chicks!",'🥚')]
for i,w in enumerate(['one','two','three']):
    count.extend([(2.4+4.8*i,'studio/count_'+w,'Find '+w+' chick'+('!' if i==0 else 's!'),'🐥'*(i+1)),
                  (4.8+4.8*i,'book/'+w,w.capitalize()+'!','🐥'*(i+1))])
count.extend([(16.8+i*1.2,'book/'+w,w.capitalize()+'!','🐥'*(i+1)) for i,w in enumerate(['one','two','three'])])
count.append((20.4,'adventures/done','You did it!','⭐'))
mix('chicks','893be676c332',count)
mix('night','d0040acf7e8e',[
 (.7,'studio/night',"It's bedtime.",'🌛'),(3.2,'studio/night_book','Open the book.','📖'),
 (5.8,'studio/night_lamp','Turn off the lamp.','💡'),(8.4,'studio/night_moon','Say good night to the moon.','🌙'),
 (11.3,'studio/goodnight','Good night, little one.','🐥'),(14,'adventures/sleep','I can sleep!','😴'),
 (16.6,'studio/night_moon','Say good night to the moon.','🌙'),(19.6,'studio/goodnight','Good night, little one.','💤')])
(out/'songs.json').write_text(json.dumps(songs,indent=2,ensure_ascii=False)+'\n')
