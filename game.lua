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

function reset_run()
  platforms = {}
  next_platform_y = 88
  camera_y = 0
  player.x = 56
  player.y = 100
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
  local w = 16 + flr(rnd(40)) -- 16-55 px wide
  local x = flr(rnd(128 - w))
  add_platform(x, next_platform_y, w)
  local gap = 18 + flr(rnd(14))
  next_platform_y -= gap
end

-- one-way platforms: only the top surface, and only when falling onto it.
-- returns the platform top y if the feet would land on it this step, else nil.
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

-- solid only for horizontal: a platform blocks if the body overlaps its solid band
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

-- wrap without embedding: place at the opposite edge, on top of any platform there
function wrap_x(nx)
  if collide_side(nx, player.y) then
    return false
  end
  player.x = nx
  -- if the new spot is inside a platform, stand on it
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

  -- camera follows upward only; score is height climbed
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

  -- drop platforms well below the camera, never ones the player is still near
  for i=#platforms,1,-1 do
    if platforms[i].y > max(camera_y, player.y) + 160 then
      deli(platforms, i)
    end
  end

  -- fell off the bottom: full reset, not an additive one
  if player.y > camera_y + 160 then
    reset_run()
  end
end

function _draw()
  cls(1)
  camera(0, camera_y)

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
