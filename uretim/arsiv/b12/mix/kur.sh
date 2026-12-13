#!/bin/bash
# Bombay bölüm 12 miksajı
set -e
cd /home/claude/b12/mix
A="aformat=sample_rates=44100:channel_layouts=stereo"
W=wav; mkdir -p $W
dur(){ ffprobe -v error -show_entries format=duration -of csv=p=0 "$1"; }

# tüm sesleri wav'a çevir
for f in cold-1 intro-1 s1a s1b s2a s2b s3a s3b s4 outro; do ffmpeg -y -v error -i $f.mp3 -af "$A" $W/$f.wav; done
# ikinci ses: hafif "belge" tınısı
for f in v1 v2 v3; do ffmpeg -y -v error -i $f.mp3 -af "$A,highpass=f=160,lowpass=f=7000,aecho=0.85:0.5:45|90:0.22|0.12,volume=0.95" $W/$f.wav; done
sil(){ ffmpeg -y -v error -f lavfi -t $1 -i anullsrc=r=44100:cl=stereo $W/sil$1.wav; }
sil 0.7; sil 1.0; sil 1.6

# ses dizisi birleştir: cikti, parcalar...
cat_(){ local o=$1; shift; args=""; n=0; for f in "$@"; do args="$args -i $f"; n=$((n+1)); done
  ffmpeg -y -v error $args -filter_complex "concat=n=$n:v=0:a=1" $o; }

# sahne: ses dizisi + ortam yatağı. sahne CIKTI AMB KAZANC(dB) parçalar...
sahne(){ local o=$1; amb=$2; g=$3; shift 3
  cat_ $W/tmpv.wav $W/sil1.6.wav "$@" $W/sil1.6.wav
  L=$(dur $W/tmpv.wav)
  ffmpeg -y -v error -stream_loop -1 -i $amb -i $W/tmpv.wav -filter_complex "
  [0:a]$A,atrim=0:$L,asetpts=PTS-STARTPTS,volume=${g}dB,
  volume='if(lt(t,1.4),1.9,if(lt(t,2.4),1.9-(t-1.4)*0.9,if(gt(t,$L-1.6),1.0+(t-($L-1.6))*0.6,1.0)))':eval=frame,
  afade=t=in:d=1.0,afade=t=out:st=$(python3 -c "print($L-2.2)"):d=2.2[b];
  [b][1:a]amix=inputs=2:normalize=0:duration=longest[o]" -map "[o]" $o
}

# 1) soğuk açılış — liman sabahı
sahne $W/p_cold.wav amb1.mp3 -6 $W/cold-1.wav

# 2) tema + giriş (müzik başı 3.6 sn sessiz; 3.6'dan al)
IL=$(dur $W/intro-1.wav)
read E ST <<< "$(python3 -c "L=$IL; e=2.2+L; print(f'{e:.2f} {e+3.0:.2f}')")"
ffmpeg -y -v error -ss 3.6 -t $ST -i muzik-1.mp3 -i $W/intro-1.wav -filter_complex "
[0:a]$A,volume='1.25*if(lt(t,2.0),1,if(lt(t,$E-0.2),0.32,0.32+min(1,(t-($E-0.2))/1.2)*0.68))':eval=frame,afade=t=in:d=0.6,afade=t=out:st=$(python3 -c "print($ST-2.4)"):d=2.4[m];
[1:a]adelay=2200|2200[v];[m][v]amix=inputs=2:normalize=0:duration=first[o]" -map "[o]" $W/p_intro.wav

# köprüler (7 sn)
kopru(){ ffmpeg -y -v error -ss $1 -t 7 -i muzik-1.mp3 -af "$A,volume=1.15,afade=t=in:d=1.2,afade=t=out:st=4.3:d=2.7" $W/$2.wav; }
kopru 13.5 br1; kopru 27.5 br2; kopru 41.5 br3

# 3) sahneler
sahne $W/p1.wav amb2.mp3 -5  $W/s1a.wav $W/sil0.7.wav $W/v1.wav $W/sil0.7.wav $W/s1b.wav
sahne $W/p2.wav amb3.mp3 -2  $W/s2a.wav $W/sil0.7.wav $W/v2.wav $W/sil0.7.wav $W/s2b.wav
sahne $W/p3.wav amb4.mp3 -22 $W/s3a.wav $W/sil0.7.wav $W/v3.wav $W/sil0.7.wav $W/s3b.wav
sahne $W/p4.wav amb5.mp3 4   $W/s4.wav

# 4) kapanış: müzik sonu altında outro
OL=$(dur $W/outro.wav)
read E T <<< "$(python3 -c "L=$OL; e=2.0+L; print(f'{e:.2f} {e+8:.2f}')")"
ffmpeg -y -v error -ss 44 -t $T -i muzik-1.mp3 -i $W/outro.wav -filter_complex "
[0:a]$A,volume='1.2*if(lt(t,1.8),1,if(lt(t,$E),0.35,0.35+min(1,(t-$E)/1.5)*0.65))':eval=frame,afade=t=in:d=1.5,afade=t=out:st=$(python3 -c "print($T-5.5)"):d=5.5[m];
[1:a]adelay=2000|2000[v];[m][v]amix=inputs=2:normalize=0:duration=first[o]" -map "[o]" $W/p_out.wav

cat_ $W/ham.wav $W/p_cold.wav $W/sil0.7.wav $W/p_intro.wav $W/sil0.7.wav $W/p1.wav $W/br1.wav $W/p2.wav $W/br2.wav $W/p3.wav $W/br3.wav $W/p4.wav $W/sil1.0.wav $W/p_out.wav
J=$(ffmpeg -hide_banner -i $W/ham.wav -af loudnorm=I=-16:TP=-1.5:LRA=11:print_format=json -f null - 2>&1 | sed -n '/^{/,/^}/p')
read a b c d e <<< "$(echo "$J" | python3 -c "import json,sys;d=json.load(sys.stdin);print(d['input_i'],d['input_tp'],d['input_lra'],d['input_thresh'],d['target_offset'])")"
ffmpeg -y -v error -i $W/ham.wav -af loudnorm=I=-16:TP=-1.5:LRA=11:measured_I=$a:measured_TP=$b:measured_LRA=$c:measured_thresh=$d:offset=$e:linear=true -ar 44100 -b:a 128k 12-bombay.mp3
dur 12-bombay.mp3
for p in p_cold p_intro p1 br1 p2 br2 p3 br3 p4 p_out; do printf "%s %.1f\n" $p $(dur $W/$p.wav); done
