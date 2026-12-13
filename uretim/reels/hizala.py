import json,re,subprocess,math,sys
D=json.load(open('/home/claude/b13/flat.json'))
def speech(f):
    o=subprocess.run(['ffmpeg','-nostats','-i',f,'-af','silencedetect=noise=-38dB:d=0.22','-f','null','-'],capture_output=True,text=True).stderr
    ss=[float(x) for x in re.findall(r'silence_start: ([0-9.]+)',o)]; se=[float(x) for x in re.findall(r'silence_end: ([0-9.]+)',o)]
    dur=float(subprocess.run(['ffprobe','-v','error','-show_entries','format=duration','-of','csv=p=0',f],capture_output=True,text=True).stdout)
    iv=[];st=0.0
    for a,b in zip(ss,se+[dur]):
        if a-st>0.05: iv.append((st,a))
        st=b
    if dur-st>0.1: iv.append((st,dur))
    return iv
def units(t):
    t=re.sub(r'\[[^\]]*\]','',t); t=re.sub(r'\s+',' ',t).strip()
    return [u.strip() for u in re.findall(r'[^,;:.…]+[,;:.…]*',t) if u.strip()]
def align(key):
    iv=speech(f'/home/claude/b13/mix/wav2/{key}.wav'); U=units(D[key])
    tot=sum(b-a for a,b in iv); ch=sum(len(u) for u in U); r=tot/ch
    n,m=len(U),len(iv); INF=1e9
    C=[[INF]*(m+1) for _ in range(n+1)]; B=[[None]*(m+1) for _ in range(n+1)]; C[0][0]=0
    for i in range(n+1):
        for j in range(m+1):
            if C[i][j]>=INF: continue
            for k in range(1,5):
                for l in range(1,5):
                    if i+k>n or j+l>m: continue
                    c=sum(len(u) for u in U[i:i+k])*r; d=iv[j+l-1][1]-iv[j][0]
                    cost=abs(math.log(d/c))+0.15*(k-1)+0.15*(l-1)
                    if C[i][j]+cost<C[i+k][j+l]: C[i+k][j+l]=C[i][j]+cost; B[i+k][j+l]=(i,j)
    out=[];i,j=n,m
    while (i,j)!=(0,0):
        pi,pj=B[i][j]; out.append((iv[pj][0],iv[j-1][1],' '.join(U[pi:i]))); i,j=pi,pj
    return out[::-1]
for k in sys.argv[1:]:
    print('==',k)
    for a,b,t in align(k): print(f'{a:7.2f} {b:7.2f}  {t}')
