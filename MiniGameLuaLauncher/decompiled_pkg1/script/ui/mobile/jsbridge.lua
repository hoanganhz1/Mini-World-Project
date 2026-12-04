local JsBridge = {
  m_iCurFuncIndex = 0,
  m_aFuncParams = {},
  m_aRewardList = {},
  m_clsRewardDisplay = nil,
  m_JsJumpMap = true,
  eventListener = {}
}
_G.JsBridge = JsBridge
RegisterBirdgeActionScope("JsBridge", JsBridge)
launchGameEnterType = {
  quickEnter = "quickEnter",
  enterNormalRoom = "enterNormalRoom",
  enterCloudRoom = "enterCloudRoom"
}
launchGameCreateRoomType = {
  onlyCreate = "onlyCreate",
  notCreate = "notCreate",
  autoCreate = "autoCreate"
}
onLineHallPageType = {
  adventure = "adventure",
  create = "create",
  pvp = "pvp",
  parkour = "parkour",
  firstPage = "firstPage",
  createRoomPage = "createRoomPage"
}
JsBridgeLuaSaveType = {
  CustomerServiceData = "CustomerServiceData"
}
local jumpRoomTable = {
  [onLineHallPageType.adventure] = 2,
  [onLineHallPageType.create] = 3,
  [onLineHallPageType.pvp] = 4,
  [onLineHallPageType.parkour] = 5,
  [onLineHallPageType.firstPage] = -1
}
JsBridge_jumpRoomTable = jumpRoomTable

function JsBridge:__Debug(msg)
  MiniLog(msg)
end

function JsBridge:OnBrowserPause()
  self:__Debug("JsBridge:OnBrowserPause")
  ActivityMainCtrl:AntiActive()
  GetClientInfo():setPause(false)
end

function JsBridge:OnBrowserResume()
  self:__Debug("JsBridge:OnBrowserResume")
  gFunc_showWindowBrowserUrl()
  GetClientInfo():setPause(true)
end

function JsBridge:OnBrowserClose()
  if self.m_iCurFuncIndex and self.m_iCurFuncIndex > 0 and self[self.m_iCurFuncIndex] then
    self:CleanFunctionByIndex(self.m_iCurFuncIndex)
    gFunc_closeWindowBrowserUrl()
  end
end

function JsBridge:OpenStoreFrameMiniCoin()
  self:OnBrowserPause()
  JumpToMiniCoinRechargeFrame()
  self:PushFunction(self.OnBrowserResume)
end

function JsBridge:OpenMiniWorksArchiveInfoFrame(fromowid)
  self:OnBrowserPause()
  JumpToMiniWorks()
  ShowMiniWorksMapDetailByMapID(tonumber(fromowid))
  self:PushFunction(self.OnBrowserResume)
end

function JsBridge:clearRewardList()
  self.m_aRewardList = {}
end

function JsBridge:addRewardItem(prop_id, p_number)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
end

function JsBridge:isRewardListEmpty()
  return not self.m_aRewardList or #self.m_aRewardList <= 0
end

function JsBridge:PushFunction(func, ltype, ...)
  self.pushtype = ltype
  print("PopFunction(): pushtype" + self.pushtype)
  print("PushFunction(): func = " + func)
  if not func then
    print("PushFunction(): function nil")
    return
  end
  if type(func) ~= "function" then
    print("PushFunction(): not a function")
    return
  end
  local iNewFuncIndex = self.m_iCurFuncIndex + 1
  print("PushFunction(): iNewFuncIndex = " + iNewFuncIndex)
  self.m_iCurFuncIndex = iNewFuncIndex
  print("PushFunction(): m_iCurFuncIndex = " + self.m_iCurFuncIndex)
  self.m_aFuncParams[iNewFuncIndex] = {
    ...
  }
  if not self.funs then
    self.funs = {}
  end
  self.funs[iNewFuncIndex] = func
  print("PushFunction(): iNewFuncIndex = " + self[iNewFuncIndex])
end

function JsBridge:PopFunction()
  print("PopFunction(): ")
  local iFuncIndex = self.m_iCurFuncIndex
  print("PopFunction(): iFuncIndex = " + iFuncIndex)
  if iFuncIndex <= 0 then
    print("PopFunction(): no functions")
    return
  end
  local func = self.funs[iFuncIndex]
  if self.pushtype then
    print("PopFunction(): pushtype" + self.pushtype)
  end
  if not func then
    if self.pushtype and self.pushtype == 1 then
      print("PopFunction(): no functions OnBrowserResume")
      self:OnBrowserResume()
      print("PopFunction()2: no functions OnBrowserResume")
      self.pushtype = 2
      self.m_iCurFuncIndex = iFuncIndex - 1
    end
    print("PopFunction(): function nil")
    return
  end
  self.funs[iFuncIndex] = nil
  print("PopFunction(): func = " + func)
  local funcParams = self.m_aFuncParams[iFuncIndex]
  self.m_aFuncParams[iFuncIndex] = nil
  print("PopFunction(): funcParams = " + funcParams)
  self.m_iCurFuncIndex = iFuncIndex - 1
  if type(func) ~= "function" then
    print("PopFunction(): not a function")
    return
  end
  if funcParams then
    threadpool:work(func, self, unpack(funcParams))
  else
    threadpool:work(func, self)
  end
end

function JsBridge:CleanFunctionByIndex(index)
  print("JsBridge:CleanFunctionByIndex()")
  if not index or index <= 0 then
    print("CleanFunctionByIndex(): index error")
    return
  end
  local func = self[index]
  if func then
    self[index] = nil
  end
end

function JsBridge:ExtractDefinedItem(hasItemIds, mItemNums)
  print("ExtractDefinedItem(): ")
  threadpool:work(AccountManager.notify_data_update, AccountManager)
  threadpool:wait(2)
  print("ExtractDefinedItem(): 2 seconds later after notify_data_update")
  hasItemIds = hasItemIds or {}
  if not mItemNums then
    self:OnPostExtractDefinedItemOnPC(hasItemIds)
    return
  end
  if GetClientInfo():isPC() then
    self:OnPostExtractDefinedItemOnPC(hasItemIds)
    return
  end
  if self:isRewardListEmpty() then
    if IsIosPlatform() then
      self:OnPostExtractDefinedItemOnPC(hasItemIds)
    else
      threadpool:work(self.OnPostExtractDefinedItemOnPC, self, hasItemIds, mItemNums)
    end
  elseif IsIosPlatform() then
    self:OnPostExtractDefinedItemOnMobile(hasItemIds, mItemNums)
  else
    threadpool:work(self.OnPostExtractDefinedItemOnMobile, self, hasItemIds, mItemNums)
  end
end

function JsBridge:OnPostExtractDefinedItemOnMobile(hasItemIds, mItemNums)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  local AccountData = AccountManager:getAccountData()
  local aRewardList = self.m_aRewardList
  print("OnPostExtractDefinedItemOnMobile(): aRewardList = " + aRewardList)
  if not aRewardList then
    return
  end
  local RewardDisplay = self.m_clsRewardDisplay
  local itemId, itemNum
  local hasChameleonSkin = false
  local hasWrappedChameleonUnlockDisplay = false
  local env = GetIWorldConfig():getGameData("game_env")
  RewardDisplay = DecoratorUtils:recycleAll(RewardDisplay)
  for i = 1, #aRewardList do
    itemId = aRewardList[i].id
    itemNum = aRewardList[i].num
    print("OnPostExtractDefinedItemOnMobile(): itemId = " + itemId)
    print("OnPostExtractDefinedItemOnMobile(): itemNum = " + itemNum)
    if itemId and hasItemIds[itemId] then
      if ItemUseSkinDefTools:isChameleonSkinItem(itemId) then
        if hasWrappedChameleonUnlockDisplay == false and ItemUseSkinDefTools:checkChameleonUnlocked() then
          hasWrappedChameleonUnlockDisplay = true
          RewardDisplay = RewardDisplayFactory:newChameleonUnlockDisplay(self, RewardDisplay, 34)
          print("OnPostExtractDefinedItemOnMobile(): chameleon unlocked")
        end
        RewardDisplay = RewardDisplayFactory:newChameleonUnlockDisplay(self, RewardDisplay)
        print("OnPostExtractDefinedItemOnMobile(): add chameleon")
        RewardDisplay:setSkinItemId(itemId)
      elseif ItemUseSkinDefTools:isPermanentSkinItem(itemId) then
        RewardDisplay = RewardDisplayFactory:newSkinDisplay(self, RewardDisplay)
        RewardDisplay:setSkinItemId(itemId)
        print("OnPostExtractDefinedItemOnMobile(): add skin")
      elseif itemNum <= mItemNums[itemId] then
        RewardDisplay = RewardDisplayFactory:newItemDisplay(self, RewardDisplay, itemId, itemNum)
        print("OnPostExtractDefinedItemOnMobile(): add item")
      end
    end
  end
  self.m_clsRewardDisplay = RewardDisplay
  self:clearRewardList()
  if RewardDisplay then
    RewardDisplay:show()
  end
end

function JsBridge:OnPostExtractDefinedItemOnPC(hasItemIds)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  self:clearRewardList()
  print("OnPostExtractDefinedItemOnPC(): hasItemIds = " + hasItemIds)
  local AccountData = AccountManager:getAccountData()
  if not (AccountData and AccountData.getBagSize) or not AccountData.getAccountItem then
    return
  end
  local bagSize = AccountData:getBagSize()
  print("OnPostExtractDefinedItemOnPC(): bagSize = " + bagSize)
  local RewardDisplay
  local env = GetIWorldConfig():getGameData("game_env")
  for i = 1, bagSize do
    local accountItem = AccountData:getAccountItem(i - 1)
    if accountItem and accountItem.itemId and hasItemIds[accountItem.itemId] then
      local itemId = tonumber(accountItem.itemId)
      print("OnPostExtractDefinedItemOnPC(): itemId = " + itemId)
      if ItemUseSkinDefTools:isPermanentSkinItem(itemId) then
        RewardDisplay = RewardDisplayFactory:newSkinDisplay(self, RewardDisplay)
        RewardDisplay:setSkinItemId(itemId)
        print("OnPostExtractDefinedItemOnPC(): add skin")
      end
    end
  end
  if RewardDisplay then
    RewardDisplay:show()
  end
end

function JsBridge:OpenRoomsByOwidAndUinRangeOnMobile(owid, uin_range)
  if owid and uin_range and owid ~= "" and uin_range ~= "" then
    self:OnBrowserPause()
    WebReqOpenRooms(owid, uin_range)
    self:PushFunction(self.OnBrowserResume)
  end
end

function JsBridge:OpenMiniWorksTheme(specId)
  if specId and specId ~= "" then
    specId = tonumber(specId)
    self:OnBrowserPause()
    getglobal("MiniWorksFrame"):Show()
    MiniworksGotoLabel(4)
    JumpToTopic(specId)
    self:PushFunction(self.OnBrowserResume)
  end
end

function JsBridge:ArchiveDownload(owid)
  local foundUgcTemp
  if type(owid) == "string" then
    foundUgcTemp = string.find(owid, "ugctemp_")
  end
  if not foundUgcTemp then
    print("JsBridge:ArchiveDownload", owid)
    if owid then
      self:OnBrowserPause()
      GetInst("UIManager"):Open("ArchiveDownload", {owid = owid})
      self:PushFunction(self.OnBrowserResume)
    else
    end
  else
    local templateIdPos = string.find(owid, "_")
    if not templateIdPos then
      return
    end
    local templateId = string.sub(owid, templateIdPos + 1)
    if GetCreateArchiveNum() >= CreateArchiveMaxNum() then
      local text = GetS(10)
      MessageBox(4, text)
      getglobal("MessageBoxFrame"):SetClientString("\229\136\155\229\187\186\229\156\176\229\155\190\228\184\138\233\153\144")
      return
    end
    if getglobal("ActivityMainFrame"):IsShown() and ActivityMainCtrl then
      ActivityMainCtrl:AntiActive()
    end
    CreateWorldFrameReset()
    local nickName = ReplaceFilterString(AccountManager:getNickName())
    getglobal("WorldRuleBoxMapNameEdit"):SetDefaultText(nickName .. GetS(674))
    GetInst("UIManager"):Open("createWorldTemplete")
    local theCWT = GetInst("UIManager"):GetCtrl("createWorldTemplete")
    theCWT.view.root:Hide()
    local tryStartTime = os.time()
    local waitTimer
    waitTimer = GetInst("MiniUIScheduler"):regGloabel(function()
      local bOK = false
      local theCWTShowList = theCWT.model:GetDataList()
      local index = 0
      for i = 1, #theCWTShowList do
        local data = theCWT.model:GetDataByShowIdx(i)
        if data.templeteId and data.templeteId == templateId or data.templateId and data.templateId == templateId then
          index = i
          break
        end
      end
      if 0 < index then
        CreateWorldRuleFrameTerrainReset()
        theCWT:ItemClick(index)
        theCWT:CreateMap2()
        GetInst("MiniUIScheduler"):unreg(waitTimer)
        return
      end
      if os.time() - tryStartTime >= 10 then
        GetInst("MiniUIScheduler"):unreg(waitTimer)
        self:PopFunction()
        return
      end
    end, 0.02, -1, 0, false)
    self:OnBrowserPause()
    self:PushFunction(self.OnBrowserResume)
  end
end

function JsBridge:EnterCloudRoom(owid)
  print("JsBridge:EnterCloudRoom", owid)
  if owid then
    threadpool:work(function()
      self:OnBrowserPause()
      local ret, tip = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(owid, {forceQuickUpCSRoom = true, outtime = 30})
      self:PushFunction(self.OnBrowserResume)
      if not ret then
        ShowGameTipsWithoutFilter(tostring(tip))
        threadpool:delay(1.5, function()
          self:PopFunction()
        end)
      end
    end)
  end
end

function JsBridge:OpenMapDesc(owid)
  print("JsBridge:OpenMapDesc", owid)
  if owid then
    self:OnBrowserPause()
    print("start pushfunc000")
    ShowMiniWorksMapDetailByMapID(owid, {trace_id = "H5"})
    print("start pushfunc111")
    self:PushFunction(self.OnBrowserResume, 1)
    print("start pushfunc222")
  end
end

function JsBridge:open_workshop(posId, id)
  print("JsBridge:open_workshop: ", posId, id)
  if posId and posId ~= "" then
    if posId == "5" then
      self:OpenMapDesc(id)
    else
      self:OnBrowserPause()
      GoToPageByPosId(posId, id)
      self:PushFunction(self.OnBrowserResume)
    end
  end
end

function JsBridge:OpenGameUI(cmd, params)
  if get_game_env() == 11 then
    Android.LOG_CONFIG[Android.SITUATION.JAVA2LUA].switch = true
  end
  if self[cmd] then
    self:OnBrowserPause()
    local _params = json2table(params)
    self[cmd](self, _params)
  end
end

function JsBridge:launchGame(mapIdTable)
  local userData = {
    mapId = mapIdTable.mapId,
    sceneId = CloudEnterGameScene.activity,
    enterType = mapIdTable.type,
    createRoomType = mapIdTable.createRoomType,
    mapIdTable = mapIdTable,
    isSkipFakeLoading = mapIdTable.isSkipFakeLoading or false
  }
  print("[JsBridge:launchGame]userData=", userData)
  
  function userData.onGetMapCb(isOK, map, userData)
    local mapId = userData.mapId
    local createRoomType = userData.createRoomType
    local enterType = userData.enterType
    ActivityManager:OnEnterMap(mapId)
    ZhaiYueActivity:OnEnterMap()
    if not launchGameCreateRoomType[createRoomType] then
      threadpool:delay(3, function()
        createRoomType = createRoomType or ""
        SandboxLua.eventDispatcher:Emit(nil, "EVENT_RESET_COMMON_COMPETITION_ACTIVITY_FLAG", MNSandbox.SandboxContext():SetData_Number("code", 0))
        ShowGameTips("H5 create room param error:" .. createRoomType)
      end)
    end
    if not launchGameEnterType[enterType] then
      threadpool:delay(3, function()
        enterType = enterType or ""
        SandboxLua.eventDispatcher:Emit(nil, "EVENT_RESET_COMMON_COMPETITION_ACTIVITY_FLAG", MNSandbox.SandboxContext():SetData_Number("code", 0))
        ShowGameTips("H5 type param error:" .. enterType)
      end)
    end
  end
  
  function userData.onEnterMapCb(...)
    local extra = {
      ...
    }
    print("[[JsBridge:launchGame]]onEnterMapCb isOK=", extra)
  end
  
  if mapIdTable.type == launchGameEnterType.quickEnter or mapIdTable.type == nil then
    ReqMapInfo({
      mapIdTable.mapId
    }, EnterMap, mapIdTable.type)
  end
  if mapIdTable.type == launchGameEnterType.enterCloudRoom then
    gJumpCloudRoom(userData.mapId, userData)
  end
  if mapIdTable.type == launchGameEnterType.enterNormalRoom then
    ReqMapInfo({
      mapIdTable.mapId
    }, EnterMap, mapIdTable.type)
  end
  threadpool:delay(20, function()
    if IsMiniLobbyShown() and not IsUIFrameShown("LoadingFrame") then
      print("show game tip is ", GetS(50187))
      ShowGameTips(GetS(50187))
      SandboxLua.eventDispatcher:Emit(nil, "EVENT_RESET_COMMON_COMPETITION_ACTIVITY_FLAG", MNSandbox.SandboxContext():SetData_Number("code", 0))
    end
  end)
end

function JsBridge:openMapInfo(mapInfo)
  ShowMiniWorksMapDetailByMapID(mapInfo.mapId)
end

function JsBridge:openOnlineHall(param)
  if jumpRoomTable[param.pageType] then
    getRoomFrameVar().showLeftBtn = jumpRoomTable[param.pageType]
    MiniLobbyFrameCenterMultiplayer_OnClick()
  elseif param.pageType == onLineHallPageType.createRoomPage then
    MiniLobbyFrameCenterLocalMap_OnClick()
  end
end

function JsBridge:openUserBrowser(param)
  open_http_link(param.url)
end

function JsBridge:openWholeCreateView()
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  mgr:OpenVoteView()
end

local _isWaiting = false

local function _setRequestWaiting(val)
  _isWaiting = val
  local TAG = "[jumpCloud][.]"
  print(TAG, "\232\174\190\231\189\174\231\173\137\229\190\133\230\160\135\232\174\176\228\189\141", val)
end

local function _isRequestWaiting()
  return _isWaiting
end

function gJumpCloudRoom(inputMapId, inputUserData)
  JsBridge.m_JsJumpMap = true
  local TAG = "[jumpCloud][.]"
  local userData = {
    mapId = inputMapId,
    sceneId = CloudEnterGameScene.mapRoom,
    enterType = launchGameEnterType.quickEnter,
    createRoomType = launchGameCreateRoomType.autoCreate,
    isPVP = false,
    onGetMapCb = nil,
    onEnterMapCb = nil
  }
  table.merge(userData, inputUserData or {})
  print(TAG, "mapId=", inputMapId, ",userData=", userData)
  ReqMapInfo({inputMapId}, function(mapInfos, userData)
    if threadpool.running ~= nil then
      print(TAG, "\229\183\178\231\187\143\229\156\168\229\141\143\231\168\139\229\134\133")
      onGetMapInfo(mapInfos, userData)
    else
      print(TAG, "\231\173\137\229\190\133\229\141\143\231\168\139")
      threadpool:work(function(mapInfos, userData)
        print(TAG, "\229\141\143\231\168\139\230\137\167\232\161\140\229\174\140\230\136\144")
        onGetMapInfo(mapInfos, userData)
      end, mapInfos, userData)
    end
  end, userData)
end

local function _onGetMapCb(isOK, mapId, userData)
  if userData and userData.onGetMapCb then
    userData.onGetMapCb(isOK, mapId, userData)
  end
end

local function _onEnterMapCb(isOK, mapId, userData, respData)
  if userData and userData.onEnterMapCb then
    userData.onEnterMapCb(isOK, mapId, userData, respData)
  end
  _setRequestWaiting(false)
end

function onGetMapInfo(mapInfos, userData)
  local TAG = "[jumpCloud][onGetMapInfo]"
  if _isRequestWaiting() then
    print(TAG, "\232\175\183\230\177\130\228\184\173,\232\175\183\231\173\137\229\190\133\229\174\140\230\136\144")
    threadpool:work(function()
      threadpool:wait(15)
      print(TAG, "\232\182\133\230\151\182\232\174\190\231\189\174\229\174\140\230\136\144")
      _setRequestWaiting(false)
    end)
    return
  end
  _setRequestWaiting(true)
  local mapId = userData.mapId
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    JsBridge.m_JsJumpMap = false
    ShowGameTips(GetS(26045))
    local resultData = {
      mapId = mapId,
      errorCode = GetInst("RoomService").GetFailedCodeEnum().IN_TEAM or 100001,
      respData = nil,
      tips = nil
    }
    _onEnterMapCb(false, mapId, userData, resultData)
    return
  end
  local isEmptyMap = not mapInfos or next(mapInfos) == nil
  print(TAG, "isEmptyMap=", isEmptyMap)
  isEmptyMap = false
  local mapInfo = mapInfos[1]
  if userData.onGetMapCb then
    userData.onGetMapCb(false, mapInfo, userData)
  end
  if not userData.isSkipFakeLoading then
    ShowJumpCloudLoading()
  end
  local isOK, respData
  if isEmptyMap then
    print(TAG, "\231\155\174\229\137\141\230\178\161\230\156\137\230\136\191\233\151\180\239\188\140\228\184\187\229\138\168\229\136\155\229\187\186 mapId=", mapId)
    SetMiniWorksOneKeyEnterRoomState(1)
    ShowLoadLoopFrame2(true, "LoadingJumpCloud", 35)
    if ClientCurGame and ClientCurGame:isInGame() then
      print(TAG, "\230\184\184\230\136\143\229\134\133\232\183\179\232\189\172\229\156\176\229\155\190\233\156\128\232\166\129\229\133\136\232\183\179\232\189\172\233\157\158\230\184\184\230\136\143\229\156\186\230\153\175")
      GoToMainMenu()
    end
    GetInst("MiniUIGuideMgr"):AddGuideBlock(20)
    isOK, respData = GetInst("RoomService"):ReqCreateCloudRoom(mapId, userData)
    HideLoadLoopFrame2("LoadingJumpCloud")
  else
    print(TAG, "\232\175\183\230\177\130\229\138\160\229\133\165\228\186\145\230\156\141\230\136\191\233\151\180")
    SetMiniWorksOneKeyEnterRoomState(2)
    isOK, respData = GetInst("RoomService"):ReqJoinCloudRoom(mapId, mapInfo, userData)
  end
  if not isOK then
    JsBridge.m_JsJumpMap = false
    local tips = string.format("%s(%s)", GetS(35888) or "", tostring(respData.errorCode or 0))
    ShowGameTips(tips)
  end
  _onEnterMapCb(isOK, mapId, userData, respData)
  threadpool:wait(0)
  if not userData.isSkipFakeLoading then
    HideJumpCloudLoading(not isOK)
  end
end

function ShowJumpCloudLoading()
  print("[jumpCloud]ShowJumpCloudLoading")
  CheckLoadingHomeLandToc()
  local ctrl = GetInst("UIManager"):GetCtrl("HomeLandLoading", "uiCtrlOpenList")
  if ctrl then
    ctrl:Refresh()
  else
    GetInst("UIManager"):Open("HomeLandLoading", {disableOperateUI = true})
  end
end

function HideJumpCloudLoading(showMinilobby)
  print("[jumpCloud]HideJumpCloudLoading showMinilobby=", showMinilobby)
  GetInst("UIManager"):Close("HomeLandLoading")
  if showMinilobby then
    if ClientCurGame and ClientCurGame:isInGame() then
      print("[jumpCloud]HideJumpCloudLoading\230\184\184\230\136\143\229\134\133\232\183\179\232\189\172\229\164\177\232\180\165\228\184\141\230\152\190\231\164\186\229\164\167\229\142\133")
      return
    end
    if not IsMiniLobbyShown() then
      ShowMiniLobby()
    end
  end
end

JsBridge.CODE_EXCEPTION = -1
JsBridge.CODE_FAIL = 0
JsBridge.CODE_SUC = 1

function JsBridge:openSkinDetails(params, callback)
  params = params or {}
  local nSkinId = params.skinId
  local reopenUrl = params.reopenUrl
  if not nSkinId then
    callback({
      code = -1,
      msg = "skinId not find"
    })
    return false
  end
  nSkinId = tonumber(nSkinId)
  local skinDef = RoleSkinCsv:get(nSkinId)
  
  local function skin_callback()
    if reopenUrl then
      CallMobileMethod("reopenWebView", {reopenUrl = reopenUrl})
    end
  end
  
  if skinDef then
    global_jump_ui(36, nSkinId, nil, {skin_callback = skin_callback})
    callback({
      code = 0,
      msg = "openSuccess"
    })
    return true
  else
    callback({
      code = -1,
      msg = "No skin found from CSV"
    })
    return false
  end
end

function JsBridge:handleMapCollection(params, callback)
  params = params or {}
  local nMapId = params.mapId
  local nT = params.type
  if not nMapId or not nT then
    callback({code = -1, msg = "not MapId"})
    return false
  end
  nMapId = tonumber(nMapId)
  nT = tonumber(nT)
  ReqMapInfo({nMapId}, function(maps)
    if maps and next(maps) then
      local bFind = false
      for i = 1, #maps do
        local map = maps[i]
        local bCollected = IsMapCollected(map.owid, map.ctype)
        if map.owid == nMapId then
          if bCollected and nT == 0 then
            ReqRemoveCollectMap(map, {
              bNoLoading = true,
              map_callback = function(code)
                callback({
                  code = code,
                  type = map.cloud and 1 or 0
                })
              end
            })
          elseif not bCollected and nT == 1 then
            ReqAddCollectMap(map, {
              bNoLoading = true,
              map_callback = function(code)
                callback({
                  code = code,
                  type = map.cloud and 1 or 0
                })
              end
            })
          else
            callback({
              code = 0,
              type = map.cloud and 1 or 0
            })
          end
          bFind = true
          break
        end
      end
      if not bFind then
        callback({
          code = -1,
          msg = "no map infos"
        })
      end
    else
      callback({
        code = -1,
        msg = "no map infos"
      })
    end
  end)
  return true
end

function JsBridge:getPropsDetails(params, callback)
  params = params or {}
  local propIds = params.propIds
  if not propIds or type(propIds) ~= "table" then
    callback({
      code = -1,
      msg = "propIds nil"
    })
    return false
  end
  local props = {}
  for k, v in pairs(propIds) do
    local nV = tonumber(v)
    local itemDef = ItemDefCsv:get(nV)
    local isOwned = IsItemOwned(nV)
    if itemDef then
      props[#props + 1] = {
        propId = nV,
        propName = itemDef.Name,
        showType = itemDef.ShowType,
        showId = itemDef.ShowId,
        showDesc = itemDef.Desc,
        isOwned = isOwned
      }
    end
  end
  callback({code = 0, data = props})
  return true
end

function JsBridge:getTaskCfg(params, callback)
  params = params or {}
  local activityName = params.activityName
  if not activityName then
    callback({
      code = -1,
      msg = "parameter error"
    })
    return
  end
  local eventMgr = GetInst("eventMgr")
  local eventName = EnumGameEvent.TaskService_GetTaskCfg .. "_" .. activityName
  local failEventName = EnumGameEvent.TaskService_Fail .. "_" .. eventName
  local task_callback
  
  function task_callback(_, name, msg)
    eventMgr:unRegister(failEventName, task_callback, self)
    eventMgr:unRegister(eventName, task_callback, self)
    print("JsBridge:getTaskCfg -> ", "name:", name)
    print("JsBridge:getTaskCfg -> ", "msg:", msg)
    if msg.code == ErrorCode.OK and msg.data then
      callback({
        code = 0,
        data = msg.data
      })
    else
      callback({
        code = msg.code,
        msg = msg.msg
      })
    end
  end
  
  eventMgr:register(failEventName, task_callback, self)
  eventMgr:register(eventName, task_callback, self)
  taskService:CreateTaskSendMsg(activityName)
  taskService:SetGetTaskCfg()
  taskService:SendTaskMsg()
end

function JsBridge:getTaskState(params, callback)
  params = params or {}
  local activityName = params.activityName
  local taskIds = params.taskIds
  if not activityName or not taskIds then
    callback({
      code = -1,
      msg = "parameter error"
    })
    return
  end
  local eventMgr = GetInst("eventMgr")
  local eventName = EnumGameEvent.TaskService_GetTaskStatus .. "_" .. activityName
  local failEventName = EnumGameEvent.TaskService_Fail .. "_" .. eventName
  local task_callback
  
  function task_callback(_, name, msg)
    eventMgr:unRegister(failEventName, task_callback, self)
    eventMgr:unRegister(eventName, task_callback, self)
    print("JsBridge:getTaskCfg -> ", "name:", name)
    print("JsBridge:getTaskCfg -> ", "msg:", msg)
    if msg.code == ErrorCode.OK and msg.data then
      callback({
        code = 0,
        data = msg.data
      })
    else
      callback({
        code = msg.code,
        msg = msg.msg
      })
    end
  end
  
  eventMgr:register(failEventName, task_callback, self)
  eventMgr:register(eventName, task_callback, self)
  taskService:CreateTaskSendMsg(activityName)
  taskService:SetGetTaskStatue(taskIds)
  taskService:SendTaskMsg()
end

function JsBridge:bindConvertType(params, callback)
  params = params or {}
  local activityName = params.activityName
  local convertTypeId = params.convertTypeId
  local taskTypeId = params.taskTypeId
  if not activityName or not convertTypeId then
    callback({
      code = -1,
      msg = "parameter error"
    })
    return
  end
  TaskName2TypeID[activityName] = taskTypeId
  ExchangeTypeToTaskType[convertTypeId] = activityName
  TaskGiftIds[activityName] = {}
  NoticeExchangeParam[convertTypeId] = {
    type = convertTypeId,
    gift_ids = {}
  }
  local noticeModeData = ClassList.NoticeModeByExchange:GetInst()
  if noticeModeData and noticeModeData.data and next(noticeModeData.data) ~= nil then
    NoticeModeByExchange:SaveCommonParam()
    callback({
      code = 0,
      data = {},
      msg = "success"
    })
  else
    callback({
      code = -1,
      msg = "data not initialization"
    })
  end
end

function JsBridge:getTaskGiftInfo(params, callback)
  params = params or {}
  local activityName = params.activityName
  if not activityName then
    callback({
      code = -1,
      msg = "parameter error"
    })
    return
  end
  local eventMgr = GetInst("eventMgr")
  local eventName = EnumGameEvent.TaskService_GetGiftState .. "_" .. activityName
  local failEventName = EnumGameEvent.TaskService_Fail .. "_" .. eventName
  local task_callback
  
  function task_callback(_, name, msg)
    eventMgr:unRegister(failEventName, task_callback, self)
    eventMgr:unRegister(eventName, task_callback, self)
    print("getTaskGiftInfo -> ", "name:", name)
    print("getTaskGiftInfo -> ", "msg:", msg)
    local msgData = msg.data
    local newTable = {}
    for key, value in pairs(msgData) do
      if type(key) == "number" then
        local newKey = tostring(key)
        newTable[newKey] = value
      end
    end
    if next(newTable) then
      msg.data = newTable
    end
    if msg.code == ErrorCode.OK and msg.data then
      callback({code = 0, data = msg})
    else
      callback({
        code = msg.code,
        msg = msg.msg
      })
    end
  end
  
  eventMgr:register(failEventName, task_callback, self)
  eventMgr:register(eventName, task_callback, self)
  taskService:CreateTaskSendMsg(activityName)
  taskService:SetGetGiftInfo()
  taskService:SendTaskMsg()
end

function JsBridge:getTaskGiftList(params, callback)
  params = params or {}
  local convertId = params.convertId
  local taskGroupId = params.taskGroupId
  local convertTypeId = params.convertTypeId
  if not convertId and not taskGroupId and not convertTypeId then
    callback({
      code = -1,
      msg = "parameter error"
    })
    return
  end
  local noticeModeData = ClassList.NoticeModeByExchange:GetInst()
  local infoTable = {}
  if noticeModeData and noticeModeData.data then
    for _, v in ipairs(noticeModeData.data) do
      if convertId and v.itemId == tonumber(convertId) then
        table.insert(infoTable, v)
      end
      if taskGroupId and v.relationId == tonumber(taskGroupId) then
        table.insert(infoTable, v)
      end
      if convertTypeId and v.basicCondition and v.basicCondition.redeemType == tonumber(convertTypeId) then
        table.insert(infoTable, v)
      end
    end
  end
  callback({code = 0, data = infoTable})
end

function JsBridge:receiveGift(params, callback)
  params = params or {}
  local activityName = params.activityName
  local taskId = params.taskId
  if not activityName or not taskId then
    callback({
      code = -1,
      msg = "parameter error"
    })
    return
  end
  local eventMgr = GetInst("eventMgr")
  local eventName = EnumGameEvent.TaskService_GetReceiveGifts .. "_" .. activityName
  local failEventName = EnumGameEvent.TaskService_Fail .. "_" .. eventName
  print("kkkkk", "JsBridge:receiveGift -> failEventName:", failEventName)
  local task_callback
  
  function task_callback(_, name, msg)
    eventMgr:unRegister(failEventName, task_callback, self)
    eventMgr:unRegister(eventName, task_callback, self)
    print("receiveGift -> ", "name:", name)
    print("receiveGift -> ", "msg:", msg)
    if msg.code == ErrorCode.OK and msg.data then
      callback({code = 0, data = msg})
    else
      callback({
        code = msg.code,
        msg = msg.msg
      })
    end
  end
  
  eventMgr:register(failEventName, task_callback, self)
  eventMgr:register(eventName, task_callback, self)
  taskService:CreateTaskSendMsg(activityName)
  taskService:SetReceiveGift(taskId)
  taskService:SendTaskMsg()
end

function JsBridge:getActivityEntryInfo(params, callback)
  params = params or {}
  local linkId = params.linkId
  if not linkId then
    callback({
      code = -1,
      msg = "parameter error"
    })
    return
  end
  local activityInfo = CanViewActivity:GetCfgById(linkId)
  activityInfo = activityInfo or {}
  callback({code = 0, data = activityInfo})
end

function JsBridge:convertReward(params, callback)
  params = params or {}
  local linkId = params.linkId
  local actId = params.actId
  local preId = params.preId
  local num = params.num
  if not linkId and not actId then
    callback({
      code = -1,
      msg = "parameter error"
    })
    return
  end
  local eventMgr = GetInst("eventMgr")
  local eventName = EnumGameEvent.TreasureActivity_GetOptExchange .. "_" .. actId
  local failEventName = EnumGameEvent.TaskService_Fail .. "_" .. eventName
  local task_callback
  
  function task_callback(_, name, msg)
    eventMgr:unRegister(failEventName, task_callback, self)
    eventMgr:unRegister(eventName, task_callback, self)
    print("convertReward -> ", "name:", name)
    print("convertReward -> ", "msg:", msg)
    if msg.code == ErrorCode.OK and msg.data then
      callback({code = 0, data = msg})
    else
      callback({
        code = msg.code,
        msg = msg.msg
      })
    end
  end
  
  eventMgr:register(failEventName, task_callback, self)
  eventMgr:register(eventName, task_callback, self)
  convertService:CreateConvertSendMsg(actId, linkId)
  convertService:SetConvertReq(preId, num)
  convertService:SendTreasureMsg()
end

function JsBridge:registerEvent(params, callback)
  params = params or {}
  local eventName = params.eventName
  if eventName then
    JsBridge.eventListener[eventName] = callback
  else
    callback({
      code = -1,
      msg = "parameter error"
    })
  end
end

function JsBridge:EnterMap(params, callback)
  params = params or {}
  local mapId = params.mapId
  local reopenUrl = params.reopenUrl
  local backScene = params.backScene or "h5BackHome"
  if not mapId then
    callback({
      code = -1,
      msg = "parameter error"
    })
    return
  end
  SetEnterMainMenuBy(backScene)
  ReqMapInfo({mapId}, function(maps)
    if not maps or #maps < 0 then
      callback({
        code = -1,
        msg = "get map info fail."
      })
    else
      self.m_JsJumpMap = false
      
      local function enterMapCallback(ret)
        if not ret then
          callback({
            code = -1,
            msg = "enter map fail."
          })
        else
          if reopenUrl then
            SandboxLua.eventDispatcher:CreateEvent(nil, "EVENT_RESET_COMMON_COMPETITION_ACTIVITY_FLAG")
            local handler
            handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, "EVENT_RESET_COMMON_COMPETITION_ACTIVITY_FLAG", function(context)
              if not self.m_JsJumpMap then
                SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "EVENT_RESET_COMMON_COMPETITION_ACTIVITY_FLAG", handler)
                print("JsBridge:EnterMap -> \233\128\128\229\135\186\229\156\176\229\155\190", handler)
                if reopenUrl then
                  CallMobileMethod("reopenWebView", {reopenUrl = reopenUrl})
                  if JsBridge.eventListener and JsBridge.eventListener.leaveMap then
                    JsBridge.eventListener.leaveMap({
                      code = 0,
                      data = {eventName = "leaveMap"}
                    })
                    JsBridge.eventListener.leaveMap = nil
                  end
                end
              end
              self.m_JsJumpMap = false
            end)
          end
          callback({
            code = 0,
            msg = "enter map success."
          })
        end
      end
      
      local userData = {
        mapId = mapId,
        sceneId = CloudEnterGameScene.activity
      }
      threadpool:work(function()
        local isEmptyMap = not maps or next(maps) == nil
        local mapInfo = maps[1]
        if not userData.isSkipFakeLoading then
          ShowJumpCloudLoading()
        end
        local TAG = "JsBridge"
        local isOK, respData
        if isEmptyMap then
          print(TAG, "\231\155\174\229\137\141\230\178\161\230\156\137\230\136\191\233\151\180\239\188\140\228\184\187\229\138\168\229\136\155\229\187\186 mapId=", mapId)
          SetMiniWorksOneKeyEnterRoomState(1)
          ShowLoadLoopFrame2(true, "LoadingJumpCloud", 35)
          if ClientCurGame and ClientCurGame:isInGame() then
            print(TAG, "\230\184\184\230\136\143\229\134\133\232\183\179\232\189\172\229\156\176\229\155\190\233\156\128\232\166\129\229\133\136\232\183\179\232\189\172\233\157\158\230\184\184\230\136\143\229\156\186\230\153\175")
            GoToMainMenu()
          end
          GetInst("MiniUIGuideMgr"):AddGuideBlock(20)
          isOK, respData = GetInst("RoomService"):ReqCreateCloudRoom(mapId, userData)
          if isOK then
            enterMapCallback(isOK)
          else
            enterMapCallback(isOK)
          end
        else
          print(TAG, "\232\175\183\230\177\130\229\138\160\229\133\165\228\186\145\230\156\141\230\136\191\233\151\180")
          SetMiniWorksOneKeyEnterRoomState(2)
          isOK, respData = GetInst("RoomService"):ReqJoinCloudRoom(mapId, mapInfo, userData)
          if isOK then
            enterMapCallback(isOK)
          else
            enterMapCallback(isOK)
          end
        end
      end)
    end
  end)
end

function JsBridge:playAd(params, callback)
  params = params or {}
  local adPosition = params.adPosition
  local taskReportType = params.taskType
  if not adPosition then
    callback({
      code = -1,
      msg = "parameter error"
    })
    return
  end
  if IsAdUseNewLogic(adPosition) then
    local ad_info = ad_data_new.GetAdInfoByPosId(position_id)
    if not ad_data_new.canShow(adPosition, ad_info) then
      callback({
        code = -2,
        msg = "The advertisement is not ready yet."
      })
      return
    end
    local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(adPosition)
    
    local function adPlayFinish(data)
      threadpool:wait(0)
      if taskReportType and tonumber(taskReportType) == UserTaskReportType.UserTaskReportType_WatchADNow then
        print("kkkkk TriggerUserTask", taskReportType)
        GetInst("UserTaskTriggerManager"):TriggerUserTask(UserTaskReportType.UserTaskReportType_WatchADNow, tonumber(adPosition), 1)
      end
      GetInst("AdService"):Ad_Finish(data.adPos, function(ad_info)
        AccountManager:ad_finish(data.adPos, {platform_id = id})
        AD_StandReportEventResult("0", data.adPos)
        callback({
          code = 0,
          msg = "advertisement play success."
        })
      end)
    end
    
    local function adPlayFail(result)
      AD_StandReportEventResult("0", adPosition, true, result)
      callback({
        code = -1,
        msg = GetS(4972)
      })
    end
    
    ad_data_new.curADCallBack = adPlayFinish
    ad_data_new.curADFailedCallBack = adPlayFail
    ad_data_new.curAdCallData = {adPos = adPosition}
    GetInst("AdService"):Ad_StartPlay(adPosition, function()
      Advertisement:request(curWatchADType, id, adPosition)
      AD_StandReportEventActive("0", adPosition)
    end)
  else
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(adPosition)
    if not t_ad_data.canShow(adPosition) then
      callback({
        code = -2,
        msg = GetS(4977)
      })
      return
    end
    
    local function adPlayFinish(data)
      threadpool:wait(0)
      local adPlatform = {platform_id = id}
      AccountManager:ad_finish(data.adPos, adPlatform)
      AD_StandReportEventResult("0", data.adPos)
      if taskReportType and tonumber(taskReportType) == UserTaskReportType.UserTaskReportType_WatchADNow then
        print("kkkkk TriggerUserTask", taskReportType)
        GetInst("UserTaskTriggerManager"):TriggerUserTask(UserTaskReportType.UserTaskReportType_WatchADNow, tonumber(adPosition), 1)
      end
      callback({
        code = 0,
        msg = "advertisement play success."
      })
    end
    
    local function adPlayFail(result)
      AD_StandReportEventResult("0", adPosition, true, result)
      callback({
        code = -1,
        msg = "ad play fail."
      })
    end
    
    t_ad_data.curADCallBack = adPlayFinish
    t_ad_data.curADFailedCallBack = adPlayFail
    t_ad_data.curAdCallData = {adPos = adPosition}
    Advertisement:request(curWatchADType, id, adPosition)
    AD_StandReportEventActive("0", adPosition)
  end
end
