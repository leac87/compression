/* Private, incompatible research stream. One learner per component and band.
 * A projection is constructed by the archive decoder from an earlier JPEG.
 * Only the previously coded values are used to estimate reliability. */
typedef struct { int32_t logit, curvature; } lab_feature;
typedef struct {
    lab_feature states[1<<18];
    uint8_t history[8192];
    uint16_t support[8192];
    int share;
    int chroma,quality,above,good,energy,column,group,band,ref;
    int event,stage,boundary;
    int keys[8], nkeys, flip, prediction;
} lab_model;
intptr_t lab_bytes(void) { return sizeof(lab_model); }
/* 32-byte header and one to three planes in zigzag order */
static const int16_t *lab_source(const v7work_t *wk,intptr_t w,intptr_t h) {
    if(!wk->projection || wk->size<32 || w<=0 || h<=0 || w>8192 || h>8192)return 0;
    const uint8_t *p=wk->projection;
    if(p[0]!='C'||p[1]!='P'||p[2]!='J'||p[3]!='2') return 0;
    int channel=wk->lumaC?(wk->prevC?2:1):0;
    p+=8+channel*8;
    if ((p[0]+256*p[1])!=w || (p[2]+256*p[3])!=h) return 0;
    intptr_t offset=p[4]+256*p[5]+65536*p[6]+16777216*(intptr_t)p[7];
    if(offset<32 || offset%2!=0 || offset+128*w*h>wk->size)return 0;
    return (const int16_t*)(wk->projection+offset);
}
static inline void lab_begin(lab_model *m,int x,int haveA,int chroma){
    m->chroma=chroma; m->column=x;
    int top=haveA?m->history[x]:3;
    int left=x?m->history[x-1]:top;
    int upper=haveA?m->support[x]:32768;
    int beside=x?m->support[x-1]:upper;
    m->share=2048+((upper+beside)*15>>5);
    m->quality=m->above=(top+left+1)/2;
    m->good=0; m->energy=0;
}
static inline void lab_value(lab_model *m,int group,int band,int ref){
    m->group=group; m->band=band; m->ref=ref;
}
/* Estimate a local offset between the two exposures from restored DCs.
 * Only the left and above neighbors in the current band are consulted. */
static inline int lab_dc(const int16_t *x,const int16_t *r,int w,int left,int above){
    int a=left?8*x[-64]-r[-64]:0;
    int b=above?8*x[-w*64]-r[-w*64]:0;
    int offset=left&&above ? (a+b)/2 : a+b;
    if(left&&above){
        int c=8*x[-(w+1)*64]-r[-(w+1)*64];
        int pa=iabs(b-c),pb=iabs(a-c);
        if(2*pa<pb)offset=a;
        if(2*pb<pa)offset=b;
    }
    return r[0]+offset;
}
static inline void lab_done(lab_model *m,int v){
    int a=clampi(m->ref,-192,192),b=clampi(v*8,-192,192);
    int e=iabs(a)+iabs(b);
    m->good+=e-iabs(a-b);m->energy+=e;
    m->quality=(m->good*8+m->above*100+(m->energy+100)/2)/(m->energy+100);
    m->history[m->column]=(uint8_t)m->quality;
}
static inline void lab_event(lab_model *m,int e,int stage,int boundary){
    m->event=e;m->stage=clip(stage,8);m->boundary=boundary;
}
static inline int lab_bucket(int x){return clip(bitlen64(x),12);}
static inline int lab_new(lab_model *m,uint32_t id,uint32_t context){
    uint32_t i=((context*23u+id)*0x9e3779b1u)>>14;
    m->keys[m->nkeys++]=i;
    return m->states[i].logit;
}
static inline int lab_probability(lab_model *m,int p){
    int a=m->group*10+2*m->event+m->chroma;
    int r=iabs(m->ref);
    int flip=m->event==3 && m->ref<0;
    int q=flip?65536-p:p;
    int z=T.st[q>>4];
    int b=(clampi(z,-1279,1279)+1280)/256;
    int v=m->quality, d=(v+1)/2;
    int gap=r-8*m->boundary+4;
    int f=m->event==3 || m->event==0 ? lab_bucket(r) : 2*lab_bucket(gap)+(gap>0);
    int h=a*32+f,stage=m->stage,band=m->band;
    m->nkeys=0;m->flip=flip;
    int l=lab_new(m,0,h*10+b)
         +lab_new(m,1,(h*9+stage)*5+d)
         +lab_new(m,2,(h*10+b)*5+d)
         +lab_new(m,3,(h*8+band)*5+d);
    if(m->event==3){
        l+=lab_new(m,4,((a*9+stage)*9+v)*13+lab_bucket(r));
        l+=lab_new(m,5,(h*9+stage)*10+b);
        int rel=clip((3*r)/(m->boundary+3),38);
        l+=lab_new(m,7,((a*9+v)*8+band)*14+rel/3);
    }else if (m->event==1||m->event==2){
        l+=lab_new(m,6,(h*9+stage)*5+b/2);
        int z=clampi(4*gap/(m->boundary+2),-20,20);
        l+=lab_new(m,8,((a*9+v)*8+band)*41+z+20);
    }else{
        l+=lab_new(m,9,((a*8+band)*9+v)*17+clip(r,16));
    }
    int delta=(l+128)>>8;
    int pred=delta==0?q:((int)T.sq[clampi(z+delta,-2048,2047)+2048]<<4);
    m->prediction=pred;
    return flip?65536-pred:pred;
}
static inline int lab_learn(lab_model *m,int bit){
    int p=m->prediction;
    int error=(((bit^m->flip)<<16)-p)*24500;
    int curvature=((65536-p)*p+32768)>>16;
    for(int i=0;i<m->nkeys;i++){
        lab_feature *f=&m->states[m->keys[i]];
        f->curvature=clip(f->curvature+curvature,240*65536);
        f->logit=clampi(f->logit+error/(10*65536+f->curvature),-380000,380000);
    }
    return bit;
}
/* A block can be occluded. Sequentially update the odds of the two models
 * within this block. Share the final odds with the next row and column. */
static inline int lab_observe(lab_model *m,int p,int other,int bit){
    uint32_t a=(uint32_t)m->share*(bit?other:65536-other);
    uint32_t b=(65536u-m->share)*(bit?p:65536-p);
    m->share=clampi((int)(((uint64_t)a<<16)/(a+b)),1,65535);
    m->support[m->column]=m->share;
    return lab_learn(m,bit);
}
static inline int lab_blend(lab_model *m,int p,int other){
    return p+(int)(((int64_t)(other-p)*m->share+32768)>>16);
}
static inline int lab_encode(lab_model *m,aenc_t *dc,int p,int bit){
    if(!m)return ebit(dc,p,bit);
    int pred=lab_probability(m,p);
    return lab_observe(m,p,pred,ebit(dc,lab_blend(m,p,pred),bit));
}
static inline int lab_decode(lab_model *m,adec_t *dc,int p){
    if(!m)return dbit(dc,p);
    int pred=lab_probability(m,p);
    return lab_observe(m,p,pred,dbit(dc,lab_blend(m,p,pred)));
}
