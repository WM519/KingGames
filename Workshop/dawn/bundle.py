from catalog import *
import base64,io,sys,os
def enc(f):
    return base64.b64encode(f.read_bytes()).decode('ascii')
def emb(rec,key='sheet'):
    return 'data:image/png;base64,'+enc(ART/rec[key])
def lib():
    assets=inventory()
    data={}
    for a in assets:
        u=a.copy()
        u['data']=emb(a);u['source64']=enc(ART/a['ase'])
        u['info64']=enc(ART/a['json'])
        data[u['id']]=u
    for a in olditems():
        id=a['id']
        oldkey=id.split('_')[0]
        if oldkey not in ('01','02','03','04','05','06','07','08','09','10','11','12','B01','B03','B04','B05','B06','B07','B08','B09','B10','B11','B12'):continue
        info=a['technical'];f=a['files']
        img=OLD/f['sheet']
        W,H=map(int,info['dimensions'].split('x'))
        dic={'id':oldkey,'name':a['role'],'w':W,'h':H,'cols':info['sheet_columns'],'n':info['frames'],'pivot':list(info['anchor'].values()),'ms':info['duration_ms'],'data':'data:image/png;base64,'+enc(img),'tags':[],'group':'base'}
        for t in info['tags_0_based']:
            dic['tags'].append(dict(key=t['key'],cn=t['title'],start=t['a'],count=t['b']-t['a']+1,duration=sum(dic['ms'][t['a']:t['b']+1])))
        data[oldkey]=dic
    (ART/'Play/library.js').write_text('window.TIDE_ASSETS='+json.dumps(data,ensure_ascii=False,separators=(',',':'))+';\n',encoding='utf-8')
    print('Art library',len(assets),'new artworks plus',len(data)-len(assets),'supporting assets')
def build():
    import re
    play=ART/'Play'
    html=(ART/'index.html').read_text(encoding='utf8')
    css=(play/'dawn.css').read_text(encoding='utf8')
    html=html.replace('<link rel="stylesheet" href="Play/dawn.css">','<style>'+css+'</style>')
    for js in re.findall('<script src="Play/([^"]+)"></script>',html):
        value=(play/js).read_text(encoding='utf8')
        value=value.replace('</script','<\\/script')
        html=html.replace('<script src="Play/'+js+'"></script>','<script>\n'+value+'\n</script>')
    assert 'src="Play/' not in html and 'href="Play/' not in html
    license=(play/'Phaser-License.md').read_text(encoding='utf8')
    html=html.replace('</head>','<!-- Phaser 3.90.0\n'+license+'\n-->\n</head>')
    dest=ROOT/'FirstNight_Offline.html'
    dest.write_text(html,encoding='utf8')
    print('Single file',dest.stat().st_size)
if __name__=='__main__':
    if 'only' not in sys.argv:lib()
    if (ART/'index.html').exists():build()
