"""Box and line diagram of KidsLearn AI (informal architecture sketch), drawn as SVG."""
import os
from dfd_svg import Diagram, HERE

d = Diagram(1500, 760)
# ── Container for the app on the phone ──
d.shapes.append('<rect x="250" y="40" width="950" height="690" rx="14" fill="none" stroke="#000" stroke-width="2.6"/>'
                + d.text(725, 70, 'Android phone: KidsLearn AI app', 20, bold=True))
# ── Boxes ──
d.entity('P', 110, 260, 'Parent', w=150)
d.entity('C', 110, 590, 'Child', w=150)
d.entity('PS', 430, 260, 'Parent screens\n(log in, gate, create,\npreview, library)', w=250, h=100)
d.entity('CS', 430, 590, "Child screens\n(who's reading, path map,\nviewer, Reader Mode)", w=250, h=100)
d.entity('SE', 760, 260, 'Story engine\n(write, draw, save)', w=230, h=80)
d.entity('RE', 760, 590, 'Reading engine\n(record, text,\nPhoneticScorer)', w=230, h=100)
d.entity('DB', 760, 425, 'SQLite database\nand picture files', w=230, h=80)
d.entity('DEV', 1060, 590, 'Phone voice and\nspeech recogniser', w=230, h=80)
d.entity('FB', 1370, 130, 'Firebase\nAuthentication', w=200, h=80)
d.entity('CF', 1370, 260, 'Cloudflare\nWorkers AI', w=200, h=80)
d.entity('GQ', 1370, 425, 'Groq API\n(story text,\nWhisper)', w=200, h=100)


def link(a, b, via=None, end=None, start=None):
    ax, ay = d.nodes[a][1], d.nodes[a][2]
    bx, by = d.nodes[b][1], d.nodes[b][2]
    pts_mid = via or []
    p1 = start or d.edge_point(a, *(pts_mid[0] if pts_mid else (bx, by)))
    p2 = end or d.edge_point(b, *(pts_mid[-1] if pts_mid else (ax, ay)))
    pts = [p1] + pts_mid + [p2]
    d.lines.append('<path d="M' + ' L'.join(f'{x:.1f} {y:.1f}' for x, y in pts)
                   + '" fill="none" stroke="#000" stroke-width="2"/>')


link('P', 'PS')
link('C', 'CS')
link('PS', 'SE')
link('CS', 'RE')
link('SE', 'DB')
link('RE', 'DB')
link('RE', 'DEV')
link('PS', 'FB', via=[(430, 130)])
link('SE', 'CF')
link('SE', 'GQ', via=[(1100, 260), (1100, 405)], end=(1270, 405))
link('RE', 'GQ', start=(875, 560), via=[(900, 560), (900, 450), (1150, 450)], end=(1270, 450))
open(os.path.join(HERE, 'boxline.svg'), 'w', encoding='utf-8').write(d.svg())
print('boxline written')
