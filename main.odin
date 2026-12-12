package main

import "core:math/rand"
import "core:fmt"
import rl "vendor:raylib"
import "core:math/linalg"


SIZE_BULLET::   20.5
SIZE_ENEMY::    60.0
Bullets::struct{
    position:rl.Vector2,
    acceleration:rl.Vector2,
    disabled:bool, 
    color:rl.Color
}

Enemies::struct{
    position:rl.Vector2,
    acceleration:rl.Vector2,
    disabled:bool,
    color:rl.Color
}

Player::struct{
    rect:rl.Rectangle,
    puntiation:int,
    life:int
}

Scenes::enum{
    MENU,
    GAME,
    GAME_OVER
}






main :: proc() {
    width:i32 =800;
    height:i32 = 600;
    SPAWN_INTERVAL :: 2.0
    spawnTimer:f32 = 0
    rl.InitWindow(width,height,"Hello World")

    rl.SetTargetFPS(60);
    CurrentState:Scenes = Scenes.MENU
    play:Player
    play.rect=rl.Rectangle{x=f32(width/2 - 40),y=f32((height-40)/2),width=f32(80.0),height=f32(80.0)};
    play.life=10
    play.puntiation=0

    camara:rl.Camera2D
    camara.target=rl.Vector2{play.rect.x,play.rect.y}
    camara.offset=rl.Vector2{f32(rl.GetRenderWidth()/2.0),f32(rl.GetRenderHeight()/2.0)}
    camara.rotation=0.0
    camara.zoom=1.0
    
    bullets: [dynamic]Bullets
    defer delete(bullets)
    enemiesArr: [dynamic]Enemies
    defer delete(enemiesArr)
    for rl.WindowShouldClose()==false {
        rl.BeginDrawing();
        processMaus:rl.Vector2=rl.GetScreenToWorld2D(rl.GetMousePosition(),camara)
       
        if CurrentState == Scenes.GAME{

            spawnTimer+=rl.GetFrameTime()
            if spawnTimer>=SPAWN_INTERVAL{
                spawnTimer-=SPAWN_INTERVAL
                append(&enemiesArr,generateEnemies(play.rect, camara))
            }
            processInput(&play.rect,&camara,&bullets,processMaus)
            checkColisions(&bullets,&enemiesArr,&play)
        }
        
            if CurrentState == Scenes.MENU{
                rl.ClearBackground(rl.BLUE);
                
            }else if CurrentState==Scenes.GAME{
                rl.ClearBackground(rl.RAYWHITE);

                insideCamera(camara,play.rect,&bullets,&enemiesArr)
                coordinates:cstring = fmt.ctprintf("x: %.0f y: %.0f",processMaus.x,processMaus.y)
                infoGm:cstring = fmt.ctprintf("points: %d life: %d",play.puntiation,play.life)
                rl.DrawText(coordinates,30,30,20,rl.RED)
                rl.DrawText(infoGm,60,60,20,rl.RED)
            }else if CurrentState==Scenes.GAME_OVER{

            }
            
        rl.EndDrawing();

        free_all(context.temp_allocator)
    }
   
    rl.CloseWindow();
    
}