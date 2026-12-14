/* Differential test for the actual spatial helpers. Only the feature sink
 * and context are stubs. Compile with GCC -std=c11 -O2 tests/rectangle.c.
 * No JPEG or external codec source is needed. */
#include <stdint.h>
#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#ifdef NDEBUG
#error "Enable assertions"
#endif

#define REL_MODE 9
typedef struct {
    int32_t planes[4][64];
    int seen;
    int count[4][2], direction[4][2];
} phase_state;
static struct { int avx2; } T;
static int nzsign(int x) { return (x>0)-(x<0); }
static int iabs(int x) { return abs(x); }
static int clip(int x,int hi) { return x>hi?hi:x; }
static int bitlen64(uint64_t x) { int k=0; while(x) { x>>=1; k++; } return k; }

/* Intercept every call, including abstentions, before the learner. */
static void feature(phase_state *s,int index,int value) {
    assert(index>=6200 && index<6200+2048*4);
    int m=(index-6200)/2048, offset=(index-6200)%2048;
    int kind=(offset>=416 && offset<544);
    int *n=&s->count[m][kind];
    if((*n)++) assert(value==s->direction[m][kind]);
    s->direction[m][kind]=value;
}
#include "../src/spatial.h"

static uint32_t state=20261213;
static int magnitude(void) {
    state=state*1664525u+1013904223u;
    return 1+(state%16383u);
}
/* Criterion at any of the 64 cells. Test inequalities, without computing
 * a spatial score or relying on cosine evaluation in floating point. */
static void oracle(int m,const int *pos,const int *amp,int *active) {
    for(int k=0;k<64;k++) {
        int a[4],sum=0,largest=0;
        for(int i=0;i<4;i++) {
            a[i]=abs(gradients[m][pos[i]][k])*amp[i];
            if(i<3){sum+=a[i];if(a[i]>largest)largest=a[i];}
        }
        if(!a[0]||!a[1]||!a[2]||!a[3])continue;
        if(sum>=2*largest)active[1]=1;
        if(a[3]<sum && 2*largest<sum+a[3])active[0]=1;
    }
}
int main(void) {
    int available=0;
#if defined(__x86_64__) && defined(__GNUC__)
    __builtin_cpu_init();
    available=!!__builtin_cpu_supports("avx2");
#endif
    int rectangles=0,events=0,active[2]={0};
    for(int x=1;x<8;x++)for(int u=x+1;u<8;u+=2)
    for(int y=1;y<8;y++)for(int v=y+1;v<8;v+=2) {
        const int pos[]={8*y+x,8*y+u,8*v+x,8*v+u};
        rectangles++;
        for(int r=0;r<64;r++) {
            int amp[4],hit[4][2]={{0}};
            for(int i=0;i<4;i++) {
                if(r<16)amp[i]=(r>>i)&1?16383:1;
                else if(r<32)amp[i]=1+magnitude()%9;
                else amp[i]=magnitude();
            }
            for(int m=0;m<4;m++)oracle(m,pos,amp,hit[m]);
            for(int bits=0;bits<8;bits++) {
                events++;
                int product=-1;
                phase_state base={0};
                grad_begin(&base);
                for(int i=0;i<3;i++) {
                    int neg=(bits>>i)&1;
                    if(neg)product=-product;
                    grad_set(&base,pos[i],neg,amp[i]);
                }
                for(int simd=0;simd<=available;simd++) {
                    T.avx2=simd;
                    phase_state s=base;
                    grad_vote(&s,pos[3],amp[3],1,1,1,1);
                    for(int m=0;m<4;m++)for(int j=0;j<2;j++) {
                        assert(s.count[m][j]==(j?2:7));
                        assert(s.direction[m][j]==product*hit[m][j]);
                        if(!simd)active[j]+=hit[m][j];
                    }
                }
            }
        }
    }
    assert(rectangles==144 && events==73728);
    printf("%d rectangles, %d signed cases, %d vote checks per path\n",rectangles,events,events*8);
    printf("active margins %d, active slopes %d, scalar OK, AVX2 %s\n",
           active[0],active[1],available?"OK":"not available");
}
