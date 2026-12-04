local MainLobbyMgr = Class("MainLobbyMgr")
local _instance
G_LobbyStatus = {
  ReadyCreate = "ReadyCreate",
  ReadyCreate2 = "ReadyCreate2",
  Init = "Init",
  Loaded = "Loaded",
  ReadyEnter = "ReadyEnter",
  Enter = "Enter",
  ReadyExit = "ReadyExit",
  Exit = "Exit",
  Destroy = "Destroy"
}
for i = 1, 20 do
  G_LobbyStatus["CheckFlag" .. i] = "CheckFlag" .. i
end

local function _debugPrint(...)
  print(...)
end

G_LobbyMgrStatus = {
  None = "None",
  PreLoad = "PreLoad",
  Init = "Init",
  LoadUI = "LoadUI",
  ShowUI = "ShowUI",
  HideUI = "HideUI",
  CloseUI = "CloseUI",
  Clear = "Clear"
}
local ABTEST_FLAG = 5
local LobbyMgrFSM = {
  PreLoad = {
    onEnter = function(params)
      MainLobbyMgr:preLoadTextures()
    end
  },
  Init = {
    onEnter = function(params)
      NewRedDotMgr:InitMgr()
      MainLobbyMgr:InitMgr()
      local newLobbyType, newLobbyConstants = MainLobbyMgr:InitLobbyConfig()
      if newLobbyType and newLobbyConstants then
        MainLobbyMgr:UpdateLobbyConfig(newLobbyType, newLobbyConstants)
      end
    end
  },
  LoadUI = {
    onEnter = function(params)
      MainLobbyMgr:LoadUI()
      local curLobbyType = MainLobbyMgr:GetLobbyType()
    end
  },
  ShowUI = {
    onEnter = function(params)
      MainLobbyMgr:ShowUI()
    end
  },
  HideUI = {
    onEnter = function(params)
      MainLobbyMgr:HideUI()
    end
  },
  CloseUI = {
    onEnter = function(params)
      MainLobbyMgr:CloseUI()
      MainLobbyMgr:preLoadTextures()
    end
  },
  Clear = {
    onEnter = function(params)
      MainLobbyMgr:CloseUI()
      MainLobbyMgr:InitMgr()
      MainLobbyMgr:preLoadTextures()
    end
  }
}

function LogMainLobby(...)
  _debugPrint("[newlobby][MainLobbyMgr]", ...)
end

function MainLobbyMgr:GetInst()
  if _instance == nil then
    LogMainLobby("\229\174\158\228\190\139\229\140\150 MainLobbyMgr")
    _instance = ClassList.MainLobbyMgr.instance()
  end
  return _instance
end

function MainLobbyMgr:GetLobbyMgrStatus()
  return self.curStatus or G_LobbyMgrStatus.None
end

function MainLobbyMgr:preLoadTextures()
  LogMainLobby("\233\162\132\229\138\160\232\189\189\229\164\167\229\142\133\232\181\132\230\186\144")
  local resPath2 = "miniui/miniworld/mainv2minilobby"
  local resPath3 = "miniui/miniworld/mainv3lobby"
  local resPath4 = "miniui/miniworld/mainv4lobby"
  local commonResPath = "miniui/miniworld/mainV2common"
  if self.curLobbyType then
    if not GetInst("MainV2Config"):isUseMainV2() then
      return
    end
    local mainLobbyAttr = self:GetMainUIAttribute(G_V2LobbyConstants.EUIType.MainLobby)
    if mainLobbyAttr then
      GetInst("MiniUIManager"):AddPackage({
        commonResPath,
        mainLobbyAttr.resPath
      })
      return
    end
  end
  GetInst("MiniUIManager"):AddPackage({
    commonResPath,
    resPath2,
    resPath3,
    resPath4
  })
end

function MainLobbyMgr:SetLobbyMgrStatus(status, params)
  if not self.curStatus or self.curStatus ~= status then
    local prevStatus = self.curStatus
    local prevStatusInfo = LobbyMgrFSM[prevStatus]
    if prevStatusInfo and prevStatusInfo and prevStatusInfo.onExit then
      prevStatusInfo.onExit(params)
    end
    self.curStatus = status
    local nextStatusInfo = LobbyMgrFSM[self.curStatus]
    if nextStatusInfo and nextStatusInfo and nextStatusInfo.onEnter then
      nextStatusInfo.onEnter(params)
    end
    if prevStatus and self.mgrStatusCostTime then
      LogMainLobby("CheckStatusChange:Mgr--", prevStatus, ">>", status, "### cost_time=", os.time() - self.mgrStatusCostTime)
      self.mgrStatusCostTime = os.time()
    end
  end
end

function MainLobbyMgr:InitMgr()
  self.mgrStatusCostTime = os.time()
  self.lobbyStatusCostTime = os.time()
  LogMainLobby("InitMgr")
  _G.G_MainLobbyJumpUtils = nil
  _G.G_MainLobbyJumpUtils = ClassList.MainLobbyJumpUtils:new()
  self.curLobbyType = nil
  self.curLobbyConstants = nil
  self.LobbyInfoDict = {
    LobbyIdx1 = {
      lobbyType = G_V2LobbyConstants.LobbyType.LobbyV1,
      constants = G_V2LobbyConstants
    },
    LobbyIdx2 = {
      lobbyType = G_V2LobbyConstants.LobbyType.LobbyV2,
      constants = G_V2LobbyConstants
    },
    LobbyIdx3 = {
      lobbyType = G_V2LobbyConstants.LobbyType.LobbyV3,
      constants = G_V3LobbyConstants
    },
    LobbyIdx4 = {
      lobbyType = G_V2LobbyConstants.LobbyType.LobbyV4,
      constants = G_V4LobbyConstants
    },
    Default = {
      lobbyType = G_V2LobbyConstants.LobbyType.LobbyDefault,
      constants = G_V3LobbyConstants
    }
  }
end

function MainLobbyMgr:LoadCSV()
  local lobbyCsvDef = MainLobbyLoader:GetMatchData()
  local lobbyInfo
  if tostring(lobbyCsvDef.gamehall_show) == tostring(ABTEST_FLAG) then
    LogMainLobby("\230\163\128\230\181\139\229\145\189\228\184\173 key=", lobbyCsvDef.abtest_key)
    if ABTestMgr.IsABHitExpAccount(lobbyCsvDef.abtest_key) then
      LogMainLobby("\229\145\189\228\184\173\229\174\158\233\170\140\231\187\132idx=", lobbyCsvDef.gamehall_show_exp)
      lobbyInfo = self.LobbyInfoDict["LobbyIdx" .. lobbyCsvDef.gamehall_show_exp]
    else
      LogMainLobby("\229\145\189\228\184\173\229\175\185\231\133\167idx=", lobbyCsvDef.gamehall_show_com)
      lobbyInfo = self.LobbyInfoDict["LobbyIdx" .. lobbyCsvDef.gamehall_show_com]
    end
  else
    lobbyInfo = self.LobbyInfoDict["LobbyIdx" .. lobbyCsvDef.gamehall_show]
  end
  lobbyInfo = lobbyInfo or self.LobbyInfoDict.Default
  GetInst("MainV2Config"):setUseMainV2(lobbyInfo and lobbyInfo.lobbyType ~= G_V2LobbyConstants.LobbyType.LobbyV1)
  LogMainLobby("[LoadCSV]lobbyType=", lobbyInfo.lobbyType, ",lobbyCsvDef=", lobbyCsvDef)
  return lobbyInfo.lobbyType, lobbyInfo.constants
end

function MainLobbyMgr:LoadUI()
  if not GetInst("MainV2Config"):isUseMainV2() then
    return
  end
  local mainLobbyAttr = self:GetMainUIAttribute(G_V2LobbyConstants.EUIType.MainLobby)
  local ctrlClass = mainLobbyAttr.ctrlClass
  local resPath = mainLobbyAttr.resPath
  local uiName = mainLobbyAttr.uiName
  local viewClass = mainLobbyAttr.viewClass
  local modelClass = mainLobbyAttr.modelClass
  local parentResPath = "miniui/miniworld/mainv2minilobby"
  local commonResPath = "miniui/miniworld/mainV2common"
  LogMainLobby("resPath=", resPath)
  LogMainLobby("uiName=", uiName)
  LogMainLobby("ctrlClass=", ctrlClass)
  LogMainLobby("viewClass=", viewClass)
  GetInst("MiniUIManager"):AddPackage({
    parentResPath,
    commonResPath,
    resPath
  })
  GetInst("MiniUIManager"):OpenUI(uiName, resPath, ctrlClass, {
    isFirstEnter = isFirstEnter,
    keep_for_remove_all = true,
    viewClass = viewClass,
    modelClass = modelClass,
    constants = self:GetLobbyConstants()
  })
end

function MainLobbyMgr:ShowUI()
  _debugPrint("ShowUI memory cnt=", collectgarbage("count"))
  local mainLobbyAttr = self:GetMainUIAttribute(G_V2LobbyConstants.EUIType.MainLobby)
  if not mainLobbyAttr then
    return
  end
  local ctrlClass = mainLobbyAttr.ctrlClass
  if GetInst("MainV2Config"):isUseMainV2() then
    GetInst("MiniUIManager"):ShowUI(ctrlClass)
  end
end

function MainLobbyMgr:HideUI()
  local mainLobbyAttr = self:GetMainUIAttribute(G_V2LobbyConstants.EUIType.MainLobby)
  if not mainLobbyAttr then
    return
  end
  local ctrlClass = mainLobbyAttr.ctrlClass
  if GetInst("MainV2Config"):isUseMainV2() then
    GetInst("MiniUIManager"):HideUI(ctrlClass)
  end
  self.mgrStatusCostTime = os.time()
  self.lobbyStatusCostTime = os.time()
end

function MainLobbyMgr:CloseUI()
  _debugPrint("CloseUI memory cnt=", collectgarbage("count"))
  local mainLobbyAttr = self:GetMainUIAttribute(G_V2LobbyConstants.EUIType.MainLobby)
  if not mainLobbyAttr then
    return
  end
  local ctrlClass = mainLobbyAttr.ctrlClass
  if GetInst("MainV2Config"):isUseMainV2() then
    GetInst("MiniUIManager"):CloseUI(ctrlClass)
  end
  self.mgrStatusCostTime = os.time()
  self.lobbyStatusCostTime = os.time()
end

function MainLobbyMgr:ShowMiniLobby(isFirstEnter)
  LogMainLobby("[ShowMiniLobby]\230\137\147\229\188\128\233\166\150\233\161\181 isFirstEnter=", isFirstEnter, gDebugTraceback())
  if isFirstEnter or self:GetLobbyStatus() == G_LobbyStatus.Destroy or not self:GetLobbyUI() then
    self:SetLobbyMgrStatus(G_LobbyMgrStatus.LoadUI)
  else
    self:SetLobbyMgrStatus(G_LobbyMgrStatus.ShowUI)
  end
  local ui = GetMainV2LobbyCtrl()
  if ui then
    if not params then
      params = {}
    end
    ui:doEnterLobby(isFirstEnter, params)
  end
end

function MainLobbyMgr:InitLobbyConfig()
  local newLobbyType, newLobbyConstants = self:LoadCSV()
  return newLobbyType, newLobbyConstants
end

function MainLobbyMgr:UpdateLobbyConfig(newLobbyType, newLobbyConstants)
  if newLobbyType == self.curLobbyType then
    LogMainLobby("\233\133\141\231\189\174\231\155\184\229\144\140\239\188\140\230\151\160\233\156\128\233\135\141\229\164\141\229\144\136\229\185\182")
    return
  end
  self.curLobbyType = newLobbyType
  local mainConstants = deep_copy_table_and_func(self.LobbyInfoDict.LobbyIdx1.constants)
  local mergeList = G_V2LobbyConstants.MergeConstants
  for k, v in pairs(mergeList) do
    local subConstants = deep_copy_table_and_func(newLobbyConstants[k])
    if subConstants then
      table.merge(mainConstants[k], subConstants)
    end
  end
  local replaceList = G_V2LobbyConstants.ReplaceConstants
  for k, v in pairs(replaceList) do
    local subConstants = deep_copy_table_and_func(newLobbyConstants[k])
    if subConstants then
      mainConstants[k] = subConstants
    end
  end
  self.curLobbyConstants = mainConstants
end

function MainLobbyMgr:GetLobbyType()
  return self.curLobbyType
end

function MainLobbyMgr:IsV2Lobby()
  return self.curLobbyType == G_V2LobbyConstants.LobbyType.LobbyV2
end

function MainLobbyMgr:GetLobbyConstants()
  return self.curLobbyConstants
end

function MainLobbyMgr:GetMainUIAttribute(uiType)
  if nil == self.curLobbyConstants then
    return nil
  end
  return self.curLobbyConstants.EUIAttrMapper[uiType]
end

function MainLobbyMgr:SetLobbyStatus(status)
  if not status then
    return
  end
  if self.status ~= status then
    local isInvalidStatus = self.status == G_LobbyStatus.Destroy and status == G_LobbyStatus.Init
    if not isInvalidStatus and self.lobbyStatusCostTime then
      LogMainLobby("CheckStatusChange:Lobby--", self.status, ">>", status, "### cost_time=", os.time() - self.lobbyStatusCostTime)
    end
    self.lobbyStatusCostTime = os.time()
    self.status = status
  end
end

function MainLobbyMgr:GetLobbyStatus()
  return self.status
end

function MainLobbyMgr:IsLobbyValid()
  if not GetInst("MainV2Config"):isUseMainV2() then
    return false
  end
  return self.status ~= G_LobbyStatus.Destroy and self.status ~= G_LobbyStatus.Exit
end

function MainLobbyMgr:GetLobbyUI()
  if not MainLobbyMgr:IsLobbyValid() then
    return nil
  end
  local mainLobbyAttr = self:GetMainUIAttribute(G_V2LobbyConstants.EUIType.MainLobby)
  if not mainLobbyAttr then
    _debugPrint("\230\181\139\232\175\149\230\138\165\233\148\153 mainLobbyAttr is nil", gDebugTraceback())
    return nil
  end
  return GetInst("MiniUIManager"):GetUI(mainLobbyAttr.ctrlClass)
end

function MainLobbyMgr:UpdateLobbyView(displayData)
  if not self:IsLobbyValid() then
    return
  end
  local ui = self:GetLobbyUI()
  if ui then
    ui:updateDisplay(displayData)
  end
end

function MainLobbyMgr:addThousandSeparator(value)
  if not value then
    return
  end
  local valueStrArr = string.split(tostring(value), ".")
  local valueStr = valueStrArr[1]
  local splitCnt = 3 < #valueStr and #valueStr / 3 or 0
  if #valueStr % 3 == 0 then
    splitCnt = splitCnt - 1
  end
  local splitIdx = #valueStr
  local ret = valueStr
  for i = 1, splitCnt do
    ret = string.sub(ret, 1, splitIdx - 3) .. "," .. string.sub(ret, splitIdx - 2, #ret)
    splitIdx = splitIdx - 3
  end
  if valueStrArr[2] then
    ret = ret .. "." .. valueStrArr[2]
  end
  return ret
end

function MainLobbyMgr:clearDynamicBtns(rootNode, submoduleDict)
  if not rootNode then
    return
  end
  if not submoduleDict and type(submoduleDict) ~= "table" then
    return nil
  end
  
  local function getAttachNode(rootNode, moduleKey)
    local strArr = string.split(moduleKey, "Module")
    local attachNode = rootNode:getChildByPath("list_submodule" .. strArr[2])
    return attachNode
  end
  
  for moduleKey, btnList in pairs(submoduleDict) do
    local parentNode = getAttachNode(rootNode, moduleKey)
    parentNode:removeChildren()
  end
end

function MainLobbyMgr:addDynamicBtns(rootNode, submoduleUIPath, submoduleDict)
  if not rootNode then
    return nil
  end
  if not submoduleUIPath then
    return nil
  end
  if not submoduleDict and type(submoduleDict) ~= "table" then
    return nil
  end
  local btns = {}
  
  local function getAttachNode(rootNode, moduleKey)
    local strArr = string.split(moduleKey, "Module")
    local attachNode = rootNode:getChildByPath("list_submodule" .. strArr[2])
    return attachNode
  end
  
  for moduleKey, btnList in pairs(submoduleDict) do
    local parentNode = getAttachNode(rootNode, moduleKey)
    if parentNode then
      for _, uiType in ipairs(btnList) do
        local info = self:GetMainUIAttribute(uiType)
        if info then
          if uiType == G_V2LobbyConstants.EUIType.Download then
            if EnableSmallPkg() then
              local btn = self:addBtnFromCfg(parentNode, info, submoduleUIPath)
              btns[uiType] = btn
            end
          else
            local btn = self:addBtnFromCfg(parentNode, info, submoduleUIPath)
            btns[uiType] = btn
          end
        end
      end
    end
  end
  return btns
end

function EnableSmallPkg()
  return _G.IsSmallPkg
end

function MainLobbyMgr:addBtnFromCfg(listOwner, info, submoduleUIPath)
  if not listOwner or not info then
    return nil
  end
  if not info.uiName then
    LogMainLobby("\229\138\168\230\128\129\230\183\187\229\138\160\230\140\137\233\146\174\229\164\177\232\180\165 uiType=", info.uiType)
  end
  if info.uiType ~= nil then
    LogMainLobby("\229\138\168\230\128\129\230\183\187\229\138\160\230\140\137\233\146\174 uiType=", info.uiType, gDebugTraceback())
  else
  end
  local cell = listOwner:addItemFromPool(submoduleUIPath .. "/btn/" .. info.uiName)
  cell.info = info
  cell:setName("cell_" .. tostring(info.uiName))
  if info.iconName then
    if string.find(info.iconName, "ui://") then
      cell:setIcon(info.iconName)
    else
      cell:setIcon(submoduleUIPath .. "/" .. info.iconName)
    end
  end
  local redDotComp = cell:getChild("RedDotComp")
  if redDotComp then
    redDotComp:setVisible(false)
  end
  if info.stringId and cell.setText then
    cell:setText(GetS(info.stringId))
  end
  return cell
end

_G.MainLobbyMgr = GetInst("MainLobbyMgr")
MiniLog("MainLobbyMgr loaded finish")
