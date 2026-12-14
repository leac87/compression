"""Subpixel refinement on a grid, in the coordinate frame after the homography."""
import numpy as np, cv2 as cv

def lift(grid,w,h,s,delta=0):
    # Resize a padded node array with grid spacing s and integer centers.
    # Explicit maps avoid half-pixel shifts from resize.
    y,x=np.indices((h,w),dtype=np.float32)
    return cv.remap(grid,(x+delta)/s,(y+delta)/s,cv.INTER_LINEAR,borderMode=cv.BORDER_REPLICATE)

def refine(t,b,nodes,seed,step):
    h,w=t.shape
    rows,cols=nodes.shape[:2]
    # Coarse inverse search. DIS expects ordinary intensities, then high
    # pass and robust gradient equations handle differences of exposure.
    tw,th=(w+3)//4,(h+3)//4
    def shrink(x):
        return cv.resize(x,(tw,th),interpolation=cv.INTER_AREA)
    solve=cv.DISOpticalFlow_create(cv.DISOPTICAL_FLOW_PRESET_MEDIUM)
    solve.setFinestScale(0)
    solve.setVariationalRefinementIterations(4)
    s=solve.calc(shrink(t),shrink(b),None)
    offset=nodes*np.array([tw/w,th/h],np.float32)
    flow=cv.remap(s,offset,None,cv.INTER_LINEAR,borderMode=cv.BORDER_REPLICATE)
    flow*=np.array([w/tw,h/th],np.float32)
    flow=cv.medianBlur(flow,3)
    bound=min(w,h)*.1
    flow=np.clip(flow,-bound,bound)
    # One 2x2 normal equation per node, integrated with a tent basis.
    # Two box filters produce that basis. Lag neighbor parameters per update.
    for scale,iterations in ((4,3),(2,3),(1,3)):
        stride=step//scale
        # Symmetric kernel on integer nodes, valid at borders by reflection.
        k=stride
        def aggregate(f):
            z=cv.boxFilter(f,-1,(k,k),anchor=(k//2,k//2))
            z=cv.boxFilter(z,-1,(k,k),anchor=((k-1)//2,(k-1)//2))
            d=z[::k,::k]
            return cv.copyMakeBorder(d,0,rows-len(d),0,cols-d.shape[1],cv.BORDER_REPLICATE)
        def details(img):
            v=img
            for _ in range(scale.bit_length()-1):v=cv.pyrDown(v)
            v=cv.GaussianBlur(v,(5,5),.72).astype('f')
            return v-cv.GaussianBlur(v,(0,0),3.2)
        A=details(t)
        B=details(b)
        # Sample a coarser subset at scale 1; no need to transmit the patches.
        spacing=2 if scale<=2 else 1
        yf,xf=np.indices(A[::spacing,::spacing].shape,dtype=np.float32)*spacing
        A=A[::spacing,::spacing]
        k//=spacing
        dx=cv.Sobel(B,cv.CV_32F,1,0,ksize=3,scale=.125)
        dy=cv.Sobel(B,cv.CV_32F,0,1,ksize=3,scale=.125)
        xgrid=xf/stride
        ygrid=yf/stride
        def warp(z,x,y):
            return cv.remap(z,x,y,cv.INTER_LINEAR,borderMode=cv.BORDER_REFLECT)
        for _ in range(iterations):
            dense=cv.remap(flow,xgrid,ygrid,cv.INTER_LINEAR)/scale
            X=xf+dense[:,:,0]; Y=yf+dense[:,:,1]
            v=warp(B,X,Y)
            rx=warp(dx,X,Y)
            ry=warp(dy,X,Y)
            diff=A-v
            weight=1/(1+diff**2/100)
            a=aggregate(weight*rx*rx)
            b0=aggregate(weight*rx*ry)
            c=aggregate(weight*ry*ry)
            u=aggregate(weight*diff*rx)
            v=aggregate(weight*diff*ry)
            # Weak membrane term where the image has no observable gradient.
            med=cv.medianBlur(flow,3)
            current=(med-flow)/scale
            penalty=.24/(1+.4*np.sum(current**2,axis=2))
            a+=penalty+.10;c+=penalty+.10
            u+=penalty*current[:,:,0];v+=penalty*current[:,:,1]
            den=a*c-b0*b0
            stepX=(u*c-b0*v)/den
            stepY=(a*v-b0*u)/den
            shift=np.stack([stepX,stepY],axis=2)
            flow+=np.clip(shift,-1.4,1.4)*scale*1.12
    stats={'medianResidualPx':round(float(np.median(np.linalg.norm(flow,axis=2))),3)}
    return seed+flow,stats
