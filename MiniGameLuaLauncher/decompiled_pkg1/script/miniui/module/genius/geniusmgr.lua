local GeniusMgr = Class("GeniusMgr")
local instance
local GENIUS_CHIPS_ITEM_ID = 10043

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function GeniusMgr:GetInst()
  if instance == nil then
    instance = ClassList.GeniusMgr.instance()
  end
  return instance
end

function GeniusMgr:Init()
  self.data = {}
  self.define = {}
  self.EventEnum = {}
  self.EventEnum.RespGetCurGenius = "RespGetCurGenius"
  self.EventEnum.RespItemExchange = "RespItemExchange"
  self.EventEnum.RespUpgradeGenius = "RespUpgradeGenius"
  self.EventEnum.RespEquipGenius = "RespEquipGenius"
  self.EventEnum.RespDemountGenius = "RespDemountGenius"
  self.data.curGenius = nil
  self.data.geniusLvTab = {}
  self.data.guide = {}
  self.data.migrate = false
  self.data.curUin = 0
end

function GeniusMgr:InitData()
end

function GeniusMgr:IsOpenGeniusSys()
  local openCtlVersion = 70144
  local ctlVersion = LuaInterface:getCltVersion()
  if openCtlVersion <= ctlVersion and AccountManager:getAccountData().is_move_actor_role then
    return AccountManager:getAccountData():is_move_actor_role()
  end
  return false
end

function GeniusMgr:IsRoleSkin(skinID)
  if skinID and 257 <= skinID and skinID <= 266 then
    return true
  end
  return false
end

function GeniusMgr:GetGeniusChipID()
  return GENIUS_CHIPS_ITEM_ID
end

function GeniusMgr:GetGeniusChipsNum()
  local chipID = self:GetGeniusChipID()
  return AccountManager:getAccountData():getAccountItemNum(chipID)
end

function GeniusMgr:OpenGenius(param)
  if not self:CheckIsHaveGeniusData() then
    ShowGameTipsWithoutFilter(GetS(111352))
    return
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_shop",
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):OpenUI("main_Specialty", "miniui/miniworld/Specialty_status", "Specialty_mainAutoGen", param)
end

function GeniusMgr:OpenGeniusChipsConvert(param)
  MiniUI_main_Exchange.ShowUI(param)
end

function GeniusMgr:IsEnableSpecialProp()
  local bit = ENABLE_SPECIALPROP
  if CurWorld and CurWorld.isGameMakerRunMode and CurWorld:isGameMakerRunMode() and CurMainPlayer and WorldMgr and WorldMgr.getPlayerPermit then
    local teamId = CurMainPlayer:getTeam()
    return WorldMgr:getPlayerPermit(bit, teamId)
  end
  return true
end

function GeniusMgr:GetCurEquipGeniusIcon()
  if not self.data.curGenius or self.data.curGenius < 0 then
    return "items/Genius_icon00.png"
  end
  local curLv = self:GetGeniusLvByType(self.data.curGenius)
  return self:GetGeniusIconByTypeAndLv(self.data.curGenius, curLv)
end

function GeniusMgr:GetGeniusIconByTypeAndLv(gType, gLv)
  local data = self:GetOriginGeniusDefByTypeAndLv(gType, gLv)
  if not data then
    return "items/Genius_icon00.png"
  end
  return "items/" .. data.GeniusID .. ".png"
end

function GeniusMgr:GetCurGeniusType()
  return self.data.curGenius
end

function GeniusMgr:SetCurGeniusType(genius)
  self.data.curGenius = genius
end

function GeniusMgr:GetCurGeniusData()
  if not self.data.curGenius or self.data.curGenius < 0 then
    return nil
  end
  local curLv = self:GetGeniusLvByType(self.data.curGenius)
  return self:GetOriginGeniusDefByTypeAndLv(self.data.curGenius, curLv)
end

function GeniusMgr:ResetMyGeniusRef()
  self.data.curGenius = nil
  self.data.geniusLvTab = {}
  self.data.guide = {}
  self.data.migrate = false
  self.data.curUin = 0
  self:ReqGenius(AccountManager:getUin())
end

function GeniusMgr:CheckAndResetMyGeniusRef()
  if self:CheckIsHaveGeniusData() then
    return
  end
  self:ResetMyGeniusRef()
end

function GeniusMgr:CheckIsHaveGeniusData()
  if self.data.curUin == AccountManager:getUin() then
    return true
  end
  return false
end

function GeniusMgr:CanShowRoleTab()
  return true
end

function GeniusMgr:CheckCanGuide(id)
  id = tostring(id)
  if not self.data.migrate then
    return false
  end
  if self.data.guide and self.data.guide[id] then
    return false
  end
  return true
end

function GeniusMgr:CheckIsItemCanExchange(itemID)
  if itemID and itemID == self:GetGeniusChipID() then
    return true
  end
  return false
end

function GeniusMgr:CheckIsRoleItemTrans(itemID)
  return Genius_Helper:GetOriginRoleItemTransByItemID(itemID)
end

function GeniusMgr:GetOwnGeniusChips()
  local ret = {}
  local count = AccountManager:getAccountData():getBagSize()
  for i = 1, count do
    local accountItem = AccountManager:getAccountData():getAccountItem(i - 1)
    if self:CheckIsRoleItemTrans(accountItem.itemId) then
      table.insert(ret, {
        id = accountItem.itemId,
        num = accountItem.num
      })
    end
  end
  return ret
end

function GeniusMgr:GetAllTransGeniusChipsNum()
  if not ns_role_skill_config or not ns_role_skill_config.RoleItemTrans then
    return 0
  end
  local total = 0
  for k, v in pairs(ns_role_skill_config.RoleItemTrans) do
    local oldItemNum = AccountManager:getAccountData():getAccountItemNum(v.OldID)
    total = total + math.ceil(oldItemNum * v.Ratio * 0.01)
  end
  return total
end

function GeniusMgr:GetGeniusDefDataByType(gType)
  local gLv = self:GetGeniusLvByType(gType)
  return self:GetOriginGeniusDefByTypeAndLv(gType, gLv)
end

function GeniusMgr:GetGeniusLvByType(gType)
  return self.data.geniusLvTab[gType] or 0
end

function GeniusMgr:SetGeniusLvByType(gType, gLv)
  self.data.geniusLvTab[gType] = gLv
end

function GeniusMgr:GetGeniusMaxLvByType(gType)
  local data = Genius_Helper:GetOriginGeniusDefByType(gType)
  return #data
end

function GeniusMgr:GetOriginGeniusDefByTypeAndLv(gType, gLv)
  return Genius_Helper:GetOriginGeniusDefByTypeAndLv(gType, gLv)
end

function GeniusMgr:GetGeniusIDByType(gType)
  local curLv = self:GetGeniusLvByType(gType)
  local data = self:GetOriginGeniusDefByTypeAndLv(gType, curLv)
  if data then
    return data.ID
  end
  return 0
end

function GeniusMgr:GetIsMigrate()
  return self.data.migrate or false
end

function GeniusMgr:GetCostItemHasNum(itemID)
  local hasNum = 0
  if itemID == 10000 then
    hasNum = AccountManager:getAccountData():getMiniBean()
  elseif itemID == 10002 then
    hasNum = AccountManager:getAccountData():getMiniCoin()
  elseif itemID == 10009 then
    hasNum = AccountManager:getAccountData():getADPoint()
  elseif itemID == 10013 then
    hasNum = 0
  else
    hasNum = AccountManager:getAccountData():getAccountItemNum(itemID)
  end
  return hasNum
end

function GeniusMgr:CheckGeniusCanUpgrade(gType)
  local curLv = self.data.geniusLvTab[gType] or 0
  local nextLvData = self:GetOriginGeniusDefByTypeAndLv(gType, curLv + 1)
  if not nextLvData then
    return false, 0, 0
  end
  if 0 < nextLvData.ULConsume1ID and 0 < nextLvData.ULConsume1Num then
    local hasNum = self:GetCostItemHasNum(nextLvData.ULConsume1ID)
    if hasNum < nextLvData.ULConsume1Num then
      return false, nextLvData.ULConsume1ID, nextLvData.ULConsume1Num - hasNum
    end
  end
  if 0 < nextLvData.ULConsume2ID and 0 < nextLvData.ULConsume2Num then
    local hasNum = self:GetCostItemHasNum(nextLvData.ULConsume2ID)
    if hasNum < nextLvData.ULConsume2Num then
      return false, nextLvData.ULConsume2ID, nextLvData.ULConsume2Num - hasNum
    end
  end
  return true
end

function GeniusMgr:CheckIsHaveGeniusCanUpgrade()
  local geniusDef = Genius_Helper:GetOriginGeniusDef()
  for k, v in pairs(geniusDef or {}) do
    if v and v[0] then
      local canUpgrade = self:CheckGeniusCanUpgrade(v[0].GeniusType)
      if canUpgrade then
        return canUpgrade
      end
    end
  end
  return false
end

function GeniusMgr:CheckIsCostGeniusChipsForUpgrade(gType)
  local curLv = self.data.geniusLvTab[gType] or 0
  local nextLvData = self:GetOriginGeniusDefByTypeAndLv(gType, curLv + 1)
  if not nextLvData then
    return false, 0, 0
  end
  local cost = false
  local order = 0
  local totalNum = 0
  if 0 < nextLvData.ULConsume1ID and 0 < nextLvData.ULConsume1Num then
    totalNum = totalNum + 1
    if self:CheckIsItemCanExchange(nextLvData.ULConsume1ID) then
      order = 1
      cost = true
    end
  end
  if 0 < nextLvData.ULConsume2ID and 0 < nextLvData.ULConsume2Num then
    totalNum = totalNum + 1
    if self:CheckIsItemCanExchange(nextLvData.ULConsume2ID) then
      order = 2
      cost = true
    end
  end
  return cost, order, totalNum
end

function GeniusMgr:GetMyGeniusInfoStr()
  local ret = ""
  for k, v in pairs(self.data.geniusLvTab) do
    if v and tonumber(v) > 0 then
      if ret ~= "" then
        ret = ret .. "|"
      end
      if k == self.data.curGenius then
        ret = ret .. k .. "_" .. v .. "_1"
      else
        ret = ret .. k .. "_" .. v .. "_0"
      end
    end
  end
  return ret
end

function GeniusMgr:ReqGenius(uin, forceReq)
  uin = uin or AccountManager:getUin()
  local url = g_http_root .. "/miniw/skill?"
  local reqParams = {
    act = "skill_query",
    id = uin
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, handler(self, self.RespGenius), {uin = uin}, nil, true, true)
end

function GeniusMgr:RespGenius(ret, data)
  print("lwtaoP GeniusMgr RespGenius ret = ", ret)
  if not (ret and ret.ret) or ret.ret ~= ErrorCode.OK then
    return
  end
  if ret.data and ret.data.list and ret.data.wear and data then
    if data and data.uin and data.uin == AccountManager:getUin() then
      self.data.guide = ret.data.guide or {}
      self.data.migrate = ret.data.migrate or false
      self.data.curUin = data.uin
      self.data.curGenius = ret.data.wear[1]
      self.data.geniusLvTab = {}
      for k, v in pairs(ret.data.list or {}) do
        self.data.geniusLvTab[v.id] = v.level
      end
    end
    local ID = 0
    if uin == AccountManager:getUin() then
      ID = self:GetGeniusIDByType(ret.data.wear[1])
    else
      local gType = ret.data.wear[1]
      local gLv = 0
      for k, v in pairs(ret.data.list) do
        if gType == v.id then
          gLv = v.level
        end
      end
      local config = self:GetOriginGeniusDefByTypeAndLv(gType, gLv)
      if config then
        ID = config.ID
      end
    end
    SandboxLua.eventDispatcher:Emit(nil, self.EventEnum.RespGetCurGenius, MNSandbox.SandboxContext():SetData_Number("code", ret.ret):SetData_Number("uin", tonumber(data.uin or AccountManager:getUin())):SetData_Number("curGeniusID", ID))
  end
end

function GeniusMgr:ReqItemExchange(itemsTab)
  local url = g_http_root .. "/miniw/skill?"
  local value = JSON:encode(itemsTab)
  local str = ""
  for k, v in pairs(itemsTab or {}) do
    if str ~= "" then
      str = str .. "|"
    end
    str = str .. v.id .. "_" .. v.num
  end
  local reqParams = {
    act = "skilitem_exchange",
    items = ns_http.func.url_encode(value, true)
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, handler(self, self.RespItemExchange), {listStr = str}, nil, true, true)
end

function GeniusMgr:RespItemExchange(ret, data)
  print("LwtaoP RespItemExchange ", ret)
  local ret = ret or {}
  local context = MNSandbox.SandboxContext()
  context:SetData_Number("code", ret.ret or -1)
  local itemId = 0
  local itemNum = 0
  if ret.ret == ErrorCode.OK and ret.data and next(ret.data) then
    itemId = ret.data[1].id
    itemNum = ret.data[1].num
  end
  context:SetData_Number("itemId", itemId)
  context:SetData_Number("itemNum", itemNum)
  context:SetData_String("listStr", data.listStr)
  SandboxLua.eventDispatcher:Emit(nil, self.EventEnum.RespItemExchange, context)
end

function GeniusMgr:ReqUpgradeGenius(gType)
  local curLv = self.data.geniusLvTab[gType] or 0
  local url = g_http_root .. "/miniw/skill?"
  local reqParams = {
    act = "skill_upgrade",
    id = gType,
    level = curLv + 1
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, handler(self, self.RespUpgradeGenius), {srcLv = curLv, srcType = gType}, nil, true, true)
end

function GeniusMgr:RespUpgradeGenius(ret, data)
  print("lwtaop RespUpgradeGenius ", ret)
  ret = ret or {}
  if ret.ret == ErrorCode.OK and ret.data then
    self.data.geniusLvTab[ret.data.id] = ret.data.level
  end
  SandboxLua.eventDispatcher:Emit(nil, self.EventEnum.RespUpgradeGenius, MNSandbox.SandboxContext():SetData_Number("code", ret.ret or -1):SetData_Number("GeniusType", ret.data and ret.data.id or 0):SetData_Number("GeniusLv", ret.data and ret.data.level or 0):SetData_Number("GeniusSrcLv", data.srcLv or 0):SetData_Number("GeniusSrcType", data.srcType or 0))
end

function GeniusMgr:ReqEquipGenius(gType, lastGeniusType)
  local url = g_http_root .. "/miniw/skill?"
  local reqParams = {act = "skill_wear", id = gType}
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, handler(self, self.RespEquipGenius), {lastGeniusType = lastGeniusType}, nil, true, true)
end

function GeniusMgr:RespEquipGenius(ret, data)
  print("lwtaop RespEquipGenius ", ret)
  ret = ret or {}
  if ret.ret == ErrorCode.OK then
    for k, v in pairs(ret.data or {}) do
      self.data.curGenius = k
      break
    end
  end
  local ID = self:GetGeniusIDByType(self.data.curGenius)
  SandboxLua.eventDispatcher:Emit(nil, self.EventEnum.RespEquipGenius, MNSandbox.SandboxContext():SetData_Number("code", ret.ret or -1):SetData_Number("uin", tonumber(AccountManager:getUin())):SetData_Number("curGeniusID", ID):SetData_Number("curGeniusType", self.data.curGenius):SetData_Number("lastGeniusType", data.lastGeniusType or -1))
end

function GeniusMgr:ReqDemountGenius(gType)
  local url = g_http_root .. "/miniw/skill?"
  local reqParams = {
    act = "skill_unwear",
    id = gType
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, handler(self, self.RespDemoutGenius), {lastGeniusType = gType}, nil, true, true)
end

function GeniusMgr:RespDemoutGenius(ret, data)
  print("lwtaop RespEquipGenius ", ret)
  ret = ret or {}
  if ret.ret == ErrorCode.OK then
    self.data.curGenius = nil
  end
  SandboxLua.eventDispatcher:Emit(nil, self.EventEnum.RespDemountGenius, MNSandbox.SandboxContext():SetData_Number("code", ret.ret or -1):SetData_Number("uin", tonumber(AccountManager:getUin())):SetData_Number("lastGeniusType", data.lastGeniusType))
end

function GeniusMgr:ReqFinishedGeniusGuide(id)
  if not id then
    return
  end
  id = tostring(id)
  if not self.data.migrate then
    return
  end
  if self.data.guide[id] then
    return
  end
  self.data.guide[id] = true
  local url = g_http_root .. "/miniw/skill?"
  local reqParams = {
    act = "skill_guide",
    id = id
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, nil, nil, nil, true, true)
end
