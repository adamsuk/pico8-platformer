gravity = 0.25

player = {}
player.x = 20
player.y = 96
player.w = 7
player.h = 7
-- player.h = 2 -- make the avatar height tiny until I deal with floor collisions
player.sprite = 0
player.speed = 2
player.moving = 0
player.anim_rate = 10 // as in 10 frames per movement
player.movement_counter = 0
player.vy = 0
player.jump = 4

function _init()
  last = time()
end

function isplatform(tile)
	if (tile>=48 and tile<=63) return true
	
	return false
end

-- improved collide that checks the four corners of the hitbox at a proposed position
function collide_at(x, y)
  local tile1 = mget(flr(x/8), flr(y/8))
  local tile2 = mget(flr((x+player.w)/8), flr(y/8))
  local tile3 = mget(flr(x/8), flr((y+player.h)/8))
  local tile4 = mget(flr((x+player.w)/8), flr((y+player.h)/8))
  return isplatform(tile1) or isplatform(tile2) or isplatform(tile3) or isplatform(tile4)
end

function moveanim()
    player.movement_counter += 1
    if player.movement_counter >= player.anim_rate then
        player.sprite += 1
        if player.sprite > 2 then
            player.sprite = 1
        end
        player.movement_counter = 0
    end
end

function _update()
    player.moving = 0
    fps = 1 / (time() - last)
    last = time()

    -- horizontal (kept original button style)
    if (btn(0)) then
        player.moving = -1
        local nx = player.x - player.speed
        if not collide_at(nx, player.y) then
            player.x = nx
            if player.x < -10 then
                player.x = 128
            end
        end
        moveanim()
    end
    if (btn(1)) then
        player.moving = 1
        local nx = player.x + player.speed
        if not collide_at(nx, player.y) then
            player.x = nx
            if player.x > 128 then
                player.x = -10
            end
        end
        moveanim()
    end

    -- vertical with gravity (extended)
    player.vy += gravity
    local grounded = collide_at(player.x, player.y + 1)
    if (btn(2)) and grounded and player.vy >= 0 then
        player.vy = -player.jump
    end

    local ny = player.y + player.vy
    if not collide_at(player.x, ny) then
        player.y = ny
    else
        player.vy = 0
    end

    if player.moving == 0 then
        player.sprite = 0
    end
end

function _draw()
    cls()
    map(0,0,0,0,124,124)
    if player.moving < 0 then
        spr(player.sprite, player.x, player.y, 1, 1, true)
    else
        spr(player.sprite, player.x, player.y)
    end
    // print("dir: "..player.moving, 0, 0)
    // print("x: "..player.x..", y: "..player.y, 0, 0)
    // print("fps: "..fps)
    print("vy: "..player.vy)
    print("grounded: "..tostring(collide_at(player.x, player.y+1)))
end
