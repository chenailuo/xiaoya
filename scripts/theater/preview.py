"""Build the offline family screening page from the same cue sheet as Flutter."""
import html
import json
from pathlib import Path

root = Path(__file__).resolve().parents[2]
movies = root / "xiaoya_l0/assets/movies"
films = json.loads((movies / "episodes.json").read_text())
tasks = {
    "tidy": "把小球、小车和机器人放进箱子。",
    "train": "听名字，把小兔、熊猫和小熊送上车。",
    "count": "点开蛋壳，数数孵出了几只小鸡。",
    "warm": "帮小熊戴帽子、围围巾、穿靴子。",
    "sea": "在游动的泡泡里找到鱼、螃蟹和海龟。",
    "picnic": "听小熊点餐，把它想吃的水果送到嘴边。",
    "balloons": "听到颜色后，点破对应的气球。",
    "move": "和小鸡一起跳、挥手，再跳支舞。",
    "shapes": "用正方形、三角形和圆形搭一座小屋。",
    "where": "把球放到桌上、桌下或盒子里。",
    "weather": "换一换天气，看看天空有什么变化。",
    "garden": "播种、浇水，看花儿长出来。",
    "feel": "找找开心、难过和困倦的表情。",
    "lunch": "把面包、奶酪和番茄叠在一起。",
    "pets": "从花丛里找出小狗、小猫和兔子。",
    "night": "读绘本、关灯，跟月亮说晚安。",
}

chants = json.loads((movies.parent / 'audio/songs/songs.json').read_text())
song_cards = []
for song, name in zip(chants, ['I Can Jump!', 'Count the Chicks', 'Good Night']):
    song_cards.append(f'''<div class="chant"><h2>{name}</h2>
    <audio controls preload="none" src="../xiaoya_l0/assets/audio/songs/{song['id']}.wav"></audio>
    <output>♫</output></div>''')
captions = {item['id']: item['lines'] for item in films}
cards = []
for number, film in enumerate(films, 1):
    key = film["id"]
    for ext in ("mp4", "jpg"):
        assert (movies / f"{key}.{ext}").stat().st_size > 2048
    path = "../xiaoya_l0/assets/movies/" + key
    title = html.escape(film["title"])
    samples = "".join(f'<li>{html.escape(film["lines"][index][1])}</li>' for index in film["practice"])
    cards.append(f'''<article id="{key}">
  <video aria-label="{title}" controls playsinline preload="none" src="{path}.mp4" poster="{path}.jpg"></video>
  <div class="notes">
    <small>{number:02d}　/　{film["length"]} 秒</small>
    <h2>{title}</h2>
    <p>{tasks[key]}</p>
    <details><summary>陪孩子说三句</summary><ol lang="en">{samples}</ol></details>
  </div>
</article>''')

page = """<!doctype html>
<html lang="zh-CN"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>小芽放映厅 · 家庭预览</title>
<style>
* {box-sizing:border-box}
body {background:#fff9eb;color:#1a3e50;margin:0;font:16px/1.6 system-ui,sans-serif}
header,main,footer{max-width:1190px;margin:auto;padding:36px clamp(18px,4vw,56px)}
header{display:flex;align-items:center;gap:22px}
header img{border-radius:26%;width:clamp(64px,10vw,112px)}
h1,h2,p{margin:0}
h1{font-size:clamp(25px,4vw,44px);font-weight:900;letter-spacing:.03em}
p{color:#476575}
main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,410px),1fr));gap:26px;padding-top:0;align-items:start}
article{background:white;border:1px solid #efe8d4;overflow:hidden;border-radius:24px;box-shadow:0 5px 14px #a56d2a0c}
video{display:block;aspect-ratio:16/9;width:100%;background:#203d58}
.notes{padding:18px 24px 12px}
small{color:#158477;font-variant-numeric:tabular-nums;font-weight:750;float:right;margin-top:6px}
h2{font-size:21px;margin-bottom:5px}
details{border-top:1px solid #e0efed;margin-top:15px}
summary{cursor:pointer;color:#067d75;font-weight:700;padding:10px 0}
li{margin:5px 0}
ol{margin:0 0 10px;padding-left:24px}
footer{color:#476575;padding-top:0}
aside{max-width:1190px;margin:auto;padding:0 clamp(18px,4vw,56px) 30px}
aside details{padding:5px 20px;background:#e0f5ed;border-radius:18px;border:0}
aside video{aspect-ratio:3/4;max-height:68vh;max-width:430px;margin:12px auto;border-radius:16px;object-fit:contain}
@media(max-width:600px){header{align-items:flex-start;gap:14px}header p{font-size:14px} .notes{padding:16px}}
.chants{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(265px,100%),1fr));gap:12px}
.chant{background:#fff;padding:15px;border-radius:20px}
audio{width:100%}output{display:block;color:#14665d;font-size:19px;font-weight:700}
</style>
<header>
<img alt="" src="../xiaoya_l0/ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png">
<div><h1>小芽放映厅</h1><p>家庭预览 · 选择一集听听看。下方是孩子在 App 里看完后可以玩的游戏。</p></div>
</header>
<aside><div class="chants">""" + "".join(song_cards) + """</div></aside>
<aside><details><summary>看看片尾怎么玩　·　种花游戏实录</summary>
<p>模拟器无声录屏，约 21 秒。在 App 里，孩子能听到每一步的英语提示。</p>
<video controls playsinline preload="none" aria-label="种花游戏操作" src="shots/v21-grow.mp4" poster="shots/v21-grow-end.jpg"></video>
</details></aside>
<main>
""" + "\n".join(cards) + """
</main>
<footer>本页直接播放项目里的本地短片。要体验拖动和跟读，请打开小芽，点底部粉色播放图标。当前为开发版合成语音。</footer>
<script>
const captions = """ + json.dumps(captions,ensure_ascii=False).replace("</","<\\/") + """
const songs = """ + json.dumps(chants,ensure_ascii=False).replace("</","<\\/") + """
document.querySelectorAll('audio').forEach((audio,i) => {
  const lines = songs[i].lines
  audio.ontimeupdate = () => {
    const row = lines.filter(line => line[0] <= audio.currentTime*1000).pop()
    audio.nextElementSibling.textContent = row ? row[2] + ' ' + row[1] : '♫'
  }
})
if(window.VTTCue) for(const card of document.querySelectorAll('article')){
  const track = card.querySelector('video').addTextTrack('captions','English','en')
  track.mode = 'showing'
  captions[card.id].forEach(([at,text],i,lines) => {
    track.addCue(new VTTCue(at,Math.min(at+2.8,lines[i+1]?.[0] ?? Infinity),text))
  })
}
document.addEventListener('play', e => {
  for(const video of document.querySelectorAll('video,audio')) if(video !== e.target) video.pause()
}, true)
</script>
</html>
"""
(root / "design/theater.html").write_text(page)
