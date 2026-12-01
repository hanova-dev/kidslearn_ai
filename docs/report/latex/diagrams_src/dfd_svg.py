"""Draw the level 0 and level 1 data flow diagrams (DeMarco-Yourdon notation) as SVG.

Processes are circles, external entities are rectangles, data stores are open
rectangles with an ID cell, and every arrow is a labelled data flow.
Run:  py dfd_svg.py  -> writes dfd_level0.svg and dfd_level1.svg next to this file.
"""
import math, os

HERE = os.path.dirname(os.path.abspath(__file__))
FONT = "Arial, Helvetica, sans-serif"


class Diagram:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.shapes, self.lines, self.labels = [], [], []
        self.nodes = {}

    # ── Nodes ──
    def entity(self, key, x, y, text, w=190, h=70, dup=False):
        self.nodes[key] = ('rect', x, y, w / 2, h / 2)
        s = f'<rect x="{x-w/2}" y="{y-h/2}" width="{w}" height="{h}" fill="#fff" stroke="#000" stroke-width="2.6"/>'
        if dup:
            s += f'<line x1="{x-w/2}" y1="{y+h/2-14}" x2="{x-w/2+14}" y2="{y+h/2}" stroke="#000" stroke-width="2"/>'
        self.shapes.append(s + self.text(x, y, text, 19, bold=True))

    def process(self, key, x, y, num, text, r=74):
        self.nodes[key] = ('circle', x, y, r, r)
        s = f'<circle cx="{x}" cy="{y}" r="{r}" fill="#fff" stroke="#000" stroke-width="2.2"/>'
        s += f'<line x1="{x-r*0.8}" y1="{y-r*0.38}" x2="{x+r*0.8}" y2="{y-r*0.38}" stroke="#000" stroke-width="1.4"/>'
        s += self.text(x, y - r * 0.58, num, 17, bold=True)
        s += self.text(x, y + 10, text, 17)
        self.shapes.append(s)

    def store(self, key, x, y, sid, text, w=250, h=50, dup=False):
        self.nodes[key] = ('rect', x, y, w / 2, h / 2)
        l, t = x - w / 2, y - h / 2
        s = f'<rect x="{l}" y="{t}" width="{w}" height="{h}" fill="#F2F2F2" stroke="none"/>'
        s += f'<path d="M{l+w} {t} H{l} V{t+h} H{l+w}" fill="none" stroke="#000" stroke-width="2.2"/>'
        s += f'<line x1="{l+52}" y1="{t}" x2="{l+52}" y2="{t+h}" stroke="#000" stroke-width="1.6"/>'
        if dup:
            s += f'<line x1="{l+8}" y1="{t}" x2="{l+8}" y2="{t+h}" stroke="#000" stroke-width="1.6"/>'
        s += self.text(l + 30 if not dup else l + 31, y, sid, 17, bold=True)
        s += self.text(l + 52 + (w - 52) / 2, y, text, 17)
        self.shapes.append(s)

    # ── Helpers ──
    def text(self, x, y, txt, size, bold=False, anchor='middle'):
        rows = txt.split('\n')
        out = []
        start = y - (len(rows) - 1) * size * 0.6
        for i, r in enumerate(rows):
            out.append(f'<text x="{x}" y="{start + i*size*1.2}" font-family="{FONT}" font-size="{size}" '
                       f'font-weight="{"bold" if bold else "normal"}" text-anchor="{anchor}" dominant-baseline="middle">{r}</text>')
        return ''.join(out)

    def edge_point(self, key, tx, ty):
        kind, x, y, a, b = self.nodes[key]
        dx, dy = tx - x, ty - y
        if kind == 'circle':
            d = math.hypot(dx, dy) or 1
            return x + dx / d * a, y + dy / d * a
        sx = a / abs(dx) if dx else 1e9
        sy = b / abs(dy) if dy else 1e9
        s = min(sx, sy)
        return x + dx * s, y + dy * s

    # ── Data flows ──
    def flow(self, a, b, label, offset=0, lpos=0.5, ldx=0, ldy=0, via=None, lnorm=0):
        """Arrow from node a to node b. offset shifts it sideways (for flow pairs); via = list of bend points."""
        ax, ay = self.nodes[a][1], self.nodes[a][2]
        bx, by = self.nodes[b][1], self.nodes[b][2]
        pts_mid = via or []
        first_target = pts_mid[0] if pts_mid else (bx, by)
        last_source = pts_mid[-1] if pts_mid else (ax, ay)
        dx, dy = first_target[0] - ax, first_target[1] - ay
        d = math.hypot(dx, dy) or 1
        nx, ny = -dy / d * offset, dx / d * offset
        p1 = self.edge_point(a, first_target[0] + nx, first_target[1] + ny)
        p1 = (p1[0] + nx, p1[1] + ny)
        dx2, dy2 = bx - last_source[0], by - last_source[1]
        d2 = math.hypot(dx2, dy2) or 1
        nx2, ny2 = -dy2 / d2 * offset, dx2 / d2 * offset
        p2 = self.edge_point(b, last_source[0] - nx2, last_source[1] - ny2)
        p2 = (p2[0] + nx2, p2[1] + ny2)
        pts = [p1] + [(x + nx, y + ny) for x, y in pts_mid] + [p2]
        path = 'M' + ' L'.join(f'{x:.1f} {y:.1f}' for x, y in pts)
        self.lines.append(f'<path d="{path}" fill="none" stroke="#000" stroke-width="1.8" marker-end="url(#arr)"/>')
        # label on the longest segment
        segs = list(zip(pts, pts[1:]))
        (sx, sy), (ex, ey) = max(segs, key=lambda s: math.hypot(s[1][0]-s[0][0], s[1][1]-s[0][1]))
        lx, ly = sx + (ex - sx) * lpos + ldx, sy + (ey - sy) * lpos + ldy
        if lnorm:
            sd = math.hypot(ex - sx, ey - sy) or 1
            lx += -(ey - sy) / sd * lnorm
            ly += (ex - sx) / sd * lnorm
        rows = label.split('\n')
        wmax = max(len(r) for r in rows) * 8.6 + 10
        hh = len(rows) * 18 + 6
        self.labels.append(f'<rect x="{lx-wmax/2}" y="{ly-hh/2}" width="{wmax}" height="{hh}" fill="#fff" stroke="none"/>'
                           + self.text(lx, ly, label, 15))

    def svg(self, title=None):
        head = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.w}" height="{self.h}" viewBox="0 0 {self.w} {self.h}">'
                '<defs><marker id="arr" markerWidth="12" markerHeight="10" refX="11" refY="5" orient="auto" markerUnits="userSpaceOnUse">'
                '<path d="M0 0 L12 5 L0 10 Z" fill="#000"/></marker></defs>'
                f'<rect width="{self.w}" height="{self.h}" fill="#fff"/>')
        return head + ''.join(self.lines) + ''.join(self.labels) + ''.join(self.shapes) + '</svg>'


# ── Level 0 (context diagram) ──
d0 = Diagram(1500, 1010)
d0.process('P0', 750, 500, '0', 'KidsLearn AI\napp', r=110)
d0.entity('P', 170, 500, 'Parent')
d0.entity('C', 750, 920, 'Child')
d0.entity('FB', 750, 90, 'Firebase\nAuthentication', w=240, h=80)
d0.entity('GQ', 1330, 500, 'Groq API')
d0.entity('CF', 1300, 150, 'Cloudflare\nWorkers AI', w=220, h=80)
d0.flow('P', 'P0', 'log-in details, child details,\nstory text, approval', offset=-20, lnorm=-48)
d0.flow('P0', 'P', 'story preview, messages', offset=-20, lnorm=-34)
d0.flow('C', 'P0', 'taps,\nreading voice', offset=-20, lnorm=-90)
d0.flow('P0', 'C', 'story, read-aloud voice,\nword colours, stars', offset=-20, lnorm=-140)
d0.flow('P0', 'FB', 'email, password', offset=-20, lnorm=-110)
d0.flow('FB', 'P0', 'user ID', offset=-20, lnorm=-60)
d0.flow('P0', 'GQ', 'story request (no real name),\nrecording + page text', offset=-20, lnorm=-50, lpos=0.64)
d0.flow('GQ', 'P0', 'story JSON, transcript', offset=-20, lnorm=-34)
d0.flow('P0', 'CF', 'picture prompt', offset=20, lnorm=56)
d0.flow('CF', 'P0', 'picture', offset=20, lnorm=46)
open(os.path.join(HERE, 'dfd_level0.svg'), 'w', encoding='utf-8').write(d0.svg())

# ── Level 1 ──
d1 = Diagram(1600, 1180)
d1.entity('P', 130, 360, 'Parent', w=170)
d1.entity('C', 130, 980, 'Child', w=170)
d1.entity('FB', 1470, 110, 'Firebase\nAuthentication', w=220, h=80)
d1.entity('GQ', 1470, 380, 'Groq API', w=200)
d1.entity('CF', 1470, 650, 'Cloudflare\nWorkers AI', w=200, h=80)
d1.entity('GQ2', 1470, 980, 'Groq API', w=200, dup=True)
d1.process('P1', 520, 120, '1.0', 'Manage account\nand children')
d1.process('P2', 520, 380, '2.0', 'Write story')
d1.process('P4', 520, 650, '4.0', 'Preview and\napprove')
d1.process('P5', 520, 980, '5.0', 'Read and\nscore')
d1.process('P3', 1170, 650, '3.0', 'Draw pictures')
d1.store('D1', 900, 240, 'D1', 'Child profiles')
d1.store('D2', 900, 500, 'D2', 'Stories and scenes')
d1.store('D3', 900, 800, 'D3', 'Picture files')
d1.store('D4', 900, 900, 'D4', 'Reading sessions')
d1.store('D1b', 900, 1100, 'D1', 'Child profiles', dup=True)

d1.flow('P', 'P1', 'log-in and\nchild details', ldx=-10, ldy=-6)
d1.flow('P1', 'FB', 'email, password', offset=-12, ldy=-20)
d1.flow('FB', 'P1', 'user ID', offset=-12, ldy=20)
d1.flow('P1', 'D1', 'child profile', ldx=40, ldy=-22)
d1.flow('P', 'P2', 'situation or value,\nfavourite character', ldy=-30)
d1.flow('D1', 'P2', 'name, buddy,\nage group', ldx=-10, ldy=22)
d1.flow('P2', 'GQ', 'story request\n(name hidden)', offset=-12, lpos=0.4, ldy=-36)
d1.flow('GQ', 'P2', 'title, sheet, 12 pages', offset=-12, lpos=0.62, ldy=22)
d1.flow('P2', 'D2', 'draft, pages,\nstatus', ldx=40, ldy=10)
d1.flow('D2', 'P3', 'picture prompts,\ncharacter sheet', offset=-12, ldx=50, ldy=-30)
d1.flow('P3', 'D2', 'picture path', offset=-12, ldx=-20, ldy=22)
d1.flow('P3', 'CF', 'picture prompt', offset=-12, ldy=-20)
d1.flow('CF', 'P3', 'picture', offset=-12, ldy=20)
d1.flow('P3', 'D3', 'picture file', ldx=40, ldy=10)
d1.flow('D2', 'P4', 'story pages', offset=-12, ldx=-20, ldy=-20)
d1.flow('P4', 'D2', 'approved flag', offset=-12, ldx=30, ldy=22)
d1.flow('D3', 'P4', 'pictures', lpos=0.25, ldy=-22)
d1.flow('P4', 'P', 'story preview', offset=-12, ldx=-70, ldy=20)
d1.flow('P', 'P4', 'approve, new\nversion, delete', offset=-12, ldx=85, ldy=-20)
d1.flow('D2', 'P5', 'approved pages', lpos=0.82, ldx=-70, ldy=0)
d1.flow('C', 'P5', 'reading voice', offset=-12, ldy=-20)
d1.flow('P5', 'C', 'word colours,\nread-aloud voice', offset=-12, ldy=30)
d1.flow('P5', 'GQ2', 'recording + page text', offset=-12, lpos=0.7, ldy=-20)
d1.flow('GQ2', 'P5', 'transcript', offset=-12, lpos=0.3, ldy=20)
d1.flow('P5', 'D4', 'session,\nwords read', lpos=0.55, ldy=-26)
d1.flow('P5', 'D1b', 'stars', lpos=0.55, ldy=18)
open(os.path.join(HERE, 'dfd_level1.svg'), 'w', encoding='utf-8').write(d1.svg())
print('written')
