if not SSClassResource then
  assert(false)
  return
end
if not ScriptSupportCtrl then
  assert(false)
  return
end
_G.SSMgrClassShopModel = SSClassResource:Class()
SSMgrClassShopModel.__index = SSMgrClassShopModel
SSMgrClassShopModel._version = "1.0"
SSMgrClassShopModel.datas = nil

function SSMgrClassShopModel:Instance()
  local ins = SSClassResource.Instance(self, "shoplock.data")
  return ins
end

function SSMgrClassShopModel:InitData()
  self.datas = {}
end

function SSMgrClassShopModel:Clean()
  self.datas = {}
  SSClassResource.Clean(self)
end

function SSMgrClassShopModel:LeaveWorld(owid, reset)
  SSClassResource.LeaveWorld(self, owid, reset)
  self.datas = {}
end

function SSMgrClassShopModel:checkModelUnlockInMap(modelName)
  if type(modelName) ~= "string" then
    return false
  end
  local ix = string.find(modelName, "_")
  if not ix then
    return false
  end
  local typename = string.sub(modelName, 1, ix - 1)
  local typeID = string.sub(modelName, ix + 1)
  if typename == "avator" or typename == "skin" or typename == "role" or typename == "mob" then
    local block = false
    for uin, v in pairs(self.datas) do
      if typename == "avator" and v.avator then
        block = v.avator[typeID]
      elseif typename == "skin" and v.skin then
        block = v.skin[typeID]
      elseif typename == "role" and v.role then
        block = v.role[typeID]
      elseif typename == "mob" and v.mob then
        block = v.mob[typeID]
      end
      if block then
        break
      end
    end
    block = block or self:checkHorseLockInEdit(typeID)
    if typename == "skin" then
      local skinId = tonumber(typeID)
      local skinCostDef
      if AccountManager.get_skincostdef then
        skinCostDef = AccountManager:get_skincostdef()
      end
      if PlatformUtility:isPureServer() then
        skinCostDef = cloudServerGetSkincostdef()
      end
      if skinCostDef then
        local previous_def
        local previous_def_list = skinCostDef[skinId]
        if previous_def_list then
          for k, v in pairs(previous_def_list) do
            if type(v) == "table" and v.SkinID == skinId then
              previous_def = v
              break
            end
          end
        end
        local BeginTime = type(previous_def) == "table" and type(previous_def.BeginTime) == "number" and previous_def.BeginTime or 0
        local now = AccountManager:getSvrTime()
        if BeginTime > now then
          return false
        end
      end
    end
    return block
  end
  return true
end

function SSMgrClassShopModel:checkModeLockInEdit(modelName)
  if type(modelName) ~= "string" then
    return false
  end
  local ix = string.find(modelName, "_")
  if not ix then
    return false
  end
  local typename = string.sub(modelName, 1, ix - 1)
  local typeID = string.sub(modelName, ix + 1)
  if typename == "avator" then
    return self:checkAvatorLockInEdit(typeID)
  elseif typename == "skin" then
    return self:checkSkinLockInEdit(typeID)
  elseif typename == "role" then
    return self:checkRoleLockInEdit(typeID)
  elseif typename == "mob" then
    return self:checkHorseLockInEdit(typeID)
  end
  return false
end

function SSMgrClassShopModel:addModelInEdit(modelName)
  if type(modelName) ~= "string" then
    return
  end
  local ix = string.find(modelName, "_")
  if not ix then
    return
  end
  local typename = string.sub(modelName, 1, ix - 1)
  local typeID = string.sub(modelName, ix + 1)
  if typename == "avator" then
    return self:addAvatorID(AccountManager:getUin(), typeID)
  elseif typename == "skin" then
    return self:addEditSkinID(AccountManager:getUin(), typeID)
  elseif typename == "role" then
    return self:addRoleID(AccountManager:getUin(), typeID)
  elseif typename == "mob" then
    return self:addMobID(AccountManager:getUin(), typeID)
  end
  self:Save(ScriptSupportCtrl:getCurOwid())
end

function SSMgrClassShopModel:removeModelInEdit(modelName)
  if type(modelName) ~= "string" then
    return
  end
  local ix = string.find(modelName, "_")
  if not ix then
    return
  end
  local typename = string.sub(modelName, 1, ix - 1)
  local typeID = string.sub(modelName, ix + 1)
  if typename == "avator" then
    return self:removeAvator(AccountManager:getUin(), typeID)
  elseif typename == "skin" then
    return self:removeSkin(AccountManager:getUin(), typeID)
  elseif typename == "role" then
    return self:removeRole(AccountManager:getUin(), typeID)
  elseif typename == "mob" then
    return self:removeMob(AccountManager:getUin(), typeID)
  end
end

function SSMgrClassShopModel:SaveAvatorInMap(mapid, data)
end

function SSMgrClassShopModel:checkSkinLockInEdit(skinID)
  skinID = tonumber(skinID)
  local skinTime = AccountManager:getAccountData():getSkinTime(skinID)
  if skinTime == -1 then
    return true
  end
  return false
end

function SSMgrClassShopModel:checkRoleLockInEdit(roleid)
  roleid = tonumber(roleid)
  local skinTime = AccountManager:getAccountData():getGenuisLv(roleid)
  if -1 < skinTime then
    return true
  end
  return false
end

function SSMgrClassShopModel:checkHorseLockInEdit(mobID)
  local disableID = {
    [3405] = true,
    [3406] = true,
    [3407] = true,
    [3415] = true,
    [3422] = true,
    [3891] = true,
    [3896] = true
  }
  local actorid = tonumber(mobID)
  local horseDef = DefMgr:getHorseDef(actorid)
  if horseDef and horseDef.HorseType == 3 and not disableID[actorid] then
    local canable = false
    local horseInfos = AccountManager:getAccountData():getHorse_all()
    for i = 1, #horseInfos do
      local horseInfo = horseInfos[i]
      local horseID = horseInfo.RiderID
      local level = horseInfo.RiderLevel
      for curLv = 1, level do
        local realHorseId = horseID + curLv
        if actorid == realHorseId then
          return true
        end
      end
    end
    return false
  end
  return true
end

function SSMgrClassShopModel:checkAvatorLockInEdit(skinID)
  local icount = ChangeModelManager and ChangeModelManager:getAvatorCount() or ResourceCenter:getMapAcatorCount()
  for i = 1, icount do
    local json = ChangeModelManager and ChangeModelManager:getAvatorData(i - 1) or ResourceCenter:getAvatorData(i - 1)
    if json ~= "" then
      local data = json2table(json)
      if data and data.id == skinID then
        return true
      end
    end
  end
end

function SSMgrClassShopModel:addEditSkinID(uin, skinID)
  if not uin then
    return
  end
  if self.datas[uin] == nil then
    self.datas[uin] = {}
  end
  self.datas[uin].owid = ScriptSupportCtrl:getCurOwid()
  if not self.datas[uin].skin then
    self.datas[uin].skin = {}
  end
  self.datas[uin].skin[skinID] = true
end

function SSMgrClassShopModel:addAvatorID(uin, avatorID)
  if not uin then
    return
  end
  if self.datas[uin] == nil then
    self.datas[uin] = {}
    self.datas[uin].skin = {}
  end
  self.datas[uin].owid = ScriptSupportCtrl:getCurOwid()
  if not self.datas[uin].avator then
    self.datas[uin].avator = {}
  end
  self.datas[uin].avator[avatorID] = true
end

function SSMgrClassShopModel:addRoleID(uin, avatorID)
  if not uin then
    return
  end
  if self.datas[uin] == nil then
    self.datas[uin] = {}
  end
  self.datas[uin].owid = ScriptSupportCtrl:getCurOwid()
  if not self.datas[uin].role then
    self.datas[uin].role = {}
  end
  self.datas[uin].role[avatorID] = true
end

function SSMgrClassShopModel:addMobID(uin, mobID)
  if not uin then
    return
  end
  if not mobID or not tonumber(mobID) then
    return
  end
  local actorid = tonumber(mobID)
  local horseDef = DefMgr:getHorseDef(actorid)
  if horseDef and horseDef.HorseType == 3 then
    local canable = false
    local horseInfos = AccountManager:getAccountData():getHorse_all()
    for i = 1, #horseInfos do
      local horseInfo = horseInfos[i]
      local horseID = horseInfo.RiderID
      local level = horseInfo.RiderLevel
      for curLv = 1, level do
        local realHorseId = horseID + curLv
        if actorid == realHorseId then
          canable = true
          break
        end
      end
      if canable then
        break
      end
    end
    if not canable then
      return
    end
    if self.datas[uin] == nil then
      self.datas[uin] = {}
    end
    self.datas[uin].owid = ScriptSupportCtrl:getCurOwid()
    if not self.datas[uin].mob then
      self.datas[uin].mob = {}
    end
    self.datas[uin].mob[mobID] = true
  end
end

function SSMgrClassShopModel:removeSkin(uin, skinID)
  if not uin then
    return
  end
  self.datas[uin].skin[skinID] = nil
end

function SSMgrClassShopModel:removeAvator(uin, avatorID)
  if not uin then
    return
  end
  self.datas[uin].avator[avatorID] = nil
end

function SSMgrClassShopModel:removeRole(uin, roleID)
  if not uin then
    return
  end
  self.datas[uin].role[roleID] = nil
end

function SSMgrClassShopModel:removeMob(uin, mobID)
  if not uin then
    return
  end
  self.datas[uin].mob[mobID] = nil
end

function SSMgrClassShopModel:ToRunMode(owid, reset)
  self:Save(ScriptSupportCtrl:getCurOwid())
end

function SSMgrClassShopModel:ToEditMode(owid, reset)
end

function SSMgrClassShopModel:Save(owid)
  local buffer = {
    version = SSMgrClassShopModel._version,
    datas = {}
  }
  buffer.datas = copy_table(self.datas)
  return self:SaveData(owid, buffer)
end

function SSMgrClassShopModel:Load(owid)
  local ret = false
  local buffer = self:LoadData(owid)
  if buffer then
    local version = buffer.version
    local datas = buffer.datas
    if version and datas and version == SSLibClassVar._version then
      self.datas = copy_table(datas)
      ret = true
    end
  else
    ret = true
  end
  if ret and SSMainManager.isDevelopmentMode then
    print("SSMgrClassShopModel = " .. data_to_string(self.datas))
  end
  if not ret then
    print("SS ERROR! load data failed!", owid)
  end
  return ret
end
