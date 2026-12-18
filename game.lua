local update_rate = 30 -- _update runs at 30 ticks per second
local pixels_per_unit = 30
gravity = 9.81 * pixels_per_unit / (update_rate * update_rate) -- pixels per tick squared

player = {}
player.x = 56
player.y = 100
player.w = 7
player.h = 7
player.sprite = 0
player.speed = 2
player.moving = 0
player.anim_rate = 10 // as in 10 frames per movement
player.movement_counter = 0
player.vy = 0
player.jump = 4.75 -- pixels per tick

-- world
platforms = {}
next_platform_y = 88
camera_y = 0
highest = 0

function _init()
  last = time()
  srand(time())
  -- starting floor
  add_platform(0, 112, 128)
  -- seed a few platforms above
  for i=1,8 do
    generate_platform()
  end
end

function add_platform(x, y, w)
  add(platforms, {x=x, y=y, w=w})
end

function generate_platform()
  local w = 16 + flr(rnd(40)) -- 16-55 px wide
  local x = flr(rnd(128 - w))
  add_platform(x, next_platform_y, w)
  -- next one is higher (smaller y), gap scales a little with height
  local gap = 18 + flr(rnd(14))
  next_platform_y -= gap
end

function isplatform(tile)
  if (tile>=48 and tile<=63) return true
  return false
end

-- platform under / overlapping the player at a proposed position
function collide(x, y)
  local px, py, pw, ph = x, y, player.w, player.h
  for p in all(platforms) do
    if px+pw > p.x and px < p.x+p.w and py+ph > p.y and py < p.y+8 then
      return true
    end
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

  -- horizontal, wrap around the screen
  if (btn(0)) then
    player.moving = -1
    local nx = player.x - player.speed
    if not collide(nx, player.y) then
      player.x = nx
    end
    if player.x < -player.w then
      player.x = 128
    end
    moveanim()
  end
  if (btn(1)) then
    player.moving = 1
    local nx = player.x + player.speed
    if not collide(nx, player.y) then
      player.x = nx
    end
    if player.x > 128 then
      player.x = -player.w
    end
    moveanim()
  end

  -- vertical: gravity, jump when grounded
  player.vy += gravity
  if (btn(2)) and collide(player.x, player.y + 1) and player.vy >= 0 then
    player.vy = -player.jump
  end
  local remaining = player.vy
  while remaining != 0 do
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

  -- camera follows upward, score is height climbed
  local target = player.y - 80
  if target < camera_y then
    camera_y = target
  end
  local climbed = flr(-camera_y)
  if climbed > highest then
    highest = climbed
  end

  -- generate more platforms above the camera
  while next_platform_y > camera_y - 32 do
    generate_platform()
  end

  -- drop platforms that have fallen off the bottom
  for i=#platforms,1,-1 do
    if platforms[i].y > camera_y + 140 then
      deli(platforms, i)
    end
  end

  -- fell off the bottom: reset
  if player.y > camera_y + 140 then
    _init()
    player.y = 100
    camera_y = 0
  end
end

function _draw()
  cls(1)
  camera(0, camera_y)

  -- platforms (tile 48 from the existing gfx)
  for p in all(platforms) do
    local tiles = flr(p.w / 8)
    for i=0,tiles-1 do
      spr(48, p.x + i*8, p.y)
    end
  end

  if player.moving < 0 then
    spr(player.sprite, player.x, player.y, 1, 1, true)
  else
    spr(player.sprite, player.x, player.y)
  end

  camera()
  print("height: "..highest, 2, 2, 7)
end
