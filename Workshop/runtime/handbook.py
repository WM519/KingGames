"""Make a local, navigable development manual from Docs/*.md."""
from pathlib import Path
import html,re,mistune
from urllib.parse import unquote
base=Path(__file__).resolve().parents[2]/'Docs'
chapters=sorted(base.glob('[0-9][0-9]_*.md'))
assert len(chapters)==15
nav=[]
contents=[]
parse=mistune.create_markdown(plugins=['table'])
pictures={'00':'cape','02':'recruit','04':'day','05':'chart','06':'spell','07':'options','08':'port','09':'pause','13':'lights'}
for i,path in enumerate(chapters):
    number,name=path.stem.split('_',1)
    assert int(number)==i
    nav.append(f'<a href="#part{number}"><span>{number}</span> {html.escape(name)}</a>')
    text=parse(path.read_text(encoding='utf8'))
    text=re.sub('href="([0-9]{2})_[^"]+?\\.md"',r'href="#part\1"',text)
    text=text.replace('<table>', '<div class="scroll"><table>').replace('</table>', '</table></div>')
    if number in pictures:
        pic=f'<img loading="lazy" alt="{name} · 试玩画面" src="Preview/{pictures[number]}.png">'
        text=text.replace('</h1>','</h1>'+pic,1)
    contents.append(f'<section id="part{number}">'+text+'<a class="top" href="#top">目录 ↑</a></section>')
header="""<!doctype html><html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>暮潮王国 · 制作手册</title>
<style>
:root{color-scheme:dark;--gold:#ffdb93;--edge:#354157;--sea:#95e1d6}
*{box-sizing:border-box}body{margin:0 auto;background:#0a1525;color:#e2e4e7;font:16px/1.85 "Microsoft YaHei",sans-serif;max-width:1416px;display:grid;grid-template-columns:285px 1fr}
nav{position:sticky;top:0;max-height:100vh;overflow:auto;background:#101f31;padding:32px 18px}
nav div{color:var(--gold);font-family:STZhongsong,serif;font-size:24px;text-align:center}
small{display:block;color:#93b2c6;text-align:center;margin-bottom:18px}
nav a{color:#dbe4ed;display:block;font-size:14px;padding:5px 9px;border-left:2px solid transparent}
nav a:hover,nav a.active{border-color:var(--gold);color:var(--gold);background:#1a3546}
nav span{padding-right:8px;color:#80a4b8;font:13px Consolas,monospace}
a{color:var(--sea);text-decoration:none}main{min-width:0;padding:0 5vw 70px}main a:hover{text-decoration:underline}
section{padding:25px 0 40px;border-bottom:1px solid var(--edge)}h1,h2{font-family:STZhongsong,serif;font-weight:500;line-height:1.5}
h1,th,strong{color:var(--gold)}h1{font-size:clamp(23px,3vw,32px)}h2{margin-top:36px;font-size:22px}img{width:100%;border:1px solid var(--edge);display:block;margin:18px 0 24px}
.scroll,pre{overflow:auto}table{width:100%;border-collapse:collapse;font-size:15px}th,td{text-align:left;padding:10px 13px;vertical-align:top;border-bottom:1px solid var(--edge)}
th{background:#1a3245;white-space:nowrap}tr:nth-child(even){background:#0f1d30}td:first-child{min-width:5em}code{font-family:Consolas,monospace;overflow-wrap:anywhere;color:#b0dbfd}pre{background:#07101b;padding:18px;border-left:3px solid var(--edge)}
.top{font-size:14px}li{margin:6px 0}@media(max-width:930px){body{display:block}nav{position:relative;max-height:none}nav a{display:inline-block}main{padding:0 18px}}@media print{body{display:block;color:#151e26;background:#fff}nav,.top{display:none}section{break-before:page}section:first-child{break-before:avoid}h1,h2,th,strong,a,code{color:#152834}pre,th,tr:nth-child(even){background:#f0f3f5}img{max-width:60%}tr{break-inside:avoid}}
</style></head><body id="top"><nav><div>暮潮王国</div><small>制作手册　V1.1　/　试玩 0.1.2</small>"""
footer="""</main><script>
const n=[...document.querySelectorAll('nav a')],s=[...document.querySelectorAll('main section')];
function locate(){let v=s.filter(e=>e.getBoundingClientRect().top<150).length-1;n.forEach((a,i)=>a.classList.toggle('active',i===Math.max(0,v)))}document.addEventListener('scroll',locate,{passive:true});locate();
</script></body></html>"""
page=header+''.join(nav)+'</nav><main>'+''.join(contents)+footer
for link in re.findall('(?:href|src)="([^"]+)"',page):
    if link.startswith('#'): assert f'id="{link[1:]}"' in page
    else: assert (base/unquote(link)).exists(),link
(base/'index.html').write_text(page,encoding='utf8')
print('Handbook:',len(chapters),'chapters, all links OK')
