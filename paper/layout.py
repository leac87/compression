"""Vector PDF typesetting for the accompanying research manuscript."""
import math,html,re
from pathlib import Path
from reportlab.pdfgen.canvas import Canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.platypus import Paragraph
from reportlab.lib.enums import TA_JUSTIFY,TA_LEFT
from matplotlib.textpath import TextPath
from matplotlib.path import Path as MPath
import matplotlib as mpl
import os
fonts=Path(mpl.get_data_path())/'fonts/ttf'
for name,file in [('Text','STIXGeneral'),('B','STIXGeneralBol'),('I','STIXGeneralItalic'),('BI','STIXGeneralBolIta'),('S','DejaVuSans'),('SB','DejaVuSans-Bold'),('Code','DejaVuSansMono')]:
    pdfmetrics.registerFont(TTFont(name,str(fonts/(file+'.ttf'))))
pdfmetrics.registerFontFamily('Text',normal='Text',bold='B',italic='I',boldItalic='BI')
mpl.rcParams['mathtext.fontset']='stix'
ink='#142233';quiet='#42576B';teal='#08615E';pale='#E9F4F2';gray='#D0D9DF';light='#F3F6F8'
W,H=A4
L=58;R=W-L;A=R-L
def fill(col):return HexColor(col)
def esc(t):return html.escape(t,quote=False)
def sw(txt,f='S',z=9):return pdfmetrics.stringWidth(txt,f,z)
def inline(txt):
    txt=esc(txt)
    txt=re.sub(r'\*\*(.*?)\*\*',r'<b>\1</b>',txt)
    txt=re.sub(r'(?<!\*)\*([^\*]+?)\*(?!\*)',r'<i>\1</i>',txt)
    txt=re.sub(r'\[([^\]]+)\]\(([^)]+)\)',lambda m:'<link href="'+m[2]+'" color="'+teal+'">'+m[1]+'</link>',txt)
    return txt
class Article:
    def __init__(self,path,title,draft):
        # Fixed UTC date for a reproducible research edition.
        import calendar
        os.environ['SOURCE_DATE_EPOCH']=str(calendar.timegm((2026,12,13,23,0,0)))
        self.c=Canvas(str(path),pagesize=A4,invariant=True,pageCompression=1)
        self.c.setTitle(title);self.c.setAuthor('Leandro Cota');self.c.setCreator('RPJA research manuscript')
        self.c.setSubject('Lossless JPEG recompression, transform sign prediction and an integer geometric identity')
        self.n=0;self.y=0;self.draft=draft;self.title=title;self.md=[];self.bad=[]
    def line(self,x,y,x2,y2,color=gray,w=.5):
        c=self.c;c.setLineWidth(w);c.setStrokeColor(fill(color));c.line(x,y,x2,y2)
    def box(self,x,y,w,h,col):
        self.c.setFillColor(fill(col));self.c.rect(x,y,w,h,stroke=0,fill=1)
    def text(self,x,y,s,z=10,face='S',color=ink,align='left'):
        c=self.c;c.setFillColor(fill(color));c.setFont(face,z)
        {'left':c.drawString,'center':c.drawCentredString,'right':c.drawRightString}[align](x,y,s)
    def finish(self):
        if not self.n:return
        print(f'Page {self.n:2d}   body bottom {self.y:5.1f} pt')
        if self.y<49:self.bad.append((self.n,'bottom',self.y))
        self.c.showPage()
    def page(self,label,title=None):
        self.finish();self.n+=1
        self.c.bookmarkPage('p'+str(self.n));self.c.addOutlineEntry(label,'p'+str(self.n))
        self.text(L,H-36,'L. COTA    /    JPEG RECOMPRESSION',8,'SB',teal)
        self.text(R,H-36,('LAYOUT DRAFT' if self.draft else 'RESEARCH PREPRINT')+'     13 DEC 2026',8,'S',quiet,'right')
        self.line(L,H-46,R,H-46,teal,.7)
        self.line(L,44,R,44)
        self.text(L,28,'github.com/leac87/compression',8,'S',quiet)
        self.c.linkURL('https://github.com/leac87/compression',(L,22,L+155,39),relative=0,thickness=0)
        self.text(R,28,str(self.n),9,'SB',teal,'right')
        self.y=H-61
        if title:
            self.md.append('## '+title)
            self.y-=22;self.text(L,self.y,title,20,'B')
            assert sw(title,'B',20)<A,title
            self.y-=13
    def cover(self,title2):
        self.md.append('# '+self.title+'\n\n'+title2+'\n\n**Leandro Cota** · [@leac87](https://github.com/leac87) · Research preprint · 13 December 2026\n\n[Download the typeset paper](when-jpeg-sign-predictors-agree.pdf) · [Software and evidence](../README.md)')
        self.y-=32;self.text(L,self.y,self.title,27,'B',ink)
        assert sw(self.title,'B',27)<A
        self.y-=27;self.text(L,self.y,title2,16.8,'I',teal)
        assert sw(title2,'I',16.8)<A
        self.y-=30;self.text(L,self.y,'Leandro Cota',14,'B')
        self.text(L+99,self.y+1,'Independent research    ·    @leac87',9.4,'S',quiet)
        self.y-=14;self.line(L,self.y,R,self.y);self.y-=15
    def para(self,t,sz=11.6,lead=15.2,after=8,col=ink,face='Text',pad=0,justify=True,md=True):
        if md:self.md.append(t)
        p=Paragraph(inline(t),ParagraphStyle('body',fontName=face,fontSize=sz,leading=lead,
            textColor=fill(col),alignment=TA_JUSTIFY if justify else TA_LEFT,spaceBefore=0,spaceAfter=0,
            allowWidows=1,allowOrphans=1,splitLongWords=1))
        _,h=p.wrap(A-2*pad,H);p.drawOn(self.c,L+pad,self.y-h);self.y-=h+after
    def sub(self,t):
        self.md.append(('## ' if t.startswith('1   ') else '### ')+t)
        self.y-=16;self.text(L,self.y,t,13.6,'B',teal);self.y-=7
    def cap(self,t):
        self.para(t,sz=10.2,lead=13.4,col=quiet,after=10,justify=False)
    def eq(self,t,no='',z=14.6,gap=8):
        self.md.append('$$\n'+t+(r'\tag{'+str(no)+'}' if no else '')+'\n$$')
        path=TextPath((0,0),'$'+t+'$',size=z,usetex=False);q=path.get_extents()
        k=min(1,(A-53)/q.width)
        if k*z<10.3:self.bad.append((self.n,'equation',no,k*z))
        top=self.y-4
        c=self.c;c.saveState();c.translate(W/2-k*(q.x0+q.x1)/2,top-k*q.y1);c.scale(k,k)
        p=c.beginPath();x0=y0=0
        for v,code in path.iter_segments(curves=True,simplify=False):
            if code==MPath.MOVETO:p.moveTo(*v)
            elif code==MPath.LINETO:p.lineTo(*v)
            elif code==MPath.CURVE3:
                u,w,x1,y1=v;p.curveTo((x0+2*u)/3,(y0+2*w)/3,(x1+2*u)/3,(y1+2*w)/3,x1,y1)
            elif code==MPath.CURVE4:p.curveTo(*v)
            elif code==MPath.CLOSEPOLY:p.close()
            if code!=MPath.CLOSEPOLY:x0,y0=v[-2:]
        c.setFillColor(fill(ink));c.drawPath(p,fill=1,stroke=0,fillMode=1);c.restoreState()
        if no:self.text(R,top-k*q.height/2-3,'('+str(no)+')',10.2,'Text',quiet,'right')
        self.y=top-k*q.height-gap
    def table(self,headers,rows,weights,size=9.6,h=20,hi=-1):
        assert len(headers)==len(weights)
        self.md.append('\n'.join('| '+' | '.join(map(str,row))+' |' for row in [headers,['---']+['---:']*(len(headers)-1),*rows]))
        widths=[A*w/sum(weights) for w in weights]
        self.y-=3;self.line(L,self.y,R,self.y,ink,.7)
        for j,row in enumerate([headers]+rows):
            assert len(row)==len(headers)
            self.y-=h
            if j==hi+1 and j>0:self.box(L,self.y,A,h,pale)
            elif j>0 and j%2==0:self.box(L,self.y,A,h,light)
            x=L
            for i,(w,v) in enumerate(zip(widths,row)):
                f='SB' if j==0 else ('B' if j==hi+1 else 'Text')
                z=size*.86 if j==0 else size+1
                text=str(v)
                if sw(text,f,z)>w-9:
                    z=min(z,(w-9)*z/sw(text,f,z))
                if z<7.25:self.bad.append((self.n,'table',text,round(z,2)))
                self.text(x+w-5 if i else x+5,self.y+(h-z)/2+.19*z,text,z,f,teal if not j else ink,'right' if i else 'left')
                x+=w
            if j==0:self.line(L,self.y,R,self.y,teal,.52)
        self.line(L,self.y,R,self.y,ink,.58);self.y-=7
    def cite(self,i,auth,title,source,url):
        s='['+str(i)+'] '+auth.rstrip('.')+'. ['+title+']('+url+'). '+source+'.'
        self.para(s,10.4,12.8,5.4,justify=False)
    def save(self,md):
        self.finish();self.c.save()
        if self.bad:print('Layout issues',self.bad)
        if not self.draft and self.bad:raise ValueError(self.bad)
        md.write_text('\n\n'.join(self.md)+'\n',encoding='utf8',newline='\n')
