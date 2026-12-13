import librosa, numpy as np, sys
src={'4':'/home/claude/b4','5':'/home/claude/b5','6':'/home/claude/b6','7':'/home/claude/b7'}
sr=16000; hop=160
def feat(y):
    m=librosa.feature.mfcc(y=y,sr=sr,n_mfcc=20,hop_length=hop)[1:]
    m=(m-m.mean(1,keepdims=True))/(m.std(1,keepdims=True)+1e-6)
    return m
def speech(y):
    iv=librosa.effects.split(y,top_db=35)
    return np.concatenate([y[a:b] for a,b in iv])
for k in sys.argv[1:]:
    e,s=k.split('-')
    ref,_=librosa.load(f"{src[e]}/s{s}.mp3",sr=sr); D=len(ref)/sr
    q,_=librosa.load(f"k{k}.mp3",sr=sr)
    qs=speech(q); L=len(qs)/sr
    w=min(D,max(30,L*3)); r=ref[int((D-w)*sr):]
    C=librosa.sequence.dtw(X=feat(qs),Y=feat(r),subseq=True,metric='cosine',backtrack=True)
    Dm,wp=C
    st=wp[-1][1]*hop/sr+(D-w); en=wp[0][1]*hop/sr+(D-w)
    print(f"{k} start={st:.2f} end={en:.2f} filedur={D:.2f} speechQ={L:.1f} cost={Dm[-1,wp[0][1]]/len(wp):.3f}")
