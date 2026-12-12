package main

import "core:math/rand"
import "core:fmt"
import rl "vendor:raylib"
import "core:math/linalg"

Bullets::struct{
    position:rl.Vector2,
    acceleration:rl.Vector2,
    disabled:bool, 
    color:rl.Color
}

Enemies::struct{
    position:rl.Vector2,
    acceleration:rl.Vector2,
    color:rl.Color
}

generateEnemies::proc(player:rl.Rectangle) -> Enemies{
    randVal:int = rand.int_range(0,3)
    enemy:Enemies
    switch (randVal){
        case 0:
            y:int=(rand.int_range(0,int(rl.GetScreenHeight())))
            enemy.position=rl.Vector2{f32(0),f32(y)}
            break;
        case 1:
            x:int=(rand.int_range(0,int(rl.GetScreenWidth())))
            enemy.position=rl.Vector2{f32(x),f32(0)}
            break;
        case 2:
            y:int=(rand.int_range(0,int(rl.GetScreenHeight())))
            enemy.position=rl.Vector2{f32(rl.GetScreenWidth()),f32(y)}
            break;
        case 3:
            x:int=(rand.int_range(0,int(rl.GetScreenWidth())))
            enemy.position=rl.Vector2{f32(x),f32(rl.GetScreenHeight())}
            break;
    }
    enemy.acceleration=(linalg.normalize(enemy.position+rl.Vector2{player.x,player.y}))*5.0
    enemy.color=rl.BLUE
    return enemy
}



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
            for &enemy in enemies{
                enemy.position+=enemy.acceleration
                rl.DrawRectangleRec(rl.Rectangle{enemy.position.x,enemy.position.y,60,60},enemy.color)
            }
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

main :: proc() {
    width:i32 =800;
    height:i32 = 600;
    
    rl.InitWindow(width,height,"Hello World")

    rl.SetTargetFPS(60);
  
    proba:rl.Rectangle=rl.Rectangle{x=f32(width/2 - 40),y=f32((height-40)/2),width=f32(80.0),height=f32(80.0)};

    camara:rl.Camera2D
    camara.target=rl.Vector2{proba.x,proba.y}
    camara.offset=rl.Vector2{f32(rl.GetRenderWidth()/2.0),f32(rl.GetRenderHeight()/2.0)}
    camara.rotation=0.0
    camara.zoom=1.0
    
    bullets: [dynamic]Bullets
    defer delete(bullets)
    enemiesArr: [dynamic]Enemies
    defer delete(enemiesArr)
    for rl.WindowShouldClose()==false {

       
        

        processMaus:rl.Vector2=rl.GetScreenToWorld2D(rl.GetMousePosition(),camara)
        append(&enemiesArr,generateEnemies(proba))

        processInput(&proba,&camara,&bullets,processMaus)
        

        rl.BeginDrawing();
            rl.ClearBackground(rl.RAYWHITE);
            insideCamera(camara,proba,&bullets,&enemiesArr)
            rl.DrawText("Congrats! on creating a window",100,200,20,rl.LIGHTGRAY);
            // text:string="x:",processMaus.x," y:",processMaus.y
            coordinates:cstring = fmt.ctprintf("x: %.0f y: %.0f",processMaus.x,processMaus.y)
            rl.DrawText(coordinates,30,30,20,rl.RED)
        rl.EndDrawing();

        free_all(context.temp_allocator)
    }
   
    rl.CloseWindow();
    
}