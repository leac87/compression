/* Exercise release sign-helper arithmetic and index bounds in isolation.
 * The regular archive pilot checks actual JPEG coding and restoration. */
#include "pjav7c.c"
#include <stdlib.h>
#include <stdio.h>
#include <math.h>
#include <assert.h>

static uint32_t seed=1292473211u;
static uint32_t next_u32(void) {
    seed=seed*1664525u+1013904223u;
    return seed;
}
static int sign(void) {return next_u32()>>31 ? -1 : 1;}
static int sample(void) {return 1+(next_u32()%32767);}
static uint16_t sq[4096];
static int16_t st[4096];
static uint8_t zig[64];
static int counts[3], maxima[3], largest=0, minp=65535,maxp=0;
static void observe(phase_state *s,int p,int kind){
    assert(p>=1&&p<=65535);
    if(p<minp)minp=p;if(p>maxp)maxp=p;
    assert(s->n>=0&&s->n<=320);
    counts[kind]++;
    if(s->n>maxima[kind]) maxima[kind]=s->n;
    for(int k=0;k<s->n;k++){
        assert(s->loc[k]>=0&&s->loc[k]<65536);
        if(s->loc[k]>largest)largest=s->loc[k];
        assert(s->val[k]==1||s->val[k]==-1);
    }
    phase_update(s,p,next_u32()>>31);
}
int main(void) {
    printf("bytes: lab=%zu phase=%zu total=%zu\n",sizeof(lab_model),sizeof(phase_state),(size_t)lab_bytes());
    for(int i=0;i<4096;i++){
        sq[i]=clampi((int)(.5+4096./(1.+exp(-(double)(i-2048)/256.))),1,4095);
        int y=i?i:1;
        st[i]=clampi((int)(256.*log((double)y/(4096.-y))),-2048,2047);
    }
    for(int i=0;i<64;i++)zig[i]=i;
    T.unzig=zig;T.st=st;T.sq=sq;
    phase_state *s=calloc(1,sizeof(*s));assert(s);
    for(int n=0;n<1024;n++){
        int q[64];int16_t left[64],top[64];
        uint32_t px[2][8],ka[32];
        for(int i=0;i<64;i++){
            q[i]=n%4==0?65535:1+(next_u32()%255);
            left[i]=(int16_t)(n%3?sample()*sign():32767);
            top[i]=(int16_t)(n%5?sample()*sign():-32768);
        }
        for(int i=0;i<8;i++){px[0][i]=next_u32();px[1][i]=next_u32();}
        for(int i=0;i<32;i++)ka[i]=next_u32();
        if(n%64==0)for(int i=0;i<65536;i++){
            s->learned[i].age=n%128?268435455:0;
            s->learned[i].w=n%128?sign()*1120000:0;
        }
        start_phase(s);grad_begin(s);
        signal_begin(s,n%5?left:NULL,n%7?top:NULL,q);
        for(int sum=2;sum<=14;sum++)for(int i=1;i<=7;i++){
            int j=sum-i;
            if(j<1||j>7)continue;
            int p=i*8+j,x=n%2?sample():32767,amp=clip(x*q[p],16383);
            int base=(n%3==0?1:n%3==1?65535:32768);
            int neg=next_u32()>>31;
            int pr=phase_predict(s,base,p,x,n%49+1,left[p],top[p],1,left[63-p],amp);
            observe(s,pr,0);phase_set(s,p,neg,x);grad_set(s,p,neg,amp);signal_update(s,p,neg,amp);
        }
        for(int i=0;i<14;i++){
            int x=sample(),k=next_u32()%4096;
            int pr=edge_sign(s,1+next_u32()%65535,i,x,n%50,sign()*12000000,n%3,n%2,sign(),sign(),
              clip(x*q[i],16383),st[k],st[4095-k],sign(),sign(),sample()*sign());
            observe(s,pr,1);
        }
        int x=1+next_u32()%65535,k=next_u32()%4096;
        int pr=level_sign(s,1+next_u32()%65535,x,n%9,n%24,n%17,n%3,n%9,n%50,
          32767*sign(),q[0],n%7?px[0]:NULL,n%13?px[1]:NULL,ka,sign(),sign(),st[k],st[4095-k]);
        observe(s,pr,2);
    }
    for(int k=0;k<3;k++)printf("kind=%d events=%d max_features=%d\n",k,counts[k],maxima[k]);
    printf("largest_index=%d min_probability=%d max_probability=%d\n",largest,minp,maxp);
    free(s);return 0;
}
