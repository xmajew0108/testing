package main


import "core:math/rand"
import "core:fmt"
import rl "vendor:raylib"
import "core:math"
import "core:math/linalg"


insideCamera:: proc(camara:rl.Camera2D,rectan:rl.Rectangle,bullets:^[dynamic]Bullets,enemies:^[dynamic]Enemies){
    rl.BeginMode2D(camara)
            rl.DrawRectangleRec(rectan, rl.MAROON);
            idx:int
            for idx < len(bullets){
                if bullets[idx].disabled {
                    ordered_remove(bullets,idx) 
                    continue
                }
                bullets[idx].position+=bullets[idx].acceleration
                rl.DrawCircle(i32(bullets[idx].position.x),i32(bullets[idx].position.y),20.5,bullets[idx].color)
                idx += 1
            }
            idx=0
            for idx< len(enemies){
                if enemies[idx].disabled {
                    ordered_remove(enemies,idx)
                    continue
                }
                enemies[idx].position+=enemies[idx].acceleration
                rl.DrawRectangleRec(rl.Rectangle{enemies[idx].position.x,enemies[idx].position.y,60,60},enemies[idx].color)
                idx+=1
            }
            // circleRad:f32=math.sqrt(((rectan.width/2)*(rectan.width/2)+((rectan.height/2)*(rectan.height/2))))
            mouse:rl.Vector2=rl.GetScreenToWorld2D(rl.GetMousePosition(),camara)
            center    := rl.Vector2{rectan.x + rectan.width/2, rectan.y + rectan.height/2}
            circleRad := linalg.length(rl.Vector2{rectan.width/2, rectan.height/2})

            dir   := mouse - center
            angle := math.to_degrees(math.atan2(dir.y, dir.x))   // where the mouse is, in degrees

            SPREAD :: 30.0   // half the arc width, in degrees
            rl.DrawRing(center, circleRad+2, circleRad + 8, angle - SPREAD, angle + SPREAD, 16, rl.GRAY)
    rl.EndMode2D()
}



processInput::proc(rectan:^rl.Rectangle, camara:^rl.Camera2D,bullets:^[dynamic]Bullets,position:rl.Vector2){
    
        if (rl.IsKeyDown(rl.KeyboardKey.W)){
            fmt.println("W: ",rectan.y);
            rectan.y-=3.0;
        }
        if (rl.IsKeyDown(rl.KeyboardKey.A)){
            rectan.x-=3.0;
        }
        if (rl.IsKeyDown(rl.KeyboardKey.S)){
            rectan.y+=3.0;
        }
        if (rl.IsKeyDown(rl.KeyboardKey.D)){
            rectan.x+=3.0;
        }

        camara.target=rl.Vector2{rectan.x + rectan.width/2, rectan.y + rectan.height/2}

        if rl.IsMouseButtonPressed(rl.MouseButton.LEFT){
            center := rl.Vector2{rectan.x + rectan.width/2, rectan.y + rectan.height/2}
            dir    := linalg.normalize0(position - center)

            if dir != 0 {
                BULLET_RADIUS :: 5.0
                GAP           :: 4.0
                half := rectan.width/2 + BULLET_RADIUS + GAP   

                scale := half / max(abs(dir.x), abs(dir.y))
                spawn := center + dir * scale

                append(bullets, Bullets{
                    position     = spawn,
                    acceleration = dir * 5.0,
                    disabled     = false,
                    color        = rl.BLACK,
                })
            }
        }
    }

    
generateEnemies::proc(player:rl.Rectangle, camara:rl.Camera2D) -> Enemies{
    w := f32(rl.GetScreenWidth())
    h := f32(rl.GetScreenHeight())

    // pick a point on the screen border (in screen coordinates)
    screenPos: rl.Vector2
    switch rand.int_range(0,4){ // 0..3 -> all four sides
        case 0: screenPos = {0, rand.float32_range(0,h)} // left
        case 1: screenPos = {rand.float32_range(0,w), 0} // top
        case 2: screenPos = {w, rand.float32_range(0,h)} // right
        case 3: screenPos = {rand.float32_range(0,w), h} // bottom
    }

    enemy:Enemies
    // enemies are drawn inside BeginMode2D, so convert to world coordinates
    enemy.position = rl.GetScreenToWorld2D(screenPos, camara)

    playerCenter := rl.Vector2{player.x + player.width/2, player.y + player.height/2}
    // direction = target - origin
    enemy.acceleration = linalg.normalize0(playerCenter - enemy.position) * 5.0
    enemy.color=rl.BLUE
    return enemy
}


checkColisions::proc(bullets:^[dynamic]Bullets,enemies:^[dynamic]Enemies,play:^Player,state:^Scenes){
    for &b in bullets {
        if b.disabled do continue
        for &e in enemies {
            if e.disabled do continue
            rect := rl.Rectangle{e.position.x, e.position.y, SIZE_ENEMY, SIZE_ENEMY}
            if rl.CheckCollisionCircleRec(b.position, SIZE_BULLET, rect) {
                play.puntiation+=1
                b.disabled = true
                e.disabled = true
                break // this bullet is used up
            }
        }
    }

    for &e in enemies{
        if e.disabled do continue
        if rl.CheckCollisionRecs(rl.Rectangle{e.position.x,e.position.y,SIZE_ENEMY,SIZE_ENEMY},play.rect){
            play.life-=1
            if play.life==0{
                state^=.GAME_OVER
            }
            e.disabled=true
        }
    }

}