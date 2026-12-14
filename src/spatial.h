/* A nonlinear vote for the candidate sign from the still-partial block.
 * Generated tensors represent mixed differences, horizontal and vertical
 * differences, and the cosine synthesis kernel. Only interior ACs are used.
 */
#include "basis.h"
#if REL_MODE>=9 && defined(__x86_64__)
#include <immintrin.h>
static inline __attribute__((target("avx2"))) int grad_sum(__m256i x){
    __m128i a=_mm_add_epi32(_mm256_castsi256_si128(x),_mm256_extracti128_si256(x,1));
    a=_mm_add_epi32(a,_mm_shuffle_epi32(a,0x4e));
    a=_mm_add_epi32(a,_mm_shuffle_epi32(a,0xb1));
    return _mm_cvtsi128_si32(a);
}
static __attribute__((target("avx2"))) void grad_collect(const int16_t *g,const int32_t *field,
      int amp,int *contrast,int *mass,int *slope){
    __m256i c=_mm256_setzero_si256(),n=c,t=c,mag=_mm256_set1_epi32(amp);
    for(int i=0;i<64;i+=8){
        __m256i w=_mm256_cvtepi16_epi32(_mm_loadu_si128((const __m128i*)(g+i)));
        __m256i a=_mm256_loadu_si256((const __m256i*)(field+i));
        __m256i z=_mm256_mullo_epi32(w,mag);
        c=_mm256_add_epi32(c,_mm256_sub_epi32(_mm256_abs_epi32(_mm256_add_epi32(a,z)),
                                              _mm256_abs_epi32(_mm256_sub_epi32(a,z))));
        n=_mm256_add_epi32(n,_mm256_abs_epi32(z));
        t=_mm256_add_epi32(t,_mm256_sign_epi32(w,a));
    }
    *contrast=grad_sum(c);*mass=grad_sum(n);*slope=grad_sum(t);
}
#endif
static inline int plane_count(void){
    return (REL_MODE==4||REL_MODE==7)?1:(REL_MODE>=5?4:0);
}
static inline void grad_begin(phase_state *s){
    s->seen=0;
    for(int m=0;m<plane_count();++m)
        for(int i=0;i<64;++i)s->planes[m][i]=0;
}
static inline void grad_set(phase_state *s,int pos,int neg,int amp){
    if(neg)amp=-amp;
    for(int m=0;m<plane_count();++m){
        const int16_t *g=gradients[m][pos];
        int32_t *field=s->planes[m];
        for(int i=0;i<64;++i)field[i]+=amp*g[i];
    }
    s->seen++;
}
static inline void grad_vote(phase_state *s,int pos,int amp,int freq,int scale,int dens,int quality){
    if(!s->seen)return;
    for(int m=0;m<plane_count();++m){
        const int16_t *g=gradients[m][pos];
        const int32_t *field=s->planes[m];
        int margin=0,norm=0,soft=0;
        /* margin = half of (total absolute cost with positive sign
           minus total absolute cost with negative sign). */
#if REL_MODE>=9 && defined(__x86_64__)
        if(T.avx2) grad_collect(g,field,amp,&margin,&norm,&soft);
        else
#endif
        for(int i=0;i<64;++i){
            int a=field[i],z=amp*g[i];
            margin+=iabs(a+z)-iabs(a-z);
            norm+=iabs(z);
            soft+=g[i]*nzsign(a);
        }
        margin/=2;
        if(norm<1)continue;
        int vote=nzsign(margin),weak=nzsign(soft);
        int b=clip((int)(32LL*iabs(margin)/norm),12);
        int t=clip((int)(32LL*amp*iabs(soft)/norm),12);
        int j=6200+2048*m;
        feature(s,j+b,vote);
        feature(s,j+16+16*freq+b,vote);
        feature(s,j+96+16*scale+b,vote);
        feature(s,j+160+16*dens+b,vote);
        feature(s,j+224+16*quality+b,vote);
        feature(s,j+288+16*clip(bitlen64(s->seen),6)+b,vote);
        feature(s,j+416+16*scale+t,weak);
        feature(s,j+480+16*freq+t,weak);
        feature(s,j+544+16*pos+clip(b,7),vote);
    }
}
