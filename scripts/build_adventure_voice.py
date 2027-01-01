"""Offline English prompts for the interactive scenes. Local development only."""
from pathlib import Path
import tempfile
import subprocess
import wave

folder = Path(__file__).resolve().parents[1] / 'xiaoya_l0/assets/audio/adventures'
folder.mkdir(exist_ok=True, parents=True)
lines = {
    'welcome': "Let's play! Pick a game!",
    'hungry': "I'm hungry! Can you feed me?",
    'yummy': "Yummy! Thank you!",
    'pop': "Pop the bubbles!",
    'found': "You found it!",
    'echo': "Watch me! Then say it with me!",
    'turn': "Your turn!",
    'again': "Let's try again!",
    'done': "You did it!",
    'listen': "Let's listen!",
}
for food in ['apple','banana','carrot','cookie','pear','strawberry']:
    lines['feed_'+food] = f"Can I have {'an' if food=='apple' else 'a'} {food}, please?"
for animal in ['fish','crab','turtle','whale','dolphin','octopus','shark','seal']:
    lines['find_'+animal] = f"Where is the {animal}?"
for action in ['jump','wave','fly','dance','spin','sleep']:
    lines[action] = f"I can {action}!"
if __name__ == '__main__':
    with tempfile.TemporaryDirectory() as temp:
        for name, text in lines.items():
            path = Path(temp)/(name+'.wav')
            subprocess.run(['say','-v','Samantha','-r','131','-o',str(path),'--data-format=LEI16@22050',text],check=True)
            with wave.open(str(path)) as f:
                data = f.readframes(f.getnframes())
            if len(data)<5000:
                raise RuntimeError(name)
            with wave.open(str(folder/path.name),'wb') as f:
                f.setparams((1,2,24100,0,'NONE',''))
                f.writeframes(data)
    print(len(lines), 'prompts')
