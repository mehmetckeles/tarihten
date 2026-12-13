#!/bin/bash
# Bombay bölüm 12 — ikinci miksaj: yumuşak müzik geçişleri, kısaltılmış çan, nefesli ikinci ses
set -e
cd /home/claude/b13/mix
A="aformat=sample_rates=44100:channel_layouts=stereo"
W=wav2; mkdir -p $W
dur(){ ffprobe -v error -show_entries format=duration -of csv=p=0 "$1"; }
py(){ python3 -c "print($1)"; }

for f in cold intro s1a s1b s2a s2b s3a s3b s4 outro; do ffmpeg -y -v error -i $f.mp3 -af "$A" $W/$f.wav; done
# ikinci ses: %10 daha yüksek, biraz daha parlak, belge tınısı korunuyor
for f in v1 v2 v3; do ffmpeg -y -v error -i $f.mp3 -af "$A,highpass=f=120,equalizer=f=3200:t=q:w=1.2:g=2.5,lowpass=f=9000,aecho=0.85:0.5:45|90:0.2|0.1,volume=1.0" $W/$f.wav; m=$(ffmpeg -nostats -i $W/$f.wav -af ebur128 -f null - 2>&1 | grep -E "^ +I:" | tail -1 | awk '{print $2}'); g=$(python3 -c "print(round(-21.0-($m),2))"); ffmpeg -y -v error -i $W/$f.wav -af "volume=${g}dB" $W/$f.tmp.wav && mv $W/$f.tmp.wav $W/$f.wav; done
sil(){ ffmpeg -y -v error -f lavfi -t $1 -i anullsrc=r=44100:cl=stereo $W/sil$1.wav; }
sil 1.4; sil 2.4; sil 2.8

cat_(){ local o=$1; shift; local args="" n=0; for f in "$@"; do args="$args -i $f"; n=$((n+1)); done
  ffmpeg -y -v error $args -filter_complex "concat=n=$n:v=0:a=1" $o; }

# yatak: AMB'yi L uzunluğunda döngüle, kazanç g dB; SW>0 ise SW. saniyede AMB2'ye 5 sn'lik geçiş; DROP dB sonradan alçalma
yatak(){ local o=$1 amb=$2 g=$3 L=$4 sw=$5 amb2=$6 g2=$7
  if [ "$sw" = "0" ]; then
    ffmpeg -y -v error -stream_loop -1 -i $amb -af "$A,atrim=0:$L,asetpts=PTS-STARTPTS,volume=${g}dB" $o
  else
    ffmpeg -y -v error -stream_loop -1 -i $amb -stream_loop -1 -i $amb2 -filter_complex "
    [0:a]$A,atrim=0:$(py "$sw+5"),asetpts=PTS-STARTPTS,volume=${g}dB[a];
    [1:a]$A,atrim=0:$(py "$L-$sw+5"),asetpts=PTS-STARTPTS,volume=${g2}dB[b];
    [a][b]acrossfade=d=5:c1=exp:c2=qsin" $o
  fi
}
# sahne CIKTI AMB g SW AMB2 g2 parçalar...
sahne(){ local o=$1 amb=$2 g=$3 sw=$4 amb2=$5 g2=$6; shift 6
  cat_ $W/tmpv.wav $W/sil2.4.wav "$@" $W/sil2.8.wav
  local L=$(dur $W/tmpv.wav)
  yatak $W/tmpb.wav $amb $g $L $sw $amb2 $g2
  ffmpeg -y -v error -i $W/tmpb.wav -i $W/tmpv.wav -filter_complex "
  [0:a]volume='if(lt(t,2.0),1.9,if(lt(t,3.2),1.9-(t-2.0)*0.75,if(gt(t,$L-2.8),1.0+(t-($L-2.8))*0.4,1.0)))':eval=frame[b];
  [b][1:a]amix=inputs=2:normalize=0:duration=longest" $o
}

# 1) soğuk açılış — liman sabahı
sahne $W/p_cold.wav amb1.mp3 -26 0 x 0 $W/cold.wav

# 2) tema + giriş: müzik ses bittikten sonra 5 sn daha çalar (geçişi çapraz geçiş yapacak)
IL=$(dur $W/intro.wav)
read E ST <<< "$(py "f'{2.2+$IL:.2f} {2.2+$IL+5.0:.2f}'")"
ffmpeg -y -v error -ss 3.6 -t $ST -i muzik-1.mp3 -i $W/intro.wav -filter_complex "
[0:a]$A,volume='0.8*if(lt(t,2.0),1,if(lt(t,$E-0.2),0.32,0.32+min(1,(t-($E-0.2))/1.5)*0.68))':eval=frame[m];
[1:a]adelay=2200|2200[v];[m][v]amix=inputs=2:normalize=0:duration=first" $W/p_intro.wav

# köprüler: 10 sn müzik; giriş/çıkış çapraz geçişte
kopru(){ ffmpeg -y -v error -ss $1 -t 10 -i muzik-1.mp3 -af "$A,volume=0.85" $W/$2.wav; }
kopru 12.5 br1; kopru 26.5 br2; kopru 40.5 br3

# 3) sahneler — sahne 1'de çanlı liman sesi 22. saniyeden sonra çansız liman sabahına geçer;
#    sahne 2'de tapınak sesi 25. saniyeden sonra 5 dB alçalır
sahne $W/p1.wav amb2.mp3 -4 0 x 0       $W/s1a.wav $W/sil1.4.wav $W/v1.wav $W/sil1.4.wav $W/s1b.wav
sahne $W/p2.wav amb3.mp3 -15 0 x 0      $W/s2a.wav $W/sil1.4.wav $W/v2.wav $W/sil1.4.wav $W/s2b.wav
sahne $W/p3.wav amb4.mp3 -14 20 amb4.mp3 -22 $W/s3a.wav $W/sil1.4.wav $W/v3.wav $W/sil1.4.wav $W/s3b.wav
sahne $W/p4.wav amb5.mp3 3 0 x 0            $W/s4.wav

# 4) kapanış: müziğin kendi sonuna kadar, uzun ve yumuşak sönüş
OL=$(dur $W/outro.wav)
read E T <<< "$(py "f'{3.0+$OL:.2f} {3.0+$OL+9:.2f}'")"
SS=$(py "round(60.0-$T,2)")
ffmpeg -y -v error -ss $SS -t $T -i muzik-1.mp3 -i $W/outro.wav -filter_complex "
[0:a]$A,volume='0.78*if(lt(t,2.5),1,if(lt(t,$E),0.35,0.35+min(1,(t-$E)/2.0)*0.65))':eval=frame,afade=t=out:st=$(py "$T-7"):d=7:curve=exp[m];
[1:a]adelay=3000|3000[v];[m][v]amix=inputs=2:normalize=0:duration=first" $W/p_out.wav

# birleştir: müzikli her geçiş çapraz geçişle (3 sn, üstel sönüş)
xf(){ ffmpeg -y -v error -i $1 -i $2 -filter_complex "acrossfade=d=$4:c1=exp:c2=qsin" $3; }
xf $W/p_cold.wav $W/p_intro.wav $W/c1.wav 2.2
xf $W/c1.wav $W/p1.wav $W/c2.wav 3.0
xf $W/c2.wav $W/br1.wav $W/c3.wav 3.0
xf $W/c3.wav $W/p2.wav $W/c4.wav 3.0
xf $W/c4.wav $W/br2.wav $W/c5.wav 3.0
xf $W/c5.wav $W/p3.wav $W/c6.wav 3.0
xf $W/c6.wav $W/br3.wav $W/c7.wav 3.0
xf $W/c7.wav $W/p4.wav $W/c8.wav 3.0
xf $W/c8.wav $W/p_out.wav $W/ham.wav 2.6

J=$(ffmpeg -hide_banner -i $W/ham.wav -af loudnorm=I=-16:TP=-1.5:LRA=11:print_format=json -f null - 2>&1 | sed -n '/^{/,/^}/p')
read a b c d e <<< "$(echo "$J" | python3 -c "import json,sys;d=json.load(sys.stdin);print(d['input_i'],d['input_tp'],d['input_lra'],d['input_thresh'],d['target_offset'])")"
ffmpeg -y -v error -i $W/ham.wav -af loudnorm=I=-16:TP=-1.5:LRA=11:measured_I=$a:measured_TP=$b:measured_LRA=$c:measured_thresh=$d:offset=$e:linear=true -ar 44100 -b:a 128k 13-tank.mp3
dur 13-tank.mp3
for p in p_cold p_intro p1 br1 p2 br2 p3 br3 p4 p_out; do printf "%s %.1f | " $p $(dur $W/$p.wav); done; echo
