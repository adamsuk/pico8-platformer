local update_rate = 30 -- _update runs at 30 ticks per second
local pixels_per_unit = 30
gravity = 9.81 * pixels_per_unit / (update_rate * update_rate) -- pixels per tick squared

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
player.jump = 4.75 -- pixels per tick

function _init()
  last = time()
end

function isplatform(tile)
	if (tile>=48 and tile<=63) return true
	
	return false
end

-- four-corner check at a proposed position
function collide(x, y)
	local tile1=mget(flr(x/8),flr(y/8))
	local tile2=mget(flr((x+player.w)/8),flr(y/8))
	local tile3=mget(flr(x/8),flr((y+player.h)/8))
	local tile4=mget(flr((x+player.w)/8),flr((y+player.h)/8))
  if isplatform(tile1) or isplatform(tile2) or isplatform(tile3) or isplatform(tile4) then
    return true
  end
	return false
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
    if (btn(0)) then
        player.moving = -1
        local nx = player.x - player.speed
        -- don't walk into off-map columns with no ground
        if nx >= 0 and not collide(nx, player.y) then
            player.x = nx
            -- wrap to a clear on-map column, not one that overlaps terrain
            if player.x < -10 then
                local dest = 120
                if not collide(dest, player.y) then
                    player.x = dest
                end
            end
        end
        moveanim()
    end
    if (btn(1)) then
        player.moving = 1
        local nx = player.x + player.speed
        if not collide(nx, player.y) then
            player.x = nx
            if player.x > 128 then
                -- wrap to column 0, which has ground
                player.x = 0
            end
        end
        moveanim()
    end

    -- Vertical velocity in pixels per tick; gravity is 9.81 scaled to pixels/tick^2
    player.vy += gravity
    if (btn(2)) and collide(player.x, player.y + 1) and player.vy >= 0 then
        player.vy = -player.jump
    end
    local remaining = player.vy
    while remaining != 0 do
        -- Step one pixel at a time so we don't skip tiles
        local step = mid(-1, remaining, 1)
        local ny = player.y + step
        if collide(player.x, ny) then
            player.vy = 0
            break
        end
        player.y = ny
        remaining -= step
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
    print(collide(player.x, player.y+1))
end
