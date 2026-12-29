"""svg.py OUT.svg COLUMNS ROWS TITLE FRAME...: draws a terminal as a picture.

A FRAME is what `tmux capture-pane -p -e` prints. With more than one, it takes the one
with the liveliest sound wave.

Every character gets its own place, and blocks, lines and drops of blood are shapes, so
the picture looks the same with any font.
"""
import re
import sys
import unicodedata
from html import escape

# The size of one character, and the space around all of them.
WIDE, HIGH, EDGE = 8.4, 18, 14
NIGHT, BONE = '#140b10', '#f6efe6'
PLAIN = {'ink': BONE, 'paper': NIGHT, 'bold': False, 'line': False}
WAVE = re.compile('[ ▁▂▃▄▅▆▇█▔─]+')


def width(char):
    if char == '\ufe0f' or unicodedata.combining(char):
        return 0
    return 2 if ord(char) >= 0x1f300 else 1


def restyle(style, codes):
    """Follows one escape sequence, such as "0;4" or "38;2;220;31;58"."""
    codes = [int(c or 0) for c in codes.split(';')]
    while codes:
        code = codes.pop(0)
        if code == 0:
            style = PLAIN
        elif code == 1:
            style = {**style, 'bold': True}
        elif code == 4:
            style = {**style, 'line': True}
        elif code in (38, 48):
            colour = '#%02x%02x%02x' % tuple(codes[1:4])
            style = {**style, 'ink' if code == 38 else 'paper': colour}
            del codes[:4]
    return style


def read(path, columns, rows):
    """The screen as rows of (character, style). The second half of a wide one is None."""
    screen, style = [], PLAIN
    with open(path, encoding='utf-8') as f:
        lines = f.read().split('\n')[:rows]
    for line in lines:
        row = []
        for i, part in enumerate(re.split(r'\x1b\[([0-9;]*)m', line)):
            if i % 2:
                style = restyle(style, part)
                continue
            for char in part:
                row += [(char, style), (None, style)][:width(char)]
        screen.append(row[:columns])
    return screen


def liveliness(screen):
    """High bars that differ a lot from each other score best."""
    bars = {}
    for row in screen:
        text = ''.join(char or ' ' for char, _ in row)
        if WAVE.fullmatch(text) and len(text.split()) > 20:
            for x, (char, style) in enumerate(row):
                # The reflection is painted the other way round, in the colour of the paper.
                if char and '▁' <= char <= '█' and style['ink'] not in (NIGHT, BONE):
                    bars[x] = bars.get(x, 0) + ord(char) - 0x2580
    if not bars:
        return 0
    mean = sum(bars.values()) / len(bars)
    return mean + (sum((b - mean) ** 2 for b in bars.values()) / len(bars)) ** .5


def number(x):
    return f'{x:.2f}'.rstrip('0').rstrip('.')


def draw(screen, columns, rows, title):
    paper = screen[0][0][1]['paper']
    border = '#43303a' if paper == NIGHT else '#dccfc0'
    body = []

    def rect(x, y, w, h, colour):
        body.append(f'<rect x="{number(x)}" y="{number(y)}" width="{number(w)}" height="{number(h)}" fill="{colour}"/>')

    def hollow(char, style):
        """A block in the colour of the paper: only what is left of its cell has a colour."""
        return bool(char) and '▁' <= char <= '▇' and style['ink'] == paper != style['paper']

    for r, row in enumerate(screen):
        y = EDGE + r * HIGH
        # The backgrounds, in runs.
        i = 0
        while i < len(row):
            j, colour, skip = i, row[i][1]['paper'], hollow(*row[i])
            while j < len(row) and row[j][1]['paper'] == colour and hollow(*row[j]) == skip:
                j += 1
            if colour != paper and not skip:
                rect(EDGE + i * WIDE, y, (j - i) * WIDE, HIGH, colour)
            i = j
        runs = []
        for i, (char, style) in enumerate(row):
            x, ink = EDGE + i * WIDE, style['ink']
            if char is None:
                continue
            if char == ' ':
                if style['line']:
                    rect(x, y + HIGH - 3.5, WIDE, 1, ink)
            elif '▁' <= char <= '█':
                high = HIGH * (ord(char) - 0x2580) / 8
                if hollow(char, style):
                    rect(x, y, WIDE, HIGH - high, style['paper'])
                else:
                    rect(x, y + HIGH - high, WIDE, high, ink)
            elif char == '▀':
                rect(x, y, WIDE, HIGH / 2, ink)
            elif char == '▔':
                rect(x, y, WIDE, HIGH / 8, ink)
            elif char == '─':
                rect(x, y + HIGH / 2 - .75, WIDE, 1.5, ink)
            elif char == '│':
                rect(x + WIDE / 2 - .6, y, 1.2, HIGH, ink)
            elif char == '❚':
                rect(x + WIDE * .28, y + 4, WIDE * .5, HIGH - 8, ink)
            elif char == '►':
                half = number(HIGH / 2 - 4)
                body.append(f'<path d="M{number(x + 1)} {number(y + 4)}l{number(WIDE)} {half}l-{number(WIDE)} {half}z" fill="{ink}"/>')
            elif char == '🩸':
                body.append(f'<path d="M{number(x + WIDE)} {number(y + 2)}c1.6 3 5 6 5 9a5 4.8 0 0 1-10 0c0-3 3.4-6 5-9z" fill="#dc1f3a"/>')
            else:
                look = (ink, style['bold'])
                if runs and runs[-1][0] == look and runs[-1][1] + len(runs[-1][2]) == i:
                    runs[-1][2].append(char)
                else:
                    runs.append((look, i, [char]))
                if style['line']:
                    rect(x, y + HIGH - 3.5, WIDE, 1, ink)
        for (ink, bold), i, text in runs:
            places = ' '.join(number(EDGE + (i + k) * WIDE) for k in range(len(text)))
            weight = ' font-weight="700"' if bold else ''
            body.append(f'<text x="{places}" y="{number(y + 13)}" fill="{ink}"{weight}>{escape("".join(text))}</text>')

    w, h = columns * WIDE + 2 * EDGE, rows * HIGH + 2 * EDGE
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {number(w)} {number(h)}" width="{number(w)}" height="{number(h)}" role="img"'
        ' font-family="ui-monospace,SFMono-Regular,Menlo,Consolas,\'DejaVu Sans Mono\',monospace" font-size="14">'
        f'<title>{escape(title)}</title>'
        f'<rect x=".5" y=".5" width="{number(w - 1)}" height="{number(h - 1)}" rx="10" fill="{paper}" stroke="{border}"/>'
        + ''.join(body) + '</svg>\n')


def main():
    if len(sys.argv) < 6:
        sys.exit(__doc__)
    out, columns, rows, title = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
    screens = [read(path, columns, rows) for path in sys.argv[5:]]
    with open(out, 'w', encoding='utf-8') as f:
        f.write(draw(max(screens, key=liveliness), columns, rows, title))


if __name__ == '__main__':
    main()
