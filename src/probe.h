/* Diagnostic only. Single-threaded encode. Counters never affect the codec.
 * Each row has count, aligned successes and sum of aligned Q16 forecasts.
 * 0..17 = products, 18..35 = matched singles, 36 = all eligible sign events,
 * 37 = square at index 18 with exactly three earlier interior nonzeros,
 * 38..45 = four spatial votes and four soft votes on that slice,
 * 46..53 = signed agreement of each of those votes with the product.
 * 54..61 = eight individual sign patterns in the slice (unoriented bit).
 * 62 counts any saturation of a probability on a scored event.
 * 63 counts all nonzero signs at the target frequency 18.
 */
#include "basis.h"
static uint64_t trace_count[64][3];
uint64_t *audit_counters(void){ return &trace_count[0][0]; }
static inline void record_sign(int id,int vote,int prob,int neg){
    if(vote==0)return;
    trace_count[id][0]++;
    trace_count[id][1]+=vote>0?neg:1-neg;
    trace_count[id][2]+=vote>0?prob:65536-prob;
}
static inline void audit_sign(phase_state *s,int pos,int score,int neg,
     uint64_t cm,int amp,const int *q){
    record_sign(36,1,score,neg);
    if(score<=0||score>=65536)record_sign(62,1,score,neg);
    int16_t *p=s->h+position(pos);
    const int v[18][2]={{1,16},{1,17},{16,17},{1,15},{16,-15},{17,15},{17,-15},
        {1,32},{2,16},{2,32},{2,17},{32,17},{1,18},{16,33},{15,-1},{-15,-16},{1,31},{16,14}};
    for(int j=0;j<18;j++){
        int a=p[-v[j][0]],b=p[-v[j][1]],c=p[-v[j][0]-v[j][1]];
        if(!a||!b||!c)continue;
        record_sign(j,trip(a,b,c),score,neg);
        record_sign(18+j,nzsign(a),score,neg);
    }
    if(pos!=18)return;
    record_sign(63,1,score,neg);
    if(cm!=((1ull<<9)|(1ull<<10)|(1ull<<17)|(1ull<<18)))return;
    int t=trip(p[-1],p[-16],p[-17]);
    record_sign(37,t,score,neg);
    record_sign(54+4*(p[-1]>0)+2*(p[-16]>0)+(p[-17]>0),1,score,neg);
    int f[3]={9,10,17},x[3];
    for(int j=0;j<3;j++){
        int a=s->h[position(f[j])];
        x[j]=-nzsign(a)*(int)clip((int64_t)iabs(a)*q[T.unzig[f[j]]],16383);
    }
    for(int m=0;m<4;m++){
        int64_t margin=0,soft=0;
        for(int k=0;k<64;k++){
            int g=gradients[m][18][k],z=amp*g,field=0;
            for(int j=0;j<3;j++)field+=x[j]*gradients[m][f[j]][k];
            margin+=iabs(field+z)-iabs(field-z);
            soft+=g*nzsign(field);
        }
        int r=(margin>0)-(margin<0),u=(soft>0)-(soft<0);
        record_sign(38+m,r,score,neg);record_sign(42+m,u,score,neg);
        record_sign(46+m,r*t,32768,1);record_sign(50+m,u*t,32768,1);
    }
}
