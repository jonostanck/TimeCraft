-- GameGate (GDD 05), pure Lua: active play budget and cooldown on a rolling interval.
-- Default 300 s of play, then 3300 s break. Unused budget survives exit and does not stack;
-- a break of at least the cooldown after leaving with a partly used budget restores it in full.
-- Time is wall-clock seconds (os.time). Play is reserved ahead in 5 s leases, and the save holds
-- the reserved value, so a crash or restart can never give back time already reserved.
-- Not in this slice (they need the parent panel to change): quiet hours, daily cap, manual lock.
local M = {}

M.LEASE = 5
-- testing builds (owner, 2026-12-17): no break until the game is finished; the tests switch it back on
M.OFF = true

function M.new(budget, cooldown)
  return { budget = budget or 300, cooldown = cooldown or 3300, remaining = budget or 300,
    blocked_until = 0, last_exit = 0, last_wall = 0 }
end

-- the clock went backwards: keep every lock (blocked_until is absolute and only ever grows)
local function trust(t, now)
  if now < t.last_wall then now = t.last_wall end
  t.last_wall = now
  return now
end

--- 'available' | 'cooldown', and for cooldown the wall time play is possible again.
function M.status(t, now)
  now = trust(t, now)
  if M.OFF then t.blocked_until, t.remaining = 0, t.budget return 'available' end
  if t.blocked_until > now then return 'cooldown', t.blocked_until end
  if t.blocked_until > 0 then -- a finished break restores the whole budget
    t.blocked_until = 0
    t.remaining = t.budget
  elseif t.remaining < t.budget and t.last_exit > 0 and now - t.last_exit >= t.cooldown then
    t.remaining = t.budget
  end
  return 'available'
end

--- Start playing (call only when status is 'available'). Reserves the first lease.
function M.begin(t, now)
  now = trust(t, now)
  t.play_from = now
  t.played = 0
  t.reserved = math.min(M.LEASE, t.remaining)
  t.saved_remaining = t.remaining - t.reserved
end

--- The parent's PIN on the break screen: the break is over, a whole budget again.
function M.unlock(t) t.blocked_until, t.remaining = 0, t.budget end

--- Advance play time. Returns 'playing' or 'exhausted' (the break has just started),
--- and whether the save should be written now (a new lease was reserved).
function M.tick(t, now)
  if not t.play_from then return 'idle', false end
  if M.OFF then return 'playing', false end
  now = trust(t, now)
  local used = now - t.play_from
  if used < 0 then used = 0 end
  local save = false
  if used >= t.remaining then
    t.remaining = 0
    t.blocked_until = now + t.cooldown
    t.last_exit = now
    t.play_from = nil
    t.saved_remaining = 0
    return 'exhausted', true
  end
  if used >= t.reserved then
    t.reserved = math.min(t.reserved + M.LEASE, t.remaining)
    t.saved_remaining = t.remaining - t.reserved
    save = true
  end
  return 'playing', save
end

--- Leave the game (back to the clock, screen off). Gives back the unused part of the lease.
function M.exit(t, now)
  if not t.play_from then return end
  now = trust(t, now)
  local used = math.max(0, now - t.play_from)
  t.remaining = math.max(0, t.remaining - used)
  if t.remaining == 0 then t.blocked_until = now + t.cooldown end
  t.last_exit = now
  t.play_from = nil
  t.saved_remaining = nil
end

--- Whole minutes of play left (for the break screen and summaries), rounded down.
function M.minutes_left(t) return t.remaining // 60 end

--- The value to persist for `remaining` while playing (the reserved lease already deducted).
function M.persisted(t)
  local copy = {}
  for k, v in pairs(t) do copy[k] = v end
  if t.play_from then copy.remaining = t.saved_remaining end
  copy.play_from, copy.reserved, copy.saved_remaining, copy.played = nil, nil, nil, nil
  return copy
end

return M
