import Foundation
import CoreGraphics
extension Stage {
    func balloons(){
        chick(480,676,0.72,hop:41*bounce(t,1.3,0.85),wing:0.54+0.37*sin(6*t),look:0.55*sin(t*1.06))
        for i in 0..<3 {
            let start=2.0+5.13*D(i)
            let fly=f(t,22.4+D(i)*0.47,3.2)
            let x=323+318*D(i)+20*sin(1.93*t+D(i))
            let y=978-768*ease(t,start,2.24)+20*cos(t*2.2+D(i)*2)-546*fly*fly
            let scale=1.15+0.15*bounce(t,start+3.98,0.81)+0.12*bounce(t,18.68+D(i)*0.7,0.51)
            balloon(x,y,scale,skyColors[i],0.09*sin(t*1.97+D(i)))
            sparkle(x,y,166,start+3.99)
        }
    }
    func move(){
        let dance=ease(t,18.57,0.5)
        let wave=ease(t,11.1,0.38)-ease(t,17.5,0.54)
        var y:D=0
        for p in [3.75,5.25,6.75,8.25]{y += 149*bounce(t,p,1.05)}
        let tilt=0.18*sin(t*7)*dance+0.14*wave*sin(t*2)
        let wing=0.2+wave*(0.44+0.35*cos(t*9))+0.52*(y/150)+dance*(0.29+0.3*sin(6*t))
        let x=640+70*dance*sin(4*t)
        let scale=1.23-0.31*ease(t,23.8,1.5)
        chick(x,604,scale,hop:y+42*abs(sin(t*6))*dance,tilt:tilt,wing:wing,talk:t<2.75)
        if t>23.6{
            let enter=ease(t,23.6,2.7)
            for i in [-1.0,1.0] {
                let dx=mix(807,362,enter)
                chick(x+dx*i,604,0.69,hop:36*abs(sin(t*6)),tilt:tilt,wing:wing,seed:i+1,body:i<0 ? 0xffcb62:0xffb042)
            }
        }
    }
    func shapes(){
        let x=767.0
        chick(244,558,0.9,hop:22*bounce(t,1,1.05),wing:0.65+sin(4*t)*0.16,look:1)
        for i in 0..<3 {
            let start=[3.49,9.6,15.67][i]
            let show=[6.86,13.04,18.9][i]
            let p=ease(t,show,1.23)
            let dest=[466.0,276,464][i]
            let px=mix([608.0,935,445][i],x,p)
            let py=mix([244.0,185,345][i],dest,p)
            let scale=appear(t,start,0.8)*mix(i==2 ? 1.45:0.86,i==2 ? 0.75:1,p)
            shape(i,px,py,scale,(1-p)*0.07*sin(4*t))
            sparkle(px,py,i==2 ? 79:153,show+1)
        }
        if t>26.5 {
            let p=ease(t,26.7,1)
            let s=0.25*p
            chick(x,509,s,wing:0.53+0.43*sin(8*t),talk:t>28.2 && t<29.4)
        }
    }
    func whereBall(){
        // Normalized y coordinates keep the sphere tangent to the table and rug.
        for k in [502.0,865] {slab(k,340,34,237,12,0xb67143)}
        rect(492,340,422,40,10,0xbb6b3a)
        slab(451,307,502,55,21,0xffac58)
        chick(221,544,0.87,hop:18*bounce(t,0.6,1),wing:0.53+0.22*sin(t*3.4),look:0.85)
        box(1084,601,0.8,front:false)
        var x=632.0,y=243.0
        if t<3.8 {
            x=mix(351,632,ease(t,1.05,2.75))
            y=243-144*bounce(t,1.05,2.65)
        } else if t>=10 && t<15{
            // Roll to the left lip, fall and rebound beneath the table.
            x=632-261*ease(t,10,2.06)+334*ease(t,12.13,2.87)
            y=243+292*pow(f(t,12.06,1.16),2)-68*bounce(t,13.22,0.86)-16*bounce(t,14.08,0.52)
        } else if t>=15{
            let p=f(t,22.6,1.76)
            x=705+379*ease(t,22.6,1.76)
            y=535+16*p-205*4*p*(1-p)
        }
        if t<24.36 {
            let a:D=t<11.54 ? 307:601
            shadow(x,a,85,0.22)
            ball(x,y,0.92,x/65)
        } else {
            ball(1084,515+6*sin(t*2),0.92)
        }
        box(1084,601,0.8,front:true)
        for pin in [(4.0,632.0,243.0),(15.0,705.0,535.0),(25.5,1084.0,501.0)] {
            sparkle(pin.1,pin.2,97,pin.0)
        }
    }
}
