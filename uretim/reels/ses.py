import subprocess,json,sys
sys.path.insert(0,'.')
from hizala import align
W='/home/claude/b13/mix/wav2'; M='/home/claude/b13/mix'
A='aformat=sample_rates=44100:channel_layouts=stereo'
def run(*a): subprocess.run(list(a),check=True)
def dur(f): return float(subprocess.run(['ffprobe','-v','error','-show_entries','format=duration','-of','csv=p=0',f],capture_output=True,text=True).stdout)
AL={k:align(k) for k in ['s1a','s1b','s2a','s4']}
def unit(stem,prefix): # birimi metin başlangıcına göre bul
    for a,b,t in AL[stem]:
        if t.startswith(prefix): return a,b,t
    raise Exception(prefix)
# parçalar: (stem, ilk birim, son birim)
SAH=[
 ('amb2.mp3',-4,[('s1a','Bin dokuz yüz otuzlarda','Köpek aç bırakılır'),('s1a','Yemeği yalnızca','çünkü açlık'),('s1b','Sonra sırtına','köpeğin geri dönmesi')]),
 ('amb3.mp3',-15,[('s2a','Haziran','Almanya'),('s2a','Okullardaki','Okullardaki'),('s2a','Cephede tanklar','Sırtındaki yükle')]),
 ('amb5.mp3',3,[('s4','Ama köpekler kimseye','sırtlarındaki yükle')]),
]
GAP=0.5; LEAD=1.3; TAIL=1.8; XF=1.3
units=[]; parts=[]
# soğuk açılış hazır karışımdan
run('ffmpeg','-y','-v','error','-i',f'{W}/p_cold.wav','-af',f'{A},atrim=0:35.4,afade=t=out:st=34.2:d=1.2','cold.wav')
pos=35.4
for si,(amb,g,pcs) in enumerate(SAH):
    files=[]; t=LEAD; k=0
    run('ffmpeg','-y','-v','error','-f','lavfi','-t',str(LEAD),'-i','anullsrc=r=44100:cl=stereo','lead.wav')
    files.append('lead.wav')
    for pi,(stem,p0,p1) in enumerate(pcs):
        a0=unit(stem,p0)[0]; a1=unit(stem,p1)[1]
        f=f'pc{si}{pi}.wav'
        run('ffmpeg','-y','-v','error','-i',f'{W}/{stem}.wav','-af',f'{A},atrim={a0-0.04}:{a1+0.08},asetpts=PTS-STARTPTS,afade=t=in:d=0.03,afade=t=out:st={a1-a0+0.07}:d=0.05',f)
        if pi:
            run('ffmpeg','-y','-v','error','-f','lavfi','-t',str(GAP),'-i','anullsrc=r=44100:cl=stereo',f'gap{si}{pi}.wav'); files.append(f'gap{si}{pi}.wav'); t+=GAP
        for a,b,tx in AL[stem]:
            if a>=a0-0.01 and b<=a1+0.01: units.append({'sc':si,'s':round(pos-(XF if True else 0)+t+(a-a0)+0.04,3),'e':round(pos-XF+t+(b-a0)+0.04,3),'t':tx})
        files.append(f); t+=dur(f)
    run('ffmpeg','-y','-v','error','-f','lavfi','-t',str(TAIL),'-i','anullsrc=r=44100:cl=stereo','tail.wav'); files.append('tail.wav')
    ins=sum([['-i',f] for f in files],[])
    run('ffmpeg','-y','-v','error',*ins,'-filter_complex',f'concat=n={len(files)}:v=0:a=1',f'v{si}.wav')
    L=dur(f'v{si}.wav')
    run('ffmpeg','-y','-v','error','-stream_loop','-1','-i',f'{M}/{amb}','-i',f'v{si}.wav','-filter_complex',
        f"[0:a]{A},atrim=0:{L},asetpts=PTS-STARTPTS,volume={g}dB,volume='if(lt(t,1.2),1.6,if(gt(t,{L}-1.8),1.0+(t-({L}-1.8))*0.3,1.0))':eval=frame[b];[b][1:a]amix=inputs=2:normalize=0:duration=longest",f'sc{si}.wav')
    parts.append(f'sc{si}.wav'); pos=pos-XF+L
# son müzik (fragmanın onaylı müziği)
run('ffmpeg','-y','-v','error','-i','/home/claude/b13/trailer/muz.wav','-af',f'{A},atrim=0:12.5,afade=t=out:st=8.0:d=4.5:curve=exp','muz.wav')
parts.append('muz.wav')
cur='cold.wav'
for i,p in enumerate(parts):
    o=f'c{i}.wav'; run('ffmpeg','-y','-v','error','-i',cur,'-i',p,'-filter_complex',f'acrossfade=d={XF if i<len(parts)-1 else 1.6}:c1=exp:c2=qsin',o); cur=o
endvoice=pos  # müziğin başladığı an (çapraz geçişten önce)
J=subprocess.run(['ffmpeg','-hide_banner','-i',cur,'-af','loudnorm=I=-14:TP=-1.5:LRA=11:print_format=json','-f','null','-'],capture_output=True,text=True).stderr
j=json.loads(J[J.rindex('{'):J.rindex('}')+1])
run('ffmpeg','-y','-v','error','-i',cur,'-af',f"loudnorm=I=-14:TP=-1.5:LRA=11:measured_I={j['input_i']}:measured_TP={j['input_tp']}:measured_LRA={j['input_lra']}:measured_thresh={j['input_thresh']}:offset={j['target_offset']}:linear=true",'-ar','44100','ses.wav')
json.dump({'units':units,'musicStart':round(pos-1.6,2),'total':round(dur('ses.wav'),2)},open('zaman.json','w'),ensure_ascii=False,indent=0)
print(dur('ses.wav'), pos)
for u in units: print(u['s'],u['e'],u['t'])
