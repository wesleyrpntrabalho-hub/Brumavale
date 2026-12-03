"""Generate Brumavale's original ambient theme; no third-party recordings."""
import math, random, wave, struct, subprocess, tempfile
from pathlib import Path
R=22050
D=24
S=[0.0]*(R*D)
def note(start,length,midi,amp,voice):
    f=440*2**((midi-69)/12)
    for i in range(round(length*R)):
        t=i/R
        if voice=="pad":
            env=min(1,t/.7,max(0,(length-t)/1.0))
            x=(math.sin(2*math.pi*f*t)*.72+math.sin(2*math.pi*f*1.003*t)*.2+math.sin(2*math.pi*f*2*t)*.08)
        else:
            env=min(1,t/.035)*math.exp(-t*2.1)*min(1,max(0,(length-t)/.3))
            x=math.sin(2*math.pi*f*t)*.63+math.sin(2*math.pi*f*2*t)*.21+math.sin(2*math.pi*f*3*t)*.12
        S[(round(start*R)+i)%len(S)]+=amp*env*x
chords=[(50,57,62,65),(46,53,58,62),(48,55,60,64),(45,52,57,60)]
for i,chord in enumerate(chords):
    for n in chord:note(i*6,6.0,n,0.052,"pad")
melody=[(0,69),(1.5,65),(3,62),(4.5,64),(6,65),(7.5,69),(9,70),(10.5,65),
        (12,67),(13.5,64),(15,60),(16.5,62),(18,64),(19.5,60),(21,57),(22.5,62)]
for t,n in melody:
    note(t,2.5,n,.09,"bell")
    note(t+.28,2.5,n,.024,"bell")
with tempfile.TemporaryDirectory() as d:
    wav=Path(d)/"theme.wav"
    with wave.open(str(wav),"wb") as f:
        f.setnchannels(1);f.setsampwidth(2);f.setframerate(R)
        f.writeframes(b"".join(struct.pack("<h",int(max(-.98,min(.98,v))*32767)) for v in S))
    subprocess.run(["ffmpeg","-hide_banner","-loglevel","error","-y","-i",str(wav),"-c:a","libvorbis","-q:a","2",str(Path(__file__).resolve().parents[1]/"assets/audio/vale.ogg")],check=True)
