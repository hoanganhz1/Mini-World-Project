if not class then
  return
end
class.define("TriggerVarLibVar", {
  constructor = function(self, key, uin)
    self.key = key
    self.uin = uin
  end,
  Data = {
    get = function(self)
      if self.key then
        local key1 = self.key
        local data = GameVM.Trigger.VarLib2:getGlobalVarWithKey(key1)
        if type(data) == "table" then
          return setmetatable({}, {
            __index = function(_, k)
              return data[k]
            end,
            __newindex = function(_, k, v)
              data[k] = v
              GameVM.Trigger.VarLib2:setGlobalVarWithKey(key1, data)
            end
          })
        else
          return data
        end
      end
    end,
    set = function(self, val)
      if self.key then
        return GameVM.Trigger.VarLib2:setGlobalVarWithKey(self.key, val)
      end
    end
  },
  PrivateData = {
    get = function(self)
      if self.key and self.uin then
        local key1 = self.key
        local uin1 = self.uin
        local data = GameVM.Trigger.VarLib2:getPrivateVarWithKey(key1, uin1)
        if type(data) == "table" then
          return setmetatable({}, {
            __index = function(_, k)
              return data[k]
            end,
            __newindex = function(_, k, v)
              data[k] = v
              GameVM.Trigger.VarLib2:setPrivateVarWithKey(key1, uin1, data)
            end
          })
        else
          return data
        end
      end
    end,
    set = function(self, val)
      if self.key and self.uin then
        return GameVM.Trigger.VarLib2:setPrivateVarWithKey(self.key, self.uin, val)
      end
    end
  }
}, class.Base)
