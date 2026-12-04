local NewRedDotMgr = Class("NewRedDotMgr")
local _instance

function _G.LogRedDot(...)
  print("[\230\150\176\231\186\162\231\130\185\231\179\187\231\187\159]-", ...)
end

local function _LogRedDot(...)
  LogRedDot("Mgr-", ...)
end

local REDDOT_RECORD_FILE

local function GetRedDotRecordFile()
  if not REDDOT_RECORD_FILE then
    REDDOT_RECORD_FILE = "newRedDot_" .. tostring(get_game_env())
  end
  return REDDOT_RECORD_FILE
end

function NewRedDotMgr:GetInst()
  if _instance == nil then
    LogMainLobby("init NewRedDotMgr")
    _instance = ClassList.NewRedDotMgr.instance()
  end
  return _instance
end

function NewRedDotMgr:InitMgr()
  self:ClearMgr()
  self:InitRedDotData()
  self:LoadRefreshConfig(NewRedDotConst.NativeConfig)
  _LogRedDot("initData mRedDotData=", self.mRedDotData)
  for _dataType, data in pairs(self.mRedDotData) do
    _LogRedDot("datType=", _dataType, ",redDotNum=", self:GetRedDotData(_dataType))
  end
end

function NewRedDotMgr:ClearMgr()
  self.mRedDotData = {
    HomeFruit = {
      items = {},
      bindMergeTypes = {},
      redCode = 0
    }
  }
  self.mListenerIndex = 1
  self.mUpdateListener = {}
  self.mCachePushData = {}
end

function NewRedDotMgr:LoadRefreshConfig()
  local TAG = "LoadRefreshConfig-"
  _LogRedDot(TAG .. "start")
  local lobbyCsvDef = NewRedDotLoader:GetMatchData()
  if not lobbyCsvDef then
    _LogRedDot(TAG .. " failed:lobbyCsvDef is nil")
    return
  end
  for _dataType, _moduleCfg in pairs(lobbyCsvDef) do
    if self:FiltDataType(_dataType) then
      if not self.mRedDotData[_dataType] then
        self.mRedDotData[_dataType] = {
          items = {},
          bindMergeTypes = {}
        }
      end
      if tostring(_moduleCfg.redcode) == "0" then
        _LogRedDot(TAG .. "redcode=0 \229\133\179\233\151\173new _dataType=", _dataType)
        self:SetRedDotItem(_dataType, 0)
        self:SaveNativeRedDotData(_dataType)
      else
        local nativeData = self:GetNativeRedDotData(_dataType)
        if not nativeData or not nativeData.redcode then
          _LogRedDot(TAG .. "\230\156\172\229\156\176\230\151\160\229\173\152\229\130\168 \230\137\147\229\188\128new _dataType=", _dataType, ",redcode=", _moduleCfg.redcode)
          self:SetRedDotItem(_dataType, 1)
        elseif nativeData.redcode ~= _moduleCfg.redcode then
          _LogRedDot(TAG .. "redcode\228\184\141\228\184\128\230\160\183 \230\137\147\229\188\128new _dataType=", _dataType, ",new=", _moduleCfg.redcode, ",old=", nativeData.redcode)
          self:SetRedDotItem(_dataType, 1)
        else
          _LogRedDot(TAG .. "redcode\228\184\128\230\160\183 \229\133\179\233\151\173new _dataType=", _dataType, "redcode=", nativeData.redcode)
          self:SetRedDotItem(_dataType, 0)
        end
      end
      self.mRedDotData[_dataType].redcode = _moduleCfg.redcode
    end
  end
end

function NewRedDotMgr:FiltDataType(dataType)
  local E_DataType = NewRedDotConst.E_DataType
  if (dataType == E_DataType.Adsdraw or dataType == E_DataType.Adsshop) and GetClientInfo():isPC() then
    return false
  end
  return true
end

function NewRedDotMgr:InitRedDotData()
  local TAG = "InitRedDotData-"
  _LogRedDot(TAG .. "start")
  for _, _dataType in pairs(NewRedDotConst.E_DataType) do
    local nativeData = self:GetNativeRedDotData(_dataType)
    local data = {
      items = nativeData and nativeData.items or {},
      bindMergeTypes = {}
    }
    self.mRedDotData[_dataType] = data
    _LogRedDot(TAG .. "_dataType=", _dataType, ",num=", self:GetRedDotNum(_dataType))
  end
end

function NewRedDotMgr:RegRedDotRefresh(dataType, callback)
  local TAG = "RegRedDotRefresh-"
  if not dataType or not callback then
    _LogRedDot(TAG .. "failed:dataType or callback is nil", gDebugTraceback())
    return
  end
  if not self.mUpdateListener[dataType] then
    self.mUpdateListener[dataType] = {}
  end
  local key = dataType .. self.mListenerIndex
  self.mUpdateListener[dataType][key] = callback
  self.mListenerIndex = self.mListenerIndex + 1
  return key
end

function NewRedDotMgr:UnRegRedDotRefresh(dataType, key)
  local TAG = "UnRegRedDotRefresh-"
  _LogRedDot(TAG .. "dataType=", dataType)
  if not dataType or not key then
    _LogRedDot(TAG .. "failed:dataType or key is nil", gDebugTraceback())
    return
  end
  local listenerList = self.mUpdateListener[dataType]
  if not listenerList or next(listenerList) == 0 then
    return
  end
  self.mUpdateListener[dataType][key] = nil
end

function NewRedDotMgr:RegMergeRedDotRefresh(mergeType, callback)
  local TAG = "RegMergeRedDotRefresh-"
  if not mergeType or not callback then
    _LogRedDot(TAG .. "failed:dataType or callback is nil", gDebugTraceback())
    return
  end
  local mergeData = NewRedDotConst.E_MergeDataInfo[mergeType]
  if not mergeData then
    return
  end
  for _, dataType in ipairs(mergeData) do
    if self.mRedDotData[dataType] then
      if not self.mRedDotData[dataType].bindMergeTypes then
        self.mRedDotData[dataType].bindMergeTypes = {}
      end
      self.mRedDotData[dataType].bindMergeTypes[mergeType] = 1
    end
  end
  if not self.mUpdateListener[mergeType] then
    self.mUpdateListener[mergeType] = {}
  end
  local key = "Merge" .. mergeType .. self.mListenerIndex
  self.mUpdateListener[mergeType][key] = callback
  self.mListenerIndex = self.mListenerIndex + 1
  return key
end

function NewRedDotMgr:UnRegMergeRedDotRefresh(mergeType, key)
  self:UnRegRedDotRefresh(mergeType, key)
end

function NewRedDotMgr:CancelRedDot(dataType, uniqueId)
  uniqueId = uniqueId or "0000"
  if not self:IsValidDataType(dataType, "CancelRedDot") then
    return
  end
  local data = self.mRedDotData[dataType]
  if data then
    for k, v in pairs(data.items) do
      if string.find(k, "Push") then
      else
        data.items[k] = 0
      end
    end
  end
end

function NewRedDotMgr:CancelRedDotItem(dataType, uniqueId, num)
  if not self:IsValidDataType(dataType, "CancelRedDotItem") then
    return
  end
  local data = self.mRedDotData[dataType]
  if not data then
    return
  end
  if uniqueId and not data.items[dataType .. "_" .. uniqueId] then
    return
  end
  self:SetRedDotItem(dataType, num or 0, uniqueId)
end

function NewRedDotMgr:UpdateRedDotItem(dataType, uniqueId, num)
  self:SetRedDotItem(dataType, num or 1, uniqueId)
end

function NewRedDotMgr:UpdateRedDotItemOnce(dataType, uniqueId, num)
  local key = uniqueId
  key = key or "0000"
  local data = self.mRedDotData[dataType]
  if data then
    for k1, _ in pairs(data.items) do
      if key == k1 then
        return
      end
    end
  end
  self:SetRedDotItem(dataType, num or 1, uniqueId)
end

function NewRedDotMgr:SetRedDotItem(dataType, num, uniqueId)
  if not self:IsValidDataType(dataType, "SetRedDotItem") then
    return
  end
  uniqueId = uniqueId or "0000"
  num = num or 1
  if num < 0 then
    num = 0
  end
  local key = dataType .. "_" .. uniqueId
  self.mRedDotData[dataType].items[key] = num
end

function NewRedDotMgr:AddRedDotItem(dataType, uniqueId, num)
  num = num or 1
  local redDotData = self:GetRedDotItemData(dataType, uniqueId)
  self:UpdateRedDotItem(dataType, uniqueId, num + redDotData.redDotNum)
end

function NewRedDotMgr:SaveNativeRedDotData(dataType)
  if not self:IsValidDataType(dataType, "SaveNativeRedDotData") then
    return
  end
  setkv("NewRedDotNum_" .. dataType, self.mRedDotData[dataType], GetRedDotRecordFile())
  if string.find(dataType, "Push") ~= nil then
    local uniqueId2 = self.mCachePushData[dataType]
    if uniqueId2 then
      self:SaveNativePushData(dataType, uniqueId2)
    end
  end
end

function NewRedDotMgr:IsValidDataType(dataType, TAG)
  TAG = TAG or "Unknown"
  if not dataType then
    _LogRedDot(TAG .. " IsValidDataType failed dataType is nil", gDebugTraceback())
    return false
  end
  if not self.mRedDotData then
    _LogRedDot(TAG .. " IsValidDataType failed mRedDotData is nil=", gDebugTraceback())
    return false
  end
  if not self.mRedDotData[dataType] then
    _LogRedDot(TAG .. " IsValidDataType failed dataType=", dataType, gDebugTraceback())
    return false
  end
  return true
end

function NewRedDotMgr:GetNativeRedDotData(dataType)
  if not dataType then
    return
  end
  return getkv("NewRedDotNum_" .. dataType, GetRedDotRecordFile())
end

function NewRedDotMgr:SaveNativePushData(dataType, uniqueId)
  if not dataType then
    return
  end
  setkv("NewRedDotPush_" .. dataType, uniqueId, GetRedDotRecordFile())
end

function NewRedDotMgr:CacheNativePushData(dataType, uniqueId)
  if not dataType then
    return
  end
  self.mCachePushData[dataType] = uniqueId
end

function NewRedDotMgr:GetNativePushData(dataType)
  if not dataType then
    return
  end
  return getkv("NewRedDotPush_" .. dataType, GetRedDotRecordFile()) or 0
end

function NewRedDotMgr:RefreshRedDot(dataType, isSave, userData)
  if not self:IsValidDataType(dataType, "RefreshRedDot") then
    return
  end
  local total = 0
  local items = self.mRedDotData[dataType].items
  for k, num1 in pairs(items) do
    total = total + num1
  end
  if self.mUpdateListener[dataType] then
    local redDotType = self:GetRedDotType(dataType)
    for k, callback in pairs(self.mUpdateListener[dataType]) do
      callback(dataType, redDotType, total, userData)
    end
  end
  if isSave then
    self:SaveNativeRedDotData(dataType)
  end
  local mergeRedDotData = {}
  for mergeType, _ in pairs(self.mRedDotData[dataType].bindMergeTypes) do
    mergeRedDotData[mergeType] = self:GetMergeRedDotData(mergeType)
  end
  for mergeType, redDotData in pairs(mergeRedDotData) do
    if self.mUpdateListener[mergeType] then
      for k, callback in pairs(self.mUpdateListener[mergeType]) do
        callback(mergeType, redDotData.redDotType, redDotData.redDotNum, userData)
      end
    end
  end
end

function NewRedDotMgr:RefreshMergeRedDot(mergeType, userData)
  local mergeData = self:GetMergeRedDotData(mergeType)
  if mergeData and self.mUpdateListener[mergeType] then
    for k, callback in pairs(self.mUpdateListener[mergeType]) do
      callback(mergeType, mergeData.redDotType, mergeData.redDotNum, userData)
    end
  end
end

function NewRedDotMgr:GetRedDotType(dataType)
  return NewRedDotConst.RedDotInfo[dataType] or NewRedDotConst.E_RedDotType.RedDot
end

function NewRedDotMgr:GetMergeRedDotData(mergeType)
  if not NewRedDotConst.E_MergeDataInfo[mergeType] then
    return nil
  end
  local mergeRedDotData = {
    redDotNum = 0,
    redDotType = NewRedDotConst.E_RedDotType.RedDot,
    dataType = mergeType,
    isMerge = true
  }
  for _, dataType in ipairs(NewRedDotConst.E_MergeDataInfo[mergeType]) do
    local redDotNum = self:GetRedDotNum(dataType)
    if 0 < redDotNum then
      local redDotType = self:GetRedDotType(dataType)
      if redDotType > mergeRedDotData.redDotType then
        mergeRedDotData.redDotType = redDotType
      end
      mergeRedDotData.redDotNum = mergeRedDotData.redDotNum + redDotNum
    end
  end
  return mergeRedDotData
end

function NewRedDotMgr:GetMergeRedDotItemData(mergeType, uniqueId)
  if not NewRedDotConst.E_MergeDataInfo[mergeType] then
    return nil
  end
  local mergeRedDotData = {
    redDotNum = 0,
    redDotType = NewRedDotConst.E_RedDotType.RedDot,
    dataType = mergeType,
    isMerge = true
  }
  for _, dataType in ipairs(NewRedDotConst.E_MergeDataInfo[mergeType]) do
    local redDotData = self:GetRedDotItemData(dataType, uniqueId)
    if redDotData and redDotData.redDotNum > 0 then
      local redDotType = self:GetRedDotType(dataType)
      if redDotType > mergeRedDotData.redDotType then
        mergeRedDotData.redDotType = redDotType
      end
      mergeRedDotData.redDotNum = mergeRedDotData.redDotNum + redDotData.redDotNum
    end
  end
  return mergeRedDotData
end

function NewRedDotMgr:GetMergeRedDotNum(mergeType)
  local mergeRedDotData = self:GetMergeRedDotData(mergeType)
  if mergeRedDotData then
    return mergeRedDotData.redDotNum
  end
  return 0
end

function NewRedDotMgr:GetRedDotNum(dataType)
  if not self:IsValidDataType(dataType, "GetRedDotNum") then
    return 0
  end
  local total = 0
  for k, v in pairs(self.mRedDotData[dataType].items) do
    total = total + v
  end
  return total
end

function NewRedDotMgr:GetRedDotData(dataType)
  local data = {
    redDotNum = self:GetRedDotNum(dataType),
    redDotType = self:GetRedDotType(dataType),
    dataType = dataType
  }
  return data
end

function NewRedDotMgr:GetRedDotItemData(dataType, uniqueId)
  uniqueId = uniqueId or "0000"
  if not self:IsValidDataType(dataType, "GetRedDotItemData") then
    return nil
  end
  local data = {}
  data.redDotNum = self:GetRedDotItemNum(dataType, uniqueId)
  data.redDotType = self:GetRedDotType(dataType)
  data.dataType = dataType
  return data
end

function NewRedDotMgr:GetRedDotItemNum(dataType, uniqueId)
  uniqueId = uniqueId or "0000"
  if not self:IsValidDataType(dataType, "GetRedDotItemNum") then
    return 0
  end
  local key = dataType .. "_" .. uniqueId
  return self.mRedDotData[dataType].items[key] or 0
end

function NewRedDotMgr:UpdateUI(cell, redDotType, redDotNum)
  if not tolua.cast(cell, "miniui.GObject") then
    return
  end
  if not cell then
    return
  end
  redDotNum = redDotNum or 0
  local tRedDotComp = cell:getChildByPath("RedDotComp")
  if not tRedDotComp then
    if redDotNum == 0 then
      return
    end
    _LogRedDot("create RedDotComp")
    tRedDotComp = UIPackage:createObject("mainv2minilobby", "RedDotComp_s")
    cell:addChild(tRedDotComp)
    tRedDotComp:setName("RedDotComp")
    tRedDotComp:addRelation(cell, Right_Right_RelationType)
    tRedDotComp:addRelation(cell, Top_Top_RelationType)
    local absPos = Helper:convertBoundingBoxToScreen(cell:displayObject())
    local width = absPos.width
    local height = absPos.height
    tRedDotComp:setPosition(absPos.width, 0)
  elseif redDotNum == 0 then
    tRedDotComp:setVisible(false)
    return
  end
  tRedDotComp:setVisible(true)
  local controller = tRedDotComp:getController("RedDotType")
  local title = tRedDotComp:getChildByPath("txt_title")
  if redDotType == NewRedDotConst.E_RedDotType.Bubble then
    if controller then
      controller:setSelectedIndex(2)
    end
    if title then
      title:setText(99 <= redDotNum and "99+" or tostring(redDotNum))
    end
  elseif redDotType == NewRedDotConst.E_RedDotType.New then
    if controller then
      controller:setSelectedIndex(1)
    end
    if title then
      title:setText("New")
    end
  elseif controller then
    controller:setSelectedIndex(0)
  end
end

function NewRedDotMgr:UpdateOldUI(btn, redDotType, redDotNum)
  if not btn then
    return
  end
  
  local function _showChildUI(childName, isShow, text)
    local childUI = getglobal(childName)
    if childUI then
      if isShow then
        childUI:Show()
        if text then
          childUI:SetText(text)
        end
      else
        childUI:Hide()
      end
    else
      print("child ui " .. childName .. " is nil btn=", btn:GetName())
    end
  end
  
  redDotNum = redDotNum or 0
  local rootName = btn:GetName()
  if redDotNum == 0 then
    _showChildUI(rootName .. "RedTag", false)
    _showChildUI(rootName .. "RedTagBubble", false)
    _showChildUI(rootName .. "RedTagBubbleTitle", false)
    return
  end
  if redDotType == NewRedDotConst.E_RedDotType.Bubble then
    _showChildUI(rootName .. "RedTag", false)
    _showChildUI(rootName .. "RedTagBubble", true)
    local text = 99 <= redDotNum and "99+" or tostring(redDotNum)
    _showChildUI(rootName .. "RedTagBubbleTitle", true, text)
  elseif redDotType == NewRedDotConst.E_RedDotType.New then
    _showChildUI(rootName .. "RedTag", false)
    _showChildUI(rootName .. "RedTagBubble", true)
    _showChildUI(rootName .. "RedTagBubbleTitle", true, "NEW")
  else
    _showChildUI(rootName .. "RedTag", true)
    _showChildUI(rootName .. "RedTagBubble", false)
    _showChildUI(rootName .. "RedTagBubbleTitle", false)
  end
end

_G.NewRedDotMgr = GetInst("NewRedDotMgr")
MiniLog("NewRedDotMgr loaded finish")
