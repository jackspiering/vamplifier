"""compare.py SENT HEARD RATE BITS [HEARD_BITS]: is every sample we sent in the recording, in order?

Walks through the sent audio in 10 ms blocks. Each block must follow directly
after the previous one in the recording. If it doesn't, look for it further on.
"""
import sys

sent = open(sys.argv[1], "rb").read()
heard = open(sys.argv[2], "rb").read()
rate, bits = int(sys.argv[3]), int(sys.argv[4])
if len(sys.argv) > 5 and sys.argv[5] == "24" and bits == 16:
    wide = bytearray(len(sent) // 2 * 3)  # the same samples, written as 24-bit
    wide[1::3], wide[2::3] = sent[0::2], sent[1::2]
    sent, bits = bytes(wide), 24
block = bits // 8 * 2 * (rate // 100)


def ms(n):
    return n * 10 / block


pos = None
same = lost = 0
events = []
for at in range(0, len(sent) - block + 1, block):
    want = sent[at : at + block]
    if pos is not None and heard[pos : pos + block] == want:
        same += block
        pos += block
        continue
    if not want.strip(b"\0"):  # digital silence can't be located
        same += block
        pos = None if pos is None else pos + block
        continue
    start = pos or 0
    hit = heard.find(want, start, None if pos is None else start + 300 * block)
    if hit < 0:
        lost += block
        if not events or events[-1][0] != "lost" or events[-1][2] != at:
            events.append(["lost", at, at])
        events[-1][2] = at + block
        continue
    if pos is not None:
        events.append(["gap", at, hit - pos, not heard[pos:hit].strip(b"\0")])
    same += block
    pos = hit + block

total = len(sent) // block * block
print(f"sent {ms(total):.0f} ms: {100 * same / max(1, total):.2f}% bit-identical, {ms(lost):.0f} ms not found")
for kind, at, n, *silent in events[:12]:
    if kind == "lost":
        print(f"  {ms(at):.0f} ms: next {ms(n - at):.0f} ms not found")
    else:
        print(f"  {ms(at):.0f} ms: {ms(n):.1f} ms of {'silence' if silent[0] else 'other sound'} in between")

# The output holds on to its last, half-filled buffer until more sound comes. So up
# to 50 ms may be missing, but only at the very end.
at_end = len(events) == 1 and events[0][0] == "lost" and events[0][2] == total and lost <= 5 * block
if not total or (events and not at_end):
    sys.exit("not the same")
