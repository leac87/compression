/* RPJA mode 9. Mode 29 removes the two new normal-difference
 * channels. 28 removes only the long one. 26 omits the new boundary
 * value projection. 25 omits the tangential vote. 27 applies only
 * interior corrections. The PJA predictor is unchanged in every case.
 * The pre-existing spatial votes in spatial.h remain active. */
/* Integer one-dimensional transforms at a seam.
 * Axis coefficients per block are unknown at this stage. First differences
 * eliminate them. A derivative crossing a seam changes sign under reflection.
 * A separate value response keeps the known neighbour's axis coefficient. */
static const int sw[3][8] = {
#if REL_MODE==26
 {0},
#else
 {181,251,237,213,181,142,98,50},
#endif
#if REL_MODE==29
 {0},
#else
 {0,38,139,263,362,393,334,192},
#endif
#if REL_MODE==29 || REL_MODE==28
 {0}
#else
 {0,201,473,355,0,-71,196,301}
#endif
};
/* The original edge predictor extrapolates a half-pixel beyond either side
 * of a seam. Its quarter-quantum response retains polarity even when the
 * rounded predictor is zero. Condition on both signs that enter its mixer. */
static inline int edge_sign(phase_state *s,int base,int ep,int x,int total,
    int qpred,int agree,int chroma,int along,int across,int amp,int z0,int z1,
    int ls,int cs,int previous) {
  s->n=0;
  int freq=1+(ep>>1);
  int den=(total>=4)+(total>=11)+(total>=21);
  int scale=clip(bitlen64(x),6);
  int r=nzsign(qpred), mag=clip(finelog(qpred),15);
  int ratio=clip(iabs(qpred)*2/(x+1),16);
  int z=T.st[base>>4];
  feature(s,20000+64*freq+16*den+mag,r);
  feature(s,20600+24*freq+ratio,r);
  feature(s,20800+24*scale+ratio,r);
  feature(s,21000+64*scale+16*den+mag,r);
  feature(s,21500+24*den+ratio,r);
  feature(s,21600+64*freq+16*agree+mag,r);
  feature(s,22200+8*freq+scale,along);
  feature(s,22300+8*freq+scale,across);
  feature(s,22400+32*scale+4*freq+den,nzsign(previous));
  feature(s,22700+128*freq+16*scale+clip(iabs(z)>>6,15),nzsign(z));
  feature(s,23800+128*freq+16*scale+clip(iabs(z0)>>6,15),nzsign(z0));
  feature(s,24900+128*freq+16*scale+clip(iabs(z1)>>6,15),nzsign(z1));
  feature(s,26000+64*den+16*agree+clip(iabs(z)>>6,15),nzsign(z));
  if(!chroma) {
    int *h=s->signal[1-(ep&1)][freq];
    int vote[6]={h[0],h[3],h[0]-h[3],h[1]-h[4],h[2]-h[5],h[4]};
    for(int k=0;k<6;k++){
      int val=vote[k],sign=nzsign(val);
      if(!sign)continue;
      int b=clip(bitlen64(iabs(val)/(32*(amp+2))),7);
      int m=26300+768*k;
      feature(s,m+8*freq+b,sign);
      feature(s,m+64+8*scale+b,sign);
      feature(s,m+128+8*den+b,sign);
      feature(s,m+160+8*ratio+b,sign);
      feature(s,m+304+64*scale+8*den+b,sign);
    }
  }else{
    feature(s,31000+8*freq+scale,ls);
    feature(s,31100+8*freq+scale,cs);
  }
  int correction=0;
  for(int j=0;j<s->n;j++)correction+=s->learned[s->loc[j]].w*s->val[j];
  int adj=(correction+1024)>>11;
  return adj==0?base:((int)T.sq[clampi(z+adj,-2048,2047)+2048]<<4);
}
/* A confidence correction for the sign of the DC residual. The existing
 * trimmed-mean predictor and the magnitude remain unchanged. */
static inline int level_sign(phase_state *s,int base,int x,int frac,int ctx,
       int dx,int ds,int nsg,int total,int pred,int q,const uint32_t *l,
       const uint32_t *a,const uint32_t *ka,int gl,int ga,int z0,int z1){
  s->n=0;
  const int b=clip(bitlen64(x),9),z=T.st[base>>4],den=(total>=4)+(total>=12)+(total>=23);
  const int f=frac-4;
  int64_t dc=(int64_t)pred*q, step=2896LL*q*x;
  int64_t margin=0,tail=0;
  int rank=0;
  for(int k=0;k<2;k++){
    const uint32_t *side=k?a:l;
    if(!side)continue;
    int64_t sum=0;
    int vote=0;
    for(int j=0;j<8;j++){
      int64_t diff=s32(side[j]-ka[k*8+j])/4-2896*dc;
      int64_t v=diff>step?step:diff< -step?-step:diff;
      sum+=v;
      vote+=(diff>0)-(diff<0);
      tail+=diff-v;
    }
    int kt=clip((int)(2*uabs64(sum)/step),15);
    int sign=(sum>0)-(sum<0);
    feature(s,47000+16*b+kt,sign);
    feature(s,47200+16*ctx+kt,sign);
    feature(s,47600+16*b+iabs(vote),nzsign(vote));
    margin+=sum; rank+=vote;
  }
  int mt=clip((int)(4*uabs64(margin)/step),15),sign=(margin>0)-(margin<0);
  feature(s,47800+16*b+mt,sign);
  feature(s,48000+16*ctx+mt,sign);
  feature(s,48400+16*den+mt,sign);
  feature(s,48500+17*b+iabs(rank),nzsign(rank));
  feature(s,48700+17*ctx+iabs(rank),nzsign(rank));
  feature(s,49200+16*b+clip(bitlen64(tail/step),15),(tail>0)-(tail<0));
  feature(s,49400+5*ctx+iabs(f),nzsign(f));
  feature(s,49600+5*b+iabs(f),nzsign(f));
  feature(s,49700+8*b+den,gl);feature(s,49800+8*b+den,ga);
  feature(s,49900+32*b+clip((int)(uabs64(dc)/32),31),nzsign(pred));
  feature(s,50300+8*b+den,nsg%3==2?-1:nsg%3);
  feature(s,50400+8*b+den,nsg/3==2?-1:nsg/3);
  feature(s,50500+17*b+dx,ds==2?-1:ds);
  feature(s,50700+16*b+clip(iabs(z)>>5,15),nzsign(z));
  feature(s,50900+16*b+clip(iabs(z0)>>5,15),nzsign(z0));
  feature(s,51100+16*b+clip(iabs(z1)>>5,15),nzsign(z1));
  int correction=0;
  for(int j=0;j<s->n;j++)correction+=s->learned[s->loc[j]].w*s->val[j];
  int adj=(correction+1024)>>11;
  return adj==0?base:((int)T.sq[clampi(z+adj,-2048,2047)+2048]<<4);
}
/* Tangential first differences on the seam. Each normal-difference
 * projection has already removed the unknown axis parallel to this edge.
 * Taking the other difference now eliminates the remaining axis and DC.
 * This yields a residual over seven crossing positions. */
static const int16_t tangent[8][8]={{0,0,0,0,0,0,0,0},
 {5,9,12,12,12,9,5,0},
 {17,24,17,0,-17,-24,-17,0},
 {33,25,-14,-36,-14,25,33,0},
 {45,0,-45,0,45,0,-45,0},
 {49,-38,-20,53,-20,-38,49,0},
 {42,-59,42,0,-42,59,-42,0},
 {24,-44,58,-63,58,-44,24,0}} ;
static inline void seam_start(phase_state *s,int d) {
  for(int k=0;k<3;k++){
    int *row=s->jump[d][k];
    for(int p=0;p<8;p++)row[p]=0;
    for(int j=1;j<8;j++){
      int x=truncshr(s->signal[d][j][k],8);
      if(k==0)x=-x;
      for(int p=0;p<8;p++)row[p]+=x*tangent[j][p];
    }
  }
}
static inline void seam_vote(phase_state *s,int d,int i,int j,int amp,int scale,int dens,int freq) {
  for(int k=0;k<3;k++) {
    int *row=s->jump[d][k];
    int margin=0,mass=0,norm=0;
    for(int p=0;p<8;p++){
      int z=((sw[k][i]*tangent[j][p]+128)>>8)*amp;
      int a=row[p];
      margin+=iabs(a+z)-iabs(a-z);
      mass+=iabs(a)>>4;
      norm+=iabs(z);
    }
    if(!margin)continue;
    int sign=nzsign(margin);
    int b=clip((int)(8LL*iabs(margin)/(norm+1)),15);
    int t=clip((int)(2LL*iabs(margin)/(mass+1)),15);
    int m=33000+2048*k;
    feature(s,m+16*i+b,sign);
    feature(s,m+128+16*freq+b,sign);
    feature(s,m+192+16*scale+b,sign);
    feature(s,m+256+16*dens+b,sign);
    feature(s,m+320+16*scale+t,sign);
    feature(s,m+384+16*freq+t,sign);
  }
}
static inline void signal_begin(phase_state *s,const int16_t *l,const int16_t *a,const int *q){
  for(int d=0;d<2;d++){
    const int16_t *b=d?a:l;
    for(int j=1;j<8;j++){
      int *h=s->signal[d][j];
      int value=0,near=0,far=0,axis=0,energy=0;
      if(b)for(int k=0;k<8;k++){
        int z=T.unzig[d?8*k+j:8*j+k];
        int c=clampi((int)b[z]*q[z],-16383,16383);
        if(k&1)c=-c;
        if(!k)axis=c*sw[0][0];else energy+=iabs(c);
        value+=c*sw[0][k];
        near+=c*sw[1][k];
        far+=c*sw[2][k];
      }
      h[0]=value; h[1]=near; h[2]=far; h[3]=h[4]=h[5]=0;
      h[6]=axis;h[7]=energy;h[8]=0;
    }
    seam_start(s,d);
  }
}
static inline void signal_update(phase_state *s,int pos,int neg,int amp) {
  if (neg)amp=-amp;
  for(int d=0;d<2;d++){
    int i=d?pos>>3:pos&7, j=d?pos&7:pos>>3;
    int *h=s->signal[d][j];
    for (int k=0;k<3;k++)h[k+3]+=amp*sw[k][i];
    h[8]+=iabs(amp);
    for(int k=0;k<3;k++)for(int p=0;p<8;p++)
      s->jump[d][k][p]+=amp*((sw[k][i]*tangent[j][p]+128)>>8);
  }
}
static inline void signal_predict(phase_state *s,int pos,int amp,int freq,int scale,int dens) {
  for(int d=0;d<2;d++){
    int i=d?pos>>3:pos&7, j=d?pos&7:pos>>3;
    const int *h=s->signal[d][j];
    if(REL_MODE!=25)seam_vote(s,d,i,j,amp,scale,dens,freq);
    int norm=amp+3+h[7]+h[8];
    int rel=clip(bitlen64(norm/(amp+3)),7);
    int votes[7]={h[1],h[2],h[0]-h[3],h[4],h[5],h[0]-h[3]-h[6],h[0]-h[6]};
    for(int k=0;k<7;k++){
      int v=votes[k],sign=nzsign(v);
      if(!sign)continue;
      int b=clip(bitlen64(iabs(v)/(32*(amp+3))),6);
      int m=(k<5?14400:34800)+1024*k;
      feature(s,m+i*8+b,sign);
      feature(s,m+64+64*i+8*j+b,sign);
      feature(s,m+576+32*i+8*scale+b,sign);
      feature(s,m+832+16*i+4*dens+scale,sign);
      int t=clip(bitlen64(iabs(v)/(8*norm)),7);

      feature(s,43000+512*k+32*i+8*scale+t,sign);
      feature(s,43256+512*k+32*i+4*rel+dens,sign);
    }
    int diff[3]={h[1]+h[4],2*(h[0]-h[3])+h[1]-h[4],h[2]+h[5]};
    for(int k=0;k<3;k++) {
      int v=diff[k],sign=nzsign(v);
      if(!sign)continue;
      int b=clip(bitlen64(iabs(v)/(32*(amp+3))),7);
      int m=31200+480*k;
      feature(s,m+8*i+b,sign);
      feature(s,m+64+32*i+8*scale+b,sign);
      feature(s,m+320+32*freq+8*dens+b,sign);
    }
  }
}
