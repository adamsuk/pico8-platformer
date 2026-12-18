local update_rate = 30 -- _update runs at 30 ticks per second
local pixels_per_unit = 30
gravity = 9.81 * pixels_per_unit / (update_rate * update_rate) -- pixels per tick squared

player = {}
player.x = 56
player.y = 104
player.w = 7
player.h = 8 -- match the 8px sprite so feet sit on the platform, not in it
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

function reset_run()
  platforms = {}
  next_platform_y = 88
  camera_y = 0
  player.x = 56
  player.y = 104
  player.vy = 0
  player.sprite = 0
  player.moving = 0
  -- starting floor
  add_platform(0, 112, 128)
  for i=1,8 do
    generate_platform()
  end
end

function _init()
  last = time()
  srand(time())
  reset_run()
end

function add_platform(x, y, w)
  add(platforms, {x=x, y=y, w=w})
end

function generate_platform()
  -- width in whole tiles so collision and drawing are the same
  local tiles = 2 + flr(rnd(5)) -- 2-6 tiles (16-48 px)
  local w = tiles * 8
  local max_x = 128 - w
  local x = flr(rnd(max_x / 8 + 1)) * 8
  add_platform(x, next_platform_y, w)
  local gap = 18 + flr(rnd(14))
  next_platform_y -= gap
end

-- one-way platforms: only the top surface, and only when falling onto it.
function land_on(x, y, ny)
  local feet = y + player.h
  local nfeet = ny + player.h
  for p in all(platforms) do
    if x + player.w > p.x and x < p.x + p.w then
      if feet <= p.y and nfeet >= p.y then
        return p.y
      end
    end
  end
  return nil
end

function collide_side(x, y)
  for p in all(platforms) do
    if x + player.w > p.x and x < p.x + p.w and y + player.h > p.y and y < p.y + 6 then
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

function wrap_x(nx)
  if collide_side(nx, player.y) then
    return false
  end
  player.x = nx
  for p in all(platforms) do
    if player.x + player.w > p.x and player.x < p.x + p.w then
      if player.y + player.h > p.y and player.y < p.y then
        player.y = p.y - player.h
        player.vy = 0
      end
    end
  end
  return true
end

function _update()
  player.moving = 0
  fps = 1 / (time() - last)
  last = time()

  -- horizontal, wrap around the screen
  if (btn(0)) then
    player.moving = -1
    local nx = player.x - player.speed
    if nx < 0 then
      wrap_x(128 - player.w)
    elseif not collide_side(nx, player.y) then
      player.x = nx
    end
    moveanim()
  end
  if (btn(1)) then
    player.moving = 1
    local nx = player.x + player.speed
    if nx + player.w > 128 then
      wrap_x(0)
    elseif not collide_side(nx, player.y) then
      player.x = nx
    end
    moveanim()
  end

  -- vertical: gravity, jump when grounded
  local grounded = land_on(player.x, player.y, player.y + 1) ~= nil
  player.vy += gravity
  if (btn(2)) and grounded and player.vy >= 0 then
    player.vy = -player.jump
  end
  local remaining = player.vy
  while remaining != 0 do
    local step = mid(-1, remaining, 1)
    local ny = player.y + step
    if step > 0 then
      local top = land_on(player.x, player.y, ny)
      if top then
        -- feet exactly on the platform top
        player.y = top - player.h
        player.vy = 0
        break
      end
    end
    player.y = ny
    remaining -= step
  end

  if player.moving == 0 then
    player.sprite = 0
  end

  -- camera follows the player up and down
  camera_y = player.y - 64
  local climbed = flr(-min(camera_y, 0))
  if climbed > highest then
    highest = climbed
  end

  -- generate more platforms above the camera
  while next_platform_y > camera_y - 32 do
    generate_platform()
  end

  -- keep every platform below the player so a fall still has ground.
  -- only cull ones far above, which a fall will never reach again.
  for i=#platforms,1,-1 do
    if platforms[i].y < camera_y - 400 then
      deli(platforms, i)
    end
  end
end

function _draw()
  cls(1)
  camera(0, camera_y)

  for p in all(platforms) do
    -- draw exactly the collision width, one tile per 8px
    for i=0,p.w/8-1 do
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
