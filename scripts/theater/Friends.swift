import Foundation
import CoreGraphics

enum Animal { case bear, panda, rabbit }
extension Stage {
    func eye(_ x:D,_ y:D,_ r:D=14,_ look:D=0,_ shut:Bool=false){
        if shut {
            curve(x-r,y+1,x,y-r*1.12,x+r,y+1,r*0.42,cocoa)
            return
        }
        egg(x,y,r,r*1.24,0x3b2730)
        oval(x+look*r*0.13-r*0.3,y-r*0.52,r*0.37,r*0.38,white)
        oval(x+r*0.34,y+r*0.38,r*0.18,r*0.18,cream)
    }
    func blink(_ delta:D=0)->Bool {
        let cycle=(t+delta).truncatingRemainder(dividingBy:3.15)
        return (cycle>2.92 && cycle<3.07)
    }
    // All characters pivot at their feet. Wings rotate relative to the shoulder.
    func chick(_ x:D,_ feet:D,_ scale:D=1,hop:D=0,tilt:D=0,wing:D=0.3,look:D=0,talk:Bool=false,seed:D=0,body:Int=0xffce32){
        let phase=t*3.2+seed*3.41
        shadow(x,feet+3,scale*125*max(0.54,1-hop/340))
        place(x,feet-hop,scale,tilt) {
            let breathe=3*sin(phase)
            for side in [-1.0,1.0] {
                place(side*41,-13+min(hop/12,7),1,0.09*side+min(hop/180,0.46)*side){
                    egg(0,0,37,15,0xff8830)
                }
            }
            place(0,breathe) {
                egg(0,-95,103,88,body)
                egg(0,-78,69,52,0xffefad)
                for side in [-1.0,1.0] {
                    let a=side<0 ? wing*0.35:wing
                    place(side*82,-126,1,-side*(0.44+a*1.88+0.08*sin(phase*1.3))) {
                        egg(0,44,33,64,lighter(body,-0.04))
                        oval(-8,38,10,31,white,0.14)
                    }
                }
                place(0,-127) {
                    // Knotted teal collar.
                    place(60,11,1,-0.68+0.1*sin(phase)) {egg(0,5,18,42,0x02ab96)}
                    egg(0,0,91,20,0x06bfa6)
                    oval(-37,-4,24,4,white,0.46)
                }
                place(look*6,-209,1,look*0.065+0.024*sin(phase)) {
                    for side in [-1.0,1.0] {
                        place(0,-98,1,(0.79+0.06*sin(phase))*side){
                            egg(0,-30,17,37,0x82be36)
                            line(0,0,0,-39,3,0x4f9b39)
                        }
                    }
                    egg(0,0,132,109,body,0.09)
                    glow(-39,-61,63,33,0xffffce,0.65)
                    for side in [-1.0,1.0] {
                        glow(side*83,30,29,17,0xff7258,0.8)
                        eye(side*52+look*9,-3,16,look,blink(seed))
                    }
                    let mouth:D = talk ? 8+7*sin(23*t):0
                    place(look*10,22) {
                        egg(0,17+mouth,23,15,0xe3531f)
                        if talk {oval(0,14+mouth*0.51,22,8+mouth*0.45,0x823626)}
                        egg(0,5,33,16,0xff8e1a)
                        oval(-8,0,10,3,0xffdc64)
                    }
                }
            }
        }
    }
    func critter(_ species:Animal,_ x:D,_ feet:D,_ size:D,look:D=0,wave:D=0,talk:Bool=false,chew:Bool=false,cold:Bool=false){
        let fur:Int=species == .bear ? 0xd9985b:0xfffaef
        let dark:Int=species == .panda ? 0x38424f:fur
        let paw:Int=species == .panda ? 0x34303b:0xf4c496
        let bob=sin(t*3.5)*2.8
        shadow(x,feet,164*size)
        place(x+(cold ? sin(41*t)*2.4:0),feet,size){
            egg(0,-126,118,129,fur)
            egg(0,-121,86,93,species == .bear ? 0xffe3b6:white)
            for side in [-1.0,1.0] {
                let a:D=side>0 ? 0.42+wave*1.92:0.38
                place(side*94,-186,1,-side*(a+0.025*sin(3.3*t))){
                    egg(0,53,39,78,dark)
                    oval(0,102,22,17,paw)
                }
                egg(side*63,-31,56,35,dark)
                oval(side*66,-24,31,17,paw)
            }
            place(look*6,-293+bob,1,0.025*sin(3*t)+0.04*look) {
                for side in [-1.0,1.0] {
                    if species == .rabbit {
                        place(side*64,-97,1,side*(0.29+0.09*sin(t*3))) {
                            egg(0,-43,38,97,fur)
                            oval(0,-52,20,69,0xffbfc2)
                        }
                    } else {
                        egg(side*109,-90,58,57,dark)
                        if species == .bear {egg(side*109,-90,38,37,0xdf8d74)}
                    }
                }
                egg(0,0,164,141,fur,0.15)
                place(look*14,0){
                    for side in [-1.0,1.0] {
                        if species == .panda {
                            place(side*65,-15,1,-side*0.55) {
                                egg(0,0,35,48,0x3c424c)
                            }
                        }
                        glow(side*103,21,29,18,0xff938a,0.64)
                        eye(side*64,-19,15,look,blink(1.1) || chew)
                    }
                    if species == .bear {egg(0,51,78,63,0xffe7bd,0.09)}
                    if talk {
                        let m=17+7*sin(19*t)
                        oval(0,70,33,m+5,cocoa)
                        oval(0,70+m*0.53,19,m*0.42,0xff9381)
                    } else {
                        let m:D=chew ? 6*sin(19*t):0
                        for side in [-1.0,1.0] {
                            curve(0,48+m,side*12,79+m,side*32,56+m,6,cocoa)
                        }
                    }
                    egg(0,33,species == .rabbit ? 18:31,species == .rabbit ? 13:21,species == .rabbit ? 0xe8868b:cocoa)
                    oval(-8,26,8,4,0xffdcd3,0.55)
                }
            }
        }
    }
    func hat(_ x:D,_ y:D,_ size:D){
        place(x,y,size) {
            egg(0,-31,124,82,red)
            for j in -4...4 {
                let off=D(j)*22
                curve(off*0.29,-102,off*0.96,-79,off,-10,5,0xd92949,0.7)
            }
            slab(-138,-24,276,47,18,0xff6059)
            for j in -6...6 {rect(D(j)*20-3,-19,7,37,3,0xff9486)}
            egg(-4,-117,33,33,white)
        }
    }
    func scarf(_ x:D,_ y:D,_ size:D){
        place(x,y,size) {
            place(62,34,1,-0.36) {
                slab(-26,0,52,105,14,0x0caf9e)
                for i in [12.0,44,76] {rect(-26,i,52,12,2,0x86eec9)}
                for i in -2...2 {line(D(i)*9,103,D(i)*9,119,5,0x177d79)}
            }
            slab(-127,-9,254,51,25,0x22c8ad)
            for j in -3...3 {rect(D(j)*32-5,-8,12,49,4,0x93f3cc)}
            egg(53,22,29,28,0x11ad9b)
        }
    }
    func boots(_ x:D,_ y:D,_ size:D){
        place(x,y,size){
            for side in [-1.0,1.0] {
                place(side*63,0) {
                    rect(-45,-64,90,54,10,gold)
                    egg(side*8,-25,54,28,0xffc229)
                    rect(-52,-77,104,20,8,0xff8d1d)
                    rect(side*8-55,-13,110,17,7,0xcc6026)
                    oval(side*35,-32,9,4,white,0.7)
                }
            }
        }
    }
}
