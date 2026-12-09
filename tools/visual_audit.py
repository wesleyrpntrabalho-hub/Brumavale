"""Visual evidence, not an automatic beauty score. Approval binds to a tested SHA."""
import argparse, json, hashlib, sys
from pathlib import Path
from PIL import Image, ImageChops, ImageEnhance, ImageDraw

WEIGHTS = {"sprites":25,"animation":20,"identity":20,"clarity":15,"depth":10,"consistency":10}
SCENES = [f"{profile}-{scene}" for profile in ("desktop","mobile") for scene in
          ("village","cave","combat-0","combat-1","combat-2","forest","npc","magic","equipment")] + [f"{profile}-magic-{kind}-{i}" for profile in ("desktop","mobile") for kind in ("fire","ice","lightning","necromancy","possess","light","poison","shadow","earth") for i in range(3)] + [f"{profile}-creature-{kind}-{pose}" for profile in ("desktop","mobile") for kind in ("wolf","rat","mine_bat","cave_centipede") for pose in ("idle","attack","hurt")]

def compare(before, after, out, label):
    out.mkdir(parents=True, exist_ok=True)
    rows = {}
    for scene in SCENES:
        # UI is required for equipment; world-only crops for other scenes.
        suffix = "" if scene.endswith("-equipment") else "-world"
        name = scene+suffix+".png"
        a = Image.open(before/name).convert("RGB")
        b = Image.open(after/name).convert("RGB")
        if a.size != b.size:
            raise ValueError(f"Different viewport geometry: {scene}: {a.size} vs {b.size}")
        diff = ImageChops.difference(a,b)
        pixels = list(diff.getdata())
        fraction = sum(max(p)>=12 for p in pixels)/len(pixels)
        mean = sum(sum(p) for p in pixels)/(len(pixels)*3*255)
        rows[scene] = {"changed_fraction":round(fraction,6),"mean_rgb_delta":round(mean,6),
                       "material_change_candidate":fraction>=0.005 and mean>=0.0015}
        # Same-size actual images, plus amplified difference, all labelled.
        full_a=Image.open(before/(scene+".png")).convert("RGB")
        full_b=Image.open(after/(scene+".png")).convert("RGB")
        if full_a.size != full_b.size: raise ValueError("Full frame size mismatch: "+scene)
        w,h=full_a.size
        strip=Image.new("RGB",(w*3,h+26),(24,24,28))
        strip.paste(full_a,(0,26));strip.paste(full_b,(w,26))
        strip.paste(ImageEnhance.Brightness(ImageChops.difference(full_a,full_b)).enhance(4),(w*2,26))
        draw=ImageDraw.Draw(strip)
        for i,title in enumerate(("BEFORE","AFTER","DIFFERENCE x4")):
            draw.text((i*w+8,7),title,fill="white")
        strip.save(out/(scene+".png"))
    report={"comparison":label,"scenes":rows}
    (out/"metrics.json").write_text(json.dumps(report,indent=2))
    return report

def approve(report,sha,baseline,score_json,focus,notes,reviewer):
    data=json.loads(report.read_text())
    if data["candidate_sha"]!=sha or data["baseline_tag"]!=baseline:
        raise ValueError("Review belongs to different code or baseline")
    scores=json.loads(score_json)
    if set(scores)!=set(WEIGHTS) or any(type(v) not in (int,float) or not 60<=v<=100 for v in scores.values()):
        raise ValueError("All six review scores are required, each 60–100")
    total=sum(scores[k]*WEIGHTS[k] for k in WEIGHTS)/100
    if total<85: raise ValueError("Art review below 85/100")
    chosen=[x.strip() for x in focus.split(",") if x.strip()]
    metrics=data["comparison"]["scenes"]
    if not chosen or any(x not in metrics or not metrics[x]["material_change_candidate"] for x in chosen):
        raise ValueError("Every reviewed focus scene must show measurable visual change")
    if len(notes.strip())<80:
        raise ValueError("Record concrete before/after findings, including any device limitations")
    return {"candidate_sha":sha,"baseline_tag":baseline,"score":total,"scores":scores,
            "focus":chosen,"reviewer":reviewer,"notes":notes,
            "review_report_sha256":hashlib.sha256(report.read_bytes()).hexdigest()}

def main():
    p=argparse.ArgumentParser()
    sub=p.add_subparsers(dest="command",required=True)
    c=sub.add_parser("compare")
    for name in ("before","after","out","label"): c.add_argument(name)
    c.add_argument("--candidate-sha");c.add_argument("--baseline-tag")
    a=sub.add_parser("approve")
    for name in ("report","sha","baseline","scores","focus","notes","reviewer","output"):a.add_argument(name)
    args=p.parse_args()
    if args.command=="compare":
        report=compare(Path(args.before),Path(args.after),Path(args.out),args.label)
        if args.candidate_sha:
            doc={"candidate_sha":args.candidate_sha,"baseline_tag":args.baseline_tag,"comparison":report}
            (Path(args.out)/"report.json").write_text(json.dumps(doc,indent=2))
    else:
        result=approve(Path(args.report),args.sha,args.baseline,args.scores,args.focus,args.notes,args.reviewer)
        Path(args.output).write_text(json.dumps(result,indent=2))
        print("ART REVIEW APPROVED:",result["score"],"by",result["reviewer"])
if __name__=="__main__":main()
