player = {
  x = 20,
  y = 96,
  w = 7,
  h = 7,
  vx = 0,
  vy = 0,
  speed = 1.5,
  jump = 4,
  gravity = 0.25,
  sprite = 0,
  moving = 0,
  anim_rate = 10,
  movement_counter = 0
}

function solid(x, y)
  local tile = mget(flr(x / 8), flr(y / 8))
  return tile >= 48 and tile <= 63
end

function collide(x, y)
  return solid(x, y) or solid(x + player.w, y)
      or solid(x, y + player.h) or solid(x + player.w, y + player.h)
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
  -- horizontal
  player.vx = 0
  player.moving = 0
  if btn(0) then
    player.vx = -player.speed
    player.moving = -1
  end
  if btn(1) then
    player.vx = player.speed
    player.moving = 1
  end

  player.x += player.vx
  if collide(player.x, player.y) then
    player.x -= player.vx
  end

  -- wrap horizontally
  if player.x < -10 then player.x = 128 end
  if player.x > 128 then player.x = -10 end

  -- vertical + gravity
  player.vy += player.gravity
  local grounded = collide(player.x, player.y + 1)
  if btn(2) and grounded and player.vy >= 0 then
    player.vy = -player.jump
  end

  player.y += player.vy
  if collide(player.x, player.y) then
    player.y -= player.vy
    player.vy = 0
  end

  -- animation
  if player.moving ~= 0 then
    moveanim()
  else
    player.sprite = 0
  end
end

function _draw()
  cls()
  map(0, 0, 0, 0, 16, 16)
  if player.moving < 0 then
    spr(player.sprite, player.x, player.y, 1, 1, true)
  else
    spr(player.sprite, player.x, player.y)
  end
end
