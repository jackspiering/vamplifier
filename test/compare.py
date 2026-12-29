"""compare.py SENT HEARD RATE BITS [SKIPPED_MS]

Is every sample we sent in the 24-bit recording HEARD, unchanged and at the right
moment? The test sound is noise that never repeats, so each piece has one place.

A busy Mac sometimes skips a turn: about 10 ms of sound then never reaches the test's
virtual output, whoever plays it. The recording has silence there, or old sound that
was still in a buffer, and the rest is still in its place. Up to SKIPPED_MS of that is
fine. Without SKIPPED_MS, nothing may be missing.
"""
import collections
import sys

# Old sound comes from exactly this many samples earlier. BlackHole, the virtual output,
# goes round in 65536 samples. All other old sound we saw was 16384 samples old. No
# buffer of Vamplifier has such a length.
RINGS = (16384, 65536)
FRAME = 6  # bytes in a stereo sample of 24 bits
STEP = 64 * FRAME

sent = open(sys.argv[1], "rb").read()
heard = open(sys.argv[2], "rb").read()
rate, bits = int(sys.argv[3]), int(sys.argv[4])
skipped_ms = float(sys.argv[5]) if len(sys.argv) > 5 else 0
if bits == 16:
    wide = bytearray(len(sent) // 2 * 3)  # the same samples, written as 24-bit
    wide[1::3], wide[2::3] = sent[0::2], sent[1::2]
    sent = bytes(wide)


def ms(n):
    return n / FRAME * 1000 / rate


# Where does the recording have most of the pieces that we look for?
places = collections.Counter()
for at in range(0, len(sent) - STEP, rate // 20 * FRAME):
    found = heard.find(sent[at : at + STEP])
    if found >= 0:
        places[found - at] += 1
if not places:
    sys.exit("none of the sound is in the recording, so it was changed or resampled")
start = places.most_common(1)[0][0]


def kind(at):
    """What the recording has instead of the sample at `at`."""
    got = heard[start + at : start + at + FRAME]
    if start + at < 0 or len(got) < FRAME:
        return "missing"
    if got == sent[at : at + FRAME]:
        return None
    if not any(got):
        return "silence"
    olds = (at - ring * FRAME for ring in RINGS)
    return "old sound" if any(old >= 0 and got == sent[old : old + FRAME] for old in olds) else "wrong"


holes = []  # [first byte, end, how much of each kind]
for at in range(0, len(sent), STEP):
    if start + at >= 0 and heard[start + at : start + at + STEP] == sent[at : at + STEP]:
        continue
    for i in range(at, min(at + STEP, len(sent)), FRAME):
        k = kind(i)
        if not k:
            continue
        if not holes or i - holes[-1][1] > STEP:
            holes.append([i, i, collections.Counter()])
        holes[-1][1] = i + FRAME
        holes[-1][2][k] += FRAME

# The output holds on to its last, half-filled buffer until more sound comes. So up
# to 50 ms may be missing, but only at the very end.
if holes and holes[-1][1] == len(sent) and ms(len(sent) - holes[-1][0]) <= 50 and not holes[-1][2]["wrong"]:
    print(f"the last {ms(len(sent) - holes[-1][0]):.1f} ms was still on its way")
    holes.pop()
lost = sum(sum(h[2].values()) for h in holes)
wrong = sum(h[2]["wrong"] + h[2]["missing"] for h in holes)
print(f"sent {ms(len(sent)):.0f} ms: {100 - 100 * lost / len(sent):.2f}% bit-identical and in its place")
for first, end, kinds in holes[:12]:
    print(f"  {ms(first):.1f} ms: {', '.join(f'{ms(n):.1f} ms of {k}' for k, n in kinds.items())}")
others = {round(ms(p - start), 1): n for p, n in places.items() if p != start}
if others:
    print(f"  pieces of sound at other moments, by how many ms: {others}")
for first, end, kinds in holes:
    if not kinds["wrong"]:
        continue
    # Say what it is, because this may be hard to repeat.
    runs = []  # [first byte, end, how many samples later or earlier it was sent]
    for at in range(first, end - 8 * FRAME, FRAME):
        got = heard[start + at : start + at + 8 * FRAME]
        there = sent.find(got) if any(got) else at
        moved = "unknown" if there < 0 else (there - at) // FRAME
        if runs and runs[-1][2] == moved:
            runs[-1][1] = at + 8 * FRAME
        else:
            runs.append([at, at + 8 * FRAME, moved])
    for a, b, moved in runs[:20]:
        print(f"    {ms(a):.2f} to {ms(b):.2f} ms: sound from another place, by {moved} samples")
if wrong:
    sys.exit("not the same: some sound was changed, or came at the wrong moment")
if ms(lost) > skipped_ms:
    sys.exit("not the same: too much is missing")
if lost:
    print(f"good: the computer skipped {ms(lost):.1f} ms, and up to {skipped_ms:.0f} ms is fine")
