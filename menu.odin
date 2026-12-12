
package main
import "core:math/rand"
import "core:fmt"
import rl "vendor:raylib"
import "core:math/linalg"

// 168px
PADDING:: 30

genMenu:: proc(state:^Scenes){
    widthText:i32=(rl.GetScreenWidth()/2)-(200/2)
    rl.DrawText("My Game",widthText,100,40,rl.WHITE)
    xButton:f32=f32(rl.GetScreenWidth()/2)-(200/2)
    yButton:f32=f32(140+PADDING)
    if rl.GuiButton({xButton,yButton,200,100},"Start Game"){
        state^=.GAME
    }
    xButton=f32(rl.GetScreenWidth()/2)-(200/2)
    yButton=f32(140+200+PADDING)
    if rl.GuiButton({xButton,yButton,200,100},"Quit"){
        state^=.QUIT
    }

}