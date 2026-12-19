"""Tidewatch, an original chamber score and acoustic Foley sketches.
Run with Python + numpy/scipy. For Vorbis, use soundfile or point SNDFILE_DLL
at a locally installed libsndfile binary. No samples are used.
"""
from pathlib import Path
import ctypes as C
import csv, math, os, sys, wave
import numpy as np
from scipy import signal

ROOT = Path(__file__).resolve().parent
AUDIO = ROOT.parent / 'Game/audio'
SR = 48000
TAU = np.pi * 2
rng = np.random.default_rng(271808)
log = []

def seconds(n):
    return np.arange(round(n*SR),dtype=np.float64)/SR

def filt(x, cutoff, mode='low'):
    return signal.sosfilt(signal.butter(2,cutoff,mode,fs=SR,output='sos'),x,axis=0)

def unit(x):
    return x/max(abs(x).max(),1e-9)

def noise(t,lo,hi):
    x = rng.standard_normal(len(t))
    return unit(filt(x,(lo,hi),'band'))

def ease(x):
    x = np.clip(x,0.,1.)
    return x*x*(3-2*x)

def env(t,attack,tail):
    return ease(t/attack)*ease((t[-1]-t)/tail)

def note(m):
    return 440*2**((m-69)/12)

def write_ogg(dest,x):
    try:
        import soundfile as sf
        # Bound the size of each Vorbis encode call on Windows.
        with sf.SoundFile(dest, 'w', samplerate=SR,channels=x.shape[1],format='OGG',subtype='VORBIS') as stream:
            for start in range(0,len(x),2048):
                stream.write(x[start:start+2048])
        return
    except ImportError:
        pass
    dll=Path(os.environ.get('SNDFILE_DLL','D:/blender/local/blender.shared/sndfile.dll'))
    class Info(C.Structure):
        _fields_=[('frames',C.c_longlong)]+[(key,C.c_int) for key in 'samplerate channels format sections seekable'.split()]
    with os.add_dll_directory(str(dll.parent)):
        sf=C.CDLL(str(dll))
        sf.sf_wchar_open.restype=C.c_void_p
        info = Info(0,SR,x.shape[1],0x200060)
        handle = C.c_void_p(sf.sf_wchar_open(C.c_wchar_p(str(dest)),0x20,C.byref(info)))
        if not handle.value: raise RuntimeError(str(dest))
        try:
            level=C.c_double(.42)
            sf.sf_command(handle,0x1300,C.byref(level),8)
            data=np.ascontiguousarray(x,dtype='<f4')
            for i in range(0,len(data),2048):
                part=data[i:i+2048]
                assert sf.sf_writef_float(handle, C.c_void_p(part.ctypes.data), C.c_longlong(len(part)))==len(part)
        finally:
            assert sf.sf_close(handle)==0

def save_pcm(dest,x,bits):
    with wave.open(str(dest),'wb') as f:
        f.setframerate(SR)
        f.setnchannels(x.shape[1] if x.ndim==2 else 1)
        f.setsampwidth(bits//8)
        q=np.clip(x,-1,1)*((1<<(bits-1))-1)
        if bits==24:
            f.writeframes(q.round().astype('<i4').view(np.uint8).reshape(-1,4)[:,:3].tobytes())
        else:
            f.writeframes(q.round().astype('<i2').tobytes())

def output(name,x,peak,stream=False):
    assert np.isfinite(x).all() and np.std(x)>1.e-7,name
    x=unit(x)*peak
    path=AUDIO/('music' if stream else 'sfx')/(name+('.ogg' if stream else '.wav'))
    path.parent.mkdir(parents=True,exist_ok=True)
    if stream:write_ogg(path,x)
    else:save_pcm(path,x,16)
    if '--masters' in sys.argv:
        (ROOT/'masters').mkdir(exist_ok=True)
        save_pcm(ROOT/'masters'/(name+'.wav'),x,24)
    log.append((str(path.relative_to(AUDIO)),round(len(x)/SR,3),round(20*np.log10(np.max(np.abs(x))),2),round(20*np.log10(np.std(x)),2)))

def room(x,wet=.28,decay=1.55,circular=False):
    # Short asymmetric early echoes feed a diffuse hall. Wrap the tails of loops.
    t=seconds(decay)
    raw=noise(t,145,4600)*np.exp(-5.6*t/decay)*ease((t-.031)/.038)
    imp=raw/np.linalg.norm(raw)
    for at,gain in ((.025,.28),(.061,.30),(.087,.23),(.151,.20)):
        imp[round((at+rng.uniform(-.004,.004))*SR)]+=gain
    y=signal.oaconvolve(x,imp)*wet
    if circular:
        y[:len(y)-len(x)]+=y[len(x):]
        y=y[:len(x)]
    y[:len(x)]+=x
    return y

def hit(t,f,g=.13):
    return np.sin(TAU*f*t)*np.exp(-t/g)

def dyn(t,start,end):
    return np.sin(TAU*(start*t+(end-start)/(2*t[-1])*t*t))

def soft_pluck(t,f):
    # Detuned pairs of gut strings, non-harmonic partials, fading finger noise.
    x=0
    for h,level in enumerate((1.,.48,.21,.27,.09,.08),1):
        x+=level*hit(t,f*h*(1+.00015*h*h),.67/(h**.57))
    return (x+.47*hit(t,f*1.002,.68)+.09*noise(t,1400,5500)*np.exp(-60*t))*env(t,.004,.27)

def bowed(t,f):
    x=0
    for r in (-.0019,.0014):
        arg=TAU*f*(1+r)*t+.036*np.sin(TAU*rng.uniform(4.1,5.5)*t)
        x+=np.sin(arg)+.36*np.sin(2*arg)+.17*np.sin(3*arg)+.055*np.sin(5*arg)
    return x*.54*env(t,min(.44,t[-1]*.24),min(.65,t[-1]*.3))

def flute(t,f):
    breath=noise(t,480,2600)
    v=ease(t/.34)
    arg=TAU*f*t+.26*np.exp(-t/.04)+v*.21*np.sin(TAU*5.1*t)
    tone=np.sin(arg)+.14*np.sin(2*arg)+.087*np.sin(3*arg)
    flutter=1.+.045*np.sin(TAU*2.8*t)+.028*np.sin(TAU*6.2*t)
    return ((tone*flutter)+breath*(.098+.21*np.exp(-22*t)))*env(t,.086,.16)

def drum(t,f=78.):
    strike=noise(t,340,1800)*.55*np.exp(-32*t)
    body=np.sin(TAU*(t*f+2.55*(1-np.exp(-42*t))))*np.exp(-10*t)
    return (strike+body+.19*hit(t,f*1.69,.12))*env(t,.001,.10)

def bronze(t,f):
    return sum(amp*hit(t,f*r,life) for r,amp,life in ((.5,.20,1.3),(1,1.,1.05),(2.01,.52,.7),(2.71,.18,.36),(4.1,.104,.26),(5.44,.04,.21)))*env(t,.003,.28)

def add(stream,sound,when,gain,pan,loop=True):
    a=round(when*SR)
    if loop:a%=len(stream)
    frame=sound[:,None]*gain*np.sqrt(np.array([1.-pan,1.+pan])*.5)
    count=min(len(frame),len(stream)-a)
    if count>0:stream[a:a+count]+=frame[:count]
    if loop and count<len(frame):stream[:len(frame)-count]+=frame[count:]

# Root, open fifth, 3rd, 5th, upper colour. Harp alternates registers.
chords={
    'd':(38,45,53,57,64),'f':(41,48,57,60,67),'c':(36,43,52,55,62),
    'g':(43,50,58,62,69),'b':(34,41,50,53,60),'a':(33,40,48,52,55),
    'e':(40,47,55,59,62),'G':(31,38,47,50,57),'A':(33,40,49,52,55),
}
# Each trio carries a call, an answer and a short anacrusis in the last slot.
scores={
'menu': (60,2,'dbfcdgAAdbfcgbAd',[
 (69,72,74),(77,76,74),(69,67,65),(64,0,60),
 (62,65,69),(70,69,67),(64,61,64),(69,0,0),
 (74,72,69),(65,67,70),(69,72,77),(76,0,72),
 (70,69,67),(65,64,62),(61,64,69),(62,0,0)]),
'day': (88,3,'fcdGfcGdfcdGgbcd',[
 (72,69,65),(67,64,0),(65,69,72),(71,69,67),
 (69,0,72),(76,74,72),(71,67,64),(65,0,0),
 (77,76,72),(79,76,74),(72,69,65),(67,0,71),
 (70,69,67),(65,0,62),(64,67,72),(69,0,0)]),
'dusk': (69,2,'dgbAdgba',[
 (74,0,0),(70,0,0),(69,0,0),(64,61,0),
 (62,0,65),(67,0,0),(65,64,0),(64,0,0)]),
'night': (110,4,'ddbgddcAddbgfcbA',[
 (62,0,69),(74,72,69),(65,0,60),(62,58,0),
 (62,65,69),(74,0,72),(67,64,67),(61,0,0),
 (62,0,74),(77,76,74),(70,0,69),(67,62,58),
 (65,69,72),(67,64,67),(65,62,60),(61,0,0)])}

def score(name):
    bpm,beats,prog,melody=scores[name]
    assert len(prog)==len(melody)
    step=60/bpm
    bar=step*beats
    x=np.zeros((round(bar*len(prog)*SR),2))
    for i,key in enumerate(prog):
        at=i*bar
        ch=chords[key]
        night=name=='night'
        # Warm glass reed string chorale. Leave high notes open on cadences.
        for a,pitch in enumerate(ch[:4]):
            length=bar+.74
            gain=(.160,.053,.057,.044)[a]
            add(x,bowed(seconds(length),note(pitch)),at-.22,gain,(-.06,.17,-.36,.34)[a])
        pattern=([0,1,2,1,3,4,3,1] if night else [1,2,3,4,3,2])
        if i%2==1:pattern=pattern[1:]+pattern[:1]
        for j,k in enumerate(pattern):
            if name=='dusk' and j%3:continue
            if name=='menu' and i%4==3 and j>2:continue
            if name=='day' and i%4==2 and j%3==2:continue
            m=ch[k]+(0 if night or k==4 else 12)
            when=at+bar*j/len(pattern)+rng.uniform(-.012,.012)
            add(x,soft_pluck(seconds(1.83),note(m)),when,(.071 if j%3 else .109)*rng.uniform(.92,1.08),-.32+.23*(j%2))
        for j,pitch in enumerate(melody[i]):
            if not pitch: continue
            off=(0,.53,.78)[j]
            hold=(.92 if j==0 and not melody[i][1] else (.48,.235,.23)[j])*bar
            if night:
                tone=bowed(seconds(hold+.26),note(pitch))
            elif name=='dusk' or (i in (6,7,12,13) and name=='menu'):
                tone=bronze(seconds(2.85),note(pitch))
            else:
                tone=flute(seconds(hold+.096),note(pitch))
            add(x,tone,at+bar*off,.145 if j==0 else .111,.17)
        if not night and name!='dusk' and i%4 in (0,3):
            add(x,bronze(seconds(3.1),note(ch[3]+12)),at+bar*.035,.059,.46)
        if night:
            for j,gain in [(0,.48),(1.5,.24),(2.0,.34),(3.5,.18)]:
                if i%4==3 and j>=2:continue
                add(x,drum(seconds(.68),71 if j==0 else 104),at+j*step,gain,-.08)
            for j in (1,3):
                t=seconds(.28)
                add(x,noise(t,1200,6700)*env(t,.003,.06)*np.exp(-15*t),at+step*j,.122,.24)
        elif name=='dusk':
            add(x,drum(seconds(1.),52),at,.31,0.)
        elif name=='day' and i%2==0:
            add(x,drum(seconds(.6),98),at,.11,0.)
    for j in range(2): x[:,j]=room(x[:,j],.39 if name!='night' else .27,2.05,True)
    # Circular filtering avoids discontinuities even when a bow overlaps bar 1.
    x=filt(np.vstack((x[-3000:],x)),36,'high')[3000:]
    x=np.tanh(x*1.51)
    output(name,x,.61,True)

def sea():
    t=seconds(23.)
    x=np.zeros((len(t),2))
    for j,ph in enumerate((0.,.41)):
        swell=.54+.31*np.sin(TAU*4*t/23+ph)+.14*np.sin(TAU*7*t/23+ph)
        base=noise(t,78,530)*swell+noise(t,620,3250)*.27*swell**1.8
        x[:,j]=base
    for i in range(6):
        d=rng.uniform(2.5,4.4)
        u=seconds(d)
        foam=(noise(u,200,1600)+.32*noise(u,2300,5700))*env(u,.65,d*.72)**1.65
        add(x,foam,i*23/6,.57,rng.uniform(-.78,.78))
    # Random beds fade across a short splice so a wave never clicks on wrap.
    window=round(.63*SR)
    rise=ease(np.linspace(0,1,window))[:,None]
    x[:window]=x[:window]*np.sqrt(rise)+x[-window:]*np.sqrt(1.-rise)
    output('surf',x[:-window],.54,True)


def effects():
    for key in ("hoof","gallop","hammer","impact","break","hook","shoot","hit","death","coin","pay","wave","frost","ouch","crown","recover","warning","build","hire","bell","ui","deny","victory","defeat"):
        for i in range(3 if key in ("hoof","gallop","hammer","impact","break","hook","shoot","hit","death","coin","pay") else 1):
            speed=rng.uniform(.94,1.08)
            if key in ("hoof","gallop","hammer","impact","break","hit","death"):
                d={'gallop':.165,'hoof':.21,'hammer':.29,'impact':.35,'break':.72,'hit':.32,'death':.51}[key]
                t=seconds(d)
                base={'gallop':130,'hoof':157,'hammer':231,'impact':105,'break':70,'hit':295,'death':116}[key]*speed
                x=hit(t,base,d*.18)+.35*hit(t,base*2.8,d*.09)+1.76*noise(t,90,1500)*np.exp(-12*t/d)
                if key in ('hoof','gallop'):
                    x+=np.roll(.54*x,round(.049*SR))
                if key in ('hit','hammer'):
                    x+=.47*hit(t,base*5.22,d*.29)+.22*hit(t,base*7.9,d*.34)
                if key in ('break','death'):
                    x+=1.85*noise(t,110,1200)*np.exp(-4*t)
                    for k in range(11):
                        offset=rng.uniform(0,.34)
                        q=t[t>=offset]-offset
                        x[-len(q):]+=hit(q,rng.uniform(200,1460),.03)*.4
                x*=env(t,.0009,.034)
            elif key in ('hook','shoot','wave','frost','ouch'):
                d={'hook':.31,'shoot':.32,'wave':1.08,'frost':1.3,'ouch':.38}[key]
                t=seconds(d)
                x=noise(t,310,3450)*np.sin(np.pi*(t/d)**.64)**2
                if key=='shoot':
                    x=x*.45+hit(t,396*speed,.055)+.35*hit(t,793*speed,.035)+noise(t,3000,8500)*np.exp(-30*t)
                elif key in ('wave','frost'):
                    x+=dyn(t,189,47)*.38*np.exp(-4*t)
                    for f in ([330,494,660] if key=='wave' else [659,988,1175,1975]):
                        x+=hit(t,f,.55)*.23
                elif key=='ouch': x+=dyn(t,217,74)*.57*np.exp(-6*t)
                else:x+=dyn(t,530*speed,132*speed)*.2*np.sin(t*np.pi/d)
                x*=env(t,.003,.056)
            else:
                notes={'bell':[55,67],'warning':[51,46],'coin':[88,95],'pay':[88,81],'ui':[81,88],
                  'deny':[55,50],'crown':[81,78,71,66],'recover':[69,76,81],
                  'build':[62,69,74],'hire':[67,74],'victory':[62,66,69,74,78,81],'defeat':[57,53,50,45]}[key]
                step={'bell':.04,'warning':.22,'victory':.22,'defeat':.39,'crown':.125,'ui':.035}.get(key,.068)
                d={'bell':3.3,'victory':3.5,'defeat':3.5,'ui':.16,'warning':1.1,'crown':1.25}.get(key,.57)
                t=seconds(d)
                x=np.zeros_like(t)
                for j,midi in enumerate(notes):
                    q=t[t>=j*step]-j*step
                    f=note(midi)*(1 if key not in ('coin','pay') else speed)
                    y=hit(q,f,d*.26)+.47*hit(q,2.008*f,.13*d)+.21*hit(q,3.67*f,.11*d)
                    if key in ('bell','coin','crown','pay'):y+=.34*hit(q,f*1.496,.34*d)+.2*hit(q,f*4.75,.18*d)
                    x[-len(q):]+=y*env(q,.002,.026)
                if d>=1:x=room(x,.19,.54)
            output(key+'_'+str(i+1),x,.52)
def purse_foley():
    # Quiet cloth flick on release, metal on stone, then a felt-lined landing.
    global rng
    rng=np.random.default_rng(11037)
    t=seconds(.18)
    air=noise(t,510,4900)*np.sin(np.pi*(t/.18)**.67)**2
    output('toss_1',(air+.25*hit(t,810,.021)+.17*hit(t,1610,.017))*env(t,.002,.024),.32)
    t=seconds(.29)
    x=noise(t,250,3500)*np.exp(-87*t)+.5*hit(t,270,.023)
    for start,volume,detune in [(0,1,1),(.181,.33,1.02)]:
        q=t[t>=start]-start
        partials=hit(q,1180*detune,.053)+.46*hit(q,2520*detune,.032)+.25*hit(q,3910*detune,.026)
        x[-len(q):]+=partials*volume*env(q,.001,.018)
    output('clink_1',x*env(t,.0008,.02),.33)
    t=seconds(.235)
    x=noise(t,170,1830)*np.exp(-19*t)+.43*hit(t,229,.036)
    for start,f,gain in [(0,1354,.74),(.019,1702,.42),(.048,1814,.24)]:
        q=t[t>=start]-start
        x[-len(q):]+=gain*(hit(q,f,.036)+.42*hit(q,2.21*f,.022))*env(q,.0006,.017)
    output('pouch_1',x*env(t,.001,.04),.34)

def coast_foley():
    """Short, distinct signals for the six new interactions."""
    global rng
    rng=np.random.default_rng(122063)
    for key,pitches,duration,spacing,level in (
            ('gather',[74,81,86],.65,.075,.39),
            ('lantern',[50,62,69,74],2.37,.138,.51),
            ('return_tide',[81,76,74,62],1.06,.092,.43),
            ('full',[59,59],.325,.115,.34),
            ('refund',[79,83,86],.42,.051,.34)):
        t=seconds(duration)
        x=np.zeros_like(t)
        for j,pitch in enumerate(pitches):
            q=t[t>=j*spacing]-j*spacing
            f=note(pitch)
            if key=='lantern':
                y=bronze(q,f)*(.98-.11*j)
            elif key=='full':
                y=(hit(q,f,.042)+.4*hit(q,1.92*f,.032)+.7*noise(q,120,800)*np.exp(-43*q))*env(q,.002,.03)
            else:
                y=soft_pluck(q,f)*np.exp(-1.6*q/duration)
            x[-len(q):]+=y
        if key=='return_tide':
            x+=noise(t,190,3500)*np.sin(np.pi*(t/duration)**.68)**2*2.25
        if key=='gather':
            x+=noise(t,352,4800)*np.exp(-15*t)*1.65
        if key=='lantern':
            x=room(x,.18,.64)
        output(key+'_1',x,level)
    # Two short grass tears and a quiet breath, deliberately free of metallic overtones.
    t=seconds(.77)
    x=noise(t,98,760)*.3*env(t,.31,.46)
    for when in (0.,.175,.405):
        q=t[t>=when]-when
        x[-len(q):]+=(noise(q,650,5500)+.21*hit(q,180,.06))*env(q,.025,.07)*np.exp(-16*q)
    output('graze_1',x,.36)

def shore_ambience():
    """Two independent stereo beds. Cross-fade these beneath the existing surf."""
    global rng
    rng=np.random.default_rng(122540)
    for grove in (True,False):
        t=seconds(18.6)
        x=np.zeros((len(t),2))
        for k in range(2):
            wind=.68+.17*np.sin(t*1.71+.55*k)+.15*np.sin(t*.91+.28*k)
            x[:,k]=wind*(.51*noise(t,180,820)+.16*noise(t,1700,4800))
        rise=ease(np.linspace(0.,1.,round(.6*SR)))[:,None]
        x[:len(rise)]=x[:len(rise)]*np.sqrt(rise)+x[-len(rise):]*np.sqrt(1.-rise)
        x=x[:-len(rise)]
        if grove:
            # Thrush calls alternating between the two tree lines.
            for mark,pan,freq in ((.7,-.7,2020),(4.,.65,1650),(10.6,-.35,1810),(15.3,.42,2060)):
                for offset in (0.,.21,.49):
                    u=seconds(rng.uniform(.12,.24))
                    freq*=rng.uniform(.92,1.18)
                    chirp=dyn(u,freq*.82,freq*1.21)*env(u,.034,.11)
                    add(x,chirp,mark+offset,.26,pan)
        else:
            # A loose mast line and a far-off buoy sounding over the swell.
            for mark in (.3,2.7,5.8,12.2,15.7):
                u=seconds(.41)
                creak=dyn(u,320,149)*noise(u,290,1500)*env(u,.06,.28)
                add(x,creak,mark,.47,rng.uniform(-.8,.8))
            for mark in (4.2,12.8):
                u=seconds(2.7)
                add(x,bronze(u,note(67)),mark,.22,-.45)
                add(x,bronze(u,note(62)),mark+.48,.15,-.45)
        output('grove' if grove else 'harbour',x,.41,True)

def update_catalog(name,rows):
    path=ROOT/(name+'.csv')
    previous=[]
    if path.exists():
        with path.open('r',newline='') as f:
            previous=list(csv.reader(f))[1:]
    updated={v[0].replace(chr(92),'/') for v in rows}
    with path.open('w',newline='') as f:
        cw=csv.writer(f)
        cw.writerow(['file','seconds','peak_dbfs','rms_dbfs'])
        cw.writerows(row for row in previous if row[0].replace(chr(92),'/') not in updated)
        cw.writerows(rows)

if __name__=='__main__':
    partial='--purse-only' in sys.argv or '--coast-only' in sys.argv
    if not partial and '--sfx-only' not in sys.argv:
        for name in ('menu','day','dusk','night'):
            score(name)
        sea()
    if not partial:
        effects()
    if '--coast-only' not in sys.argv:
        purse_foley()
    if '--purse-only' not in sys.argv:
        coast_foley()
        if '--sfx-only' not in sys.argv:
            shore_ambience()
    for group in ('sfx','music'):
        rows=[v for v in log if Path(v[0]).parts[0]==group]
        if rows:
            update_catalog(group,rows)
    print(len(log),'audio assets')
