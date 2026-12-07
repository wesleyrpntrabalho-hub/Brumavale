"""Generate non-destructive tangent-space relief from original pixel atlases."""
from pathlib import Path
import numpy as np
from PIL import Image

root = Path(__file__).resolve().parents[1] / "assets/world/visual"
for name in ("scenery", "monsters"):
    rgba = np.array(Image.open(root / f"{name}.png").convert("RGBA"), dtype=np.float32) / 255
    opacity = rgba[..., 3]
    height = (rgba[..., :3] @ np.array([.2126, .7152, .0722], dtype=np.float32)) * opacity
    # Clamp atlas boundaries, keep the original grain, and derive shallow relief.
    padded = np.pad(height, 1, mode="edge")
    dx = (padded[1:-1, 2:] - padded[1:-1, :-2]) * -1.4
    dy = (padded[2:, 1:-1] - padded[:-2, 1:-1]) * 1.4
    norm = np.stack([dx, dy, np.ones_like(dx)], axis=-1)
    norm /= np.linalg.norm(norm, axis=-1, keepdims=True)
    norm[opacity == 0] = [0, 0, 1]
    pixels = np.round((norm * .5 + .5) * 255).astype(np.uint8)
    Image.fromarray(pixels).quantize(colors=48, dither=Image.Dither.NONE).save(root / f"{name}_normal.png", optimize=True)
