local EMPTY_JUMP = "emptyjump"
local eJumpScene = {eHomePage = "homepage"}
local eJumpType = {
  eEmptyJump = "emptyjump",
  eMapDetailPage = "map_detail",
  eMultMapDetailPage = "multiplayerlobby_map_detail",
  eFastJoinPage = "fast_join_pop",
  eActivityPage = "benefit",
  eH5Page = "H5",
  eNewPlayerMissionPage = "newplayermission",
  eGameOpenPage = "gameopen",
  eWorkShopPage = "workshop",
  eShopPage = "shop",
  eHomeLand = "homeland",
  eHomeFruit = "homefruit",
  eOpenMap = "open_map",
  eStrongPopup = "strongPopup",
  eWholeCreate = "wholeCreateActivity",
  eFineActivity = "eFineActivity",
  eWorldCupActivity = "WorldCupActivity",
  eActivityEnter = "eActivityEnter",
  eWaiteJump = "eWaiteJump",
  eWaiteNewerTask = "eWaiteNewerTask",
  eSocialHallEnterGuide = "eSocialHallEnterGuide",
  eHomeLandEnterGuide = "eHomeLandEnterGuide",
  MisraShop = "MisraShop"
}
jumpMgr_eJumpType = eJumpType
local jumpMgr = Class("jumpMgr")
local instance

function jumpMgr:GetInst()
  if instance == nil then
    instance = ClassList.jumpMgr.instance()
  end
  return instance
end

function jumpMgr:Init()
  self.jumpTypeToFunction = {}
  self.jumpTypeToFunction[eJumpType.eEmptyJump] = {
    func = self._toEmptyJump,
    cmd = "cmdJumpCommon"
  }
  self.jumpTypeToFunction[eJumpType.eMapDetailPage] = {
    func = self._toMapDetailPage,
    cmd = "cmdJumpFastJoin"
  }
  self.jumpTypeToFunction[eJumpType.eMultMapDetailPage] = {
    func = self._toMultMapDetailPage,
    cmd = "cmdJumpFastJoin"
  }
  self.jumpTypeToFunction[eJumpType.eFastJoinPage] = {
    func = self._toFastJionPage,
    cmd = "cmdJumpFastJoin"
  }
  self.jumpTypeToFunction[eJumpType.eActivityPage] = {
    func = self._toActivityPage,
    cmd = "cmdJumpActivity"
  }
  self.jumpTypeToFunction[eJumpType.eH5Page] = {
    func = self._toH5Page,
    cmd = "cmdJumpCommon"
  }
  self.jumpTypeToFunction[eJumpType.eNewPlayerMissionPage] = {
    func = self._toNewPlayerMissionPage,
    cmd = "cmdJumpNewPlayerTask"
  }
  self.jumpTypeToFunction[eJumpType.eGameOpenPage] = {
    func = self._toBeginGamePage,
    cmd = "cmdJumpCommon"
  }
  self.jumpTypeToFunction[eJumpType.eWorkShopPage] = {
    func = self._toWorkShopPage,
    cmd = "cmdJumpCommon"
  }
  self.jumpTypeToFunction[eJumpType.eShopPage] = {
    func = self._toShopPage,
    cmd = "cmdJumpShop"
  }
  self.jumpTypeToFunction[eJumpType.eHomeLand] = {
    func = self._toHomeLand,
    cmd = "cmdJumpHomeland"
  }
  self.jumpTypeToFunction[eJumpType.eHomeFruit] = {
    func = self._toHomeFruitPage,
    cmd = "cmdJumpCommon"
  }
  self.jumpTypeToFunction[eJumpType.eOpenMap] = {
    func = self._toEmptyJump,
    cmd = "cmdJumpOpenMap"
  }
  self.jumpTypeToFunction[eJumpType.eStrongPopup] = {
    func = self._toStrongPopup,
    cmd = "cmdJumpStrongPopup"
  }
  self.jumpTypeToFunction[eJumpType.eWholeCreate] = {
    func = self._toWholeCreate,
    cmd = "cmdJumpCommon"
  }
  self.jumpTypeToFunction[eJumpType.eFineActivity] = {
    func = self._toFineActivity,
    cmd = "cmdJumpFineActivity"
  }
  self.jumpTypeToFunction[eJumpType.eWorldCupActivity] = {
    func = self._toWorldCupPage,
    cmd = "cmdJumpCommon"
  }
  self.jumpTypeToFunction[eJumpType.eActivityEnter] = {
    func = self.invokeActivityEnter,
    cmd = "cmdJumpCommon"
  }
  self.jumpTypeToFunction[eJumpType.eWaiteJump] = {
    func = self._toEmptyJump,
    cmd = "cmdDelay"
  }
  self.jumpTypeToFunction[eJumpType.eWaiteNewerTask] = {
    func = self._toEmptyJump,
    cmd = "cmdJumpNewerTask"
  }
  self.jumpTypeToFunction[eJumpType.eHomeLandEnterGuide] = {
    func = self.invokeHomeLandGuide,
    cmd = "cmdJumpCommon"
  }
  self.jumpTypeToFunction[eJumpType.eSocialHallEnterGuide] = {
    func = self.invokeSocialHallGuide,
    cmd = "cmdJumpCommon"
  }
  self.jumpTypeToFunction[eJumpType.MisraShop] = {
    func = self.invokeMislaShop,
    cmd = "cmdJumpCommon"
  }
  self.mQueueForDeepLink = {}
  self.mQueueForStrongPopup = ClassList.cmdMgr:new()
  GetInst("eventMgr"):register(GameEnum.eEvent.eJumpToOther, self.onEvent, self)
end

function jumpMgr:parseDeepLink(link)
  MiniLog("binks deepLink jumpMgr:parseDeepLink 1 ", JSON:encode(link))
  local trigerScene, triggerType = self:getParseDeepLinkParam(link)
  if trigerScene and triggerType and self.jumpTypeToFunction[triggerType] then
    local queue = self:_getQueueForDeepLink(trigerScene)
    if queue and (queue:isRuning() or queue:getCmdCount() > 0) then
      return
    end
    local func = self.jumpTypeToFunction[triggerType].func
    local cmd = ClassList[self.jumpTypeToFunction[triggerType].cmd]
    queue:pushCmd(cmd.new({
      callBack = bind(function(self, param)
        Mobpush_ClearSchemeJson()
        func(self, param)
      end, self),
      param = self:_parseParamForDeepLink(triggerType, link),
      referrer = self:_parseReferrer(link.referrer)
    }))
  end
end

function jumpMgr:getParseDeepLinkParam(link)
  if link == nil or link == "" then
    return
  end
  if link.guide_ab == 1 or link.guide_id then
    return
  end
  local trigerScene, triggerType
  if link.path3 then
    trigerScene = link.path2
    triggerType = link.path3
  elseif link.path2 then
    trigerScene = link.path1
    triggerType = link.path2
  else
    trigerScene = link.path1
    triggerType = EMPTY_JUMP
  end
  if link.is_pop == "0" then
    triggerType = EMPTY_JUMP
  end
  if trigerScene and triggerType and self.jumpTypeToFunction[triggerType] then
    return trigerScene, triggerType
  end
end

function jumpMgr:reportReferrer(link)
  logForTestServer("binks deepLink jumpMgr:reportReferrer", JSON:encode(link))
  if link == nil or link == "" then
    return
  end
  if link.referrer and ReportMgr and ReportMgr.setReferrer then
    local value = self:_parseReferrer(link.referrer)
    ReportMgr:setReferrer(value)
  end
end

function jumpMgr:_parseReferrer(referrer)
  if not referrer then
    return ""
  end
  jsonTb = {}
  local tab1 = utils.split(referrer, "&")
  if #tab1 == 0 then
    return ""
  end
  for key1, var1 in pairs(tab1) do
    local tab2 = utils.split(var1, "=")
    jsonTb[tab2[1]] = tab2[2]
  end
  local jsonString = JSON:encode(jsonTb)
  return jsonString
end

function jumpMgr:skipAnyGuide()
  threadpool:work(function()
    GetInst("MiniUIGuideMgr"):SkipCurGuideStep()
    GetInst("MiniUIGuideMgr"):DisableOldGuide()
    GetInst("MiniUIGuideMgr"):DisableU1Guide()
  end)
end

function jumpMgr:_parseParamForDeepLink(triggerType, link)
  logForTestServer("binks deepLink jumpMgr:_parseParamForDeepLink 1 ", triggerType, JSON:encode(link))
  local param = {}
  if triggerType == eJumpType.eMapDetailPage then
    param.type = link.type
    param.cid = tonumber(link.content_id)
  elseif triggerType == eJumpType.eWholeCreate then
    param.type = link.type
    param.cid = tonumber(link.content_id)
  elseif triggerType == eJumpType.eMultMapDetailPage then
    param.type = link.type
    param.cid = tonumber(link.content_id)
  elseif triggerType == eJumpType.eFastJoinPage then
    param.cid = tonumber(link.content_id)
    param.can_close = true
  elseif triggerType == eJumpType.eActivityPage then
    tmp = string.gsub(link.content_id, "{", "")
    tmp = string.gsub(tmp, "}", "")
    local splitStr = split(tmp, ",")
    param.firstLable = tonumber(splitStr[1])
    param.secondLabel = tonumber(splitStr[2])
  elseif triggerType == eJumpType.eH5Page then
    param.url = link.content_id
  elseif triggerType == eJumpType.eOpenMap then
    param.type = link.type
    param.cid = tonumber(link.content_id)
  elseif triggerType == eJumpType.eEmptyJump then
  elseif triggerType == eJumpType.eGameOpenPage then
  elseif triggerType == eJumpType.eWorkShopPage then
  elseif triggerType == eJumpType.eShopPage then
  elseif triggerType == eJumpType.eHomeLand then
  elseif triggerType == eJumpType.eHomeFruit then
  elseif triggerType == eJumpType.eNewPlayerMissionPage then
  elseif triggerType == eJumpType.eWorldCupActivity then
  end
  return param
end

function jumpMgr:tryExecuteDeepLinkOnLobbyShow()
  if (getglobal("MiniLobbyFrame"):IsShown() or GetInst("MainV2Config"):isUseMainV2() and GetInst("MiniUIManager"):IsShown("MainV2LobbyCtrl")) and self.mQueueForDeepLink[eJumpScene.eHomePage] and not self.mQueueForDeepLink[eJumpScene.eHomePage]:isRuning() then
    self.mQueueForDeepLink[eJumpScene.eHomePage]:runOnlyOne()
  end
end

function jumpMgr:tryExecuteAllDeepLink()
  self:tryExecuteDeepLinkOnLobbyShow()
end

function jumpMgr:_getQueueForDeepLink(key)
  if not self.mQueueForDeepLink[key] then
    self.mQueueForDeepLink[key] = ClassList.cmdMgr:new()
  end
  return self.mQueueForDeepLink[key]
end

function jumpMgr:tryExecuteStrongPopupV2(config)
  local func = self.jumpTypeToFunction[eJumpType.eStrongPopup].func
  local cmd = ClassList[self.jumpTypeToFunction[eJumpType.eStrongPopup].cmd]
  self.mQueueForStrongPopup:pushCmd(cmd.new({
    callBack = bind(func, self),
    param = config
  }))
  MiniLog("need wait page name is", "StrongPopup")
  self.mQueueForStrongPopup:pushCmd(ClassList.cmdWaitPageClose.new({
    pageName = "StrongPopup"
  }))
end

function jumpMgr:tryExecuteActivity(config)
  local func = self.jumpTypeToFunction[eJumpType.eActivityEnter].func
  local cmd = ClassList[self.jumpTypeToFunction[eJumpType.eActivityEnter].cmd]
  self.mQueueForStrongPopup:pushCmd(cmd.new({
    callBack = bind(func, self),
    param = config
  }))
  local id = CanViewActivity:GetCfgId(config.cfg)
  local pageName = CanViewActivity:GetNeedWaitPage(id)
  MiniLog("need wait page name is", pageName)
  if pageName ~= "" then
    self.mQueueForStrongPopup:pushCmd(ClassList.cmdWaitPageClose.new({pageName = pageName}))
  end
end

function jumpMgr:tryExecuteWait(waitTime)
  local func = self.jumpTypeToFunction[eJumpType.eWaiteJump].func
  local cmd = ClassList[self.jumpTypeToFunction[eJumpType.eWaiteJump].cmd]
  self.mQueueForStrongPopup:pushCmd(cmd.new({
    callBack = bind(func, self),
    delayTime = waitTime
  }))
end

function jumpMgr:invokeActivityEnter(popCfg)
  ActivityMainCtrl:Init()
  local config = popCfg.cfg
  local id = CanViewActivity:GetCfgId(config)
  common_activity_box_click(id, true, config.id)
  strongPopQueueSet:SetHasPop(popCfg)
end

function jumpMgr:invokeSocialHallGuide()
  MiniLobbyFrameCenterSocialHallEnterOnShow()
end

function jumpMgr:invokeMislaShop()
  MiniLog("invokeMislaShop")
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/guideu1"
  })
  GetInst("MiniUIManager"):OpenUI("MisraDiscountMallMain", "miniui/miniworld/MisraDiscountMall", "MisraDiscountMallAutoGen", {})
end

function jumpMgr:invokeHomeLandGuide()
  local homeLandCfg = CanViewActivity:GetCfgById(1083)
  if homeLandCfg then
    MiniLobbyFrameShowFrameEnterGuide(1083)
  else
    GetInst("eventMgr"):dispatchDelay(GameEnum.eEvent.ePageClose, {pageName = "GuideTips"})
  end
end

function jumpMgr:runQueue()
  self.mQueueForStrongPopup:run()
end

function jumpMgr:tryExecuteFineActivity(config)
  local cmd = ClassList[self.jumpTypeToFunction[eJumpType.eFineActivity].cmd]
  local func = self.jumpTypeToFunction[eJumpType.eFineActivity].func
  self.fineActivityCmd = cmd.new({
    callBack = bind(func, self),
    param = config
  })
  self.mQueueForStrongPopup:pushCmd(self.fineActivityCmd)
end

function jumpMgr:tryExecuteNewerTask(popCfg)
  local cmd = ClassList[self.jumpTypeToFunction[eJumpType.eWaiteNewerTask].cmd].new({})
  self.mQueueForStrongPopup:pushCmd(cmd)
  strongPopQueueSet:SetHasPop(popCfg)
  self.mQueueForStrongPopup:pushCmd(ClassList.cmdWaitPageClose.new({pageName = "NewerTask"}))
end

function jumpMgr:stopRuningQueue()
  if self.mQueueForStrongPopup then
    self.mQueueForStrongPopup:stop()
  end
end

function jumpMgr:clearQueue(all)
  if self.mQueueForStrongPopup then
    if not all then
      self.mQueueForStrongPopup.mCmdArray = {
        [1] = self.mQueueForStrongPopup.mCmdArray[1]
      }
    else
      self.mQueueForStrongPopup.mCmdArray = {}
    end
  end
end

function jumpMgr:GetRuningCmd()
  return self.mQueueForStrongPopup.mCmdArray[1]
end

function jumpMgr:_checkStrongPopupCreateTime(param)
  local isTargetPlayer = false
  local registerHour = (getServerNow() - AccountManager:get_account_create_time() or 0) / 3600
  if param.targetUser then
    local timeRange = JSON:decode(param.targetUser).timeRange
    if timeRange.le and timeRange.ge then
      if registerHour >= tonumber(timeRange.ge) and registerHour <= tonumber(timeRange.le) then
        isTargetPlayer = true
      end
    elseif timeRange.le then
      if registerHour <= tonumber(timeRange.le) then
        isTargetPlayer = true
      end
    elseif timeRange.ge and registerHour >= tonumber(timeRange.ge) then
      isTargetPlayer = true
    end
  else
    isTargetPlayer = true
  end
  return isTargetPlayer
end

function jumpMgr:_checkStrongPopupValid(param)
  local lastFixNum = getkv("strongpopup_fixnum" .. param.id) or 0
  local fixnum = CanViewNotice:GetFixNum(param)
  local ignoreCD = false
  if fixnum then
    ignoreCD = lastFixNum < fixnum
  end
  local cd = CanViewNotice:GetCd(param) or 0
  local now_ = getServerTime()
  local uin = AccountManager:getUin()
  local lastTime = getkv("strongpopuptime" .. param.id, "strongpopup", uin) or 0
  if ignoreCD == true or cd <= now_ - lastTime then
    return true
  end
  return false
end

function jumpMgr:_toMapDetailPage(param)
  if param.type == "withmultiplayerlobby" then
    self:skipAnyGuide()
    MiniLobbyFrameCenterMultiplayer_OnClick()
  end
  ShowMiniWorksMapDetailByMapID(param.cid)
end

function jumpMgr:_toMultMapDetailPage(param)
  if param.type == "withmultiplayerlobby" then
    self:skipAnyGuide()
    MiniLobbyFrameCenterMultiplayer_OnClick()
  end
  ShowMapRoomByMapID(param.cid)
end

function jumpMgr:_toFastJionPage(param)
  GetInst("MiniUIManager"):OpenUI("jumpToMapPage", "miniui/miniworld/deeplink", "MiniUIJumpToMapPageMain", deep_copy_table(param))
end

function jumpMgr:_toActivityPage(param)
  JumpToActivityFrame(param.firstLable)
  if param.firstLable == 2 then
    ActivityBtnTemplate_OnClick(param.secondLabel)
  elseif param.firstLable == 3 then
    MAFFuli_OnClick(param.secondLabel)
  elseif param.firstLable == 1 then
    AdvertCellBtn_OnClick(param.secondLabel)
  end
end

function jumpMgr:_toH5Page(param)
  open_http_link(param.url)
end

function jumpMgr:_toNewPlayerMissionPage(param)
  if MainLobbyMgr:IsV2Lobby() then
    print("hanwo>>\230\150\176\230\137\139\228\187\187\229\138\161 \230\150\176\230\161\134\230\158\182\229\177\143\232\148\189\230\150\176\230\137\139\228\187\187\229\138\161\230\139\141\232\132\184")
  else
    threadpool:work(function()
      MiniLobbyNewNoviceTaskBtn_OnClick()
    end)
  end
end

function jumpMgr:_toBeginGamePage(param)
  MiniLobbyFrameCenterLocalMap_OnClick()
end

function jumpMgr:_toWorkShopPage(param)
  MiniLobbyFrameCenterMiniWorks_OnClick()
end

function jumpMgr:_toHomeLand(param)
  threadpool:work(function()
    MiniLobbyFrameCenterHomeChest_OnClick()
  end)
end

function jumpMgr:_toHomeFruitPage(param)
  threadpool:work(function()
    JumpToHomeChest()
  end)
end

function jumpMgr:_toShopPage(param)
  MiniLobbyFrameTopGift_OnClick()
end

function jumpMgr:_toEmptyJump(param)
end

function jumpMgr:_toOpen_map(param)
  if param.type == "single" then
  elseif param.type == "online" then
    ReqMapInfo({
      param.cid
    }, function(maps)
      EnterMap(maps, nil, function(ret)
        if not ret then
          ShowGameTips(GetS(35888))
        end
      end)
    end)
  end
end

function jumpMgr:_toStrongPopup(popCfg)
  GetInst("UIManager"):Open("StrongPopup", popCfg.cfg)
  strongPopQueueSet:SetHasPop(popCfg)
end

function jumpMgr:_toFineActivity(popCfg)
  MiniLog("invoke _toFineActivity")
  strongPopQueueSet:SetHasPop(popCfg)
end

function jumpMgr:_toWholeCreate(param)
  g_ASLog("get to whole create param ", param)
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  mgr:OpenVoteView(param.cid)
end

function jumpMgr:_toWorldCupPage(param)
  self.needToCommonCompetition = true
end

function jumpMgr:onEvent(eventName, param)
  if self.mQueueForStrongPopup then
    self.mQueueForStrongPopup:endCurrentCmd()
    self.mQueueForStrongPopup:insertCmd(ClassList.cmdWaitPageClose.new({
      pageName = param.pageName
    }))
    self.mQueueForStrongPopup:run()
  end
end

function jumpMgr:Reset()
  GetInst("eventMgr"):unRegister(GameEnum.eEvent.eJumpToOther, self.onEvent, self)
end
