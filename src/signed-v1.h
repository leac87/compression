/* Causal, polarity-equivariant prediction for interior AC signs.
   Only signs already paid for by the entropy coder enter h[]. */
#ifndef REL_MODE
#define REL_MODE 2
#endif
typedef struct {int32_t w; uint32_t age;} phase_bin;
typedef struct {
    phase_bin learned[1<<15];
    int16_t h[256];
    int loc[96], val[96], n;
} phase_state;
intptr_t lab_bytes(void) {return sizeof(lab_model)+sizeof(phase_state);}
static inline int pol(int x){return (x<0)-(x>0);}
static inline void feature(phase_state *s,int key,int value){
    if(!value)return;
    s->loc[s->n]=key;
    s->val[s->n++]=value;
}
static inline void start_phase(phase_state *s){
    for(int j=0;j<256;j++)s->h[j]=0;
}
static inline int position(int pos){return ((pos>>3)+4)*16+(pos&7)+4;}
static inline void phase_set(phase_state *s,int pos,int neg,int x){
    s->h[position(pos)]=(int16_t)(neg?x:-x);
}
static inline int nzsign(int v){return (v>0)-(v<0);}
static inline int trip(int a,int b,int c){return nzsign(a)*nzsign(b)*nzsign(c);}
static inline int phase_predict(phase_state *s, int base,int pos,int x,int total,
    int l,int a,int hasRef,int ref){
    int16_t *p=s->h+position(pos);
    int u=pos&7,v=pos>>3;
    int scale=(x>1)+(x>4)+(x>12);
    int freq=(u+v>=5)+(u+v>=8)+(u+v>=11);
    int dens=(total>=7)+(total>=16)+(total>=28);
    int sx=(u>v)-(u<v);
    int quality=hasRef?(iabs(ref)>=4)+(iabs(ref)>=12):0;
    s->n=0;
    /* All single-sign coefficients are modulated only by even quantities. */
    int del[8]={2,32,34,30,-30,4,64,0};
    for(int i=0;i<7;i++){
        int d=p[-del[i]];
        if(!d)continue;
        int sign=nzsign(d),cd=clip(bitlen64(iabs(d)),4);
        feature(s,32*i+4*scale+cd-1,sign);
        feature(s,512+16*i+freq*4+dens,sign);
        feature(s,1024+64*i+pos,sign);
    }
    feature(s,1600+32*scale+4*u+freq,pol(l));
    feature(s,1800+32*scale+4*v+freq,pol(a));
    if(!REL_MODE || REL_MODE>=2){
        /* A translated pair of already coded signs says whether to
           copy or invert a third sign. No per-image training or side data. */
        int d[8]={1,16,17,15,-15,2,32,0};
        int pairs[18][2]={{1,16},{1,17},{16,17},{1,15},{16,-15},{17,15},{17,-15},
             {1,32},{2,16},{2,32},{2,17},{32,17},{1,18},{16,33},{15,-1},{-15,-16},{1,31},{16,14}};
        for(int i=0;i<18;i++){
            int j=pairs[i][0],k=pairs[i][1];
            int b=p[-j],c=p[-k],f=p[-j-k];
            int t=trip(b,c,f);
            if(!t)continue;
            int mag=clip(bitlen64(iabs(b)+iabs(c)+iabs(f)),8)-1;
            feature(s,2200+64*i+mag*4+scale,t);
            feature(s,3500+32*i+4*freq+dens,t);
            feature(s,4250+32*i+8*(sx+1)+quality,t);
        }
        if(!REL_MODE || REL_MODE>=3){
            /* Pool repeated displacements, excluding repeated operands. */
            for(int i=0;i<7;i++){
                int z=d[i];
                int r=nzsign(p[-z]); if(!r)continue;
                int sum=0;
                for(int y=-3;y<=1;y++)for(int j=-3;j<=1;j++){
                    int g=y*16+j;
                    if(g==0||g==-z||g==z)continue;
                    sum+=nzsign(p[g])*nzsign(p[g-z]);
                }
                if(sum){
                    int t=r*nzsign(sum);
                    feature(s,5000+64*i+8*scale+clip(iabs(sum),7),t);
                    feature(s,5600+64*i+4*dens+freq,t);
                }
            }
        }
    }
    int z0=T.st[base>>4],correction=0;
    for(int j=0;j<s->n;j++)correction+=s->learned[s->loc[j]].w*s->val[j];
    int adj=(correction+128)>>8;
    return adj==0?base:((int)T.sq[clampi(z0+adj,-2048,2047)+2048]<<4);
}
static inline void phase_update(phase_state *s,int probability,int bit){
    int err=(bit<<16)-probability;
    for(int j=0;j<s->n;j++){
        phase_bin *w=&s->learned[s->loc[j]];
        w->age=clip(w->age+1,2000000);
        int den=720+(w->age>>2);
        w->w=clampi(w->w+(int)((int64_t)err*s->val[j]/den),-140000,140000);
    }
}
