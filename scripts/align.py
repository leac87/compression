"""Target -> reference correspondence. All decisions needed at decode go in one stream."""
from pathlib import Path
import cv2 as cv, numpy as np
import struct, sys, zlib, json, os, time
cv.setNumThreads(2)
cv.setRNGSeed(593)
cv.ocl.setUseOpenCL(False)

def read(path):
    img=cv.imdecode(np.fromfile(path,np.uint8),cv.IMREAD_GRAYSCALE|cv.IMREAD_IGNORE_ORIENTATION)
    if img is None or img.size>48*1024*1024: raise ValueError('bad mesh image')
    return img

def global_fit(t,b):
    h,w=t.shape
    scale=min(1,1536/max(w,h))
    dims=round(w*scale),round(h*scale)
    s=cv.SIFT_create(nfeatures=6000,contrastThreshold=.027)
    def features(img):
        kp,d=s.detectAndCompute(cv.resize(img,dims,interpolation=cv.INTER_AREA),None)
        if d is None or len(kp)<8: raise ValueError('too few keypoints')
        xy=(np.array([k.pt for k in kp])+.5)*(w/dims[0],h/dims[1])-.5
        d=np.sqrt(d/(np.sum(d,axis=1,keepdims=True)+1e-7))
        return xy,d
    x,dx=features(t)
    y,dy=features(b)
    m=cv.FlannBasedMatcher(dict(algorithm=1,trees=4),dict(checks=64)).knnMatch(dx,dy,k=2)
    matches=[a for a,r in m if a.distance<.78*r.distance]
    if len(matches)<9: raise ValueError('few matching features')
    X=x[[a.queryIdx for a in matches]]
    Y=y[[a.trainIdx for a in matches]]
    H,msk=cv.findHomography(X,Y,cv.USAC_MAGSAC,4/scale,maxIters=3000,confidence=.999)
    if H is None or msk.sum()<max(8,len(matches)*.06): raise ValueError('no geometric consensus')
    pts=np.array([[0,0],[w,0],[w,h],[0,h]],np.float64)
    Z=cv.perspectiveTransform(pts[None],H)[0]
    if np.max(np.abs(pts-Z))>9*max(h,w) or not cv.isContourConvex(Z.astype(np.float32)) or not .06<cv.contourArea(Z.astype(np.float32))/w/h<48:
        raise ValueError('invalid perspective')
    return H,{'matches':len(matches),'inliers':int(msk.sum())}

def highpass(img):
    f=cv.GaussianBlur(img,(0,0),3)
    return cv.addWeighted(img,2,f,-2,128)

def refine(t,b,nodes,seed,step):
    # Coarse-to-fine optical flow, seeded by the global model. Only smooth
    # deviations from that model. Neighbours fill in textureless patches.
    h,w=t.shape
    points=nodes.reshape(-1,1,2).copy()
    points[:,:,0]=np.clip(points[:,:,0],8,w-9)
    points[:,:,1]=np.clip(points[:,:,1],8,h-9)
    flow0=seed.reshape(-1,1,2)
    def track(A,B,start,r,levels):
        return cv.calcOpticalFlowPyrLK(A,B,points,start.copy(),winSize=(r,r),maxLevel=levels,
             criteria=(cv.TERM_CRITERIA_EPS|cv.TERM_CRITERIA_COUNT,18,.012),
             flags=cv.OPTFLOW_USE_INITIAL_FLOW,minEigThreshold=.00008)
    z,st,err=track(t,b,points+flow0,37,4)
    a,c=highpass(t),highpass(b)
    # Use both an unmodified image pyramid and a detail pyramid. If the
    # exposure changed, tracking on raw signal can drift by many pixels.
    alt,sa,ea=track(a,c,points+flow0,35,3)
    z,st,err=track(a,c,z,27,1)
    alt,sa,ea=track(a,c,alt,27,1)
    use=(sa>0)&((st==0)|(ea<err))
    z=np.where(use[:,:,None],alt,z)
    st=np.where(use,sa,st)
    err=np.where(use,ea,err)
    delta=(z-points-flow0).reshape(seed.shape)
    valid=((st>0)&(err<32)).reshape(seed.shape[:2])&(np.linalg.norm(delta,axis=2)<max(w,h)*.055)
    weight=valid.astype(np.float32)
    delta[~valid]=0
    def smooth(delta,weight,sigma):
        g=lambda x:cv.GaussianBlur(x,(0,0),sigma)
        return g(delta*weight[...,None])/(g(weight)[...,None]+.00001)
    estimate=smooth(delta,weight,1.25)
    for _ in range(2):
        med=cv.medianBlur(np.where(valid[...,None],delta,estimate),3)
        diff=np.linalg.norm(delta-med,axis=2)
        trust=weight/(1+(diff/1.7)**2)
        estimate=smooth(delta,trust,.90)
    diff=np.linalg.norm(delta-med,axis=2)
    trust=weight/(1+(diff/1.4)**2)
    coverage=cv.GaussianBlur(trust,(0,0),1.35)
    shift=estimate+(delta-estimate)*(.72*trust[...,None])
    shift[coverage<.04]=0
    return seed+shift,dict(valid=round(float(valid.mean()),4),support=round(float((coverage>.25).mean()),4),medianResidualPx=round(float(np.median(np.linalg.norm(shift,axis=2))),3))

def encode(t,b,step,global_only):
    if t.shape!=b.shape: raise ValueError('different mesh geometry')
    h,w=t.shape
    if min(h,w)<80: raise ValueError('small mesh')
    try:
        if step==0:
            step=128
            global_only=True
            raise ValueError('identity control')
        H,stats=global_fit(t,b)
    except ValueError as e:
        H=np.eye(3)
        stats={'matches':0,'inliers':0,'fallback':str(e)}
    advanced=step>=256
    step%=256
    rows=(h-1)//step+2
    cols=(w-1)//step+2
    nodes=np.indices((rows,cols),dtype=np.float32)[::-1].transpose(1,2,0).copy()*step
    flow=cv.perspectiveTransform(nodes,H)-nodes
    if not global_only:
        warped=cv.warpPerspective(b,H,(w,h),flags=cv.INTER_LINEAR | cv.WARP_INVERSE_MAP,borderMode=cv.BORDER_REPLICATE)
        refine_method=refine
        if advanced:
            sys.path.insert(0,str(Path(__file__).resolve().parent))
            from fit import refine as refine_method
        correction,local=refine_method(t,warped,nodes,np.zeros_like(nodes),step)
        flow=cv.perspectiveTransform(nodes+correction,H)-nodes
        stats.update(local)
    q=np.rint(flow*8).clip(-32768,32767).astype(np.int32)
    pred=q.copy()
    pred[1:]-=pred[:-1].copy()
    pred[:,1:]-=pred[:,:-1].copy()
    # Group low bytes, high bytes and axes. Zigzag signed residuals modulo 2^16.
    pred=pred.transpose(2,0,1).astype(np.int16)
    coded=((pred<<1)^(pred>>15)).astype('<u2').copy()
    data=coded.view('u1').reshape(-1,2).T.copy().tobytes()
    payload=struct.pack('<3sHHB',b'MS2',w,h,step)+zlib.compress(data,9)
    stats.update(step=step,globalOnly=global_only,bytes=len(payload))
    return payload,stats

if __name__=='__main__':
    start=time.perf_counter()
    target,base,out=sys.argv[1:4]
    arg=int(sys.argv[4]) if len(sys.argv)>4 else 296
    payload,stats=encode(read(target),read(base),abs(arg),arg<0)
    stats.update(ms=round((time.perf_counter()-start)*1000))
    with open(out,'xb') as stream: stream.write(payload)
    print(json.dumps(stats))
