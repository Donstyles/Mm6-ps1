"""Generate the ward's original bell, footsteps, ghost and repeating night ambience."""
from pathlib import Path
import subprocess
import numpy as np

OUT = Path("src/market/audio")
RATE = 22050
rng = np.random.default_rng(5846)


def save(name, signal):
    raw = (signal / np.max(np.abs(signal)) * 30000).astype("<i2").tobytes()
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(RATE),
                    "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "4",
                    str(OUT / (name + ".ogg"))], input=raw, check=True)


def bell(t, f):
    return sum(a * np.sin(t * np.pi * 2 * f * h) * np.exp(-t * d)
               for a, h, d in [(1, 1, .84), (.59, 2.003, .71), (.77, 2.39, .99),
                               (.26, 3.01, 2.4), (.32, 4.1, 3.2), (.15, 5.29, 4)])


def noise(t, width):
    return np.convolve(rng.normal(size=len(t)), np.ones(width) / np.sqrt(width), "same")


def invitation():
    # A wooden practice sword tapping the market rhythm under a plucked fifth.
    t = np.arange(3 * RATE) / RATE
    score = np.zeros_like(t)
    for start, pitch in [(0, 293.66), (.22, 440), (.66, 587.33), (1.1, 493.88), (1.32, 440)]:
        u = np.maximum(0, t - start)
        pluck = sum(np.sin(2*np.pi*u*pitch*k)*np.exp(-u*(3+k))/k for k in range(1, 6))
        wood = np.sin(2*np.pi*u*(142 + 20*np.exp(-95*u))) * np.exp(-48*u)
        score += (pluck + wood*.85) * (1 - np.exp(-450*u))
    save("invitation", score)


def canticle():
    # An organ fifth, a suspended fourth and a sharp glass accent on the downbeat.
    t = np.arange(2.1 * RATE) / RATE
    score = np.zeros_like(t)
    for start, pitch in [(0, 293.665), (.2, 440), (.5, 587.33), (.78, 783.99)]:
        u = np.maximum(0, t-start)
        voice = 2*np.pi*u*pitch + .23*np.sin(29*u)
        score += (np.sin(voice) + .42*np.sin(2*voice) + .19*np.sin(3*voice)) * (
            1-np.exp(-14*u)) * np.minimum(1, np.exp(-(t-1.30)*15))
    hit = np.maximum(0, t-1.45)
    score += bell(hit*3, 1174.66) * (1-np.exp(-300*hit))
    save("canticle", score)


def anvil():
    # A ratchet clicks as the hammer rises, then the iron rings at impact.
    t = np.arange(2.4 * RATE) / RATE
    score = np.zeros_like(t)
    for start in [0, .24, .45, .62, .76]:
        u = np.maximum(0, t-start)
        score += .5*np.sin(2*np.pi*u*650)*np.exp(-u*51)
        score += .34*np.sin(2*np.pi*u*1670)*np.exp(-u*81)
    hit = np.maximum(0, t-1.05)
    score += (1-np.exp(-300*hit)) * (bell(hit*3, 110) +
        1.5*np.sin(2*np.pi*hit*(48+64*np.exp(-hit*18)))*np.exp(-hit*6))
    save("anvil", score)


def peal():
    # Long reflections from two stone aisles. The other bells transpose this note.
    t = np.arange(4 * RATE) / RATE
    strike = bell(t, 293.665) * (1 - np.exp(-130*t)) * np.exp(-.32*t)
    signal = strike.copy()
    for delay, gain in [(.14, .25), (.29, .16), (.47, .12), (.8, .06)]:
        n = round(RATE * delay)
        signal[n:] += strike[:-n] * gain
    save("peal", signal * np.minimum(1, (4-t)*7))


def veil():
    # A dotted harp figure with tremolo strings and a low wingbeat underneath.
    t = np.arange(16*RATE)/RATE
    air = np.random.default_rng(358).normal(size=len(t))
    flutter = np.convolve(air, np.ones(29)/np.sqrt(29), "same")
    score = .09*flutter*(.55+.45*np.cos(2*np.pi*6*t))
    for bar, root in enumerate([110, 82.407, 87.307, 73.416, 110, 130.813, 97.999, 82.407]):
        bow = np.sin(2*np.pi*root*t + .32*np.sin(29*t))
        bow += .43*np.sin(2*np.pi*root*1.5*t)
        score += np.roll(bow*(1-np.exp(-6*t))*np.exp(-1.6*t), bar*2*RATE)
        for step, ratio in [(0, 2), (3, 3), (4, 4), (6, 6), (7, 4)]:
            f = root*ratio
            pluck = sum(np.sin(t*2*np.pi*f*h)*np.exp(-t*(3+h))/h for h in [1, 2.003, 4.1])
            score += np.roll(pluck, round((bar*2+step*.25)*RATE))*(.62 if step==0 else .31)
    save("veil", score)
    sweep = (flutter*.32 + np.sin(2*np.pi*(380*t + 151*t*t))) * np.exp(-5*t)
    save("scales", sweep[:RATE])


def resonance():
    # The low casting answers the watchfires. A bell high above the market
    # takes the last note as the city opens its shutters.
    t = np.arange(12*RATE)/RATE
    score = np.zeros_like(t)
    for start, pitch, strength in [(0, 98, 1.), (.39, 196, .36), (1.3, 392, .39),
                                   (1.77, 493.88, .33), (2.24, 587.33, .36),
                                   (3.17, 440, .28), (3.64, 493.88, .27), (4.11, 587.33, .29),
                                   (4.58, 784, .34), (5.51, 196, .46), (5.55, 293.665, .32),
                                   (5.58, 392, .31), (6.45, 987.767, .27)]:
        u = np.maximum(0, t-start)
        note = bell(u, pitch) * (1-np.exp(-u*130))
        score += note*strength + .24*strength*np.roll(note, round(.31*RATE))
    for f in [98, 146.83, 196, 246.94, 293.66, 392]:
        wave = np.sin(2*np.pi*f*t+.22*np.sin(29.*t))
        score += wave*np.sin(np.pi*t/12)**1.5*.092
    save("resonance", score*np.clip((12.-t)*.7, 0, 1))


def ford():
    # A two-note warning through the hollow of a tusk, then water on stone.
    t = np.arange(round(RATE*1.74)) / RATE
    rng = np.random.default_rng(349)
    def wash(n):
        return np.convolve(rng.normal(size=len(t)), np.ones(n)/np.sqrt(n), "same")
    phase = 2*np.pi*(82.4*t - 14*t*t + .15*np.sin(21*t))
    low = np.sin(phase)+.47*np.sin(phase*2.013)+.3*np.sin(phase*3.91)
    voice = low*(1+.18*np.sin(t*35))+.18*wash(57)
    save("bellow", voice*np.sin(np.pi*t/1.74)**1.4)
    impact = np.sin(2*np.pi*(39*t+2.7*(1-np.exp(-21*t))))*np.exp(-5*t)
    water = wash(5)+.57*wash(74)
    save("deluge", impact + wash(17)*np.exp(-18*t)*.49 +
         water*(1-np.exp(-26*t))*np.exp(-3.3*t)*.34)


def quarry():
    # The chain hoist keeps time against a low plucked counter-melody.
    t = np.arange(12*RATE)/RATE
    rng = np.random.default_rng(216)
    chain = np.convolve(rng.normal(size=len(t)), np.ones(7)/np.sqrt(7), "same")
    drum = np.sin(2*np.pi*(62*t+1.6*(1-np.exp(-43*t)))) * np.exp(-9*t)
    link = (chain+np.sin(t*2817)+.63*np.sin(t*4421))*np.exp(-27*t)
    score = np.zeros_like(t)
    for bar, root in enumerate([98, 110, 82.407, 73.416, 98, 110, 130.81, 110]):
        for i in [0, 3, 5, 6, 9]:
            offset = round((bar*1.5+i*.125)*RATE)
            f = root*(1.5 if i==3 else 2 if i==6 else 1)
            pluck = np.sin(t*2*np.pi*f+.51*np.sin(t*4*np.pi*f))*np.exp(-t*8)
            score += np.roll(pluck*.62+(link*.19 if i in [3,5,9] else drum), offset)
    save("quarry", score)
    save("rattle", (np.roll(link, 0)+np.roll(link, 1730)+np.roll(link, 3180)
                    + np.sin(1796*t+2139*t*t)*np.exp(-6*t))[:RATE])


if __name__ == "__main__":
    ford()
    quarry()
    resonance()
    veil()
    peal()
    invitation()
    canticle()
    anvil()
    t = np.arange(10 * RATE) / RATE
    save("matins", sum(np.roll(bell(t, f), int(start * RATE)) for f, start in
                       [(146.83, 0), (220, 1.5), (293.66, 3), (440, 3.6), (146.83, 4.2)]))
    t = np.arange(2 * RATE) / RATE
    save("chime", bell(t * 3, 587.33))
    save("ward", (noise(t, 11) + np.sin(1850 * t + 875 * t**2)) * t * np.exp(-t * 6))
    save("wail", (noise(t, 31) + np.sin(2100 * t - 620 * t**2 + np.sin(40*t))) * t * np.exp(-t * 4))
    save("ignite", (noise(t, 35) + .27 * noise(t, 2)) * np.sin(np.pi*t/2) * np.exp(-t * 3))
    save("step", (noise(t, 62) + .32 * noise(t, 6)) * np.exp(-t * 24))
    t = np.arange(24 * RATE) / RATE
    wind = noise(t, 166) * (.4 + .25 * np.sin(t * np.pi / 4))
    drone = sum(np.sin(t * 2 * np.pi * f) * (.31 + .21 * np.sin(t * np.pi / 6 + f))
                for f in [73.4167, 110, 146.8333, 147, 220])
    chirp = np.sin(t * np.pi * 6300) * np.maximum(0, np.sin(42*t))**4
    save("night", wind + drone + .28 * chirp * np.maximum(0, np.sin(1.3*t))**6)
    save("hearth", noise(t, 58) + 2.5 * noise(t, 5) * np.maximum(0, noise(t, 300) - 1.9))
    t = np.arange(RATE) / RATE
    contact = noise(t, 6) * np.exp(-t * 44)
    blade = sum(np.sin(t * np.pi * 2 * f) for f in [823, 1167, 1764, 3114])
    save("strike", contact * 2 + blade * np.exp(-t * 9) * .32 + np.sin(500*t) * np.exp(-t*18))
    save("bolt", (np.sin(3510*t-1630*t*t) + noise(t, 7) * .48) * np.exp(-t*10) + contact)

    # One paddle hits the water every 0.43 seconds at full speed.
    rng = np.random.default_rng(952)
    t = np.arange(round(RATE * 2 * np.pi / .61)) / RATE
    beat = (t * 24 / (len(t) / RATE)) % 1
    splash = noise(t, 3) * (.31 + .48 * np.sin(np.pi * beat)**4)
    axle = np.sin(522*t + 1.8*np.sin(12*t)) * np.sin(t*1.83)**8
    save("race", splash + noise(t, 41) * .63 + axle * .68 +
         np.exp(-beat*13) * (noise(t, 17) + .64*np.sin(915*t)))
    t = np.arange(round(RATE * 3.2)) / RATE
    chain = (t * 6.3) % 1
    lift = np.minimum(1, np.maximum(0, (2.86-t)*8))
    thud = np.maximum(0, t-2.85)
    save("chain", lift * (.26*noise(t, 89) + np.exp(-chain*7) *
         (.49*noise(t, 4) + np.sin(3311*t) + .5*np.sin(5168*t))) +
         (thud>0)*np.exp(-thud*14)*(2*noise(t, 23)+2*np.sin(396*t)))

    # The seven bells on a crossing share a pentatonic tuning.
    rng = np.random.default_rng(744)
    t = np.arange(24 * RATE) / RATE
    glen = noise(t, 19) * .075 + noise(t, 188) * .15
    for start, pitch in [(0, 587), (.7, 880), (2, 988), (4.6, 1175), (9, 784),
                         (10, 659), (10.4, 587), (16, 440), (18, 587), (19, 784)]:
        note = bell(t, pitch) * (1 - np.exp(-t * 74))
        glen += np.roll(note, round(start * RATE)) * .34
        glen += np.roll(note, round((start+.32) * RATE)) * .11
    save("glen", glen)

    # Eight bars of 6/8 for the hunt. A skin drum marks the two main beats.
    rng = np.random.default_rng(311)
    t = np.arange(12 * RATE) / RATE
    drum = np.sin(2*np.pi*(57*t + 1.65*(1-np.exp(-53*t))))*np.exp(-8*t)
    drum += noise(t, 11) * .28 * np.exp(-45*t)
    score = np.zeros_like(t)
    for bar, root in enumerate([73.416, 73.416, 87.307, 65.406, 73.416, 110, 97.999, 82.407]):
        for beat in [0, 2, 3, 5]:
            level = .79 if beat in [0, 3] else .28
            score += np.roll(drum, round((bar*1.5+beat*.25)*RATE)) * level
        for beat, interval in enumerate([1, 2, 1.5, 1, 3, 2]):
            f = root * interval
            string = sum(np.sin(t*2*np.pi*f*h)*np.exp(-t*(6+h))/h for h in range(1,7))
            score += np.roll(string, round((bar*1.5+beat*.25)*RATE))*.54
        horn = np.sin(t*2*np.pi*root*4+.26*np.sin(29*t))
        score += np.roll(horn*(1-np.exp(-t*7))*np.exp(-t*1.8),round(bar*1.5*RATE))*.28
    save("hunt", score)
