from layout import L,R,A,ink,quiet,gray,teal,pale,fill,sw
def rectangle(a):
    top=a.y-2
    s=12.4
    x0=L+6
    a.text(x0,top-9,'A    Interior frequencies',8.7,'SB',teal)
    for j in range(8):
        for i in range(8):
            z=8*j+i
            col=teal if z==18 else '#B3D7D1' if z in (9,10,17) else '#D6DDE3' if not i or not j else '#EFF3F6'
            x=x0+i*s;y=top-17-(j+1)*s
            a.box(x,y,s-.85,s-.85,col)
            if z in (9,10,17,18):a.text(x+s*.46,y+3.8,str(z),6.1,'SB',ink if z!=18 else '#FFFFFF','center')
    a.text(x0+110,top-32,'9, 10, 17',9,'SB')
    a.text(x0+110,top-45,'earlier nonzeros',8.3,'S',quiet)
    a.text(x0+110,top-67,'18',9,'SB',teal)
    a.text(x0+110,top-80,'sign to code',8.3,'S',quiet)
    a.text(x0+110,top-102,'Gray axes',8.2,'SB')
    a.text(x0+110,top-114,'still unknown',8.3,'S',quiet)
    left=L+238
    a.line(L+218,top-6,L+218,top-117)
    a.text(left,top-9,'B    Allowed common diagonal',8.7,'SB',teal)
    w=(R-left-21)/8
    x=lambda t:left+11+t*w
    a.box(x(2),top-87,4*w,65,pale)
    for n,(u,v,cl,label) in enumerate([(2,6,teal,'a = 2,  b = 4'),(1,7,quiet,'c = 3,  d = 4')]):
        yy=top-39-n*32
        a.line(x(u),yy,x(v),yy,cl,2)
        a.text(x((u+v)/2),yy+6,label,8.1,'S',ink,'center')
        a.c.setFillColor(fill(cl))
        for t in [u,v]:a.c.circle(x(t),yy,2.3,stroke=0,fill=1)
    yy=top-88
    a.line(x(0),yy,x(8),yy,gray)
    for i in range(9):
        a.line(x(i),yy,x(i),yy-3,quiet)
        a.text(x(i),yy-13,str(i),7.8,'S',quiet,'center')
    a.text(x(4),yy-29,'Overlap length 4',8.2,'SB',teal,'center')
    a.y=top-128
    a.md.append('The four frequencies form the square 9, 10, 17, 18 in an 8 by 8 row-major array. For illustrative lengths 2, 4, 3, 4, the two allowed diagonal intervals are [2,6] and [1,7]. Their overlap has length four.')
def ci_plot(a,series):
    # A common signed scale. The point estimate weights files by byte count.
    import math
    top=a.y-5
    labels=[label for label,_ in series]
    left=L+158;right=R-55
    ends=[v for _,e in series if e for v in [e['percent'],*e['day95']]]
    mx=max([.1]+ends);mn=min([0]+ends)
    scale=10**math.floor(math.log10(mx-mn))
    h=(mx-mn)/scale
    step=scale*(.2 if h<1.5 else .5 if h<=3 else 1 if h<6 else 2)
    lo=math.floor(mn/step)*step;hi=math.ceil(mx/step)*step
    x=lambda q:left+(q-lo)/(hi-lo)*(right-left)
    for j in range(round((hi-lo)/step)+1):
        p=lo+j*step
        a.line(x(p),top-1,x(p),top-len(series)*22,gray if abs(p)>1e-7 else quiet,.5)
        a.text(x(p),top-len(series)*22-11,('%g'%round(p,5))+'%',7.5,'S',quiet,'center')
    for j,(label,e) in enumerate(series):
        y=top-12-22*j
        a.text(L+2,y-3,label,8.4,'S')
        if not e:continue
        bot,high=e['day95'];rate=e['percent']
        a.line(x(bot),y,x(high),y,teal,1.1)
        for z in [bot,high]:a.line(x(z),y-3,x(z),y+3,teal,.9)
        a.c.setFillColor(fill(teal));a.c.circle(x(rate),y,3.1,stroke=0,fill=1)
        a.text(R-1,y-3,f"{rate:.3f}%",8.3,'SB',teal,'right')
    a.y=top-len(series)*22-20
    a.md.append('\n'.join(['| Contrast | Reduction | Day interval |','|---|---:|---:|']+[f"| {k} | {r['percent']:.4f}% | {r['day95'][0]:.4f}% to {r['day95'][1]:.4f}% |" for k,r in series if r]))
