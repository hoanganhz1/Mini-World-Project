MobAttribLuaBase = ClassNative("MobAttribLuaBase", function(owner)
  return MobAttribLua:new(owner)
end)
local __private = {}

function MobAttribLuaBase:ctor()
  __private.autoBindCallBack(self)
end

function MobAttribLuaBase:initCallBack(pContent)
  local param = pContent:GetParamData()
  self:initBase(param)
end

function MobAttribLuaBase:getMoveBaseSpeedCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getMoveBaseSpeedBase(param)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function MobAttribLuaBase:setMoveBaseSpeedCallBack(pContent)
  local param = pContent:GetParamData()
  self:setMoveBaseSpeedBase(param.speed, param.type)
end

function MobAttribLuaBase:equipCallBack(pContent)
  local param = pContent:GetParamData()
  self:equipBase(param.t, param.itemid, param.durable)
end

function MobAttribLuaBase:damageEquipItemCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:damageEquipItemBase(param.t, param.damage)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function MobAttribLuaBase:dropEquipItemsCallBack(pContent)
  self:dropEquipItemsBase()
end

function __private:autoBindCallBack()
  local schedulerName = {
    "init",
    "getMoveBaseSpeed",
    "setMoveBaseSpeed",
    "equip",
    "damageEquipItem",
    "dropEquipItems"
  }
  for k, v in pairs(schedulerName) do
    local __callfuncName = v .. "CallBack"
    if self[__callfuncName] and type(self[__callfuncName]) == "function" then
      SandboxLua.eventDispatcher:CreateEvent(self, v)
      SandboxLua.eventDispatcher:SubscribeEvent(self, v, self, function(pContent)
        return self[__callfuncName](self, pContent)
      end)
    else
      error("MobAttribLua not find callback function" .. v)
    end
  end
end
