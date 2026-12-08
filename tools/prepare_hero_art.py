"""Import original six-directional-pose sheets for the 12 player ancestries.
Keeps the alpha silhouette and a consistent foot anchor in each 112px cell.
Usage: prepare_hero_art.py hero0_0=/path/to/atlas.png ...
"""
from pathlib import Path
import sys
from prepare_pose_pages import prepare
import prepare_pose_pages
prepare_pose_pages.OUT=Path(__file__).resolve().parents[1]/"assets/world/art_v167"
prepare_pose_pages.OUT.mkdir(parents=True,exist_ok=True)
for arg in sys.argv[1:]:
    key,path=arg.split("=",1)
    prepare(key,path,6)
    (prepare_pose_pages.OUT/f"{key}_0.png").rename(prepare_pose_pages.OUT/f"{key}.png")
