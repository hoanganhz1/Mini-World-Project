VillagerAttribLuaBase = ClassNative("VillagerAttribLuaBase", function(owner)
  return VillagerAttribLua:new(owner)
end)
local __private = {}

function VillagerAttribLuaBase:ctor()
  __private.autoBindCallBack(self)
end

function VillagerAttribLuaBase:initCallBack(pContent)
  local param = pContent:GetParamData()
  self:initBase(param)
end

function VillagerAttribLuaBase:addHPCallBack(pContent)
  local param = pContent:GetParamData()
  self:addHPBase(param.hp, param.overflowable)
end

function __private:autoBindCallBack()
  local schedulerName = {"init", "addHP"}
  for k, v in pairs(schedulerName) do
    local __callfuncName = v .. "CallBack"
    if self[__callfuncName] and type(self[__callfuncName]) == "function" then
      SandboxLua.eventDispatcher:CreateEvent(self, v)
      SandboxLua.eventDispatcher:SubscribeEvent(self, v, self, function(pContent)
        return self[__callfuncName](self, pContent)
      end)
    else
      error("VillagerAttribLua not find callback function" .. v)
    end
  end
end
