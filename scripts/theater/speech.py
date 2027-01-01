"""Prepare local development speech and mix nonmusical effects for the short films.
Run from the repository root with macOS Python 3. No network services are used.
"""
import array
import hashlib
import json
import math
from pathlib import Path
import random
import subprocess
import wave

here = Path(__file__).resolve().parent
app = here.parents[1] / "xiaoya_l0"
cache = app / 'build/theater'
extra = app / 'assets/audio/studio'
rate = 24000
cache.mkdir(exist_ok=True, parents=True)
extra.mkdir(exist_ok=True, parents=True)

def write(path, samples):
    with wave.open(str(path),'wb') as f:
        f.setparams((1,2,rate,0,'NONE',''))
        f.writeframes(array.array('h',(max(-32000,min(32000,int(s))) for s in samples)).tobytes())

def voice(text):
    key = hashlib.sha256(('sam138-'+text).encode()).hexdigest()[:18]
    path = cache / (key+'.wav')
    if not path.is_file():
        subprocess.run(['say','-v','Samantha','-r','138','-o',str(path),'--data-format=LEI16@22050',text],check=True)
    with wave.open(str(path)) as f:
        track=array.array('h',f.readframes(f.getnframes()))
    if len(track)<3200 or max(track)<800:
        raise ValueError(text)
    gain=min(1.55,23500/max(abs(x) for x in track))
    return [int(x*gain) for x in track]

def fx(track, at, kind):
    # Low thump, airy bubble or soft scrape, synthesized as short one-shot noises.
    rng=random.Random(int(at*100)+417)
    j=int(at*rate)
    length={'pop':0.115,'tap':0.113,'slide':0.32,'thump':0.24,'steam':0.8}[kind]
    v=0
    for i in range(int(length*rate)):
        t=i/rate
        p=t/length
        noise=rng.uniform(-1,1)
        v=.7*v+.3*noise
        if kind=='pop':
            sound=4300*math.sin(2*math.pi*(340+190*p)*t)*math.sin(math.pi*p)**2
        elif kind in ('steam','slide'):
            sound=(1650 if kind=='slide' else 900)*v*math.sin(math.pi*p)
        else:
            sound=math.sin(2*math.pi*(292 if kind=='tap' else 94)*t)*(1-p)
            sound=(2700*sound+3200*v)*math.exp(-5*p)*min(1,i/75)
        track[j+i]+=int(sound)

effects={
    'weather': {'pop':[14,15,16.8]},
    'garden': {'thump':[7.35],'pop':[13.2,17,22.2]},
    'feel': {'slide':[10.15]},
    'lunch': {'thump':[9.15,14.4,18.45,21.3]},
    'pets': {'pop':[6.45,13,19.65,28.2]},
    'night': {'slide':[7.38,10.24],'tap':[14.65]},
    'tidy': {'thump':[10.8,16.3,21.9]},
    'train':{'steam':[0.25,27.8],'thump':[10.3,16.3,24.3]},
    'count':{'tap':[5.97,10.97,15.97],'pop':[6.25,11.25,16.25]},
    'warm':{'slide':[9,14.8,20.8]},
    'sea':{'pop':[1.9,5.5,9.4,12.2,18.9,24.6]},
    'picnic':{'thump':[9.65,15.7,22.3]},
    'balloons':{'slide':[2.6,7.8,12.9,22.9]},
    'move':{'thump':[4.8,6.3,7.8,9.3]},
    'shapes':{'tap':[8.1,14.2,20.1,26.2,26.5]},
    'where':{'thump':[3.7,13.2,14.1,24.4]},
}

def episode_audio(e, render=voice, destination=cache):
    track=array.array('i',[0])*(e['length']*rate)
    ends=0
    for at,text in e['lines']:
        samples=render(text)
        i=int(at*rate)
        assert i >= ends, (e['id'],text,i-ends)
        ends=i+len(samples)
        assert ends<len(track),text
        track[i:ends]=array.array('i',samples)
    for name,times in effects[e['id']].items():
        for at in times:
            fx(track,at,name)
    write(destination / (e['id']+'.wav'),track)
    print(e['id'],len(track)/rate,flush=True)

def studio_lines():
    prompts={
        'cinema':'Pick a story!',
        'peek':"Wipe away the clouds! What's hiding?",
        'peek_again':"Rub, rub, rub!",

        'weather':'How is the weather?', 'weather_sun':'Find the sun.', 'weather_rain':'Find the rain.', 'weather_snow':'Find the snow.',
        'grow':"Let's plant a seed!", 'grow_seed':'Put the seed in the pot.', 'grow_water':'Water the seed.', 'grow_flower':'Touch the flower.',
        'seed':'A seed.', 'plant_done':'You grew a flower!',
        'feel':'How do you feel?', 'feel_happy':'Who is happy?', 'feel_sad':'Who is sad?', 'feel_sleepy':'Who is sleepy?',
        'lunch':"Let's make a sandwich!", 'lunch_bread':'Bread, please.', 'lunch_cheese':'Cheese, please.', 'lunch_tomato':'A tomato, please.', 'eat':'Time for lunch!',
        'pets':'Peekaboo!', 'pets_dog':'Can you find the dog?', 'pets_cat':'Can you find the cat?', 'pets_rabbit':'Can you find the rabbit?',
        'night':"It's bedtime.", 'night_book':'Open the book.', 'night_lamp':'Turn off the lamp.', 'night_moon':'Say good night to the moon.', 'goodnight':'Good night, little one.',
        'sleepy':'Sleepy.', 'sunny':"It's sunny!",'rainy':"It's raining!",'snowy':"It's snowing!",
        'happy_face':"I'm happy.",'sad_face':"I'm sad.",'sleepy_face':"I'm sleepy.",
        'drag':'Can you give it to me?',
        'ready':"Ready? Let's play!",
        'tidy':"Let's tidy up!",
        'train':'All aboard!',
        'count':"Let's count the chicks!",
        'dress':"Let's get dressed!",
        'balloons':'Pop the balloons!',
        'where':'Where does the ball go?',
        'shapes':"Let's build a house!",
        'go':'Off we go!',
        'warm':"Now I'm warm!",
        'tidied':'All tidy!',
        'more':'One more!',
        'shape_done':'A little house!',
        'now_you':'Now you try!',
        'all_done':'All done!',
        'your_choice':'Pick a game!',
        'listen_again':'Listen again.',
        'in':'Put the ball in the box.',
        'on':'Put the ball on the table.',
        'under':'Put the ball under the table.',
        'rest':"Time for a little break.",
    }
    for w in ['ball','car','robot','train','teddy bear','drum','puzzle','kite','book','doll','plane','boat']:
        prompts['tidy_'+w.replace(' ','_')]=f'Put the {w} in the box.'
    for w in ['rabbit','panda','bear','cat','dog','duck','pig','monkey','elephant','lion','fox','tiger','cow','mouse','horse','frog']:
        prompts['train_'+w]=f'Help the {w} get on the train.'
    for w in ['hat','scarf','boots','gloves','coat','socks','glasses']:
        prompts['dress_'+w]=f'Put on your {w}.'
    for w in ['red','orange','yellow','green','blue','purple','pink','white','black','brown']:
        prompts['balloons_'+w]=f'Pop the {w} balloon!'
    for w in ['one','two','three','four','five','six','seven','eight','nine','ten']:
        prompts[w]=w.capitalize()+'!'
        prompts['count_'+w]='Find '+w+' chick'+('!' if w=='one' else 's!')
    for w in ['circle','square','triangle','star','heart','rectangle','oval','diamond']:
        prompts['shapes_'+w]=f'Find the {w}.'
        prompts[w]=w.capitalize()+'.'
    for w in ['in','on','under','jump','dance','wave','fly','sleep','spin']:
        prompts['word_'+w]=w.capitalize()+'.'
    return prompts

def library():
    prompts = studio_lines()
    for name,text in prompts.items():
        write(extra / (name+'.wav'),voice(text))
    print(len(prompts),'interactive lines')
    for name in ('pop','thump','slide','tap','steam'):
        samples=[0]*rate
        fx(samples,0,name)
        end=next(i for i in range(rate-1,0,-1) if samples[i]!=0)
        write(extra / (name+'.wav'),samples[:end+1])

if __name__=='__main__':
    for episode in json.loads((app/'assets/movies/episodes.json').read_text()):
        episode_audio(episode)
    library()
