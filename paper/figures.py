"""Vector illustrations placed by LaTeX. Coordinates and type are in points."""
from reportlab.pdfgen import canvas
from reportlab.lib.colors import HexColor


def figure(a, name, size):
    c = canvas.Canvas(str(a.assets / name), pagesize=size, invariant=True, pageCompression=1)
    c.setAuthor('Leandro Cota')
    c.setCreator('RPJA preprint')
    return c


def label(c, x, y, s, size=8, face='Times-Roman', align='left', color='#151515'):
    c.setFillColor(HexColor(color))
    c.setFont(face, size)
    {'left':c.drawString, 'middle':c.drawCentredString, 'right':c.drawRightString}[align](x,y,s)


def line(c,x,y,u,v,weight=.5,color='#282828'):
    c.setLineWidth(weight)
    c.setStrokeColor(HexColor(color))
    c.line(x,y,u,v)


def rectangle(a):
    c = figure(a, 'rectangle.pdf', (240,113))
    label(c,46,105,'(a) Frequency indices',8.6,'Times-Bold','middle')
    label(c,171,105,'(b) Feasible diagonals',8.6,'Times-Bold','middle')
    step = 10.5
    for y in range(8):
        for x in range(8):
            k = 8*y + x
            left,low = 4+x*step, 14+(7-y)*step
            fill = ('#202020' if k==18 else '#b3c8d2' if k in (9,10,17)
                    else '#d9d9d9' if x==0 or y==0 else '#ffffff')
            c.setFillColor(HexColor(fill))
            c.setStrokeColor(HexColor('#8b8b8b'))
            c.setLineWidth(.34)
            c.rect(left,low,step,step,fill=1,stroke=1)
            if k in (9,10,17,18):
                label(c,left+step/2,low+2.8,str(k),7.5,'Times-Bold','middle',
                      '#ffffff' if k==18 else '#101010')
    label(c,46,3,'Target in black',7.5,'Times-Italic','middle')
    x = lambda n:105+16*n
    c.setFillColor(HexColor('#e6edf1'))
    c.rect(x(2),26,x(6)-x(2),67,fill=1,stroke=0)
    for lo,hi,y,name in [(2,6,75,'a = 2,  b = 4'),(1,7,46,'c = 3,  D = 4')]:
        label(c,x(4),y+6,name,8.3,'Times-Italic','middle')
        line(c,x(lo),y,x(hi),y,1.4)
        for i in (lo,hi):
            c.setFillColor(HexColor('#171717'))
            c.circle(x(i),y,1.8,stroke=0,fill=1)
    for i in (2,6):
        c.setDash(1.4,1.4)
        line(c,x(i),26,x(i),72,.5,'#536977')
        c.setDash()
    line(c,x(0),26,x(8),26)
    for i in range(9):
        line(c,x(i),26,x(i),23)
        label(c,x(i),15,str(i),7.6,'Times-Roman','middle')
    label(c,x(4),3,'Overlap length = 4',7.5,'Times-Italic','middle')
    c.save()
    a.md.append('The four frequencies form the square 9, 10, 17, 18 in an 8 by 8 row-major array. For illustrative lengths 2, 4, 3, 4, the two allowed diagonal intervals are [2,6] and [1,7]. Their overlap has length four.')


def ci_plot(a,series):
    c = figure(a, 'intervals.pdf', (240,110))
    x = lambda v:77+110*(v-1.0)/.9
    label(c,1,100,'Input / baseline',8.4,'Times-Bold')
    label(c,131,100,'Reduction (%)',8.4,'Times-Bold','middle')
    label(c,238,100,'Estimate',8.4,'Times-Bold','right')
    line(c,1,95,238,95)
    for i in range(5):
        t=1+.2*i
        line(c,x(t),16,x(t),92,.32,'#b1b5ba')
        label(c,x(t),5,f'{t:.1f}',7.7,'Times-Roman','middle')
    for j,((_,r),title) in enumerate(zip(series,('Native / PJA','Derived / PJA','Native / M5','Derived / M5'))):
        y=84-j*19
        lo,hi=r['day95']
        assert 1 <= lo <= r['percent'] <= hi <= 1.9
        label(c,1,y-3,title,8.6)
        label(c,238,y-3,f"{r['percent']:.3f}%",8.5,'Times-Roman','right')
        line(c,x(lo),y,x(hi),y,1)
        for v in (lo,hi):line(c,x(v),y-2.5,x(v),y+2.5,.75)
        c.setFillColor(HexColor('#151515'))
        c.setStrokeColor(HexColor('#151515'))
        if j%2:c.rect(x(r['percent'])-1.9,y-1.9,3.8,3.8,fill=1,stroke=1)
        else:c.circle(x(r['percent']),y,2.25,fill=1,stroke=1)
    line(c,1,55.5,238,55.5,.32,'#b1b5ba')
    line(c,77,16,187,16)
    c.save()
    a.md.append('\n'.join(['| Contrast | Reduction | Day interval |','|---|---:|---:|']+
          [f"| {k} | {r['percent']:.4f}% | {r['day95'][0]:.4f}% to {r['day95'][1]:.4f}% |" for k,r in series]))
