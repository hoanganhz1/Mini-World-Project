local CommonCompetitionCtrl = Class("CommonCompetitionCtrl", ClassList.UIBaseCtrl)

function CommonCompetitionCtrl:Create(param)
  return ClassList.CommonCompetitionCtrl.new(param)
end

function CommonCompetitionCtrl:Init(param)
  self.super:Init()
end

function CommonCompetitionCtrl:Start()
  self.super:Start()
  self.view:Start()
  if not self.schedulerKey then
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self.view:DoUpdate()
    end, 60, nil, nil, false)
  end
  self.rightPanelBtnPositions = {
    self.view.widgets.btn_dailylogin:getPosition(),
    self.view.widgets.group_competitionRank:getPosition(),
    self.view.widgets.btn_competitionShop:getPosition(),
    self.view.widgets.group_competitionShare:getPosition()
  }
  self.activeRightPanelBtn = {
    self.view.widgets.btn_dailylogin,
    self.view.widgets.group_competitionRank,
    self.view.widgets.btn_competitionShop,
    self.view.widgets.group_competitionShare
  }
  for i, btn in pairs(self.activeRightPanelBtn) do
    if not tolua.isnull(btn) then
      btn:setVisible(false)
    end
  end
  self.needShowBtns = {}
end

function CommonCompetitionCtrl:updateBtnPosition(button)
  if not tolua.isnull(button) then
    table.insert(self.needShowBtns, button)
  end
  for i, btn in pairs(self.needShowBtns) do
    if not tolua.isnull(btn) then
      btn:setVisible(true)
      btn:setPosition(self.rightPanelBtnPositions[i].x, self.rightPanelBtnPositions[i].y)
    end
  end
end

function CommonCompetitionCtrl:Refresh()
  if GetInst("CommonCompetitionManager"):hitPvpLocalConfigs() then
    GetInst("CommonCompetitionManager"):getPvpOwnInfo(true)
  end
  self:updateRightActionPanel()
end

function CommonCompetitionCtrl:updateRightActionPanel()
  self.needShowBtns = {}
  local loginState = GetInst("CommonCompetitionManager"):getTaskRewardStateByType(UserTaskReportType.UserTaskReportType_LoginEveryDay)
  if loginState and loginState ~= TaskStatueTreasureEnum.TaskRewardReceived then
    self.view.widgets.btn_dailylogin:setVisible(true)
    self:updateBtnPosition(self.view.widgets.btn_dailylogin)
  else
    self.view.widgets.btn_dailylogin:setVisible(false)
  end
  self:updateBtnPosition(self.view.widgets.group_competitionRank)
  self:updateBtnPosition(self.view.widgets.btn_competitionShop)
  local shareState = GetInst("CommonCompetitionManager"):getTaskRewardStateByType(UserTaskReportType.UserTaskReportType_WorldCupShare)
  self:updateBtnPosition(self.view.widgets.group_competitionShare)
  self.view.widgets.sharerewardStateImg:setVisible(shareState ~= TaskStatueTreasureEnum.TaskRewardReceived)
  self.view.widgets.sharerewardStateImgCup:setVisible(shareState ~= TaskStatueTreasureEnum.TaskRewardReceived)
  self.view:updateCoinsNum()
  self.view.widgets.btn_show_adPanel:getChild("n1"):setVisible(self:getAdTaskStatOrCfg(1))
  local times, total, title = self:getAdTaskStatOrCfg(2)
  if total <= times and self.view.widgets.ctrl_adUI:getSelectedIndex() == 1 then
    self.view.widgets.ctrl_adUI:setSelectedIndex(0)
  end
  self.view.widgets.adCoin:setText(string.format("%s(%s/%s)", title, times, total))
  print("adCfg: ", adGroupCfg)
end

function CommonCompetitionCtrl:getAdTaskStatOrCfg(tag)
  local adGroupState = GetInst("CommonCompetitionManager"):getTaskRewardStateByType(UserTaskReportType.UserTaskReportType_WorldCupAD, true)
  local adGroupCfg = GetInst("CommonCompetitionManager"):reqCurrentTaskCfg(UserTaskReportType.UserTaskReportType_WorldCupAD)
  if adGroupState and next(adGroupState) and adGroupCfg and next(adGroupCfg) then
    local currenAdPlayTimes = adGroupState.finished_times
    local totalAdPlayTimes = adGroupCfg[1].repeat_task.finished_times
    local adTitle = adGroupCfg[1].task_title
    if tag == 1 then
      if GetClientInfo():isPC() and GetClientInfo():GetAppId() == 999 and get_game_env() == 11 then
        return true
      elseif currenAdPlayTimes >= totalAdPlayTimes then
        return false
      end
      return true
    else
      if currenAdPlayTimes and totalAdPlayTimes and adTitle then
        return currenAdPlayTimes, totalAdPlayTimes, adTitle
      end
      return 0, 0, ""
    end
  elseif tag == 1 then
    return false
  else
    return 0, 0, ""
  end
end

function CommonCompetitionCtrl:Reset()
end

function CommonCompetitionCtrl:FGUIHandleEvent(eventName)
end

function CommonCompetitionCtrl:Btn_ClosePvpUI(obj, context)
  GetInst("MiniUIManager"):CloseUI("CommonCompetitionAutoGen", true)
  GetInst("CommonCompetitionManager"):resetRequestDataFlag()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "CommonCompetitionCtrl"
  })
end

function CommonCompetitionCtrl:Btn_startGame(obj, context, typee, flag)
  local state = GetInst("CommonCompetitionManager"):getPvPActivityState()
  if state == 1 then
    GetInst("CommonCompetitionManager"):enterPvpCloudRoom(typee, flag)
    local taskMgr = ClassList.UserTaskTriggerManager:GetInst()
    taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_JoinTimeLimitGame, nil, 1)
  end
end

function CommonCompetitionCtrl:Img_DialogMaskClick()
  local ctrlId = self.view.widgets.ctrl_mainUI:getSelectedIndex()
end

function CommonCompetitionCtrl:Pvp_Control_Jump(obj, context, index)
  self.view.widgets.ctrl_mainUI:setSelectedIndex(index)
  if index == 1 then
    local cfg = CanViewActivity:GetCfgById(1082)
    local actId = CanViewActivity:GetCfgJumpUrl(cfg)
    standReportEvent("93", "MAIN_PAGE", "More", "click", {act_id = actId})
  end
end

function CommonCompetitionCtrl:ad_Control_Jump(obj, context)
  if self.view.widgets.ctrl_adUI:getSelectedIndex() == 0 then
    if not self:getAdTaskStatOrCfg(1) then
      return
    end
    self.view.widgets.ctrl_adUI:setSelectedIndex(1)
    AD_StandReportEventShow("0", "34")
  else
    self.view.widgets.ctrl_adUI:setSelectedIndex(0)
  end
end

function CommonCompetitionCtrl:beginPlay_Ad(obj, context)
  local adstate = GetInst("CommonCompetitionManager"):getTaskRewardStateByType(UserTaskReportType.UserTaskReportType_WorldCupAD)
  if adstate == TaskStatueTreasureEnum.TaskCompleted then
    GetInst("CommonCompetitionManager"):reqObtainTaskRewardByType(UserTaskReportType.UserTaskReportType_WorldCupAD)
    return
  end
  if not self:getAdTaskStatOrCfg(1) then
    return
  end
  local cfg = CanViewActivity:GetCfgById(1082)
  local actId = CanViewActivity:GetCfgJumpUrl(cfg)
  standReportEvent("93", "MAIN_PAGE", "WatchAds", "click", {act_id = actId})
  GetInst("CommonCompetitionManager"):playCompetitionAd()
end

function CommonCompetitionCtrl:Btn_ShowShop(obj, context)
  GetInst("CompetitionLotteryMgr"):OpenLotteryView()
  local cfg = CanViewActivity:GetCfgById(1082)
  local actId = CanViewActivity:GetCfgJumpUrl(cfg)
  standReportEvent("93", "MAIN_PAGE", "MallEntrance", "click", {act_id = actId})
end

function CommonCompetitionCtrl:Btn_JumpToRank(obj, context)
  if not self:hitPvpLocalConfigs() then
    return
  end
  local rankOwnInfoData = GetInst("CommonCompetitionManager"):getRankOwnInfoData()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_newNoviceTask",
    "miniui/miniworld/activity_commonCompetition_main"
  })
  GetInst("MiniUIManager"):OpenUI("cup_pvp", "miniui/miniworld/activity_commonCompetition_main", "CommonCompetitionRankAutoGen", {param = rankOwnInfoData})
  local cfg = CanViewActivity:GetCfgById(1082)
  local actId = CanViewActivity:GetCfgJumpUrl(cfg)
  standReportEvent("93", "MAIN_PAGE", "RankingEntrance", "click", {act_id = actId})
end

function CommonCompetitionCtrl:refreshLabelByTime(label, ctrl, configData, titleStr)
end

function CommonCompetitionCtrl:Btn_JumpToDailyLogin()
  GetInst("CommonCompetitionManager"):reqObtainTaskRewardByType(UserTaskReportType.UserTaskReportType_LoginEveryDay)
  local cfg = CanViewActivity:GetCfgById(1082)
  local actId = CanViewActivity:GetCfgJumpUrl(cfg)
  standReportEvent("93", "MAIN_PAGE", "DailyloginReward", "click", {act_id = actId})
end

function CommonCompetitionCtrl:Btn_JumpToShareReward()
  local miniUIManager = GetInst("MiniUIManager")
  local shareData = ns_version and ns_version.shareinfo_config
  local cfg = CanViewActivity:GetCfgById(1082)
  local act_id = CanViewActivity:GetCfgJumpUrl(cfg)
  local sceneID = "93"
  miniUIManager:OpenUI("commonShare", "miniui/miniworld/commonShare", "MiniUICommonShareAutoGen", {
    shareScene = "WorldCup",
    shareData = shareData,
    reportSceneId = sceneID,
    act_id = act_id
  })
  standReportEvent("93", "MAIN_PAGE", "ActivityShare", "click", {act_id = act_id})
end

function CommonCompetitionCtrl:hitPvpLocalConfigs()
  local hitResult = false
  local countryId = gFunc_getCountry()
  local zoneInfo = GameZoneCsv:countryGameZone(get_game_country())
  local zoneId = zoneInfo and zoneInfo.Zone or ""
  local langId = get_game_lang() or "nil"
  local localConfigData = GetInst("CommonCompetitionManager"):getCachePvpRankConfigData()
  if localConfigData and next(localConfigData) then
    if localConfigData.countryIds and localConfigData.countryIds ~= "" and localConfigData.countryIds and localConfigData.countryIds ~= "" then
      print("CommonCompetitionCtrl:hitPvpLocalConfigs: country zone ", localConfigData.countryIds, localConfigData.zones, countryId, zoneId)
      local splitZone = string.split(localConfigData.zones, ",")
      for k, v in pairs(splitZone) do
        if v == zoneId then
          hitResult = true
          return hitResult
        end
      end
      print("CommonCompetitionCtrl:hitPvpLocalConfigs: not hit zone ", localConfigData.zones, zoneId)
      local splitCountry = string.split(localConfigData.countryIds, ",")
      for k, v in pairs(splitCountry) do
        if v == countryId then
          hitResult = true
          return hitResult
        end
      end
      print("CommonCompetitionCtrl:hitPvpLocalConfigs: not hit country ", localConfigData.countryIds, countryId)
    else
      print("CommonCompetitionCtrl:hitPvpLocalConfigs: country and zone not config")
      hitResult = true
    end
  end
  return hitResult
end
