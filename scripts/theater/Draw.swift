import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// Film space is always 1280 x 720 with y increasing toward the ground.
typealias D = Double
let tau = D.pi * 2
func unit(_ t:D)->D { max(0,min(1,t)) }
func f(_ t:D,_ start:D,_ length:D)->D { unit((t-start)/length) }
func ease(_ t:D,_ start:D,_ length:D)->D { let p=f(t,start,length); return p*p*(3-2*p) }
func mix(_ a:D,_ b:D,_ p:D)->D { a+(b-a)*p }
func bounce(_ t:D,_ start:D,_ length:D)->D { let p=f(t,start,length);return 4*p*(1-p) }
func pulse(_ t:D,_ start:D,_ length:D)->D { sin(.pi*f(t,start,length)) }
func appear(_ t:D,_ start:D,_ duration:D=0.54)->D {
    let p=f(t,start,duration)-1
    return 1+2.35*p*p*p+1.35*p*p
}
let rgb = CGColorSpaceCreateDeviceRGB()
let cream=0xfff1cd, white=0xffffff, cocoa=0x4b2f33, red=0xf2464c, gold=0xffbe2f, mint=0x28c7ad, blue=0x248ee9, navy=0x25436c
let skyColors=[0xff443f,0xffd928,0x2385f2]
func color(_ n:Int, _ a:D=1)->CGColor {
    CGColor(red:D((n>>16)&255)/255,green:D((n>>8)&255)/255,blue:D(n&255)/255,alpha:a)
}
func lighter(_ n:Int, _ k:D)->Int {
    var out=0
    for i in [0,8,16] {
        let a=D((n>>i)&255)
        out |= Int(mix(a,k>0 ? 255:0,abs(k)))<<i
    }
    return out
}
func loadImage(_ url:URL)->CGImage {
    let source=CGImageSourceCreateWithURL(url as CFURL,nil)!
    return CGImageSourceCreateImageAtIndex(source,0,[kCGImageSourceShouldCacheImmediately:true] as CFDictionary)!
}
func jpeg(_ image:CGImage, _ url:URL){
    let d=CGImageDestinationCreateWithURL(url as CFURL,UTType.jpeg.identifier as CFString,1,nil)!
    CGImageDestinationAddImage(d,image,[kCGImageDestinationLossyCompressionQuality:0.89] as CFDictionary)
    precondition(CGImageDestinationFinalize(d))
}
struct Stage{
    let g:CGContext
    let t:D
    func place(_ x:D,_ y:D,_ scale:D=1,_ rotate:D=0,_ opacity:D=1,_ body:()->Void){
        if scale<0.001 || opacity<=0 {return}
        g.saveGState()
        g.translateBy(x:x,y:y)
        if rotate != 0 {g.rotate(by:rotate)}
        if scale != 1 {g.scaleBy(x:scale,y:scale)}
        if opacity<1 {g.setAlpha(opacity);g.beginTransparencyLayer(auxiliaryInfo:nil)}
        body()
        if opacity<1 {g.endTransparencyLayer()}
        g.restoreGState()
    }
    func image(_ image:CGImage,x:D=0,y:D=0,w:D=1280,h:D=720){
        g.saveGState()
        g.translateBy(x:x,y:y+h)
        g.scaleBy(x:1,y:-1)
        g.draw(image,in:CGRect(x:0,y:0,width:w,height:h))
        g.restoreGState()
    }
    func oval(_ x:D,_ y:D,_ rx:D,_ ry:D,_ n:Int,_ alpha:D=1) {
        guard rx>0,ry>0 else{return}
        g.setFillColor(color(n,alpha))
        g.fillEllipse(in:CGRect(x:x-rx,y:y-ry,width:rx*2,height:ry*2))
    }
    func glow(_ x:D,_ y:D,_ rx:D,_ ry:D,_ n:Int,_ alpha:D){
        guard rx>0,ry>0 else{return}
        place(x,y){
            g.scaleBy(x:rx,y:ry)
            let grad=CGGradient(colorsSpace:rgb,colors:[color(n,alpha),color(n,0)] as CFArray,locations:[0,1])!
            g.drawRadialGradient(grad,startCenter:.zero,startRadius:0,endCenter:.zero,endRadius:1,options:[])
        }
    }
    func egg(_ x:D,_ y:D,_ rx:D,_ ry:D,_ n:Int,_ shade:D=0.16){
        guard rx>0,ry>0 else{return}
        place(x,y){
            g.scaleBy(x:rx,y:ry)
            g.addEllipse(in:CGRect(x:-1,y:-1,width:2,height:2));g.clip()
            let grad=CGGradient(colorsSpace:rgb,colors:[color(lighter(n,0.31)),color(n),color(lighter(n,-shade))] as CFArray,locations:[0,0.68,1])!
            g.drawRadialGradient(grad,startCenter:CGPoint(x:-0.23,y:-0.38),startRadius:0,endCenter:CGPoint(x:-0.12,y:-0.25),endRadius:1.26,options:.drawsAfterEndLocation)
        }
    }
    func rect(_ x:D,_ y:D,_ w:D,_ h:D,_ r:D,_ n:Int,_ a:D=1){
        guard w>0,h>0 else{return}
        let rr=min(w/2,h/2,r)
        g.addPath(CGPath(roundedRect:CGRect(x:x,y:y,width:w,height:h),cornerWidth:rr,cornerHeight:rr,transform:nil))
        g.setFillColor(color(n,a));g.fillPath()
    }
    func slab(_ x:D,_ y:D,_ w:D,_ h:D,_ r:D,_ n:Int){
        rect(x,y+5,w,h,r,lighter(n,-0.23))
        rect(x,y,w,h,r,n)
        rect(x+r*0.7,y+4,w-r*1.4,5,2.5,white,0.28)
    }
    func line(_ x:D,_ y:D,_ xx:D,_ yy:D,_ width:D,_ n:Int,_ alpha:D=1){
        g.setStrokeColor(color(n,alpha));g.setLineWidth(width);g.setLineCap(.round)
        g.move(to:CGPoint(x:x,y:y));g.addLine(to:CGPoint(x:xx,y:yy));g.strokePath()
    }
    func curve(_ x:D,_ y:D,_ cx:D,_ cy:D,_ xx:D,_ yy:D,_ width:D,_ n:Int,_ a:D=1){
        g.setStrokeColor(color(n,a));g.setLineWidth(width);g.setLineCap(.round)
        g.move(to:CGPoint(x:x,y:y));g.addQuadCurve(to:CGPoint(x:xx,y:yy),control:CGPoint(x:cx,y:cy));g.strokePath()
    }
    func polygon(_ points:[(D,D)],_ n:Int,_ round:D=0){
        g.move(to:CGPoint(x:points[0].0,y:points[0].1))
        for (x,y) in points.dropFirst(){g.addLine(to:CGPoint(x:x,y:y))}
        g.closePath()
        g.setFillColor(color(n));g.setStrokeColor(color(n));g.setLineWidth(round);g.setLineJoin(.round)
        g.drawPath(using: round>0 ? .fillStroke:.fill)
    }
    func star(_ x:D,_ y:D,_ r:D,_ n:Int,_ angle:D=0){
        if r<0.3{return}
        var vertices=[(D,D)]()
        for i in 0..<10 {
            let a=D(i)*D.pi/5+angle
            let d=i%2==0 ? r:r*0.51
            vertices.append((x+sin(a)*d,y-cos(a)*d))
        }
        polygon(vertices,n,r*0.13)
    }
    func sparkle(_ x:D,_ y:D,_ radius:D,_ start:D,_ duration:D=1.25){
        let a=f(t,start,duration)
        if a<=0 || a>=1 {return}
        for k in 0..<11 {
            let phi=D(k)*tau/11
            let r=radius*(0.5+0.65*a)*(k%2==0 ? 1:0.78)
            let s=sin(a*D.pi)*D(8+k%5*2)
            star(x+r*cos(phi),y+r*sin(phi)+30*a*a,s,[0xfffff5,0xffda35,0xff8346][k%3],a*2)
        }
    }
    func shadow(_ x:D,_ y:D,_ r:D,_ opacity:D=0.25){
        glow(x,y,r,r*0.19,0x534024,opacity)
    }
    func snow(){
        for i in 0..<70{
            let z=D(i%6)
            let x=D((i*281+147)%1340)-30+20*sin(t*(0.8+z*0.1)+D(i))
            let y=(D(i*199)+t*(48+z*14)).truncatingRemainder(dividingBy:780)-30
            oval(x,y,2+z,2+z,white,0.54)
        }
    }
}
