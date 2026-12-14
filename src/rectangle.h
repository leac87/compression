/* Causal rectangle votes for the isolated experiment (modes 34 and 35).
 * At most three odd lower offsets per frequency axis, hence at most nine
 * rectangles and 36 emissions. Input amp is clamped to 1..16383.
 * The response is the absolute contrast of a *restricted* partial IDCT in
 * which only the three rectangle corners are retained. Other coefficients
 * remain in the actual stream. We need no new block buffer or model data. */
#include "basis.h"
static inline int quad_room(int a,int b,int c,int d){
    int lo=a<b?a:b,hi=a>b?a:b;
    lo=lo<c?lo:c;lo=lo<d?lo:d;
    hi=hi>c?hi:c;hi=hi>d?hi:d;
    int r=a+b+c+d-2*hi;
    return r<0?0:(r<2*lo?r:2*lo);
}
static inline void rectangle_votes(phase_state *s,int pos,int amp,int scale,int freq,int dens){
    int u=pos&7,v=pos>>3;
    for(int dx=1;dx<u;dx+=2)for(int dy=1;dy<v;dy+=2){
        int a=pos-dx,b=pos-8*dy,c=b-dx;
        int t=trip(s->h[position(a)],s->h[position(b)],s->h[position(c)]);
        if(!t)continue;
        int ma=s->deq[a],mb=s->deq[b],mc=s->deq[c];
        int room=0,soft=0,weight=0;
        /* Reflection gives four identical magnitudes per orbit. The
         * common factor of four in the normalizer cancels between modes.
         * The flat control uses the same inputs with a unit spatial basis. */
        for(int k=0;k<(RECT_FLAT?1:16);k++){
            int q=(k&3)+8*(k>>2);
            int A=ma*(RECT_FLAT?1:iabs(gradients[3][a][q]));
            int B=mb*(RECT_FLAT?1:iabs(gradients[3][b][q]));
            int C=mc*(RECT_FLAT?1:iabs(gradients[3][c][q]));
            int g=RECT_FLAT?1:iabs(gradients[3][pos][q]);
            room+=quad_room(A,B,C,amp*g);
            soft+=g*quad_room(A,B,C,1);
            weight+=g;
        }
        if(!weight)continue;
        int x=(int)(8LL*room/(amp*weight)), y=8*soft/weight;
        int h=8000+512*((dx/2)*3+dy/2);
        feature(s,h+32*scale+x,t);
        feature(s,h+128+32*freq+x,t);
        feature(s,h+256+32*dens+y,t);
        feature(s,h+384+32*scale+y,t);
    }
}
