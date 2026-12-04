local PvpCompetitionCtrl = Class("PvpCompetitionCtrl", ClassList.UIBaseCtrl)

function PvpCompetitionCtrl:Create(param)
  return ClassList.PvpCompetitionCtrl.new(param)
end

function PvpCompetitionCtrl:Init(param)
  self.super:Init()
end

function PvpCompetitionCtrl:Start()
  self.super:Start()
  self.view:Start()
end

function PvpCompetitionCtrl:Refresh()
  if GetInst("PvpCompetitionManager"):hitPvpLocalConfigs() then
    GetInst("PvpCompetitionManager"):getPvpOwnInfo(true)
  end
end

function PvpCompetitionCtrl:Reset()
end

function PvpCompetitionCtrl:FGUIHandleEvent(eventName)
end

function PvpCompetitionCtrl:Btn_ClosePvpUI(obj, context)
  GetInst("MiniUIManager"):CloseUI("PvpCompetitionAutoGen", true)
  GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "Close", "click")
  GetInst("PvpCompetitionManager"):resetRequestDataFlag()
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "PvpCompetitionCtrl"
  })
end

function PvpCompetitionCtrl:Btn_ReportMsg(obj, context)
  GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "Report_Button", "click")
  self.view.widgets.ctrl_mainUI:setSelectedIndex(4)
  GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "Report_Popup", "view")
end

function PvpCompetitionCtrl:Btn_JumpToRank(obj, context)
  local rankOwnInfoData = GetInst("PvpCompetitionManager"):getRankOwnInfoData()
  GetInst("MiniUIManager"):OpenUI("PVP_RankingList", "miniui/miniworld/activity_PVP_Eventupgrade", "CompetitionRankAutoGen", {param = rankOwnInfoData})
  GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "Rank_Button", "click")
end

function PvpCompetitionCtrl:Btn_JumpToReward(obj, context)
  GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "Reward_Button", "click")
  self.view.widgets.ctrl_mainUI:setSelectedIndex(2)
  GetInst("PvpCompetitionManager"):pvpEventReport("9813", "REWARD_POPUP", "-", "view")
end

function PvpCompetitionCtrl:BtnConfirmGetReward(obj, context)
  local ownInfoData = GetInst("PvpCompetitionManager"):getRankOwnInfoData()
  if ownInfoData and ownInfoData.hasreward and not ownInfoData.hasreward.reward then
    self:getPvpRewardProp(function(ret)
      if ret.code == ErrorCode.OK and ret.data and type(ret.data.reward_do) == "table" then
        if ret.data.reward_do.code == 0 then
          ownInfoData.hasreward.reward = true
          self.view.widgets.Img_gift_red:setVisible(false)
          ShowGameTips(GetS(50654))
        else
          ShowGameTips(GetS(50655))
        end
        self.view.widgets.ctrl_mainUI:setSelectedIndex(0)
      end
    end)
  elseif ownInfoData and ownInfoData.hasreward and ownInfoData.hasreward.reward then
    ShowGameTips(GetS(102063))
  end
  GetInst("PvpCompetitionManager"):pvpEventReport("9813", "REWARD_CLAIM_POPUP", "Confirm_Button", "click")
end

function PvpCompetitionCtrl:Btn_startGame(obj, context, flag)
  local state = GetInst("PvpCompetitionManager"):getPvPActivityState()
  if state == 1 then
    SetEnterMainMenuBy("multiplayer")
    GetInst("PvpCompetitionManager"):enterPvpCloudRoom(flag)
  end
end

function PvpCompetitionCtrl:Img_DialogMaskClick()
  local ctrlId = self.view.widgets.ctrl_mainUI:getSelectedIndex()
  if ctrlId == 3 then
    self.view.widgets.ctrl_mainUI:setSelectedIndex(2)
  elseif ctrlId == 2 or ctrlId == 4 or ctrlId == 5 or ctrlId == 6 then
    self.view.widgets.ctrl_mainUI:setSelectedIndex(0)
  end
end

function PvpCompetitionCtrl:Btn_ShowScore(obj, context, show)
  local index = self.view.widgets.ctrl_mainUI:getSelectedIndex()
  if index == 1 then
    self.view.widgets.ctrl_mainUI:setSelectedIndex(0)
    GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "More_Button", "click", {
      standby1 = "\230\148\182\232\181\183\230\140\137\233\146\174"
    })
  else
    if not show then
      return
    end
    self.view.widgets.ctrl_mainUI:setSelectedIndex(1)
    local rankOwnInfo = GetInst("PvpCompetitionManager"):getRankOwnInfoData()
    self.view:refreshDetailOwnInfo(rankOwnInfo)
    GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "More_Button", "click", {
      standby1 = "\229\177\149\229\188\128\230\140\137\233\146\174"
    })
    GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "Detail_Pts", "view")
  end
end

function PvpCompetitionCtrl:ReportGroup_BtnClose(obj, context)
  self.view.widgets.ctrl_mainUI:setSelectedIndex(0)
  GetInst("PvpCompetitionManager"):resetReportUploadConfig()
end

function PvpCompetitionCtrl:ReportGroup_BtnCancel(obj, context)
  self.view.widgets.ctrl_mainUI:setSelectedIndex(0)
  GetInst("PvpCompetitionManager"):resetReportUploadConfig()
  GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "Report_Cancel", "click")
end

function PvpCompetitionCtrl:ReportGroup_BtnConfirm(obj, context)
  self:reportCheatAction(function()
    self.view.widgets.ctrl_mainUI:setSelectedIndex(0)
  end)
  GetInst("PvpCompetitionManager"):resetReportUploadConfig()
end

function PvpCompetitionCtrl:RewardGroup_BtnConfirm(obj, context)
  self.view.widgets.ctrl_mainUI:setSelectedIndex(0)
  GetInst("PvpCompetitionManager"):pvpEventReport("9813", "REWARD_POPUP", "Reward_Confirm", "click")
end

function PvpCompetitionCtrl:ReportGroup_ImageAdd(obj, context, index)
  local item = self.view.widgets.reportGroup_uploadItem1
  if index == 2 then
    item = self.view.widgets.reportGroup_uploadItem2
  end
  if index == 3 then
    item = self.view.widgets.reportGroup_uploadItem3
  end
end

function PvpCompetitionCtrl:ReportGroup_ImageDelete(obj, context, index)
  local item = self.view.widgets.reportGroup_uploadItem1
  if index == 2 then
    item = self.view.widgets.reportGroup_uploadItem2
  end
  if index == 3 then
    item = self.view.widgets.reportGroup_uploadItem3
  end
end

function PvpCompetitionCtrl:RewardGroup_ListRewardItemRenderer(comp, idx, cell)
  idx = idx + 1
  local info = GetInst("PvpCompetitionManager"):getRewardDescList(idx) or {}
  self.view:UpdateRewardListCellAtIndex(cell, idx, info)
end

function PvpCompetitionCtrl:RewardGroup_ListRewardItemClick(obj, context)
end

function PvpCompetitionCtrl:Pvp_Control_Jump(obj, context, index)
  self.view.widgets.ctrl_mainUI:setSelectedIndex(index)
  if index == 5 then
    GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "Activity_Rule", "click")
  end
end

function PvpCompetitionCtrl:setConfigView()
  local configData
end

function PvpCompetitionCtrl:refreshLabelByTime(label, ctrl, configData, titleStr)
end

function PvpCompetitionCtrl:getPvpConfigData()
end

function PvpCompetitionCtrl:getPvpRewardProp(callback_)
  threadpool:work(function()
    local configUrls = GetInst("PvpCompetitionManager"):getPvpConfigUrl()
    local postStr = GetInst("PvpCompetitionManager"):generateActServerParam(3)
    if postStr == "" then
      return
    end
    
    local function callback(retStr)
      if retStr then
        print("resp: ", retStr)
        local ok, ret = pcall(JSON.decode, JSON, retStr)
        if ok and type(ret) == "table" and ret.code == ErrorCode.OK then
          if callback_ then
            callback_(ret)
          end
        else
          ShowGameTips(GetS(50655))
        end
      else
        ShowGameTips(GetS(50655))
      end
    end
    
    GetInst("PvpCompetitionManager"):pullDataByPost(configUrls, postStr, callback, true)
  end)
end

function PvpCompetitionCtrl:reportCheatAction(callback)
  local reportUrl = UrlPath:GetAddress(UrlPathConf.PvpCompetitionEventReport)
  local editUin = self.view.widgets.reportGroup_uinEdit:getText()
  local editReason = self.view.widgets.reportGroup_reasonEdit:getText()
  if editUin == "" then
    ShowGameTips(GetS(50589))
    return
  end
  if editReason == "" then
    ShowGameTips(GetS(50590))
    return
  end
  if editReason == "" or editReason == GetS(50590) then
    ShowGameTips(GetS(50590))
    return
  end
  local numberUin = tonumber(editUin) or 0
  if numberUin < 1 then
    ShowGameTips(GetS(50589))
    return
  end
  local currentConfigs = GetInst("PvpCompetitionManager"):getCachePvpConfigData()
  local postBody = {
    eventId = currentConfigs.id,
    defendantUin = tonumber(editUin),
    languageId = get_game_lang(),
    reportReason = gFunc_urlEscape(editReason),
    images = "",
    uin = tostring(AccountManager:getUin())
  }
  local ok, data = pcall(JSON.encode, JSON, postBody)
  if not ok and not data then
    print("PvpCompetitionCtrl:reportCheatAction: json param error")
    return
  else
    print("reportCheatAction json: ", data)
    
    local function callback_(retStr)
      print("PvpCompetitionCtrl:reportCheatAction: ", retStr)
      if retStr then
        local ok, ret = pcall(JSON.decode, JSON, retStr)
        if ok and ret.code == ErrorCode.OK then
          if callback then
            callback()
          end
          ShowGameTips(GetS(50657))
          self.view.widgets.reportGroup_uinEdit:setText(GetS(50589))
          self.view.widgets.reportGroup_reasonEdit:setText(GetS(50590))
          GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "Report_Confirm", "click", {
            standby1 = "\228\184\190\230\138\165\230\136\144\229\138\159"
          })
        else
          ShowGameTips(GetS(50658))
          GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "Report_Confirm", "click", {
            standby2 = "\228\184\190\230\138\165\229\164\177\232\180\165"
          })
        end
      else
        ShowGameTips(GetS(50658))
        GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "Report_Confirm", "click", {
          standby2 = "\228\184\190\230\138\165\229\164\177\232\180\165"
        })
      end
    end
    
    ShowLoadLoopFrame(true, "pvp -- report cheat action")
    local https_header = "Content-Type: application/json;charset:utf-8"
    ns_http.func.rpc_do_http_post(reportUrl, callback_, nil, data, https_header, true)
  end
end
