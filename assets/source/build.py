#!/usr/bin/env python3
"""Build and check the Vamplifier artwork. Run from any directory with Python 3.10+."""
from pathlib import Path
from collections import Counter
import argparse
import io
import math
import re
import struct
import zipfile
import xml.etree.ElementTree as ET

from PIL import Image, ImageDraw, ImageFont, ImageChops, PngImagePlugin
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
import resvg_py

SOURCE = Path(__file__).resolve().parent
ROOT = SOURCE.parent
FONT = SOURCE / 'Rubik-Bold.ttf'
PALETTE = [
    ('Blood red', '#DC1F3A', 'Fang V, lettering, signal bars and the four letters “bite”'),
    ('Purple', '#9355C8', 'Peak caps on light backgrounds'),
    ('Lavender', '#D4ABE9', 'Optional accent within dark shapes or on dark surfaces'),
    ('Green', '#289A4E', 'Optional small accent'),
    ('Yellow', '#FBDF3E', 'Peak caps on dark backgrounds only'),
    ('Night', '#140B10', 'Dark tiles, dark artwork and text on light surfaces'),
    ('Bone', '#F6EFE6', 'Light surfaces and text on dark surfaces'),
    ('Dark red on dark', '#7A1528', 'Wave reflection on dark backgrounds'),
    ('Dark red on light', '#8F1A2C', 'Wave reflection on light backgrounds'),
]
RED, PURPLE, LAVENDER, GREEN, YELLOW, NIGHT, BONE, DIM, DEEP = [p[1] for p in PALETTE]
TAG = 'Maximize your biterate.'
SUB = 'Hi-fi internet radio. Lossless only.'
BLACK, WHITE = '#000000', '#FFFFFF'
FACE = TTFont(FONT)
GLYPHS = FACE.getGlyphSet()
MAP = FACE.getBestCmap()
UPM = FACE['head'].unitsPerEm
MASTERS = ('mark','mark-small','wordmark','lockup-horizontal')
V = {n:(SOURCE/'masters'/f'{n}.svg').read_text() for n in MASTERS}

def svg(w,h,body):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">\n{body}\n</svg>\n'

def dim(s):
    return tuple(map(int, ET.fromstring(s).get('viewBox').split()[2:]))

def place(s,x,y,width):
    scale = width / dim(s)[0]
    content = s.split('>',1)[1].rsplit('</svg>',1)[0]
    return f'<g transform="translate({x} {y}) scale({scale})">{content}</g>'

def rect(x,y,w,h,color,r=0):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{color}"/>'

def render(s,width=None):
    if width is None:
        width = dim(s)[0]
    data = resvg_py.svg_to_bytes(svg_string=s,width=width,skip_system_fonts=True)
    return Image.open(io.BytesIO(data)).convert('RGBA')

# Genuine tight bounds. The mark extends from (52,41) to (460,471) on its grid.
V['lockup-stacked'] = svg(5628,3340,place(V['mark'],1454,-217.8125,2720)
                         + place(V['wordmark'],0,2503,5628))
for key in ('mark','wordmark','lockup-horizontal'):
    for suffix,col in [('black',BLACK),('white',WHITE)]:
        V[key+'-'+suffix] = V[key].replace(RED,col)
V['symbolic'] = V['mark-small'].replace(RED,BLACK)

def centered(size,frac):
    mark = V['mark-small' if size<=32 else 'mark']
    side = size*frac
    inset = (size-side)/2
    return place(mark,inset,inset,side)

V['background'] = svg(1024,1024,rect(0,0,1024,1024,NIGHT))
V['foreground'] = svg(1024,1024,centered(1024,.75))

def tile(n,style):
    if style=='bare':
        return V['mark-small' if n<=32 else 'mark']
    if style=='mac':
        pad = 1 if n==16 else 100*n/1024
        bg = rect(pad,pad,n-2*pad,n-2*pad,NIGHT,185*n/1024)
        scale = .75 if n>32 else .6875
    elif style=='rounded':
        bg = rect(0,0,n,n,NIGHT,n*.22)
        scale = .88 if n>32 else 1-4/n
    else:
        bg = rect(0,0,n,n,NIGHT)
        scale = {'apple':.865,'avatar':.85,'mask':.72}[style]
    if n==16:
        # Fit the six bars of the approved small master to six device
        # columns. This preserves one full pixel of air between neighbours.
        half = ET.fromstring(V['mark-small']).find('.//{*}path').get('d')
        bars = ['M'+d for d in half.split('M') if d]
        body = ''
        for x,start,span,d in zip([2,4,6],[0,3,5.875],[2,2,1.125],bars):
            body += f'<path transform="translate({x} 2) scale({1/span} .75) translate({-start} 0)" d="{d}"/>'
        return svg(n,n,bg+f'<g fill="{RED}">{body}<g transform="translate(16 0) scale(-1 1)">{body}</g></g>')
    return svg(n,n,bg+centered(n,scale))

# All generated lettering is outlined. The colour split preserves the full string.
def lettering(string,cx,baseline,size,ink):
    scale = size/UPM
    glyphs = [MAP[ord(c)] for c in string]
    advances = [GLYPHS[g].width for g in glyphs]
    x = -sum(advances)/2
    paths = []
    for i,(name,advance) in enumerate(zip(glyphs,advances)):
        pen = SVGPathPen(GLYPHS)
        GLYPHS[name].draw(pen)
        color = RED if string==TAG and string.index('bite')<=i<string.index('bite')+4 else ink
        if pen.getCommands():
            paths.append(f'<path fill="{color}" transform="translate({x} 0)" d="{pen.getCommands()}"/>')
        x += advance
    return f'<g transform="translate({cx} {baseline}) scale({scale} {-scale})">'+''.join(paths)+'</g>'

def wave(w,base,peak,half,light):
    # Mirror a modulated envelope and give a few local maxima a detached cap.
    step = w/(2*half+1)
    bw = 2*round(step*.28)
    heights = []
    for i in range(half+2):
        t = i/half
        envelope = .13+.87*math.exp(-3.3*t)+.34*math.exp(-((t-.44)/.108)**2)+.18*math.exp(-((t-.78)/.065)**2)
        mod = .5+.21*math.cos(1.71*i)+.18*math.cos(.61*i)+.11*math.cos(3.12*i)
        heights.append(round(peak*(.055+.945*envelope*mod)))
    parts = []
    last = -10
    for i in range(half+1):
        h = heights[i]
        cap = i-last>=5 and h>=heights[i+1] and (i==0 or h>heights[i-1]) and h>peak*.19
        if cap:
            last=i
        for sign in ([1,-1] if i else [1]):
            x = w//2+sign*round(i*step)-bw//2
            parts += [rect(x,base-h,bw,h,RED),rect(x,base+round(step*.45),bw,round(.43*h),DEEP if light else DIM)]
            if cap:
                parts.append(rect(x,base-h-round(step*.85),bw,max(4,round(step*.32)),PURPLE if light else YELLOW))
    return ''.join(parts)

# Dimensions, lockup position, baseline and type size pairs, signal parameters
ART = {
    'light':(2560,640,1740,48,400,91,None,None,558,106,65),
    'dark': (2560,640,1740,48,400,91,None,None,558,106,65),
    'social':(1280,640,1020,96,350,60,413,31,570,106,55),
    'og':(1200,630,950,99,340,56,404,30,560,106,52),
}

def artwork(kind,signal=True):
    w,h,lw,top,y,pt,y2,pt2,base,peak,half = ART[kind]
    light = kind=='light'
    ink = NIGHT if light else BONE
    body = rect(0,0,w,h,NIGHT) if y2 and signal else ''
    body += place(V['lockup-horizontal'],(w-lw)/2,top,lw)
    body += lettering(TAG,w/2,y,pt,ink)
    if y2:
        body += lettering(SUB,w/2,y2,pt2,ink)
    if signal:
        body += wave(w,base,peak,half,light)
    return svg(w,h,body)

# Each row specifies output path, pixel dimensions or container entries,
# source recipe, purpose and whether any uncovered pixels are required.
FILES = {}
def add(path,size,kind,usage,alpha=True):
    assert path not in FILES
    FILES[path] = (size,kind,usage,alpha)

for k,desc,width in [('mark','Fang V',1024),('wordmark','Outlined name',2000),
                     ('lockup-horizontal','Horizontal logo',2400),('lockup-stacked','Stacked logo',1600)]:
    variants = [''] if k=='lockup-stacked' else ['','-black','-white']
    if k=='mark':
        add('logo/mark-small.svg',(16,16),'mark-small','Small mark up to 32 px')
    for ext in ('svg','png'):
        for suffix in variants if ext=='svg' or k=='mark' else ['']:
            name=k+suffix
            w,h=dim(V[name])
            size=(w,h) if ext=='svg' else (width,math.ceil(width*h/w))
            add(f'logo/{name}.{ext}',size,name,desc+suffix.replace('-',' in '))

for theme in ('light','dark'):
    add(f'github/readme-banner-{theme}.png',(2560,640),theme,f'GitHub README in {theme} mode')
add('github/social-preview.png',(1280,640),'social','Repository social preview',False)
add('github/avatar.png',(1024,1024),'avatar','Round profile crop',False)
add('web/favicon.svg',(16,16),'mark-small','Vector tab icon')
add('web/favicon.ico',(16,32,48),'bare','Multi-size tab icon')
add('web/apple-touch-icon.png',(180,180),'apple','Apple home screen',False)
for n in (192,512):
    add(f'web/icon-{n}.png',(n,n),'rounded','Web app icon')
add('web/icon-maskable-512.png',(512,512),'mask','Maskable web app icon',False)
add('web/og-image.png',(1200,630),'og','Open Graph preview',False)
add('macos/icon-1024.png',(1024,1024),'mac','Full macOS tile')
ICONSET = {}
for point,small,retina in [(16,'icp4','ic11'),(32,'icp5','ic12'),(128,'ic07','ic13'),
                           (256,'ic08','ic14'),(512,'ic09','ic10')]:
    for density,code in [(1,small),(2,retina)]:
        name = f'macos/Vamplifier.iconset/icon_{point}x{point}'+('@2x' if density==2 else '')+'.png'
        ICONSET[code] = (name,point,density)
        add(name,(point*density,)*2,'mac',f'{point} pt macOS icon at {density}×')
add('macos/Vamplifier.icns',tuple(v[1]*v[2] for v in ICONSET.values()),'icns','macOS app bundle')
for part in ['background','foreground']:
    add(f'macos/layers/{part}.svg',(1024,1024),part,'Icon Composer '+part,part=='foreground')
add('windows/vamplifier.ico',(16,24,32,48,64,256),'rounded','Windows application icon')
for n in (16,22,24,32,48,64,128,256,512):
    add(f'linux/hicolor/{n}x{n}/apps/vamplifier.png',(n,n),'bare','Linux hicolor app icon')
add('linux/hicolor/scalable/apps/vamplifier.svg',(512,512),'mark','Scalable Linux app icon')
add('linux/hicolor/symbolic/apps/vamplifier-symbolic.svg',(16,16),'symbolic','Monochrome Linux icon')
COUNTS = {'logo':17,'github':4,'web':7,'macos':14,'windows':1,'linux':11}

def raster(kind,width):
    if kind in ART:
        return render(artwork(kind))
    if kind in V:
        return render(V[kind],width)
    return render(tile(width,kind),width)

def ico(sizes,style):
    # Write each resolution directly to avoid implicit resizing by ICO encoders.
    header = struct.pack('<HHH',0,1,len(sizes))
    payload = b''
    for n in sizes:
        stream = io.BytesIO()
        raster(style,n).save(stream,format='PNG')
        block = stream.getvalue()
        offset = 6+16*len(sizes)+len(payload)
        header += struct.pack('<BBBBHHII',n%256,n%256,0,0,1,32,len(block),offset)
        payload += block
    return header+payload

def icns():
    chunks = []
    def chunk(code,data):
        chunks.append(struct.pack('>4sI',code.encode(),len(data)+8)+data)
    for code,(path,pt,scale) in ICONSET.items():
        # Classic RGB planes and a separate alpha mask at 16/32 pt 1x.
        # Literal runs of at most 128 bytes are valid ICNS RLE packets.
        if scale==1 and pt in (16,32):
            with Image.open(ROOT/path) as im:
                planes=[band.tobytes() for band in im.convert('RGBA').split()]
            data=b''.join(bytes([len(c)-1])+c for plane in planes[:3]
                          for j in range(0,len(plane),128) for c in [plane[j:j+128]])
            chunk('is32' if pt==16 else 'il32',data)
            chunk('s8mk' if pt==16 else 'l8mk',planes[3])
        else:
            chunk(code,(ROOT/path).read_bytes())
    records = b''.join(chunks)
    return struct.pack('>4sI',b'icns',len(records)+8)+records

def export():
    for path,(size,key,_,alpha) in FILES.items():
        p=ROOT/path
        p.parent.mkdir(exist_ok=True,parents=True)
        if p.suffix=='.svg':
            p.write_text(V[key])
        elif p.suffix=='.ico':
            p.write_bytes(ico(size,key))
        elif p.suffix=='.icns':
            p.write_bytes(icns())
        else:
            im = raster(key,size[0])
            metadata = PngImagePlugin.PngInfo()
            if key in ART:
                metadata.add_text('Tagline',TAG)
                if key in ('social','og'):
                    metadata.add_text('Description',SUB)
            if not alpha:
                assert im.getchannel('A').getextrema()==(255,255)
                im=im.convert('RGB')
            im.save(p,pnginfo=metadata,compress_level=9)
            assert im.size==size,(path,im.size,size)


def validate_svg(p):
    data = p.read_text()
    assert not re.search(r'<!|url\s*\(|href|data:|<\?',data,re.I),p
    doc=ET.fromstring(data)
    colors={v for _,v,_ in PALETTE}
    if '-black.' in p.name or '-symbolic.' in p.name:
        colors={BLACK}
    elif '-white.' in p.name:
        colors={WHITE}
    for node in doc.iter():
        assert node.tag in {'{http://www.w3.org/2000/svg}'+t for t in ('svg','path','g','rect')},p
        for key,v in node.attrib.items():
            assert key in ('width','height','viewBox','x','y','rx','d','transform','fill','stroke'),p
            if key in ('fill','stroke'):
                assert v in colors,(p,v)
    assert dim(data)==(int(doc.get('width')),int(doc.get('height')))
    assert doc.get('viewBox').startswith('0 0 ')
    return data

def verify_image(im,size,alpha,label):
    im.load()
    assert im.size==size,(label,im.size,size)
    if alpha:
        assert 'A' in im.getbands(),label
    a=im.convert('RGBA').getchannel('A')
    assert a.getextrema()==((0,255) if alpha else (255,255)),(label,a.getextrema())

def same(im,ref,path):
    assert im.size==ref.size and im.convert('RGBA').tobytes()==ref.convert('RGBA').tobytes(),path

def check():
    if not __debug__:
        raise RuntimeError('Run without -O to enable verification')
    actual={p.relative_to(ROOT).as_posix() for key in COUNTS for p in (ROOT/key).rglob('*')
            if p.is_file() and not p.name.startswith('.')}
    assert actual==set(FILES),(actual^set(FILES))
    assert Counter(f.split('/')[0] for f in actual)==COUNTS and len(actual)==54
    assert TAG=='Maximize your biterate.' and SUB=='Hi-fi internet radio. Lossless only.'
    assert 'SIL OPEN FONT LICENSE Version 1.1' in (SOURCE/'OFL.txt').read_text()
    assert FACE['OS/2'].usWeightClass==700
    for name in MASTERS:
        assert validate_svg(SOURCE/'masters'/f'{name}.svg')==V[name]
    counts=Counter()
    for path,(size,key,_,alpha) in FILES.items():
        p=ROOT/path
        counts[p.suffix]+=1
        counts['alpha' if alpha else 'solid']+=1
        if p.suffix=='.svg':
            s=validate_svg(p)
            assert dim(s)==size and s==V[key],path
            verify_image(render(s),size,alpha,path)
        elif p.suffix=='.ico':
            with Image.open(p) as container:
                assert container.format=='ICO'
                assert container.ico.sizes()=={(n,n) for n in size} and len(container.ico.entry)==len(size)
                for n in size:
                    frame=container.ico.getimage((n,n))
                    verify_image(frame,(n,n),True,path)
                    same(frame,raster(key,n),path)
            print(path, size)
        elif p.suffix=='.icns':
            with Image.open(p) as container:
                assert container.format=='ICNS'
                assert sorted(container.info['sizes'])==sorted((n,n,d) for _,n,d in ICONSET.values())
                for source,n,d in ICONSET.values():
                    frame=container.icns.getimage((n,n,d))
                    verify_image(frame,(n*d,n*d),True,path)
                    with Image.open(ROOT/source) as icon:
                        same(frame,icon,source)
            print(path, size)
        else:
            with Image.open(p) as im:
                assert im.format=='PNG'
                verify_image(im,size,alpha,path)
                same(im,raster(key,size[0]),path)
                if key=='mac' and size[0]==1024:
                    assert im.getbbox()==(100,100,924,924)
                if key in ('mask','avatar'):
                    n=size[0]
                    radius=n*(.4 if key=='mask' else .5)
                    # Compare all ink, including partially covered pixels, to the safe circle.
                    diff=ImageChops.difference(im.convert('RGB'),Image.new('RGB',size,NIGHT)).split()[0]
                    assert all((abs(x-n/2+.5)+.5)**2+(abs(y-n/2+.5)+.5)**2<=radius**2
                               for y in range(n) for x in range(n) if diff.getpixel((x,y))),path
                if key in ('wordmark','lockup-stacked','lockup-horizontal'):
                    assert im.getbbox()==(0,0,*size)
                if key in ART:
                    assert im.info['Tagline']=='Maximize your biterate.'
                    y,pt=ART[key][4:6]
                    ink=NIGHT if key=='light' else BONE
                    colors={c[:3] for _,c in im.crop((0,int(y-.8*pt),size[0],y)).getcolors(1000000)}
                    rgb=lambda h:tuple(bytes.fromhex(h[1:]))
                    assert {rgb(RED),rgb(ink)}<=colors
                    peak,reflection=(PURPLE,DEEP) if key=='light' else (YELLOW,DIM)
                    signal={c[:3] for _,c in im.crop((0,y+int(.3*pt),*size)).getcolors(1000000)}
                    assert {rgb(peak),rgb(reflection),rgb(RED)}<=signal
                    if key in ('og','social'):
                        assert im.info['Description']==SUB and p.stat().st_size<1_000_000
                        l,t,r,b=render(artwork(key,False)).getbbox()
                        safe=min(l,t,size[0]-r,size[1]-b)
                        assert safe>=80
                        print(path,p.stat().st_size,'bytes, smallest content inset',safe)
    print(dict(counts))
    return counts

def display_size(path):
    size=FILES[path][0]
    if path.endswith('.ico'):
        return ', '.join(map(str,size))+' px'
    if path.endswith('.icns'):
        return '16, 32, 128, 256, 512 pt at 1× and 2×'
    return f'{size[0]} × {size[1]}'+(' viewBox' if path.endswith('.svg') else ' px')

def preview(path):
    p=ROOT/path
    if path.endswith('.svg'):
        return render(p.read_text(),720)
    with Image.open(p) as im:
        im.load()
        return im.convert('RGBA')


def contact():
    # Spans are twelfths of the row. Shared file labels sit above paired samples.
    groups=[]
    def group(title,lines):
        groups.append((title,lines))
    def rows(paths,cols,height):
        return [(height,paths[j:j+cols]) for j in range(0,len(paths),cols)]
    take=lambda folder:[p for p in FILES if p.startswith(folder+'/')]
    logos=take('logo')
    group('Logo', rows(logos[:4],4,220)+rows(logos[4:7],3,220)+rows(logos[7:11],2,184)
          +rows(logos[11:15],2,184)+[(250,logos[15:])])
    gh=take('github')
    group('GitHub',[(344,[gh[0]]),(344,[gh[1]]),(328,gh[2:])])
    web=take('web')
    group('Web',[(224,web[:4]),(272,web[4:])])
    mac=take('macos')
    group('macOS',[(240,[mac[0]]+mac[11:])]+rows(mac[1:11],5,214))
    group('Windows',[(210,take('windows'))])
    linux=take('linux')
    group('Linux',rows(linux[:9],3,199)+[(216,linux[9:])])
    names=[p for _,lines in groups for _,row in lines for p in row]
    assert len(names)==54 and set(names)==set(FILES)
    w=2400
    margin=60
    gap=24
    top=163
    height=top+sum(97+sum(h for h,_ in lines) for _,lines in groups)+49
    page=Image.new('RGB',(w,height),NIGHT)
    draw=ImageDraw.Draw(page)
    def label(x,y,txt,size,ink=BONE,anchor='lm',maxw=None):
        f=ImageFont.truetype(str(FONT),size)
        if maxw and f.getlength(txt)>maxw:
            f=ImageFont.truetype(str(FONT),int(size*maxw/f.getlength(txt)))
        draw.text((x,y),txt,fill=ink,font=f,anchor=anchor)
    brand=render(V['lockup-horizontal'],530)
    page.paste(brand,(margin,43),brand)
    label(w-margin,65,'Fang V    /    54 assets',36,anchor='rm')
    label(w-margin,111,'Light and dark samples     •     Multi-size icons shown at their largest size',23,anchor='rm')
    y=top
    for i,(title,lines) in enumerate(groups,1):
        draw.line((margin,y,w-margin,y),fill=DIM,width=3)
        label(margin,y+48,f'{i:02}',33,RED)
        label(margin+68,y+48,title,41)
        label(w-margin,y+48,f'{sum(len(line) for _,line in lines):02} files' if len(lines)>1 else '01 file',23,anchor='rm')
        y+=97
        for h,line in lines:
            cw=(w-2*margin+gap)//len(line)-gap
            for j,path in enumerate(line):
                x=margin+j*(cw+gap)
                ph=h-64
                sw=cw//2
                name=path.split('/',1)[1]
                if name.startswith('Vamplifier.iconset/'):
                    name=name.split('/')[-1]
                label(x,y+15,name,24,maxw=cw-12)
                sample=preview(path)
                ratio=min((sw-40)/sample.width,(ph-30)/sample.height)
                transformed=sample.resize((round(sample.width*ratio),round(sample.height*ratio)),
                                          Image.Resampling.NEAREST if ratio>1 else Image.Resampling.LANCZOS)
                for k,surface in enumerate([BONE,'#0D1117']):
                    x0=x+k*sw
                    y0=y+40
                    draw.rectangle((x0,y0,x0+sw-1,y0+ph-1),fill=surface)
                    page.paste(transformed,(x0+(sw-transformed.width)//2,y0+(ph-transformed.height)//2),transformed)
            y+=h
    page.save(ROOT/'contact-sheet.png')
    return page.size

def documentation(sheet_size):
    md = [
        '# Vamplifier · Fang V','',
        'The six bars form a V with two long inner fangs. Use the full mark above 32 px and the simplified mark at 32 px or smaller. Keep the gaps open. The colour mark works on white, Bone, Night and GitHub dark (#0D1117).','',
        'The name uses custom outlines from **Rubik Bold** (weight 700). The P, F and R have extended stems. The included unmodified font is distributed under the [SIL Open Font License 1.1](source/OFL.txt). The SVG files need no installed font.','',
        '## Palette','', '| Colour | Hex | Use |','|---|---|---|',
        *[f'| {name} | `{col}` | {use} |' for name,col,use in PALETTE],'',
        'Pure black and white are reserved for monochrome variants. The symbolic icon uses black. The approved mark uses Blood red alone.','',
        '## GitHub README','',
        'The root README uses both transparent banners straight from `assets/github/`, so there is no copy to keep up to date. This is the snippet. The fallback uses the light banner.','',
        '```html','<picture>',
        '  <source media="(prefers-color-scheme: dark)" srcset="assets/github/readme-banner-dark.png">',
        '  <source media="(prefers-color-scheme: light)" srcset="assets/github/readme-banner-light.png">',
        '  <img src="assets/github/readme-banner-light.png" width="800" alt="Vamplifier. Maximize your biterate.">',
        '</picture>','```','',
        'The four letters “bite” in “biterate” are red in both themes. The pun is intentional. The dark banner uses yellow peaks and the light banner uses purple.','',
        '## Asset index','',
        'Each SVG size describes its scalable coordinate system. ICO dimensions are square pixel sizes. The ICNS contains both standard and double resolution entries for each point size. The [contact sheet](contact-sheet.png) shows Bone on the left and GitHub dark on the right. Transparent samples keep their original colours, including white on Bone and black on dark.','']
    for group in COUNTS:
        md.extend([f'### {group}/','', '| File | Size | Background | Use |','|---|---|---|---|'])
        for path,(_,_,usage,alpha) in FILES.items():
            if path.startswith(group+'/'):
                short=path.split('/',1)[1]
                md.append(f'| [{short}]({path}) | {display_size(path)} | {"Transparent" if alpha else "Night"} | {usage} |')
        md.append('')
    md.extend(['## Rebuild and verification','',
        'Use Python 3.10 or later in a virtual environment. From the unpacked folder run','',
        '```sh','python3 -m pip install Pillow fonttools resvg-py',
        'python3 source/build.py','python3 source/build.py --check','```','',
        'The build overwrites generated files here and writes `vamplifier-assets.zip` beside this folder. Use `--check` to validate existing files without writing. Use `--no-zip` to rebuild without packaging. The four SVG masters, font and licence are inputs. The horizontal lockup is an independent approved master. Keep it in sync when replacing the mark or the name.','',
        'The script uses resvg for SVG rendering and FontTools for text outlines. It builds each ICO frame directly and assembles the ICNS from the iconset. The two smallest standard-resolution ICNS entries use separate RGB and alpha planes. The 16 px tile aligns all six bars to the pixel grid. The macOS 1024 px tile is 824 px wide with a 185 px radius. Icon Composer receives separate square layers.','',
        '## Supporting files','', '| Path | Size | Use |','|---|---|---|'])
    for p,purpose in extras().items():
        if p=='README.md':
            size='Markdown'
        elif p=='contact-sheet.png':
            size=' × '.join(map(str,sheet_size))+' px'
        else:
            size=f'{(ROOT/p).stat().st_size:,} bytes'
        md.append(f'| [{p}]({p}) | {size} | {purpose} |')
    (ROOT/'README.md').write_text('\n'.join(md)+'\n',encoding='utf-8')

def extras():
    return {'README.md':'Usage and file inventory','contact-sheet.png':'Paired light and dark previews',
            'source/build.py':'Build, verification and ZIP creation',
            'source/Rubik-Bold.ttf':'Openly licensed font','source/OFL.txt':'Font copyright and licence',
            **{f'source/masters/{k}.svg':'Approved '+k+' master' for k in MASTERS}}

def verify_support():
    md=(ROOT/'README.md').read_text(encoding='utf-8')
    for p in [*FILES,*extras()]:
        assert (ROOT/p).is_file() and f']({p})' in md,p
    with Image.open(ROOT/'contact-sheet.png') as im:
        im.load()
        assert im.width==2400 and im.height>4000

def package():
    dest=ROOT.parent/'vamplifier-assets.zip'
    members=['vamplifier-assets/'+k for k in [*FILES,*extras()]]
    with zipfile.ZipFile(dest,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=9) as z:
        for member in members:
            z.write(ROOT/member.split('/',1)[1],member)
    with zipfile.ZipFile(dest) as z:
        assert z.namelist()==members and z.testzip() is None
        for name in members:
            assert z.read(name)==(ROOT/name.split('/',1)[1]).read_bytes()
    print(dest,len(members),'files,',dest.stat().st_size,'bytes')

if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--check',action='store_true',help='Only verify existing exports')
    cli.add_argument('--no-zip',action='store_true',help='Omit the ZIP')
    args=cli.parse_args()
    if not args.check:
        export()
    check()
    if not args.check:
        documentation(contact())
    verify_support()
    if not (args.check or args.no_zip):
        package()

