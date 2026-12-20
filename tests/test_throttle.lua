-- The sender's own allowance (Throttle.lua) against a model of the client's
-- documented addon-message throttle: 10 messages per prefix at once, one more
-- a second, a send past it refused. Offline: what the live realm's numbers
-- really are is a client check (docs/GROUP_RACE.md).
local namespace = {}
local Throttle = assert(loadfile("addon/AzerothKart/Throttle.lua"))("AzerothKart", namespace)
assert(namespace.Throttle == Throttle)

-- The client's side, two ways it may refill: smoothly, or a whole message at
-- each second since the prefix was last full (the stricter reading).
local function native(prefixes, discrete, capacity, perSecond)
    local model = {refused=0, accepted=0, buckets={}}
    capacity, perSecond = capacity or 10, perSecond or 1
    for _, prefix in ipairs(prefixes) do model.buckets[prefix] = {tokens=capacity, at=0} end
    function model.send(prefix, now)
        local bucket = model.buckets[prefix]
        if discrete then
            local whole = math.floor((now - bucket.at) * perSecond + 1e-9)
            if whole > 0 then
                bucket.tokens = math.min(capacity, bucket.tokens + whole)
                bucket.at = bucket.tokens >= capacity and now or bucket.at + whole / perSecond
            end
        else
            bucket.tokens = math.min(capacity, bucket.tokens + (now - bucket.at) * perSecond)
            bucket.at = now
        end
        if bucket.tokens >= 1 then
            if discrete and bucket.tokens >= capacity then bucket.at = now end
            bucket.tokens = bucket.tokens - 1
            model.accepted = model.accepted + 1
            return true
        end
        model.refused = model.refused + 1
        return false
    end
    return model
end

-- Options and prefixes are validated; a sender starts full.
assert(Throttle.new(nil, 0) == nil and Throttle.new({}, 0) == nil and Throttle.new({"A"}, -1) == nil)
assert(Throttle.new({"A", "A"}, 0) == nil, "a prefix is listed once")
assert(Throttle.new({"with space"}, 0) == nil and Throttle.new({("X"):rep(17)}, 0) == nil, "a prefix the client would refuse")
assert(Throttle.new({"A"}, 0, {capacity=0}) == nil and Throttle.new({"A"}, 0, {perSecond=0}) == nil)
do
    local t = assert(Throttle.new({"A", "B"}, 5))
    assert(Throttle.available(t, "A", 5) == Throttle.CAPACITY and Throttle.total(t, 5) == 2 * Throttle.CAPACITY)
    assert(Throttle.available(t, "C", 5) == 0 and not Throttle.take(t, "C", 5, 10), "an unknown prefix sends nothing")
    assert(select(2, Throttle.take(t, "A", 5, 256)) == "bytes", "a message over 255 bytes is refused here")
    -- The fullest prefix is picked, the earliest listed on a tie.
    assert(Throttle.pick(t, {"A", "B"}, 5, 40) == "A")
    assert(Throttle.take(t, "A", 5, 40))
    assert(Throttle.pick(t, {"A", "B"}, 5, 40) == "B" and Throttle.available(t, "A", 5) == Throttle.CAPACITY - 1)
    local view = Throttle.view(t)
    assert(view.taken == 1 and view.prefixes.A.taken == 1 and view.prefixes.B.tokens == Throttle.CAPACITY
        and view.refusals == 0 and not view.closed)
    view.prefixes.A.tokens = 99
    assert(Throttle.available(t, "A", 5) == Throttle.CAPACITY - 1, "the view is a copy")
    -- A clock that runs backwards closes the sender.
    assert(Throttle.available(t, "A", 4) == 0 and not Throttle.take(t, "B", 6, 10) and Throttle.view(t).closed)
end

-- A burst empties one prefix after CAPACITY messages, and it refills at
-- PER_SECOND; never more than the client's own 10 and one a second.
do
    local t = assert(Throttle.new({"A"}, 0))
    local client = native({"A"})
    local sent = 0
    while Throttle.take(t, "A", 0, 36) do sent = sent + 1; assert(client.send("A", 0)) end
    assert(sent == Throttle.CAPACITY and Throttle.CAPACITY < 10, "fewer at once than the client allows")
    assert(Throttle.available(t, "A", 1) == 0, "not a whole message after one second at 0.9 a second")
    assert(Throttle.available(t, "A", 1 / Throttle.PER_SECOND + 1e-6) == 1)
    assert(Throttle.PER_SECOND < 1, "slower than the client's refill")
end

-- A race's telemetry: as many sends as the allowance gives, every frame
-- asking, over K prefixes, for ten minutes at several frame rates and with
-- frame hitches. The client never refuses one, under either refill model,
-- and the sustained rate is K * PER_SECOND.
for _, discrete in ipairs({false, true}) do
    for prefixes = 1, 4 do
        for _, fps in ipairs({30, 60, 144}) do
            local names = {}
            for index = 1, prefixes do names[index] = "AZKTEST" .. index end
            local t = assert(Throttle.new(names, 0))
            local client = native(names, discrete)
            local now, frames = 0, 0
            while now < 600 do
                local prefix = Throttle.pick(t, names, now, 36)
                if prefix then
                    assert(Throttle.take(t, prefix, now, 36))
                    assert(client.send(prefix, now), ("the client refused at %.3fs (%d prefixes, %d fps, %s)")
                        :format(now, prefixes, fps, discrete and "discrete" or "smooth"))
                end
                frames = frames + 1
                -- A hitch every thousand frames: half a second without a frame.
                now = now + 1 / fps + (frames % 1000 == 0 and 0.5 or 0)
            end
            local rate = (client.accepted - prefixes * Throttle.CAPACITY) / 600
            assert(client.refused == 0 and math.abs(rate - prefixes * Throttle.PER_SECOND) < 0.02 * prefixes,
                ("sustained %.3f messages a second over %d prefixes"):format(rate, prefixes))
        end
    end
end

-- Three prefixes carry a steady 2.5 messages a second for an hour with
-- allowance to spare: none is ever empty when asked.
do
    local names = {"AZKRL1A", "AZKRL1B", "AZKRL1C"}
    local t = assert(Throttle.new(names, 0))
    local client = native(names, true)
    local lowest = math.huge
    for step = 0, 3600 * 5 / 2 do
        local now = step * 0.4
        local prefix = assert(Throttle.pick(t, names, now, 36), "a prefix is always ready at 2.5 a second")
        assert(Throttle.take(t, prefix, now, 36) and client.send(prefix, now))
        lowest = math.min(lowest, Throttle.total(t, now))
    end
    assert(client.refused == 0 and lowest >= 3, "allowance left over at the lowest point: " .. lowest)
end

-- The bytes a second are bounded too: with the message allowance out of the
-- way, 200-byte messages go at BYTES_PER_SECOND with their overhead.
do
    local names = {}
    for index = 1, 16 do names[index] = "P" .. index end
    local t = assert(Throttle.new(names, 0, {capacity=64, perSecond=16}))
    local bytes, now = 0, 0
    while now < 120 do
        local prefix = Throttle.pick(t, names, now, 200)
        if prefix and Throttle.take(t, prefix, now, 200) then bytes = bytes + 200 + #prefix + Throttle.OVERHEAD end
        now = now + 1 / 60
    end
    local perSecond = (bytes - Throttle.BYTES_AT_ONCE) / 120
    assert(math.abs(perSecond - Throttle.BYTES_PER_SECOND) < 5, "bytes a second: " .. perSecond)
    assert(Throttle.BYTES_PER_SECOND <= 400, "well under the 800 a second ChatThrottleLib keeps a client to")
end

-- A realm with a smaller allowance than documented (5 at once, one every two
-- seconds): the first refusals teach the sender, which then stays under it.
do
    local names = {"A", "B", "C"}
    local t = assert(Throttle.new(names, 0))
    local client = native(names, false, 5, 0.5)
    local now, lateRefusals = 0, 0
    while now < 900 do
        local prefix = Throttle.pick(t, names, now, 36)
        if prefix then
            assert(Throttle.take(t, prefix, now, 36))
            if not client.send(prefix, now) then
                assert(Throttle.refused(t, prefix, now))
                assert(Throttle.available(t, prefix, now) == 0 and Throttle.pick(t, {prefix}, now, 36) == nil,
                    "a refused prefix waits")
                if now > 60 then lateRefusals = lateRefusals + 1 end
            end
        end
        now = now + 1 / 60
    end
    local view = Throttle.view(t)
    assert(view.refusals >= 1 and view.perSecond < Throttle.PER_SECOND, "the refill was lowered")
    assert(view.perSecond >= Throttle.MIN_PER_SECOND, "never below the floor")
    -- The slow climb back is tried again every RECOVER_AFTER; each try costs
    -- at most a few refusals, far from the old two a second.
    assert(lateRefusals <= 40, "after learning, refusals stay rare: " .. lateRefusals)
    assert(client.accepted > 900 * 3 * 0.5 * 0.6, "and most of the realm's allowance is still used: " .. client.accepted)
end

-- After a refusal on the documented limits (another addon spent the prefix,
-- say) the prefix waits PENALTY seconds, and the refill recovers step by
-- step once refusals stop.
do
    local t = assert(Throttle.new({"A"}, 0))
    assert(Throttle.refused(t, "A", 10))
    local lowered = Throttle.view(t).perSecond
    assert(math.abs(lowered - Throttle.PER_SECOND * Throttle.BACKOFF) < 1e-12)
    assert(Throttle.view(t).prefixes.A.holding and Throttle.available(t, "A", 10 + Throttle.PENALTY - 0.01) == 0)
    assert(Throttle.available(t, "A", 10 + Throttle.PENALTY) == 1 and not Throttle.view(t).prefixes.A.holding,
        "then it sends again, from an empty allowance")
    Throttle.available(t, "A", 10 + Throttle.RECOVER_AFTER - 1)
    assert(Throttle.view(t).perSecond == lowered, "not before the quiet spell is over")
    Throttle.available(t, "A", 10 + Throttle.RECOVER_AFTER)
    assert(math.abs(Throttle.view(t).perSecond - (lowered + Throttle.RECOVER_STEP)) < 1e-12)
    local now = 10 + Throttle.RECOVER_AFTER
    for _ = 1, 20 do now = now + Throttle.RECOVER_AFTER; Throttle.available(t, "A", now) end
    assert(Throttle.view(t).perSecond == Throttle.PER_SECOND, "back to the first refill, never above it")
end

print("Throttle: per-prefix allowance under the client's documented limit (smooth and discrete refill), "
    .. "striping over 1-4 prefixes, byte bound, learning from refusals")
