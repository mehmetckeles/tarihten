import subprocess, sys
src={'4':'/home/claude/b4','5':'/home/claude/b5','6':'/home/claude/b6','7':'/home/claude/b7'}
starts={'4-1':79.86,'4-2':97.98,'4-3':92.11,'5-1':76.37,'5-2':68.97,'5-3':104.28,'6-1':67.46,'6-2':64.23,'6-3':56.53,'7-1':82.00,'7-2':74.42,'7-3':79.80}
A="aformat=sample_rates=44100:channel_layouts=stereo"
def vol(f,ss=None,to=None):
    cmd=['ffmpeg','-hide_banner']+(['-ss',str(ss)] if ss else [])+(['-to',str(to)] if to else [])+['-i',f,'-af','volumedetect','-f','null','-']
    o=subprocess.run(cmd,capture_output=True,text=True).stderr
    return float(o.split('mean_volume: ')[1].split(' ')[0])
for k,st in starts.items():
    e,s=k.split('-'); f=f"{src[e]}/s{s}.mp3"
    vo=vol(f,ss=max(0,st-20),to=st); vn=vol(f"k{k}.mp3")
    g=vo-vn
    cut=st-0.08
    subprocess.run(f'ffmpeg -y -v error -i {f} -t {cut} -af "{A}" a.wav && ffmpeg -y -v error -f lavfi -t 0.7 -i anullsrc=r=44100:cl=stereo p.wav && ffmpeg -y -v error -i k{k}.mp3 -af "{A},silenceremove=start_periods=1:start_threshold=-45dB,volume={g:.2f}dB" b.wav && ffmpeg -y -v error -i a.wav -i p.wav -i b.wav -filter_complex "concat=n=3:v=0:a=1" -b:a 192k yeni-s{e}-{s}.mp3',shell=True,check=True)
    print(k,f"gain={g:+.1f}dB")
