if not class then
  return
end
class.define("FlowCtrl", {
  name = nil,
  valid = nil,
  limit = 10,
  timeout = 600,
  key2ts = {},
  tc = 0,
  interval = 1,
  key2statics = {},
  keylist = {},
  info = {
    get = function(self)
      local info = {}
      local keylist = self.keylist
      if keylist then
        for i, key in ipairs(keylist) do
          local statics = self.key2statics[key]
          local n = 0
          if statics then
            for i = 1, 10 do
              n = n + (statics[i] or 0)
            end
          end
          info[key] = n
        end
      end
      return info
    end
  },
  constructor = function(self, cfg)
    self.timeout = cfg and cfg.timeout or self.timeout
    self.interval = cfg and cfg.interval or self.interval
    self.limit = cfg and cfg.limit or self.limit
    self.valid = true
    self.name = cfg and cfg.name or self.__cls__
    threadpool:work(function()
      self:loop()
    end)
  end,
  destroy = function(self)
    self.valid = false
    self.key2ts = nil
    self.key2statics = nil
    self.keylist = nil
  end,
  unctrl = function(self, idx)
    local keylist = self.keylist
    local key = keylist[idx]
    table.remove(keylist, idx)
    self.key2ts[key] = nil
    self.key2statics[key] = nil
  end,
  loop = function(self)
    local interval = self.interval
    local tick_interval = interval * 0.1
    local keylist = self.keylist
    local key2ts = self.key2ts
    local key2statics = self.key2statics
    local timeout = self.timeout
    while self.valid do
      local now = threadpool:now()
      self.tc = self.tc + 1
      local n = #keylist
      for i = n, 1, -1 do
        local key = keylist[i]
        local ts = key2ts[key]
        if not ts or timeout <= now - ts then
          self:unctrl(i)
        else
          key2statics[key][self.tc % 10 + 1] = 0
        end
        if i % 1000 == 0 then
          threadpool:wait(0.01)
        end
      end
      threadpool:wait(0.1)
    end
  end,
  dot = function(self, key, num)
    if not self.valid then
      return
    end
    if not key then
      return
    end
    local key2statics = self.key2statics
    if not key2statics[key] then
      key2statics[key] = {}
      table.insert(self.keylist, key)
    end
    local idx = self.tc % 10 + 1
    key2statics[key][idx] = (key2statics[key][idx] or 0) + (num or 1)
    self.key2ts[key] = threadpool:now()
  end,
  overload = function(self, key)
    if not self.valid then
      return false
    end
    local statics = self.key2statics[key]
    if statics then
      local n = 0
      for i = 1, 10 do
        n = n + (statics[i] or 0)
      end
      print("XXXXXXXXX overload check num:", n, " limit:", self.limit)
      return n >= self.limit
    else
      print("overload ", key, " num:", 0, " limit:", self.limit, " isoverload:", false)
      return false
    end
  end
})
return class.define("Statics", {
  flows = {},
  flow_ctl = function(self, name, timeout, interval, limit)
    if self.flows[name] then
      self.flows[name].destroy()
    end
    self.flows[name] = class.FlowCtrl.new({
      name = name,
      timeout = timeout,
      interval = interval,
      limit = limit
    })
    return ErrorCode.OK
  end,
  flow_unctl = function(self, name)
    local o = name and self.flows[name]
    if o then
      o:destroy()
    end
    return ErrorCode.OK
  end,
  overload = function(self, name, key, num)
    num = num or 1
    local o = name and key and self.flows[name]
    if o and o:overload(key) then
      return ErrorCode.OK, true
    else
      self:flow(name, key, num)
      print("XXXXXXX ", self:info())
      return ErrorCode.OK, false
    end
  end,
  flow = function(self, name, key, num)
    if not name or not key then
      return
    end
    local o = self.flows[name]
    if o then
      o:dot(key, num)
    end
  end,
  info = function(self)
    local t = {}
    for k, v in pairs(self.flows) do
      t[k] = v.info
    end
    return ErrorCode.OK, t
  end
}, class.ServiceBase)
