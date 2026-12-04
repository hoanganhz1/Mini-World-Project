PlayerLevelModeLuaBase = ClassNative("PlayerLevelModeLuaBase", function(pOwnerAttr)
  return PlayerLevelModeLua:new(pOwnerAttr)
end)
local __private = {}

function PlayerLevelModeLuaBase:ctor()
  __private.autoBindCallBack(self)
end

function __private:autoBindCallBack()
  local schedulerName = {}
  for k, v in pairs(schedulerName) do
    local __callfuncName = v .. "CallBack"
    if self[__callfuncName] and type(self[__callfuncName]) == "function" then
      SandboxLua.eventDispatcher:CreateEvent(self, v)
      SandboxLua.eventDispatcher:SubscribeEvent(self, v, self, function(pContent)
        return self[__callfuncName](self, pContent)
      end)
    else
      error("PlayerLevelModeLua not find callback function" .. v)
    end
  end
end

PlayerAttribLuaBase = ClassNative("PlayerAttribLuaBase", function(owner, isremote)
  return PlayerAttribLua:new(owner, isremote)
end)
local __private = {}

function PlayerAttribLuaBase:ctor()
  __private.autoBindCallBack(self)
end

function PlayerAttribLuaBase:reviveCallBack(pContent)
  self:reviveBase()
end

function PlayerAttribLuaBase:clearreviveCallBack(pContent)
  local param = pContent:GetParamData()
  self:clearreviveBase(param)
end

function PlayerAttribLuaBase:equipCallBack(pContent)
  local param = pContent:GetParamData()
  self:equipBase(param.t, param.itemid, param.durable)
end

function PlayerAttribLuaBase:damageEquipItemCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:damageEquipItemBase(param.t, param.damage)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function PlayerAttribLuaBase:dropEquipItemsCallBack(pContent)
  self:dropEquipItemsBase()
end

function PlayerAttribLuaBase:dropEquipItemsToChestCallBack(pContent)
  local param = pContent:GetParamData()
  self:dropEquipItemsToChestBase(param)
end

function PlayerAttribLuaBase:getKnockbackCallBack(pContent)
  local param = pContent:GetParamData()
  local ret = self:getKnockbackBase(param.atktype, param.targettype)
  local auto_result = MNSandbox.SandboxResult(self, true)
  auto_result:SetData_Number("auto_return", ret)
  return auto_result
end

function PlayerAttribLuaBase:updateStrengthCallBack(pContent)
  self:updateStrengthBase()
end

function PlayerAttribLuaBase:updateOverflowStrengthCallBack(pContent)
  self:updateOverflowStrengthBase()
end

function __private:autoBindCallBack()
  local schedulerName = {
    "revive",
    "clearrevive",
    "equip",
    "damageEquipItem",
    "dropEquipItems",
    "dropEquipItemsToChest",
    "getKnockback",
    "updateStrength",
    "updateOverflowStrength"
  }
  for k, v in pairs(schedulerName) do
    local __callfuncName = v .. "CallBack"
    if self[__callfuncName] and type(self[__callfuncName]) == "function" then
      SandboxLua.eventDispatcher:CreateEvent(self, v)
      SandboxLua.eventDispatcher:SubscribeEvent(self, v, self, function(pContent)
        return self[__callfuncName](self, pContent)
      end)
    else
      error("PlayerAttribLua not find callback function" .. v)
    end
  end
end
