"""Prepare original animation, spell phase and equipment sheets.
Run with creature-sheet, magic-sheet and equipment-sheet PNG paths.
"""
from PIL import Image
from pathlib import Path
import numpy as np
from prepare_art_v165 import cells, isolate
import sys
OUT=Path(__file__).resolve().parents[1]/"assets/world/art_v166"
OUT.mkdir(exist_ok=True)
def prepare(path,name,cell,mode):
    out=Image.new("RGBA",(6*cell,6*cell))
    raw=list(cells(path,6,6))
    if mode=="creature":
        # Preserve physical scale across each creature row, including fallen poses.
        sprites=[isolate(x) for x in raw]
        for row in range(6):
            group=sprites[row*6:row*6+6]
            factor=min((cell-8)/max(x.width for x in group),(cell-8)/max(x.height for x in group))
            for col,img in enumerate(group):
                img=img.resize((max(1,round(img.width*factor)),max(1,round(img.height*factor))),Image.Resampling.LANCZOS)
                out.paste(img,(col*cell+(cell-img.width)//2,row*cell+cell-4-img.height))
    else:
        for i,img in enumerate(raw):
            a=np.array(img)
            if mode=="magic":
                # Remove faint colored backdrop, keep semitransparent effects.
                alpha=a[:,:,3].astype(np.float32)
                a[:,:,3]=np.clip((alpha-24)/231*255,0,255).astype(np.uint8)
                a[a[:,:,3]==0,:3]=0
                img=Image.fromarray(a)
                img=img.crop(img.getbbox())
            else:img=isolate(img)
            factor=min((cell-6)/img.width,(cell-6)/img.height)
            img=img.resize((max(1,round(img.width*factor)),max(1,round(img.height*factor))),Image.Resampling.LANCZOS)
            out.paste(img,(i%6*cell+(cell-img.width)//2,i//6*cell+(cell-img.height)//2))
    out.save(OUT/name,optimize=True)
    print(name,out.size)
if __name__=="__main__":
    prepare(sys.argv[1],"creature_poses.png",112,"creature")
    prepare(sys.argv[2],"magic_phases.png",144,"magic")
    prepare(sys.argv[3],"gear.png",96,"gear")
    if len(sys.argv)>4:prepare(sys.argv[4],"npc_poses.png",112,"creature")
