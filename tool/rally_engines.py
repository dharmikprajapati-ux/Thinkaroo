"""Regenerate the original, seamless two-second rally loops with Python 3."""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
COUNT = RATE * 2
OUT = Path(__file__).resolve().parents[1] / "assets" / "rally"


def render(name, base, partials, beat, air):
    rng = random.Random(name)
    samples = []
    low = mid = 0
    for i in range(COUNT):
        t = math.tau * i / RATE
        # Whole and half cycles per second wrap exactly at two seconds.
        phase = base * t + .31 * math.sin(3 * t) + .56 * math.sin(.5 * t)
        motor = sum(a * math.sin(phase * (k + 1)) for k, a in enumerate(partials))
        noise = rng.uniform(-1, 1)
        low += .035 * (noise - low)
        mid += .32 * (noise - mid)
        breath = (mid - low) * min(1, i / 160, (COUNT - 1 - i) / 160)
        pulse = (.5 + .5 * math.cos(beat * t)) ** 3
        if name == "tank":
            motor += pulse * (.9 * math.sin(286 * t) + 1.3 * breath)
        if name == "rocket":
            motor += .12 * math.sin(464 * t + 3 * math.sin(t))
        if name == "shark":
            motor += .25 * math.sin(148*t + 12*math.sin(2*t)) + .5*breath*math.sin(t)**2
        if name == "rescue":
            motor += .16 * math.sin(355*t + 24*math.sin(2*t))
        if name == "sundae":
            note = (392, 494, 587, 494)[i*4 // COUNT]
            motor += .34 * math.sin(note*t) * math.sin(t)**6
        if name == "dragon":
            motor += .48 * math.tanh(3*math.sin(82*t + 6*math.sin(t))) * math.sin(t)**2
        if name == "saucer":
            motor += .27 * math.sin(301*t + 8*math.sin(4*t))
        if name == "tractor":
            motor *= .82 + .39 * math.cos(4*t)
        if name == "bulldozer":
            motor += pulse * (.65 * math.sin(208*t) + 1.15 * breath)
        if name == "police":
            motor += .23 * math.sin(402*t + 31*math.sin(2*t))
        if name == "ambulance":
            motor += .24 * (math.sin(330*t)*math.cos(.5*t)**2 + math.sin(440*t)*math.sin(.5*t)**2)
        samples.append((motor + air * breath) * (.68 + .25 * pulse + .07 * math.sin(t)))
    rms = math.sqrt(sum(x*x for x in samples) / COUNT)
    scale = min(6500 / rms, 28500 / max(map(abs, samples)))
    pcm = [round(x * scale) for x in samples]
    with wave.open(str(OUT / (name + ".wav")), "wb") as out:
        out.setparams((1, 2, RATE, COUNT, "NONE", "NONE"))
        out.writeframes(struct.pack(f"<{COUNT}h", *pcm))


if __name__ == "__main__":
    render("car", 95, [.32, .82, .22, .12], 8, .18)
    render("suv", 65, [.45, .55, .76, .14], 5, .39)
    render("sport", 124, [.2, .68, .45, .24, .1], 13, .31)
    render("tank", 58, [.4, .44, .48, .31], 7, .48)
    render("rocket", 83, [.29, .28, .1], 2, 1.6)
    render("buggy", 109, [.54, .32, .56, .21], 10, .42)
    render("monster", 56, [.52, .7, .21, .42], 4, .64)
    render("bee", 174, [.65, .29, .12], 17, .12)
    render("comet", 143, [.38, .4, .09, .19], 6, .88)
    render("stock", 79, [.42, .64, .4, .27, .32], 12, .51)
    render("ford", 72, [.49, .73, .39, .21], 8, .36)
    render("ram", 61, [.52, .75, .34, .45], 6, .57)
    render("shark", 94, [.6, .52, .13], 5, 1.05)
    render("rescue", 71, [.44, .57, .41], 7, .22)
    render("sundae", 98, [.24, .39, .12], 4, .09)
    render("dragon", 63, [.48, .38, .27], 9, .68)
    render("saucer", 151, [.43, .21, .09], 3, .18)
    render("tractor", 53, [.46, .72, .51, .32], 4, .35)
    render("bulldozer", 48, [.51, .61, .42, .35], 8, .53)
    render("police", 108, [.47, .55, .29], 10, .18)
    render("ambulance", 80, [.31, .54, .43], 6, .21)
