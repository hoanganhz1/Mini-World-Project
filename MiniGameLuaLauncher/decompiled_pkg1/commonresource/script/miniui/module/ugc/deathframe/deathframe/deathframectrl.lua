local DeathFrameCtrl = Class("DeathFrameCtrl", ClassList.UIBaseCtrl)

function DeathFrameCtrl:Create(param)
  return ClassList.DeathFrameCtrl.new(param)
end

function DeathFrameCtrl:Init(param)
  self.rewardItemId = 0
end

function DeathFrameCtrl:Start()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deathFrameADFrameReward, UIEventType_RollOver, function(obj, context)
    if self.DeathFrameADFrameRewardRollOver then
      self:DeathFrameADFrameRewardRollOver(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deathFrameADFrameReward, UIEventType_RollOut, function(obj, context)
    if self.DeathFrameADFrameRewardRollOut then
      self:DeathFrameADFrameRewardRollOut(obj, context)
    end
  end)
  local param = {
    parent = self,
    model = self.model
  }
  self.view:OnStart(param)
end

function DeathFrameCtrl:HandleShowADBtnView(visible)
  local adConfig = ns_version.revive
  local reviveAdPositionId, authorUin, mapId = GetInst("DeathFrameManager"):GetReviveAdPositionId()
  print("HandleShowADBtnView:", reviveAdPositionId, adConfig)
  if not adConfig and reviveAdPositionId ~= 105 then
    return
  end
  
  local function hideNewADFrameFunc()
    self.view:setChildVisible("deathFrameNewADFrame", false)
  end
  
  if visible and (check_apiid_ver_conditions(adConfig) or reviveAdPositionId == 105) then
    self.view:setChildVisible("deathFrameADFrame", true)
    local num = math.random()
    local liveDay = CurMainPlayer:getSurviveDay(CurWorld:getCurMapID())
    local index = 1
    local idx = 1
    while adConfig["reward" .. index] do
      local min = adConfig["reward" .. index].day_min or 0
      local max = adConfig["reward" .. index].day_max or math.huge
      if liveDay >= min and liveDay <= max then
        while adConfig["reward" .. index]["item" .. idx] do
          idx = idx + 1
        end
        break
      end
      index = index + 1
    end
    GetInst("DeathFrameManager"):DeathFrame_StandReportEvent("RESURRECTION_POPUP", "AdPlayResurrectionButton", "view")
    if AD_StandReportEventShow then
      AD_StandReportEventShow(mapId, reviveAdPositionId, false)
    end
    if adConfig["reward" .. index] or reviveAdPositionId == 105 then
      if IsAdUseNewLogic(reviveAdPositionId) then
        if reviveAdPositionId == 105 then
          StatisticsADNew("show", reviveAdPositionId, nil, nil, authorUin, mapId)
        else
          StatisticsADNew("show", reviveAdPositionId)
        end
        if IsAdReportUseNewLogic(reviveAdPositionId) then
          GetInst("AdService"):Ad_Show(reviveAdPositionId)
        elseif AccountManager.ad_show then
          AccountManager:ad_show(reviveAdPositionId)
        end
      else
        if reviveAdPositionId == 105 then
          StatisticsAD("show", reviveAdPositionId, nil, authorUin, mapId)
        else
          StatisticsAD("show", reviveAdPositionId)
        end
        if AccountManager.ad_show then
          AccountManager:ad_show(reviveAdPositionId)
        end
      end
      local isShowItem = math.random()
      isShowItem = isShowItem < (adConfig.revive_probability or 0)
      if isShowItem and reviveAdPositionId ~= 105 then
        self.view:switchDeathFrameADFrameRewardStatus(0, GetS(71033))
        local totalNum = 0
        local itemID = -1
        local itemNum = 0
        for i = 1, idx - 1 do
          if num > totalNum and num <= totalNum + (adConfig["reward" .. index]["item" .. i][3] or 0) then
            itemID = adConfig["reward" .. index]["item" .. i][1] or -1
            itemNum = adConfig["reward" .. index]["item" .. i][2] or 0
            break
          end
          totalNum = totalNum + (adConfig["reward" .. index]["item" .. i][3] or 0)
        end
        if 0 < itemID then
          local itemDef = ItemDefCsv:get(itemID)
          if itemDef then
            self.view:setDetailsNameText(itemDef.Name)
            self.view:setDetailsTypeText(itemDef.TypeDesc)
            self.view:setDetailsDescText(itemDef.Desc)
          end
          self.view:setDetailsIconItemId(itemID)
          self.view:setADFrameRewardItemIcon(itemID)
          self.rewardItemId = itemID
          self.model:SetByKey("adFrame0", itemID)
          self.model:SetByKey("adFrame1", itemNum)
          self.model:SetByKey("adFrame2", reviveAdPositionId or 2)
        else
          self.view:setADFrameRewardItemIcon(0)
          self.rewardItemId = 0
          self.model:SetByKey("adFrame0", -1)
          self.model:SetByKey("adFrame1", 0)
          self.model:SetByKey("adFrame2", reviveAdPositionId or 2)
        end
      else
        self.view:switchDeathFrameADFrameRewardStatus(1, GetS(71034))
        self.model:SetByKey("adFrame0", -1)
        self.model:SetByKey("adFrame1", 0)
        self.model:SetByKey("adFrame2", reviveAdPositionId)
        if reviveAdPositionId == 105 then
          self.view:switchDeathFrameADFrameRewardStatus(2, GetS(71034))
          hideNewADFrameFunc()
        end
      end
      if AccountManager.ad_show then
        AccountManager:ad_show(reviveAdPositionId)
      end
      if adConfig and adConfig.ad_reward_switch and adConfig.ad_reward_switch == 1 and reviveAdPositionId ~= 105 then
        self.view:setChildVisible("deathFrameADFrame", false)
        self.view:setChildVisible("deathFrameNewADFrame", true)
      else
        hideNewADFrameFunc()
      end
    else
      self.view:setChildVisible("deathFrameADFrame", false)
      hideNewADFrameFunc()
    end
    self:DeathFrame_2023ReviveADHide()
  else
    self.view:setChildVisible("deathFrameADFrame", false)
    hideNewADFrameFunc()
    self:DeathFrame_2023ReviveADHide()
  end
end

function DeathFrameCtrl:Refresh()
  if self:isInValid() then
    return
  end
  if self.schId then
    GetInst("MiniUIScheduler"):unreg(self.schId)
    self.schId = nil
  end
  self:checkShowStarPunishClock()
  self.schId = GetInst("MiniUIScheduler"):regPrivate(self.view.root:getChildByPath("DeathFrameBkg"), function()
    self:checkShowStarPunishClock()
  end, 0.25, -1)
  local param = self.model:Get().incomingParam
  if param.textCause then
    self.view:setCause(param.textCause)
  end
end

function DeathFrameCtrl:BeforeRefresh()
  if self:isInValid() then
    return
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    self:DeathFrameConfirmRevive0()
    return
  end
  local reviveAdPositionId, authorUin, mapId = GetInst("DeathFrameManager"):GetReviveAdPositionId()
  GetInst("DeathFrameManager"):DeathFrame_StandReportEvent("RESURRECTION_POPUP", "-", "view", {
    cid = tostring(mapId),
    standby3 = reviveAdPositionId
  })
  GetInst("DeathFrameManager"):DeathFrame_StandReportEvent("RESURRECTION_POPUP", "RestartButton", "view", {
    cid = tostring(mapId),
    standby3 = reviveAdPositionId
  })
  GetInst("DeathFrameManager"):DeathFrame_StandReportEvent("RESURRECTION_POPUP", "StarResurrectionButton", "view", {
    cid = tostring(mapId),
    standby3 = reviveAdPositionId
  })
  if reviveAdPositionId ~= 105 then
    threadpool:delay(1, function()
      if GetInst("MiniUIManager"):IsShown("DeathFrameAutoGen") then
        local w, h, rootW, rootH = self.view:getNativeAdWH()
        ShowNativeAd(17, GetScreenWidth() * w / rootW, GetScreenHeight() * h / rootH, GetScreenWidth() * 22 / 1560, 0)
        if getReportGameCid and AD_StandReportEventShow then
          local cid = getReportGameCid()
          AD_StandReportEventShow(cid, 17)
        end
      end
    end)
  end
  HideAllFrame("DeathFrameAutoGen", false)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("playerCenter")
  if ctrl then
    ctrl:CloseAllView()
  end
  getglobal("GongNengFrame"):Hide()
  if GetInst("QQMusicPlayerManager") then
    GetInst("QQMusicPlayerManager"):OpenUI()
  end
  for i = 1, #GetInst("DeathFrameManager").t_DeathNeedHideFrame do
    local frame = getglobal(GetInst("DeathFrameManager").t_DeathNeedHideFrame[i])
    if frame and frame:IsShown() then
      frame:Hide()
    end
  end
  if MainPlayerAttrib then
    local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
    local Revive_Need_Star_New = self:checkReviveStar()
    if starNum < Revive_Need_Star_New then
      self.view:setContinueBtnStarNumColor(255, 0, 0)
    else
      self.view:setContinueBtnStarNumColor(51, 55, 55)
    end
  end
  if ClientCurGame and ClientCurGame.setOperateUI ~= nil then
    ClientCurGame:setOperateUI(true)
  end
  standReportEvent("412", "GAME_DIE_CHOICE", "-", "view", G_GetGameStandReportDataA())
  standReportEvent("412", "GAME_DIE_CHOICE", "TryAgain", "view", G_GetGameStandReportDataA())
  standReportEvent("412", "GAME_DIE_CHOICE", "Continue", "view", G_GetGameStandReportDataA())
  GetMusicManager():PlaySound2D("sounds/ui/info/death.ogg", 1)
  if IsAdUseNewLogic(reviveAdPositionId) then
    self:HandleShowADBtnView(false)
    if not GetClientInfo():isPC() then
      GetInst("AdService"):IsAdCanShow(reviveAdPositionId, function(result, ad_info)
        if result then
          self:HandleShowADBtnView(result)
        else
          local ad_info = ad_info
          threadpool:work(function()
            for i = 1, 3 do
              if ad_data_new.canShow(reviveAdPositionId, ad_info) then
                self:HandleShowADBtnView(true)
                break
              end
              threadpool:wait(1)
            end
          end)
        end
      end)
    end
  else
    threadpool:work(function()
      for i = 1, 3 do
        if GetClientInfo():isPC() then
          self:HandleShowADBtnView(false)
          break
        elseif t_ad_data.canShow(reviveAdPositionId) then
          self:HandleShowADBtnView(true)
          break
        else
          self:HandleShowADBtnView(false)
        end
        threadpool:wait(1)
      end
    end)
  end
  GetInst("DeathFrameManager"):onFirstDayDie()
end

function DeathFrameCtrl:ViewHideReset()
  local text = ""
  text = ReplaceFilterString(GetS(464))
  self.view:setCause(text)
end

function DeathFrameCtrl:Reset()
  self.view.widgets.frame_StarPunishClock:setVisible(false)
  if self.schId then
    GetInst("MiniUIScheduler"):unreg(self.schId)
    self.schId = nil
  end
  UnsubscribeGameEvent(nil, GameEventType.LostFocus, self.LostFocus)
  if not self.realShow then
    return
  end
  self.realShow = false
  if self:isInValid() then
    return
  end
  RemoveNativeAd(17)
  threadpool:delay(1, function()
    RemoveNativeAd(17)
  end)
  self:ViewHideReset()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
  local worldDesc = AccountManager:getCurWorldDesc()
  if worldDesc and worldDesc.worldtype == 9 then
  else
    if IsInHomeLandMap and IsInHomeLandMap() then
      getglobal("GongNengFrame"):Hide()
    else
      getglobal("GongNengFrame"):Show()
    end
    GetInst("UGCCommon"):AfterHideAllUI()
  end
  RoleSkin_Helper:SetRoleSkinGeniusBuff()
end

function DeathFrameCtrl:Hide()
  self.view:Hide()
end

function DeathFrameCtrl:isInValid()
  return CurWorld == nil or ClientCurGame == nil or not ClientCurGame:isInGame()
end

function DeathFrameCtrl:DeathFrame_CanClick()
  if self:isInValid() then
    return
  end
  self.view:CanClick()
end

function DeathFrameCtrl:DeathFrame_StartTime()
  if self:isInValid() then
    return
  end
  self.view:StartTime()
end

function DeathFrameCtrl:FGUIHandleEvent(eventName)
  if not GetInst("DeathFrameManager") then
    return
  end
  local theCtrl = GetInst("DeathFrameManager"):GetCtrl()
  if not theCtrl then
    return
  end
  if theCtrl:isInValid() then
    return
  end
  if eventName == "GE_MAINPLAYER_DIE" then
    if ClientCurGame:isInGame() and (ClientCurGame:getGameStage() == 4 or CurMainPlayer ~= nil and CurMainPlayer:getGameResults() > 0) then
      return
    end
    local s = 0
    local reviveMode = 0
    reviveMode, s = CurWorld:getReviveMode(s)
    if not CurWorld:isExtremityMode() and reviveMode == 0 then
      local param = theCtrl.model:Get().incomingParam or {}
      theCtrl.model:SetByKey("DeathTime", s)
      if not GetInst("MiniUIManager"):IsShown("DeathFrameAutoGen") then
        theCtrl:BeforeRefresh()
        GetInst("MiniUIManager"):OpenUI("DeathFrame", "miniui/miniworld/ugc_DeathFrame", "DeathFrameAutoGen", param)
        theCtrl.realShow = true
      end
      if s <= 0 then
        theCtrl:DeathFrame_CanClick()
      else
        theCtrl:DeathFrame_StartTime()
      end
    end
  elseif eventName == "GE_PLAYERATTR_CHANGE" then
    local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
    local Revive_Need_Star_New = GetInst("DeathFrameManager").Revive_Need_Star
    if 0 < MainPlayerAttrib:getHP() then
      Revive_Need_Star_New = self:checkReviveStar()
    end
    if starNum < Revive_Need_Star_New then
      theCtrl.view:setContinueBtnStarNumColor(255, 0, 0)
    else
      theCtrl.view:setContinueBtnStarNumColor(51, 55, 55)
    end
    if 0 < MainPlayerAttrib:getHP() and GetInst("MiniUIManager"):IsShown("DeathFrameAutoGen") then
      GetInst("MiniUIManager"):CloseUI("DeathFrameAutoGen")
    end
  elseif eventName == "GE_CUSTOMGAME_STAGE" and GetInst("MiniUIManager"):IsShown("DeathFrameAutoGen") then
    local s = theCtrl.model:GetByKey("DeathTime")
    theCtrl.view:setRBtnMessageTime(s .. "s")
    if s <= 0 then
      theCtrl:DeathFrame_CanClick()
    end
    s = s - 1
    theCtrl.model:SetByKey("DeathTime", s)
  end
end

function DeathFrameCtrl:DeathFrameConfirmRevive0()
  if not ClientCurGame.getMainPlayer or ClientCurGame:getMainPlayer():revive(0) then
    GetInst("MiniUIManager"):CloseUI("DeathFrameAutoGen")
    ClientCurGame:setOperateUI(false)
    ShowHomeMainUI()
    if not CurMainPlayer:isSightMode() then
      CurMainPlayer:setSightMode(true)
    end
  end
end

function DeathFrameCtrl:DeathFrameReviveBtnClick()
  if self:isInValid() then
    return
  end
  if hideOtherUI() then
    showOtherUI()
  end
  local reviveAdPositionId, authorUin, mapId = GetInst("DeathFrameManager"):GetReviveAdPositionId()
  GetInst("DeathFrameManager"):DeathFrame_StandReportEvent("RESURRECTION_POPUP", "RestartButton", "click", {
    cid = tostring(mapId),
    standby3 = reviveAdPositionId
  })
  standReportEvent("412", "GAME_DIE_CHOICE", "TryAgain", "click", G_GetGameStandReportDataA())
  GetInst("DeathFrameManager").deathClick = 1
  if not CurWorld:isGameMakerRunMode() then
    MessageBox(5, GetS(968), function(btn)
      if btn == "left" then
        self:DeathFrameConfirmRevive0()
      end
    end)
  else
    self:DeathFrameConfirmRevive0()
  end
end

function DeathFrameCtrl:showStarNoteFrame(obj, context)
  local Revive_Need_Star_New = self:checkReviveStar()
  if self:IsGameNewStarConsumMode() then
    self.view.widgets.richtext_note:setText(GenerateUBBStr(GetS(86049, Revive_Need_Star_New)))
    self.view.widgets.text_remove:setText(GetS(86050))
  end
end

function DeathFrameCtrl:RemoveStarPunish(obj, context)
  local Remove_Need_Star_New = 1
  if self:IsGameNewStarConsumMode() then
    local StarDebuffTime = MainPlayerAttrib:getStarDebuffTime()
    local tick2sec = 20
    local unitSec = LuaConstants:get().revive_in_place_consume_buff_clear_unit * tick2sec
    local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
    Remove_Need_Star_New = math.ceil(LuaConstants:get().revive_in_place_consume_buff_clear_consume * math.ceil(StarDebuffTime) / unitSec)
    if starNum < Remove_Need_Star_New then
      if IsStandAloneMode() then
        ShowGameTips(GetS(25832), 3)
        return
      end
      local needNum = Remove_Need_Star_New - starNum
      local lackNum = math.ceil(needNum / MiniCoin_Star_Ratio)
      local text = GetS(466, needNum, lackNum)
      
      local function callback(success)
        if success ~= "right" or MainPlayerAttrib == nil then
          return
        end
        self:checkReviveStar()
      end
      
      StoreMsgBox(5, text, GetS(469), -2, lackNum, Remove_Need_Star_New, nil, callback)
      GetInst("UGCCommon"):DispatchStoreMsgBoxUI("\230\182\136\233\153\164\230\152\159\230\152\159\230\131\169\231\189\154\231\154\132\230\152\159\230\152\159\228\184\141\232\182\179")
    else
      local function callback(success)
        if success ~= "right" or MainPlayerAttrib == nil or MainPlayerAttrib:getStarDebuffStage() == 0 then
          return
        end
        if CurWorld and CurWorld:isRemoteMode() then
          local params = {
            type = 0,
            uin = CurMainPlayer:getObjId()
          }
          SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.GLOBAL.SET_STAR_PINISH, params)
        else
          MainPlayerAttrib:addExp(-Remove_Need_Star_New * EXP_STAR_RATIO)
          MainPlayerAttrib:setStarDebuffTime(0)
          MainPlayerAttrib:setStarDebuffStage(0)
          self:checkReviveStar()
        end
      end
      
      StoreMsgBox(21, GetS(86051, Remove_Need_Star_New), GetS(34617), -8, Remove_Need_Star_New, Remove_Need_Star_New, nil, callback)
    end
  end
end

function DeathFrameCtrl:checkShowStarPunishClock()
  if MainPlayerAttrib == nil then
    if self.schId then
      GetInst("MiniUIScheduler"):unreg(self.schId)
      self.schId = nil
    end
    return
  end
  local StarDebuffTime = MainPlayerAttrib:getStarDebuffTime()
  if self.view ~= nil and self.view.widgets ~= nil and self.view.widgets.frame_StarPunishClock ~= nil and GetInst("MiniUIManager"):IsShown("DeathFrameAutoGen") then
    if 0 < StarDebuffTime then
      self.view.widgets.frame_StarPunishClock:setVisible(true)
      local seconds = math.floor(StarDebuffTime / 20)
      local hours = math.floor(seconds / 3600)
      local minutes = math.floor(seconds % 3600 / 60)
      local remainingSeconds = seconds % 60
      local h = ""
      local m = ""
      local s = ""
      if remainingSeconds < 10 then
        s = "0"
      end
      if minutes < 10 then
        m = "0"
      end
      if hours < 10 then
        h = "0"
      end
      self.view.widgets.text_starTime:setText(h .. hours .. ":" .. m .. minutes .. ":" .. s .. remainingSeconds .. "")
      self:checkReviveStar()
    else
      self.view.widgets.frame_StarPunishClock:setVisible(false)
      self:checkReviveStar()
    end
  elseif self.schId then
    GetInst("MiniUIScheduler"):unreg(self.schId)
    self.schId = nil
  end
end

function DeathFrameCtrl:checkReviveStar()
  local Revive_Need_Star_New = GetInst("DeathFrameManager").Revive_Need_Star
  if MainPlayerAttrib == nil then
    return Revive_Need_Star_New
  end
  if self:IsGameNewStarConsumMode() then
    local StarDebuffStage = MainPlayerAttrib:getStarDebuffStage()
    local tick2sec = 20
    if StarDebuffStage < LuaConstants:get().revive_in_place_consume_buff_num_stage1 then
      Revive_Need_Star_New = Revive_Need_Star_New + StarDebuffStage * LuaConstants:get().revive_in_place_consume_buff_star_extra1
    elseif StarDebuffStage <= LuaConstants:get().revive_in_place_consume_buff_num_stage2 then
      Revive_Need_Star_New = (StarDebuffStage - LuaConstants:get().revive_in_place_consume_buff_num_stage1 + 2) * LuaConstants:get().revive_in_place_consume_buff_star_extra2
    else
      Revive_Need_Star_New = (LuaConstants:get().revive_in_place_consume_buff_num_stage2 - LuaConstants:get().revive_in_place_consume_buff_num_stage1 + 2) * LuaConstants:get().revive_in_place_consume_buff_star_extra2
    end
  end
  self.view:setContinueBtnStarNum(" x " .. Revive_Need_Star_New)
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  if Revive_Need_Star_New > starNum then
    self.view:setContinueBtnStarNumColor(255, 0, 0)
  else
    self.view:setContinueBtnStarNumColor(51, 55, 55)
  end
  return Revive_Need_Star_New
end

function DeathFrameCtrl:setNewReviveStar()
  if self:IsGameNewStarConsumMode() and MainPlayerAttrib then
    local StarDebuffTime = MainPlayerAttrib:getStarDebuffTime()
    if StarDebuffTime <= 0 then
      MainPlayerAttrib:setStarDebuffStage(0)
      MainPlayerAttrib:setStarDebuffTime(0)
    end
    local StarDebuffStage = MainPlayerAttrib:getStarDebuffStage()
    local tick2sec = 20
    if StarDebuffStage == 0 then
      StarDebuffTime = LuaConstants:get().revive_in_place_consume_buff_duration * tick2sec
      StarDebuffStage = 1
    elseif StarDebuffStage < LuaConstants:get().revive_in_place_consume_buff_num_stage1 then
      StarDebuffTime = StarDebuffTime + LuaConstants:get().revive_in_place_consume_buff_duration_extra1 * tick2sec
      StarDebuffStage = StarDebuffStage + 1
    elseif StarDebuffStage <= LuaConstants:get().revive_in_place_consume_buff_num_stage2 then
      StarDebuffTime = StarDebuffTime + LuaConstants:get().revive_in_place_consume_buff_duration_extra2 * tick2sec
      StarDebuffStage = StarDebuffStage + 1
    else
      StarDebuffTime = StarDebuffTime + LuaConstants:get().revive_in_place_consume_buff_duration_extra2 * tick2sec
    end
    MainPlayerAttrib:setStarDebuffStage(StarDebuffStage)
    MainPlayerAttrib:setStarDebuffTime(StarDebuffTime)
  end
end

function DeathFrameCtrl:DeathFrameContinueBtnClick()
  if self:isInValid() then
    return
  end
  local reviveAdPositionId, authorUin, mapId = GetInst("DeathFrameManager"):GetReviveAdPositionId()
  GetInst("DeathFrameManager"):DeathFrame_StandReportEvent("RESURRECTION_POPUP", "StarResurrectionButton", "click", {
    cid = tostring(mapId),
    standby3 = reviveAdPositionId
  })
  standReportEvent("412", "GAME_DIE_CHOICE", "Continue", "click", G_GetGameStandReportDataA())
  GetInst("DeathFrameManager").deathClick = 2
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  local Revive_Need_Star_New = 1
  Revive_Need_Star_New = self:checkReviveStar()
  if starNum < Revive_Need_Star_New then
    if IsStandAloneMode() then
      ShowGameTips(GetS(25832), 3)
      return
    end
    local needNum = Revive_Need_Star_New - starNum
    local lackNum = math.ceil(needNum / MiniCoin_Star_Ratio)
    local text = GetS(466, needNum, lackNum)
    StoreMsgBox(5, text, GetS(469), -2, lackNum, Revive_Need_Star_New)
    GetInst("UGCCommon"):DispatchStoreMsgBoxUI("\229\164\141\230\180\187\230\152\159\230\152\159\228\184\141\232\182\179")
    SetStatisticRechargeSrc(5003, "\229\164\141\230\180\187")
  else
    ClientCurGame:getMainPlayer():revive(1)
    GetInst("MiniUIManager"):CloseUI("DeathFrameAutoGen")
  end
  if hideOtherUI() then
    showOtherUI()
  end
end

function DeathFrameCtrl:DeathFrameADFrameADContinueBoxClick()
  if self:isInValid() then
    return
  end
  GetInst("DeathFrameManager").deathClick = 3
  local reviveAdPositionId, authorUin, mapId = GetInst("DeathFrameManager"):GetReviveAdPositionId()
  reviveAdPositionId = self.model:GetByKey("adFrame2") or 2
  if IsAdUseNewLogic(reviveAdPositionId) then
    if reviveAdPositionId == 105 then
      StatisticsADNew("onclick", reviveAdPositionId, nil, nil, authorUin, mapId)
    else
      StatisticsADNew("onclick", reviveAdPositionId)
    end
  elseif reviveAdPositionId == 105 then
    StatisticsAD("onclick", reviveAdPositionId, nil, authorUin, mapId)
  else
    StatisticsAD("onclick", reviveAdPositionId)
  end
  GetInst("DeathFrameManager"):DeathFrame_StandReportEvent("RESURRECTION_POPUP", "AdPlayResurrectionButton", "click", {
    cid = tostring(mapId),
    standby3 = reviveAdPositionId
  })
  if AD_StandReportEventShow then
    AD_StandReportEventShow(tostring(mapId), reviveAdPositionId, true)
  end
  local resid = self.model:GetByKey("adFrame0") or -1
  local resnum = self.model:GetByKey("adFrame1") or 0
  local reviveAdPositionData = {
    position = reviveAdPositionId,
    authorUin = authorUin,
    mapId = mapId,
    resid = resid,
    resnum = resnum
  }
  OnReqWatchADRevive(reviveAdPositionData)
  if hideOtherUI() then
    showOtherUI()
  end
end

function DeathFrameCtrl:deathFrameNewADFrameADContinueBox()
  self:DeathFrameADFrameADContinueBoxClick()
end

function DeathFrameCtrl:DeathFrameNewADFrameADContinueBoxClick()
  self:DeathFrameADFrameADContinueBoxClick()
end

function DeathFrameCtrl:DeathFrameNewADFrameBoxBtnClick()
  self:DeathFrameADFrameADContinueBoxClick()
end

function DeathFrameCtrl:DeathFrameNewADFrameGetRewardBtnClick()
  self:DeathFrameADFrameADContinueBoxClick()
end

function DeathFrameCtrl:DeathFrameADFrameADContinueBtnClick()
  self:DeathFrameADFrameADContinueBoxClick()
end

function DeathFrameCtrl:DeathFrameADFrameRewardClick()
  self:DeathFrameADFrameADContinueBoxClick()
end

function DeathFrameCtrl:DeathFrameADFrameRewardRollOver()
  if self.rewardItemId and self.rewardItemId > 0 then
    local param = {
      id = self.rewardItemId,
      index = 0,
      isOutSideCall = false,
      mousePx = 0,
      mousePy = 0
    }
    if not GetClientInfo():isPC() then
      param.isOutSideCall = true
    end
    SetNewTips(param)
  end
end

function DeathFrameCtrl:DeathFrameADFrameRewardRollOut()
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
    GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
  end
end

function DeathFrameCtrl:DeathFrame_2023ReviveADShow(mode, adTipsStr)
  if self.view.widgets.deathFrameOverSea2023ReviveAdBtn then
    self.view.widgets.deathFrameOverSea2023ReviveAdBtn:setVisible(true)
    local DeathFrame2023AdBtnText = self.view.widgets.deathFrameOverSea2023ReviveAdBtn:getChild("Text")
    local DeathFrame2023Crystalbox = self.view.widgets.deathFrameOverSea2023ReviveAdBtn:getChild("Crystalbox")
    local DeathFrame2023Revive_tmm = self.view.widgets.deathFrameOverSea2023ReviveAdBtn:getChild("Revive_tmm")
    local DeathFrame2023Effect_star = self.view.widgets.deathFrameOverSea2023ReviveAdBtn:getChild("Effect_star")
    DeathFrame2023AdBtnText:setText(adTipsStr)
  end
end

function DeathFrameCtrl:DeathFrame_2023ReviveADHide()
  if self.view.widgets.deathFrameOverSea2023ReviveAdBtn then
    self.view.widgets.deathFrameOverSea2023ReviveAdBtn:setVisible(false)
  end
end

function DeathFrameCtrl:DeathChooseFrameNewADContinueBtn_OnClick()
  if self:isInValid() then
    return
  end
  GetInst("DeathFrameManager").deathClick = 3
  local reviveAdPositionId, authorUin, mapId = GetInst("DeathFrameManager"):GetReviveAdPositionId()
  reviveAdPositionId = reviveAdPositionId or 2
  if IsAdUseNewLogic(reviveAdPositionId) then
    if reviveAdPositionId == 105 then
      StatisticsADNew("onclick", reviveAdPositionId, nil, nil, authorUin, mapId)
    else
      StatisticsADNew("onclick", reviveAdPositionId)
    end
  elseif reviveAdPositionId == 105 then
    StatisticsAD("onclick", reviveAdPositionId, nil, authorUin, mapId)
  else
    StatisticsAD("onclick", reviveAdPositionId)
  end
  GetInst("DeathFrameManager"):DeathFrame_StandReportEvent("RESURRECTION_POPUP", "AdPlayResurrectionButton", "click", {
    cid = tostring(mapId),
    standby3 = reviveAdPositionId
  })
  if AD_StandReportEventShow then
    AD_StandReportEventShow(tostring(mapId), reviveAdPositionId, true)
  end
  local reviveAdPositionData = {
    position = reviveAdPositionId,
    authorUin = authorUin,
    mapId = mapId,
    resid = advert_resid or -1,
    resnum = advert_resnum or 0
  }
  if WatchADNetworkTips(OnReqWatchADRevive, reviveAdPositionData) then
    OnReqWatchADRevive(reviveAdPositionData)
  end
  if hideOtherUI() then
    showOtherUI()
  end
end

function DeathFrameCtrl:IsGameNewStarConsumMode()
  if WorldMgr and WorldMgr:isAdvNewStarConsumMode() then
    return true
  end
  return false
end

return DeathFrameCtrl
