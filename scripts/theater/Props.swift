import Foundation
import CoreGraphics

extension Stage {
    func ball(_ x:D,_ y:D,_ scale:D=1,_ spin:D=0){
        place(x,y,scale,spin){
            egg(0,0,69,69,red)
            g.saveGState();g.addEllipse(in:CGRect(x:-68,y:-68,width:136,height:136));g.clip()
            curve(-76,35,-6,10,50,-67,17,cream)
            curve(-46,57,9,22,76,-30,10,0xffc549)
            g.restoreGState()
            oval(-26,-38,13,9,white,0.55)
        }
    }
    func wheel(_ x:D,_ y:D,_ r:D,_ spin:D){
        place(x,y,1,spin){
            egg(0,0,r,r,0x26394b)
            oval(0,0,r*0.72,r*0.72,cream)
            for i in 0...3 {
                let a=D(i)*D.pi/4
                line(-cos(a)*r*0.64,-sin(a)*r*0.64,cos(a)*r*0.64,sin(a)*r*0.64,r*0.13,red)
            }
            egg(0,0,r*0.31,r*0.31,0xe26338)
        }
    }
    func toy(_ n:Int,_ x:D,_ y:D,_ s:D,_ spin:D=0){
        if n==0 {ball(x,y,s,spin);return}
        place(x,y,s,spin) {
            if n==1 {
                slab(-64,-54,113,79,31,blue)
                rect(-48,-44,37,36,8,0xdef9ff)
                rect(-2,-44,37,36,8,0xdef9ff)
                slab(-94,-12,188,55,21,0x3e9bf1)
                oval(82,6,8,11,gold)
                for k in [-53.0,53] {wheel(k,40,26,spin)}
            } else {
                for i in [-1.0,1.0] {
                    slab(i*24-12,40,24,30,11,navy)
                    line(i*38,4,i*66,27,16,navy)
                    oval(i*68,30,13,13,mint)
                }
                slab(-42,-4,84,54,14,0x24b9a8)
                oval(0,23,10,10,0xffbb44)
                line(0,-62,0,-87,7,navy)
                oval(0,-88,11,11,red)
                slab(-61,-71,122,73,19,0x42cdb7)
                rect(-49,-61,98,52,17,navy)
                for k in [-21.0,21] {oval(k,-36,7,12,white)}
                curve(-8,-27,0,-19,8,-27,3,white)
            }
        }
    }
    func box(_ x:D,_ bottom:D,_ scale:D=1,front:Bool,closed:Bool=false){
        place(x,bottom,scale) {
            if !front {
                shadow(0,0,220)
                rect(-165,-157,330,145,24,0xaa5223)
                rect(-165,-155,330,41,18,0x6d3725)
            } else {
                slab(-162,-108,324,103,17,0xf69d43)
                slab(-175,-130,350,34,12,0xffc967)
                for k in -1...1 {star(D(k)*86,-53,26,cream)}
                if closed {slab(-172,-166,344,52,16,0xffba47)}
            }
        }
    }
    func food(_ n:Int,_ x:D,_ y:D,_ scale:D,_ angle:D=0){
        place(x,y,scale,angle){
            if n==0{
                curve(0,-22,2,-59,17,-77,9,0x81472e)
                place(-16,-55,1,0.53) {egg(0,0,28,13,0x74bf37)}
                egg(-18,0,45,54,0xf33b3c);egg(18,1,44,54,0xeb3039)
                oval(-34,-24,8,13,white,0.56)
            }else if n==1{
                curve(-52,-33,-37,85,65,5,43,0xf2a629)
                curve(-56,-40,-37,74,65,2,36,0xffdf35)
                curve(-55,-49,-38,56,69,-4,11,0xffff96)
                line(-53,-37,-65,-64,15,0xe9bd2a)
                rect(-74,-73,19,10,3,0x79502e)
                oval(79,0,5,7,0x845333)
            }else{
                polygon([(-38,0),(38,0),(0,49)],0xf33d39,22)
                egg(0,-8,58,43,red)
                for j in 0...2 {
                    let row=3-j
                    for k in 0...row {oval(D(k)*21-D(row)*10.5,D(j)*22-12,3,5,0xffdd7a)}
                }
                for k in -2...2 {place(0,-45,1,D(k)*0.86){egg(0,-13,10,23,0x4caa50)}}
            }
        }
    }
    func balloon(_ x:D,_ y:D,_ scale:D,_ n:Int,_ wobble:D){
        place(x,y,scale,wobble){
            curve(0,112,22*sin(t*2),192,-19*sin(t*1.9),273,4,0xfffcf9)
            polygon([(-10,128),(10,128),(0,108)],n,5)
            egg(0,0,101,117,n)
            place(-53,-59,1,0.6){oval(0,0,14,25,white,0.58)}
            oval(-75,-25,7,8,white,0.53)
        }
    }
    func shape(_ id:Int,_ x:D,_ y:D,_ scale:D,_ rot:D=0){
        place(x,y,scale,rot){
            switch id{
            case 0:slab(-124,-124,248,248,20,0x389bea)
            case 1:
                polygon([(-163,65),(0,-80),(163,65)],0xb62c3b,22)
                polygon([(-163,57),(0,-88),(163,57)],red,22)
            default:egg(0,0,65,65,0xffcf26,0.09)
            }
        }
    }
    func car(_ x:D,_ y:D,_ n:Int,_ spin:D){
        place(x,y) {
            let hue=[0x37b9aa,0xf2ae31,0x449cea][n]
            rect(-124,-18,248,18,8,0x31475b)
            slab(-104,-116,208,106,16,hue)
            slab(-112,-131,224,29,12,lighter(hue,0.15))
            star(0,-64,24,cream)
            for k in [-64.0,64] {wheel(k,2,34,spin)}
        }
    }
    func engine(_ x:D,_ y:D,_ spin:D){
        place(x,y){
            rect(-106,-108,146,108,14,0xd54048)
            rect(-112,-137,151,110,40,red)
            rect(-84,-201,50,87,3,navy)
            slab(-98,-219,78,31,11,gold)
            rect(13,-207,117,180,9,red)
            rect(31,-188,80,83,16,0xbfeff5)
            slab(-4,-226,150,32,12,navy)
            slab(-120,-43,259,33,14,0xffba4b)
            oval(-109,-87,16,22,0xffde69)
            wheel(59,-9,47,spin);wheel(-68,6,30,spin)
            let dx=19*cos(spin),dy=19*sin(spin)
            line(-68+dx,6+dy,59+dx,-9+dy,10,0xc2d0d6)
        }
        for i in 0..<5{
            let phase=(t/2.7+D(i)/5).truncatingRemainder(dividingBy:1)
            oval(x-60+140*phase,y-222-phase*237,16+phase*29,14+phase*24,white,0.76*(1-phase))
        }
    }
    func bubble(_ x:D,_ y:D,_ r:D){
        g.setStrokeColor(color(white,0.68));g.setLineWidth(2)
        g.strokeEllipse(in:CGRect(x:x-r,y:y-r,width:2*r,height:2*r))
        oval(x-r*0.36,y-r*0.54,r*0.24,r*0.13,white,0.84)
    }
    func fish(_ x:D,_ y:D,_ s:D){
        place(x,y,s,0.065*sin(3.6*t)){
            place(-92,0,1,0.18*sin(t*7)){
                polygon([(-37,-39),(17,0),(-37,39)],0xff832b,13)
            }
            egg(-14,-46,41,28,0xfe8430)
            egg(0,0,95,67,0xffa327)
            for k in [-52.0,0] {curve(k,-49,k-15,0,k,49,15,cream)}
            place(-16,17,1,0.28*sin(t*8)){egg(-16,4,33,17,0xfa7221)}
            eye(52,-11,11,0,blink())
            curve(58,16,72,24,79,14,4,cocoa)
        }
    }
    func turtle(_ x:D,_ y:D,_ s:D){
        place(x,y,s,0.09*sin(t*2.45)){
            for i in [-1.0,1.0]{
                place(44*i,32,1,0.51*sin(4*t)+i*0.45){egg(0,28,21,40,0x36b88b)}
            }
            egg(0,0,113,80,0x1b9269)
            for k in -1...1 {egg(D(k)*59,-19+(k==0 ? -12:0),27,31,0x86c747)}
            egg(0,34,108,22,0xd4ef85)
            egg(-115,-3,52,45,0x93d354)
            eye(-123,-10,10,0,blink(0.5))
            curve(-128,12,-136,21,-151,12,4,cocoa)
            place(-57,38,1,0.87+0.62*sin(t*3.9)){egg(0,37,20,55,0x5abb63)}
        }
    }
    func crab(_ x:D,_ y:D,_ s:D){
        place(x,y,s) {
            for side in [-1.0,1.0]{
                for i in 0..<3{
                    let z=D(i)
                    let a=sin(t*11+z+side)
                    curve(side*54,z*11,side*(121-z*15),3+z*12,side*(138-z*20),50+6*a,13,0xd23037)
                }
                place(side*74,-9,1,side*(0.74+0.24*sin(4*t))){
                    line(0,0,0,-63,18,red)
                    egg(0,-81,40,32,red)
                    for j in [-1.0,1.0] {place(20*j,-88,1,j*(0.23*sin(6*t))){egg(0,-13,15,26,red)}}
                }
                oval(side*33,-48,24,25,white)
                eye(side*33,-46,13,0,blink())
            }
            egg(0,0,86,48,0xff594c)
            curve(-23,7,0,31,23,7,6,cocoa)
            oval(44,10,10,6,0xffaea2)
            oval(-44,10,10,6,0xffaea2)
        }
    }
}
