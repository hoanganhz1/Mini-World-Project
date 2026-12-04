WorldAlienTotemContainerLua = ClassNative("WorldAlienTotemContainerLua", WorldContainerLuaBase)
local bit = require("bit")
local __private = {}

function WorldAlienTotemContainerLua:ctor()
  self:setSubTypeLua(g_WorldContainerLuaType.WorldAlienTotem)
  self.m_OxygenTicks = -1
  self.m_BeaconTicks = -1
  self.m_SafeAreaFX = nil
  self.m_BeaconFX = nil
  self.m_ActivedFX = nil
  __private.autoBindCallBack(self)
end

function WorldAlienTotemContainerLua:saveJsonCallBack(pContent)
  local t = {
    m_OxygenTicks = self.m_OxygenTicks,
    m_BeaconTicks = self.m_BeaconTicks
  }
  local value = jsonxxValue.toJsonxx(t)
  local result = MNSandbox.SandboxResult(self, true)
  local usertype = tolua.type(value)
  if usertype then
    result:SetData_Userdata(usertype, value)
  end
  return result
end

function WorldAlienTotemContainerLua:loadJsonCallBack(pContent)
  local value = pContent:GetParamData()
  local t = jsonxxValue.toTable(value)
  if type(t) == "table" then
    for k, v in pairs(t) do
      self[k] = v
    end
  end
end

function WorldAlienTotemContainerLua:getObjTypeCallBack(pContent)
  return 25
end

function WorldAlienTotemContainerLua:updateTickCallBack(pContent)
  if self.m_World == nil or self.m_World:getCurMapID() < BlockUtil.G.MAPID_MENGYANSTAR then
    return
  end
  local blockdata = self.m_World:getBlockData(self.m_BlockPos)
  local band4Result = bit.band(blockdata, 4)
  if band4Result ~= 0 and 0 > self.m_OxygenTicks then
    self:startActive(0)
  elseif band4Result == 0 and 0 <= self.m_OxygenTicks then
    self:endActive(0)
  end
  local band8Result = bit.band(blockdata, 8)
  if band8Result ~= 0 and 0 > self.m_BeaconTicks then
    self:startActive(1)
  elseif band8Result == 0 and 0 <= self.m_BeaconTicks then
    self:endActive(1)
  end
  if self.m_World:getBlockID(self.m_BlockPos) == 1058 then
    return
  end
  if 0 <= self.m_OxygenTicks then
    self.m_OxygenTicks = self.m_OxygenTicks + 1
    local age = LuaInterface:get_lua_const().planet_totem_activeage * 20
    if not m_World:isRemoteMode() then
      if 0 < age and age <= self.m_OxygenTicks then
        local blockdata = self.m_World:getBlockData(self.m_BlockPos)
        self.m_World:setBlockData(self.m_BlockPos, bit.band(blockdata, 4))
        BlockAlienTotem:destroySafeArea(1042, self.m_World, self.m_BlockPos, LuaInterface:get_lua_const().planet_safearea_radius)
        self:endActive(0)
      else
        BlockAlienTotem:stepUpdateSafeArea(self.m_OxygenTicks, self.m_World, self.m_BlockPos, LuaInterface:get_lua_const().planet_safearea_radius)
      end
    end
    if 0 < age and 0 < self.m_OxygenTicks and self.m_OxygenTicks >= age - 600 and self.m_SafeAreaFX then
      if self.m_OxygenTicks % 10 < 6 then
        self.m_SafeAreaFX:show(true)
      else
        self.m_SafeAreaFX:show(false)
      end
    end
  end
end

function WorldAlienTotemContainerLua:enterWorldCallBack(pContent)
  local pworld = pContent:GetParamData()
  self:enterWorldBase(pworld)
  if pworld:onClient() then
    local pos = BlockBottomCenter(self.m_BlockPos)
    self.m_SafeAreaFX = EffectParticle:new(pworld, "particles/alientotem.ent", pos, 0)
    self.m_SafeAreaFX:setScale(16)
    if 0 > self.m_OxygenTicks then
      self.m_SafeAreaFX:show(false)
    end
    pworld:getEffectMgr():addEffect(self.m_SafeAreaFX)
    if pworld and pworld:getBlockID(self.m_BlockPos) == 1058 then
      self.m_ActivedFX = EffectParticle:new(pworld, "particles/item_1058_1.ent", pos, 0)
    else
      self.m_ActivedFX = EffectParticle:new(pworld, "particles/item_18_activated.ent", pos, 0)
    end
    if 0 > self.m_OxygenTicks then
      self.m_ActivedFX:show(false)
    end
    pworld:getEffectMgr():addEffect(self.m_ActivedFX)
    self.m_BeaconFX = EffectParticle:new(pworld, "particles/item_18_light.ent", pos, 0)
    if 0 > self.m_BeaconTicks then
      self.m_BeaconFX:show(false)
    end
    pworld:getEffectMgr():addEffect(self.m_BeaconFX)
  end
end

function WorldAlienTotemContainerLua:leaveWorldCallBack(pContent)
  if self.m_SafeAreaFX then
    self.m_SafeAreaFX:setNeedClear()
  end
  if self.m_ActivedFX then
    self.m_ActivedFX:setNeedClear()
  end
  if self.m_BeaconFX then
    self.m_BeaconFX:setNeedClear()
  end
  self:leaveWorldBase()
end

function WorldAlienTotemContainerLua:startActive(pIndex)
  if pIndex == 0 then
    self.m_OxygenTicks = 0
    if self.m_SafeAreaFX then
      self.m_SafeAreaFX:show(true)
    end
    if self.m_ActivedFX then
      self.m_ActivedFX:show(true)
    end
  else
    self.m_BeaconTicks = 0
    if self.m_BeaconFX then
      self.m_BeaconFX:show(true)
    end
  end
end

function WorldAlienTotemContainerLua:endActive(pIndex)
  if pIndex == 0 then
    self.m_OxygenTicks = -1
    if self.m_SafeAreaFX then
      self.m_SafeAreaFX:show(false)
    end
    if self.m_ActivedFX then
      self.m_ActivedFX:show(false)
    end
  else
    self.m_BeaconTicks = -1
    if self.m_BeaconFX then
      self.m_BeaconFX:show(false)
    end
  end
end

function WorldAlienTotemContainerLua:getOxygenTick()
  return self.m_m_OxygenTicks
end

function WorldContainerLuaBase:startActiveCallBack(pContent)
  local param = pContent:GetParamData()
  self:startActive(param)
end

function WorldContainerLuaBase:getOxygenTickCallBack(pContent)
  return self:getOxygenTick()
end

function __private:autoBindCallBack()
  local schedulerName = {
    "startActive",
    "getOxygenTick"
  }
  for k, v in pairs(schedulerName) do
    local __callfuncName = v .. "CallBack"
    if self[__callfuncName] and type(self[__callfuncName]) == "function" then
      SandboxLua.eventDispatcher:CreateEvent(self, v)
      SandboxLua.eventDispatcher:SubscribeEvent(self, v, self, function(pContent)
        return self[__callfuncName](self, pContent)
      end)
    else
      error("WorldAlienTotemContainerLua not find callback function" .. v)
    end
  end
end
