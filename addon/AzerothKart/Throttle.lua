-- A sender's own picture of the client's addon-message allowance. Pure Lua:
-- explicit clocks, no WoW API.
--
-- The client gives every registered prefix an allowance of messages that
-- can go at once (10 by default) and one more each second, on every chat
-- type; past it a send is refused (Enum.SendAddonMessageResult
-- AddonMessageThrottle) and never queued. The server may change both numbers.
-- A race needs more than one message a second, so its telemetry goes out over
-- several prefixes in turn (Throttle.pick: the fullest). This module keeps a
-- slightly smaller allowance than the client's for each prefix, so a send is
-- only tried when the client will take it, and learns from a refusal: that
-- prefix waits, and every prefix refills more slowly from then on.
--
-- A second, shared allowance bounds the bytes a second across all prefixes
-- (each message counted with ChatThrottleLib's 40-byte overhead), far below
-- the 800 a second that library keeps the whole client under.
local _, namespace = ...
local Throttle = {
    CAPACITY=8,            -- of the client's 10 at once
    PER_SECOND=0.9,        -- of the client's 1 a second
    MIN_PER_SECOND=0.25,   -- the slowest refill a refusal can leave
    PENALTY=2,             -- seconds a refused prefix waits
    BACKOFF=0.7,           -- every prefix's refill after a refusal
    RECOVER_AFTER=60,      -- seconds without a refusal before the refill climbs back
    RECOVER_STEP=0.05,     -- by this much each RECOVER_AFTER
    OVERHEAD=40,           -- bytes counted for each message besides its text
    BYTES_PER_SECOND=400,
    BYTES_AT_ONCE=1200,
    MAX_PREFIXES=16,
}
local states = setmetatable({}, {__mode="k"})

local function finite(value)
    return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function prefixOK(value)
    return type(value) == "string" and #value >= 1 and #value <= 16 and not value:find("[^A-Za-z0-9_]")
end

-- options (all optional): capacity, perSecond, bytesPerSecond, bytesAtOnce.
-- `prefixes` is the list this sender uses, each starting full.
function Throttle.new(prefixes, now, options)
    options = options or {}
    if type(prefixes) ~= "table" or type(options) ~= "table" or not finite(now) or now < 0 then
        return nil, "invalid_options"
    end
    local capacity = options.capacity or Throttle.CAPACITY
    local perSecond = options.perSecond or Throttle.PER_SECOND
    local bytesPerSecond = options.bytesPerSecond or Throttle.BYTES_PER_SECOND
    local bytesAtOnce = options.bytesAtOnce or Throttle.BYTES_AT_ONCE
    if not finite(capacity) or capacity < 1 or capacity > 64 or not finite(perSecond) or perSecond <= 0
        or perSecond > 16 or not finite(bytesPerSecond) or bytesPerSecond <= 0
        or not finite(bytesAtOnce) or bytesAtOnce < 1 then return nil, "invalid_options" end
    local s = {capacity=capacity, perSecond=perSecond, basePerSecond=perSecond, now=now,
        bytes=bytesAtOnce, bytesPerSecond=bytesPerSecond, bytesAtOnce=bytesAtOnce,
        buckets={}, order={}, taken=0, refusals=0, lastRefusal=nil, recoveredAt=now}
    local count = 0
    for index, prefix in ipairs(prefixes) do
        if not prefixOK(prefix) or s.buckets[prefix] or index > Throttle.MAX_PREFIXES then
            return nil, "invalid_prefix"
        end
        s.buckets[prefix] = {tokens=capacity, holdUntil=0, taken=0, refused=0}
        s.order[index] = prefix
        count = count + 1
    end
    if count == 0 then return nil, "invalid_prefix" end
    local token = {}
    states[token] = s
    return token
end

-- Bring every allowance up to `now`. A clock that runs backwards closes the
-- sender: nothing more is allowed.
local function advance(s, now)
    if not finite(now) or now < s.now then s.closed = true; return false end
    local elapsed = now - s.now
    s.now = now
    if s.closed then return false end
    if elapsed > 0 then
        for _, bucket in pairs(s.buckets) do
            bucket.tokens = math.min(s.capacity, bucket.tokens + elapsed * s.perSecond)
        end
        s.bytes = math.min(s.bytesAtOnce, s.bytes + elapsed * s.bytesPerSecond)
    end
    -- After a quiet spell the refill climbs back toward its first value.
    if s.perSecond < s.basePerSecond and now - math.max(s.recoveredAt, s.lastRefusal or 0) >= Throttle.RECOVER_AFTER then
        s.perSecond = math.min(s.basePerSecond, s.perSecond + Throttle.RECOVER_STEP)
        s.recoveredAt = now
    end
    return true
end

-- Whole messages the prefix may send now (0 while it waits out a refusal).
function Throttle.available(token, prefix, now)
    local s = states[token]
    if not s or not advance(s, now) then return 0 end
    local bucket = s.buckets[prefix]
    if not bucket or now < bucket.holdUntil then return 0 end
    return math.floor(bucket.tokens + 1e-9)
end

-- Messages all of `prefixes` (default: every prefix) may send now together.
function Throttle.total(token, now, prefixes)
    local s = states[token]
    if not s or not advance(s, now) then return 0 end
    local sum = 0
    for _, prefix in ipairs(prefixes or s.order) do
        local bucket = s.buckets[prefix]
        if bucket and now >= bucket.holdUntil then sum = sum + math.floor(bucket.tokens + 1e-9) end
    end
    return sum
end

-- The prefix of `prefixes` with the most allowance left for a message of
-- `bytes` text bytes; the earliest listed wins a tie. nil when none can send.
function Throttle.pick(token, prefixes, now, bytes)
    local s = states[token]
    if not s or not advance(s, now) or type(prefixes) ~= "table" then return nil end
    bytes = finite(bytes) and bytes or 0
    local best, most
    for _, prefix in ipairs(prefixes) do
        local bucket = s.buckets[prefix]
        if bucket and now >= bucket.holdUntil and bucket.tokens >= 1 - 1e-9
            and s.bytes >= bytes + #prefix + Throttle.OVERHEAD and (not most or bucket.tokens > most + 1e-9) then
            best, most = prefix, bucket.tokens
        end
    end
    return best
end

-- Spend one message of `bytes` text bytes on `prefix`. Call before the native
-- send: an attempt counts whatever the client then answers.
function Throttle.take(token, prefix, now, bytes)
    local s = states[token]
    if not s then return false, "token" end
    if not advance(s, now) then return false, "clock" end
    local bucket = s.buckets[prefix]
    if not bucket then return false, "prefix" end
    if not finite(bytes) or bytes < 0 or bytes > 255 then return false, "bytes" end
    if now < bucket.holdUntil then return false, "hold" end
    if bucket.tokens < 1 - 1e-9 then return false, "messages" end
    local cost = bytes + #prefix + Throttle.OVERHEAD
    if s.bytes < cost then return false, "bytes" end
    bucket.tokens = math.max(0, bucket.tokens - 1)
    bucket.taken = bucket.taken + 1
    s.bytes, s.taken = s.bytes - cost, s.taken + 1
    return true
end

-- The client refused a send on `prefix` as throttled: its allowance is gone,
-- it waits PENALTY seconds, and every prefix refills more slowly.
function Throttle.refused(token, prefix, now)
    local s = states[token]
    if not s or not advance(s, now) then return false end
    local bucket = s.buckets[prefix]
    if not bucket then return false end
    bucket.tokens, bucket.holdUntil = 0, now + Throttle.PENALTY
    bucket.refused = bucket.refused + 1
    s.refusals, s.lastRefusal = s.refusals + 1, now
    s.perSecond = math.max(Throttle.MIN_PER_SECOND, s.perSecond * Throttle.BACKOFF)
    return true
end

-- A copy for diagnostics: per prefix {tokens, taken, refused, holding}.
function Throttle.view(token)
    local s = states[token]
    if not s then return nil end
    local view = {capacity=s.capacity, perSecond=s.perSecond, bytes=s.bytes, taken=s.taken,
        refusals=s.refusals, lastRefusal=s.lastRefusal, closed=s.closed == true, prefixes={}}
    for _, prefix in ipairs(s.order) do
        local bucket = s.buckets[prefix]
        view.prefixes[prefix] = {tokens=bucket.tokens, taken=bucket.taken, refused=bucket.refused,
            holding=s.now < bucket.holdUntil}
    end
    return view
end

if type(namespace) == "table" then namespace.Throttle = Throttle end
return Throttle
