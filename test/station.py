"""station.py PORT SENT.raw [RATE BITS SECONDS]...: a radio station for tests.

Plays noise as FLAC in Ogg, with one song for each RATE BITS SECONDS, and writes
the samples it sends to SENT.raw. Repeats the songs if REPEAT is set. The noise
never repeats within a song, so any missing or changed sample shows.
"""
import os
import random
import socket
import struct
import sys
import time
import zlib

FLIP = bytes(int(f"{i:08b}"[::-1], 2) for i in range(256))


def table(poly, width):
    top = 1 << (width - 1)
    out = []
    for i in range(256):
        r = i << (width - 8)
        for _ in range(8):
            r = (r << 1) ^ (poly if r & top else 0)
        out.append(r & ((1 << width) - 1))
    return out


CRC8, CRC16 = table(0x07, 8), table(0x8005, 16)


def crc8(data):
    c = 0
    for b in data:
        c = CRC8[c ^ b]
    return c


def crc16(data):
    c = 0
    for b in data:
        c = ((c & 0xFF) << 8) ^ CRC16[(c >> 8) ^ b]
    return c


def ogg_crc(data):  # CRC-32 with its bits the other way round, so zlib can do it
    c = zlib.crc32(data.translate(FLIP), 0xFFFFFFFF) ^ 0xFFFFFFFF
    return int(f"{c:032b}"[::-1], 2)


def page(flags, serial, number, packet):
    lacing = b"\xff" * (len(packet) // 255) + bytes([len(packet) % 255])
    head = struct.pack("<4sBBqIII", b"OggS", 0, flags, 0, serial, number, 0)
    head += bytes([len(lacing)]) + lacing
    crc = ogg_crc(head + packet)
    return head[:22] + struct.pack("<I", crc) + head[26:] + packet


def noise(rate, bits, seconds, seed):
    """Quiet noise, little-endian and interleaved."""
    width = bits // 8
    pcm = bytearray(random.Random(seed).randbytes(rate * seconds * 2 * width))
    pcm[width - 1 :: width] = pcm[width - 1 :: width].translate(
        bytes(b >> 4 if b < 128 else (b >> 4) | 0xF0 for b in range(256))
    )
    return bytes(pcm)


def frame(rate, bits, number, pcm):
    """A FLAC frame that holds its samples uncompressed."""
    width = bits // 8
    count = len(pcm) // (2 * width)
    coded = bytes([number]) if number < 128 else chr(number).encode("utf-8")
    head = b"\xff\xf8" + bytes([0x70, 0x10 | (0x08 if bits == 16 else 0x0C)])
    head += coded + struct.pack(">H", count - 1)
    out = bytearray(head + bytes([crc8(head)]))
    for channel in range(2):
        part = bytearray(count * width)
        for b in range(width):  # FLAC wants the high byte first
            part[width - 1 - b :: width] = pcm[channel * width + b :: 2 * width]
        out += b"\x02" + part
    return bytes(out) + struct.pack(">H", crc16(out))


def song(rate, bits, seconds, serial):
    """The samples, and the pages with how long each one plays."""
    pcm = noise(rate, bits, seconds, serial)
    info = struct.pack(">HH", 4096, 4096) + bytes(6)
    info += ((rate << 44) | (1 << 41) | ((bits - 1) << 36)).to_bytes(8, "big") + bytes(16)
    first = b"\x7fFLAC\x01\x00\x00\x01fLaC\x80\x00\x00\x22" + info
    tags = [b"ARTIST=Test", b"TITLE=%d-bit at %d Hz" % (bits, rate)]
    comments = b"\x84\x00\x00\x00" + struct.pack("<II", 0, len(tags))
    comments += b"".join(struct.pack("<I", len(t)) + t for t in tags)
    pages = [(page(2, serial, 0, first) + page(0, serial, 1, comments), 0)]
    size = 4096 * 2 * bits // 8
    for n, at in enumerate(range(0, len(pcm), size)):
        part = pcm[at : at + size]
        pages.append((page(0, serial, n + 2, frame(rate, bits, n, part)), len(part) / (rate * 2 * bits // 8)))
    return pcm, pages


def main():
    port, sent = int(sys.argv[1]), sys.argv[2]
    numbers = [int(x) for x in sys.argv[3:]]
    songs = [song(*numbers[i : i + 3], i + 1) for i in range(0, len(numbers), 3)]
    with open(sent, "wb") as f:
        for pcm, _ in songs:
            f.write(pcm)
    server = socket.create_server(("127.0.0.1", port))
    print("on the air", flush=True)
    client, _ = server.accept()
    client.recv(65536)
    client.sendall(b"HTTP/1.1 200 OK\r\nContent-Type: application/ogg\r\nConnection: close\r\n\r\n")
    start, sounded = time.monotonic(), 0.0
    try:
        while True:
            for _, pages in songs:
                for data, seconds in pages:
                    client.sendall(data)
                    sounded += seconds
                    # Four seconds ahead, and then as fast as it plays.
                    time.sleep(max(0, start + sounded - 4 - time.monotonic()))
            if not os.environ.get("REPEAT"):
                break
        time.sleep(30)  # silence, but no hang-up
    except OSError:
        pass


main()
