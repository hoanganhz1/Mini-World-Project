_G.g_vector_meta = {
  __add = function(t1, t2)
    if type(t2) ~= "table" then
      g_logger:debug("==Debug== ", debug.traceback())
    end
    local r = setmetatable({}, _G.g_vector_meta)
    if t1[1] then
      r[1] = t1[1] + (t2[1] or 0)
    end
    if t1[2] then
      r[2] = t1[2] + (t2[2] or 0)
    end
    if t1[3] then
      r[3] = t1[3] + (t2[3] or 0)
    end
    if t1[4] then
      r[4] = t1[4] + (t2[4] or 0)
    end
    return r
  end,
  __sub = function(t1, t2)
    if type(t1) ~= "table" or type(t2) ~= "table" then
      g_logger:debug("==Debug== ", debug.traceback())
    end
    local r = setmetatable({}, _G.g_vector_meta)
    if t1[1] then
      r[1] = t1[1] - (t2[1] or 0)
    end
    if t1[2] then
      r[2] = t1[2] - (t2[2] or 0)
    end
    if t1[3] then
      r[3] = t1[3] - (t2[3] or 0)
    end
    if t1[4] then
      r[4] = t1[4] - (t2[4] or 0)
    end
    return r
  end,
  __mul = function(t, m)
    if type(m) == "number" then
      local r = setmetatable({}, _G.g_vector_meta)
      if t[1] then
        r[1] = t[1] * m
      end
      if t[2] then
        r[2] = t[2] * m
      end
      if t[3] then
        r[3] = t[3] * m
      end
      if t[4] then
        r[4] = t[4] * m
      end
      return r
    end
    if type(m) == "table" then
      local n = 0
      if t[1] then
        n = n + t[1] * (m[1] or 0)
      end
      if t[2] then
        n = n + t[2] * (m[2] or 0)
      end
      if t[3] then
        n = n + t[3] * (m[3] or 0)
      end
      if t[4] then
        n = n + t[4] * (m[4] or 0)
      end
      return n
    end
  end,
  __div = function(t, m)
    local r = setmetatable({}, _G.g_vector_meta)
    if type(m) == "number" then
      if t[1] then
        r[1] = t[1] / m
      end
      if t[2] then
        r[2] = t[2] / m
      end
      if t[3] then
        r[3] = t[3] / m
      end
      if t[4] then
        r[4] = t[4] / m
      end
    end
    return r
  end,
  __index = function(t, k)
    if k == 1 then
      return rawget(t, "x") or rawget(t, "r")
    end
    if k == "x" or k == "r" then
      return rawget(t, 1)
    end
    if k == 2 then
      return rawget(t, "y") or rawget(t, "g")
    end
    if k == "y" or k == "g" then
      return rawget(t, 2)
    end
    if k == 3 then
      return rawget(t, "z") or rawget(t, "b")
    end
    if k == "z" or k == "b" then
      return rawget(t, 3)
    end
    if k == 4 then
      return rawget(t, "w") or rawget(t, "a")
    end
    if k == "w" or k == "a" then
      return rawget(t, 4)
    end
    if k == "length" then
      local len = 0
      if t[1] then
        len = len + t[1] * t[1]
      end
      if t[2] then
        len = len + t[2] * t[2]
      end
      if t[3] then
        len = len + t[3] * t[3]
      end
      if t[4] then
        len = len + t[4] * t[4]
      end
      return math.sqrt(len)
    end
    if k == "sqrMagnitude" then
      local len = 0
      if t[1] then
        len = len + t[1] * t[1]
      end
      if t[2] then
        len = len + t[2] * t[2]
      end
      if t[3] then
        len = len + t[3] * t[3]
      end
      if t[4] then
        len = len + t[4] * t[4]
      end
      return len
    end
    if k == "floor" then
      return function()
        if t[1] then
          t[1] = math.floor(t[1])
        end
        if t[2] then
          t[2] = math.floor(t[2])
        end
        if t[3] then
          t[3] = math.floor(t[3])
        end
        if t[4] then
          t[4] = math.floor(t[4])
        end
        return t
      end
    end
    if k == "normalize" then
      return function()
        local len = 0
        if t[1] then
          len = len + t[1] * t[1]
        end
        if t[2] then
          len = len + t[2] * t[2]
        end
        if t[3] then
          len = len + t[3] * t[3]
        end
        if t[4] then
          len = len + t[4] * t[4]
        end
        len = math.sqrt(len)
        if len <= 0 then
          g_logger:debug(" normalize error", t, debug.traceback())
        end
        assert(0 < len)
        if t[1] then
          t[1] = t[1] / len
        end
        if t[2] then
          t[2] = t[2] / len
        end
        if t[3] then
          t[3] = t[3] / len
        end
        if t[4] then
          t[4] = t[4] / len
        end
        return t
      end
    end
    if k == "round" then
      return function()
        if t[1] then
          t[1] = math.round(t[1])
        end
        if t[2] then
          t[2] = math.round(t[2])
        end
        if t[3] then
          t[3] = math.round(t[3])
        end
        if t[4] then
          t[4] = math.round(t[4])
        end
        return t
      end
    end
    if k == "ceil" then
      return function()
        if t[1] then
          t[1] = math.ceil(t[1])
        end
        if t[2] then
          t[2] = math.ceil(t[2])
        end
        if t[3] then
          t[3] = math.ceil(t[3])
        end
        if t[4] then
          t[4] = math.ceil(t[4])
        end
        return t
      end
    end
    if k == "minus" then
      local m = setmetatable({}, _G.g_vector_meta)
      if t[1] then
        m[1] = 0 - t[1]
      end
      if t[2] then
        m[2] = 0 - t[2]
      end
      if t[3] then
        m[3] = 0 - t[3]
      end
      if t[4] then
        m[4] = 0 - t[4]
      end
      return m
    end
    if k == "add" then
      return function(t2)
        if t[1] then
          t[1] = t[1] + (t2[1] or 0)
        end
        if t[2] then
          t[2] = t[2] + (t2[2] or 0)
        end
        if t[3] then
          t[3] = t[3] + (t2[3] or 0)
        end
        if t[4] then
          t[4] = t[4] + (t2[4] or 0)
        end
      end
    end
    if k == "sub" then
      return function(t2)
        if t[1] then
          t[1] = t[1] - (t2[1] or 0)
        end
        if t[2] then
          t[2] = t[2] - (t2[2] or 0)
        end
        if t[3] then
          t[3] = t[3] - (t2[3] or 0)
        end
        if t[4] then
          t[4] = t[4] - (t2[4] or 0)
        end
      end
    end
    if k == "mul" then
      return function(m)
        if type(m) == "number" then
          if t[1] then
            t[1] = t[1] * m
          end
          if t[2] then
            t[2] = t[2] * m
          end
          if t[3] then
            t[3] = t[3] * m
          end
          if t[4] then
            t[4] = t[4] * m
          end
        end
      end
    end
    if k == "div" then
      return function(m)
        if type(m) == "number" then
          if t[1] then
            t[1] = t[1] / m
          end
          if t[2] then
            t[2] = t[2] / m
          end
          if t[3] then
            t[3] = t[3] / m
          end
          if t[4] then
            t[4] = t[4] / m
          end
        end
      end
    end
    return nil
  end,
  __newindex = function(t, k, v)
    if k == "x" or k == "r" or k == 1 then
      rawset(t, 1, v)
    end
    if k == "y" or k == "g" or k == 2 then
      rawset(t, 2, v)
    end
    if k == "z" or k == "b" or k == 3 then
      rawset(t, 3, v)
    end
    if k == "w" or k == "a" or k == 4 then
      rawset(t, 4, v)
    end
  end,
  __eq = function(t, v)
    for i = 1, 4 do
      if t[i] and t[i] ~= v[i] then
        return false
      end
    end
    return true
  end
}

local function clamp01(v)
  if v < 0 then
    return 0
  end
  if 1 < v then
    return 1
  end
  return v
end

_G.itween = {
  ease = {
    linear = function(s, e, v)
      if type(s) == "table" and type(e) == "table" then
        local ret = {}
        for i = 1, table.getn(s) do
          table.insert(ret, itween.ease.linear(s[i], e[i], v))
        end
        return ret
      else
        return s + (e - s) * v
      end
    end,
    clerp = function(s, e, v)
      local min = 0
      local max = 360
      local half = math.abs((max - min) / 2)
      local retval = 0
      local diff = 0
      if e - s < -half then
        diff = (max - s + e) * v
        retval = s + diff
      elseif half < e - s then
        diff = -(max - e + s) * v
        retval = s + diff
      else
        retval = s + (e - s) * v
      end
      return retval
    end,
    spring = function(s, e, v)
      if type(s) == "table" and type(e) == "table" then
        local ret = {}
        for i = 1, table.getn(s) do
          table.insert(ret, itween.ease.spring(s[i], e[i], v))
        end
        return ret
      else
        v = clamp01(v)
        v = (math.sin(v * math.pi * (0.2 + 2.5 * v * v * v)) * math.pow(1 - v, 2.2) + v) * (1 + 1.2 * (1 - v))
        return s + (e - s) * v
      end
    end,
    easeInQuad = function(s, e, v)
      e = e - s
      return e * v * v + s
    end,
    easeOutQuad = function(s, e, v)
      e = e - s
      return -e * v * (v - 2) + s
    end,
    easeInCubic = function(s, e, v)
      print(s, e, v)
      e = e - s
      return e * v * v * v + s
    end,
    easeOutCubic = function(s, e, v)
      v = v - 1
      e = e - s
      return e * (v * v * v + 1) + s
    end,
    easeInOutCubic = function(s, e, v)
      v = 2 * v
      e = e - s
      if v < 1 then
        return e / 2 * v * v * v + s
      end
      v = v - 2
      return e / 2 * (v * v * v + 2) + s
    end,
    easeInQuart = function(s, e, v)
      e = e - s
      return e * v * v * v * v + s
    end,
    easeOutQuart = function(s, e, v)
      v = v - 1
      e = e - s
      return -e * (v * v * v * v - 1) + s
    end,
    easeInOutQuart = function(s, e, v)
      v = v * 2
      e = e - s
      if v < 1 then
        return e / 2 * v * v * v * v + s
      end
      v = v - 2
      return -e / 2 * (v * v * v * v - 2) + s
    end,
    easeInQuint = function(s, e, v)
      e = e - s
      return e * v * v * v * v * v + s
    end,
    easeOutQuint = function(s, e, v)
      v = v - 1
      e = e - s
      return e * (v * v * v * v * v + 1) + s
    end,
    easeInOutQuint = function(s, e, v)
      v = v * 2
      e = e - s
      if v < 1 then
        return e / 2 * v * v * v * v * v + s
      end
      v = v - 2
      return e / 2 * (v * v * v * v * v + 2) + s
    end,
    easeInSine = function(s, e, v)
      e = e - s
      return -e * math.cos(v / 1 * (math.pi / 2)) + e + s
    end,
    easeOutSine = function(s, e, v)
      if type(s) == "table" and type(e) == "table" then
        local ret = {}
        for i = 1, table.getn(s) do
          table.insert(ret, itween.ease.easeOutSine(s[i], e[i], v))
        end
        return ret
      else
        e = e - s
        return e * math.sin(v / 1 * (math.pi / 2)) + s
      end
    end,
    easeInOutSine = function(s, e, v)
      e = e - s
      return -e / 2 * (math.cos(math.pi * v / 1) - 1) + s
    end,
    easeInExpo = function(s, e, v)
      e = e - s
      return e * math.pow(2, 10 * (v / 1 - 1)) + s
    end,
    easeOutExpo = function(s, e, v)
      e = e - s
      return e * (-math.pow(2, -10 * v / 1) + 1) + s
    end,
    easeInOutExpo = function(s, e, v)
      v = v * 2
      e = e - s
      if v < 1 then
        return e / 2 * math.pow(2, 10 * (v - 1)) + s
      end
      v = v - 1
      return e / 2 * (-math.pow(2, -10 * v) + 2) + s
    end,
    easeInCirc = function(s, e, v)
      e = e - s
      return -e * (math.sqrt(1 - v * v) - 1) + s
    end,
    easeOutCirc = function(s, e, v)
      v = v - 1
      e = e - s
      return e * math.sqrt(1 - v * v) + s
    end,
    easeInOutCirc = function(s, e, v)
      v = v * 2
      e = e - s
      if v < 1 then
        return -e / 2 * (math.sqrt(1 - v * v) - 1) + s
      end
      v = v - 2
      return e / 2 * (math.sqrt(1 - v * v) + 1) + s
    end,
    easeInBounce = function(s, e, v)
      e = e - s
      return e - itween.ease.easeOutBounce(0, e, 1 - v) + s
    end,
    easeOutBounce = function(s, e, v)
      e = e - s
      if v < 0.36363636363636365 then
        return e * (7.5625 * v * v) + s
      elseif v < 0.7272727272727273 then
        v = v - 0.5454545454545454
        return e * (7.5625 * v * v + 0.75) + s
      elseif v < 0.9090909090909091 then
        v = v - 0.8181818181818182
        return e * (7.5625 * v * v + 0.9375) + s
      else
        v = v - 0.9545454545454546
        return e * (7.5625 * v * v + 0.984375) + s
      end
    end,
    easeInOutBounce = function(s, e, v)
      e = e - s
      if v < 0.5 then
        return itween.ease.easeInBounce(0, e, v * 2) * 0.5 + s
      end
      return itween.ease.easeOutBounce(0, e, v * 2 - 1) * 0.5 + e * 0.5 + s
    end,
    easeInBack = function(s, e, v)
      e = e - s
      local t = 1.70158
      return e * v * v * ((t + 1) * v - t) + s
    end,
    easeOutBack = function(s, e, v)
      local t = 1.70158
      e = e - s
      v = v - 1
      return e * (v * v * ((t + 1) * v + t) + 1) + s
    end,
    easeInOutBack = function(s, e, v)
      local t = 1.70158
      e = e - s
      v = v * 2
      if v < 1 then
        t = t * 1.525
        return e / 2 * (v * v * ((t + 1) * v - t)) + s
      end
      v = v - 2
      t = t * 1.525
      return e / 2 * (v * v * ((t + 1) * v + t) + 2) + s
    end,
    punch = function(amplitude, v)
      if type(amplitude) == "table" then
        local ret = {}
        for i = 1, table.getn(amplitude) do
          table.insert(ret, itween.ease.punch(amplitude[i], v))
        end
        return ret
      else
        local t = 9
        if v == 0 then
          return 0
        end
        if v == 1 then
          return 0
        end
        local period = 0.3
        t = period / (2 * math.pi) * math.asin(0)
        return amplitude * math.pow(2, -10 * v) * math.sin((v * 1 - t) * (2 * math.pi) / period)
      end
    end,
    easeInElastic = function(s, e, v)
      e = e - s
      local d = 1
      local p = d * 0.3
      local x = 0
      local a = 0
      if v == 0 then
        return s
      end
      if v == 1 then
        return s + e
      end
      a = e
      x = p / 4
      v = v - 1
      return -(a * math.pow(2, 10 * (v - 1)) * math.sin((v * d - x) * (2 * math.pi) / p)) + s
    end,
    easeOutElastic = function(s, e, v)
      e = e - s
      local d = 1
      local p = d * 0.3
      local x = 0
      local a = 0
      if v == 0 then
        return s
      end
      if v == 1 then
        return s + e
      end
      a = e
      x = p / 4
      return a * math.pow(2, -10 * v) * math.sin((v * d - x) * (2 * math.pi) / p) + e + s
    end,
    easeInOutElastic = function(s, e, v)
      e = e - s
      local d = 1
      local p = d * 0.3
      local x = 0
      local a = 0
      if v == 0 then
        return s
      end
      v = v / (d / 2)
      if v == 2 then
        return s + e
      end
      a = e
      x = p / 4
      if v < 1 then
        v = v - 1
        return -0.5 * (a * math.pow(2, 10 * v) * math.sin((v * d - x) * (2 * math.pi) / p)) + s
      end
      v = v - 1
      return a * math.pow(2, -10 * v) * math.sin((v * d - x) * (2 * math.pi) / p) * 0.5 + e + s
    end
  },
  curve = {
    bezier = function(p0, p1, p2, p3)
      assert(type(p0) == "table" and type(p1) == "table")
      if getmetatable(p0) ~= _G.g_vector_meta then
        setmetatable(p0, _G.g_vector_meta)
      end
      if getmetatable(p1) ~= _G.g_vector_meta then
        setmetatable(p1, _G.g_vector_meta)
      end
      if not p2 then
        return function(t)
          assert(0 <= t and t <= 1)
          local d = 1 - t
          return p0 * d + p1 * t
        end
      end
      if not p3 then
        assert(type(p2) == "table")
        if getmetatable(p2) ~= _G.g_vector_meta then
          setmetatable(p2, _G.g_vector_meta)
        end
        return function(t)
          assert(0 <= t and t <= 1)
          local d = 1 - t
          return p0 * d * d + p1 * 2 * t * d + p2 * t * t
        end
      end
      assert(type(p3) == "table" and type(p2) == "table")
      if getmetatable(p2) ~= _G.g_vector_meta then
        setmetatable(p2, _G.g_vector_meta)
      end
      if getmetatable(p3) ~= _G.g_vector_meta then
        setmetatable(p3, _G.g_vector_meta)
      end
      return function(t)
        assert(0 <= t and t <= 1)
        local d = 1 - t
        return p0 * d * d * d + p1 * 3 * t * d * d + p2 * 3 * t * t * d + p3 * t * t * t
      end
    end,
    catmull_rom = function(...)
      local pts = {
        ...
      }
      local n = table.getn(pts)
      assert(2 <= n)
      for i, v in ipairs(pts) do
        assert(type(v) == "table")
        if getmetatable(v) ~= _G.g_vector_meta then
          setmetatable(v, _G.g_vector_meta)
        end
      end
      pts[0] = pts[1]
      pts[n + 1] = pts[n]
      return function(t)
        assert(0 <= t and t <= 1)
        local num_sections = n - 1
        local currPt = math.min(math.floor(t * num_sections), num_sections - 1)
        local u = t * num_sections - currPt
        local a = pts[currPt]
        local b = pts[currPt + 1]
        local c = pts[currPt + 2]
        local d = pts[currPt + 3]
        return ((b * 3 - c * 3 + d - a) * (u * u * u) + (a * 2 - b * 5 + c * 4 - d) * (u * u) + (c - a) * u + b * 2) * 0.5
      end
    end,
    polyline = function(pts)
      local n = table.getn(pts)
      assert(2 <= n)
      for i, v in ipairs(pts) do
        assert(type(v) == "table")
        if getmetatable(v) ~= _G.g_vector_meta then
          setmetatable(v, _G.g_vector_meta)
        end
      end
      local dist = {0}
      local len = 0
      for i = 2, n do
        len = len + math.sqrt((pts[i] - pts[i - 1]).sqrMagnitude)
        dist[i] = len
      end
      assert(0 < len)
      return function(t)
        assert(0 <= t and t <= 1)
        for i = 1, n - 1 do
          local l = dist[i]
          if t == l / len then
            return pts[i]
          end
          if t == dist[i + 1] / len then
            return pts[i + 1]
          end
          if t > l / len and t < dist[i + 1] / len then
            return pts[i] + (pts[i + 1] - pts[i]) * ((t - l / len) / (dist[i + 1] / len - l / len))
          end
        end
      end
    end,
    new = function(pts, line_type)
      line_type = line_type or "poly"
      if line_type == "poly" then
        local n = table.getn(pts)
        assert(2 <= n)
        for i, v in ipairs(pts) do
          assert(type(v) == "table")
          if getmetatable(v) ~= _G.g_vector_meta then
            setmetatable(v, _G.g_vector_meta)
          end
        end
        local dist = {0}
        local len = 0
        for i = 2, n do
          len = len + math.sqrt((pts[i] - pts[i - 1]).sqrMagnitude)
          dist[i] = len
        end
        assert(0 < len)
        return {
          at = function(self, t)
            assert(0 <= t and t <= 1)
            for i = 1, n - 1 do
              local l = dist[i]
              if t == l / len then
                return pts[i]
              end
              if t == dist[i + 1] / len then
                return pts[i + 1]
              end
              if t > l / len and t < dist[i + 1] / len then
                return pts[i] + (pts[i + 1] - pts[i]) * ((t / len - l / len) / (dist[i + 1] / len - l / len))
              end
            end
          end,
          walk = function(self, delta)
            self.walk_from = self.walk_from or 0
            self.walk_idx = self.walk_idx or 1
            local from = self.walk_idx
            local t = self.walk_from + delta
            if t >= len then
              self.walk_idx = n
              self.walk_from = len
              return pts[n]
            end
            self.walk_from = self.walk_from + delta
            for i = from, n - 1 do
              local l = dist[i]
              if t == l then
                self.walk_idx = i
                return pts[i]
              end
              if t == dist[i + 1] then
                self.walk_idx = i + 1
                return pts[i + 1]
              end
              if t > l and t < dist[i + 1] then
                self.walk_idx = i
                return pts[i] + (pts[i + 1] - pts[i]) * ((t / len - l / len) / (dist[i + 1] / len - l / len))
              end
            end
          end,
          check_reach = function(self)
            return (self.walk_from or 0) >= len
          end,
          left = function(self)
            local ret = {}
            if not self:check_reach() then
              self.walk_from = self.walk_from or 0
              self.walk_idx = self.walk_idx or 1
              local from = self.walk_idx
              local t = self.walk_from
              for i = from, n - 1 do
                local l = dist[i]
                if t == l then
                  for j = i, n - 1 do
                    table.insert(ret, pts[j])
                  end
                  return ret
                end
                if t == dist[i + 1] then
                  for j = i + 1, n - 1 do
                    table.insert(ret, pts[j])
                  end
                  return ret
                end
                if t > l and t < dist[i + 1] then
                  table.insert(ret, pts[i] + (pts[i + 1] - pts[i]) * ((t / len - l / len) / (dist[i + 1] / len - l / len)))
                  for j = i + 1, n - 1 do
                    table.insert(ret, pts[j])
                  end
                  return ret
                end
              end
            end
            return ret
          end,
          reset = function(self)
            self.walk_from = 0
            self.walk_idx = 1
          end,
          dist = dist,
          length = len
        }
      end
    end
  }
}
