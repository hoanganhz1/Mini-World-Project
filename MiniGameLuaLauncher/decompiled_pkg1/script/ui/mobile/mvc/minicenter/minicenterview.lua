local MiniCenterView = Class("MiniCenterView", ClassList.UIBaseView)

function MiniCenterView:Create(param)
  return ClassList.MiniCenterView.new(param)
end

function MiniCenterView:Init()
  self.topBarBtns = {
    mail = getglobal("MiniCenterTopMail"),
    facebook = getglobal("MiniCenterTopFacebook")
  }
  self.activityBtns = {
    activity = getglobal("MiniCenterActivitysBoxActivity"),
    battlePass = getglobal("MiniCenterActivitysBoxBattlePass"),
    friendsPoints = getglobal("MiniCenterActivitysBoxFriendsPoints"),
    homeFruit = getglobal("MiniCenterActivitysBoxHomeFruit"),
    welfare = getglobal("MiniCenterActivitysBoxWelfare"),
    match = getglobal("MiniCenterActivitysBoxMatch"),
    stretch = getglobal("MiniCenterActivitysBoxStretch"),
    stretch1 = getglobal("MiniCenterActivitysBoxStretch1"),
    bgImage = getglobal("MiniCenterActivitysBoxBkg")
  }
  self.playerView = getglobal("MiniCenterCenterPlayerView")
  self.miniBean = getglobal("MiniCenterTopMiniBeanNum")
  self.miniCoin = getglobal("MiniCenterTopMiniCoinNum")
  self.miniPonit = getglobal("MiniCenterTopMiniPonitNum")
  self.isStretch = true
  self.topBarLastBtnName = "MiniCenterTopSetting"
  self.activityLastBtnName = "MiniCenterActivitysBoxPlus"
  self.modelViewScaleOf90 = {
    8,
    13,
    14,
    18,
    29,
    46,
    52,
    53,
    58,
    64,
    65,
    66,
    74,
    75,
    76,
    80,
    105
  }
end

function MiniCenterView:IsInTable(skinID, modelTable)
  for k, v in ipairs(modelTable) do
    if v == skinID then
      return true
    end
  end
  return false
end

function MiniCenterView:RefreshTopBarBtns(showBtnsTag)
  self.topBarLastBtnName = "MiniCenterTopSetting"
  local hideBtnsTag = {
    true,
    true,
    true,
    true
  }
  local tagNum = #showBtnsTag
  for i = 1, tagNum do
    local num = showBtnsTag[i]
    self:TopBarBtnsIsShow(num, true)
    if 0 < i and i < 5 then
      hideBtnsTag[num] = false
    end
  end
  for i = 1, 4 do
    if hideBtnsTag[i] == true then
      self:TopBarBtnsIsShow(i, false)
    end
  end
end

function MiniCenterView:Show()
  self:ShowPlayerModel()
  UpdateUI_WaterMark("MiniCenterWaterMarkFrameFont")
  standReportEvent("10002", "CONTENT_PAGE_2", "Profile", "view")
end

function MiniCenterView:Hide()
  self:HidePlayerModel()
end

function MiniCenterView:GetPlayerModelView()
  return self.playerView
end

function MiniCenterView:SetModelScale(playerModel, skinID)
  if self:IsInTable(skinID, self.modelViewScaleOf90) then
    playerModel:setScale(0.6)
  else
    playerModel:setScale(0.7)
  end
end

function MiniCenterView:ShowPlayerModel()
  local skinModel = AccountManager:getRoleSkinModel()
  self.playerModel = GetPlayer2Model()
  if self.playerModel == nil then
    return
  end
  if lobbyIsAvtModel then
    self.playerModel = UIActorBodyManager:getAvatarBody(97, false)
  end
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.playerView:detachActorBody(self.playerModel)
  else
    self.playerModel:detachUIModelView(self.playerView)
  end
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.playerView:attachActorBody(self.playerModel, 0, false)
  else
    self.playerModel:attachUIModelView(self.playerView, 0, false)
  end
  self:SetModelScale(self.playerModel, skinModel)
  self.playerView:setActorPosition(0, 30, 0)
  self.playerView:setBackgroundPos(150, 140, 50)
  if self.playerModel and t_exhibition.mood_icon and t_exhibition.mood_icon ~= "" then
    local id, effect = ZoneGetModeViewAnimId(t_exhibition.mood_icon)
    if lobbyIsAvtModel then
      self.playerModel = UIActorBodyManager:getAvatarBody(97, false)
    else
      self.playerModel = GetPlayer2Model()
    end
    if self.playerModel == nil then
      return
    end
    self.playerModel:stopAnimBySeqId(id)
    if effect and "" ~= effect then
      print("ZoneStopPlayAnim:222:" .. ", effect = " .. effect)
      local exhibitionCenterRoleView = getglobal("LobbyFrameRoleView")
      if exhibitionCenterRoleView:IsShown() then
        exhibitionCenterRoleView:stopEffect(effect, 0)
      end
    end
  end
  self.playerView:setRotateAngle(0)
  self.playerView:playActorAnim(100108, 0)
  self.playerModel:setAnimSwitchIsCall(true)
  if 0 < skinModel then
    local skinDef = DefMgr:getRoleSkinDef(skinModel)
    if skinDef ~= nil then
      if skinDef.ShowTimeEffect ~= nil then
        self.playerView:playEffect(skinDef.ShowTimeEffect, 0)
      end
      local bgPath = ""
      if skinDef.BackgroundPic ~= "" then
        bgPath = string.format("ui/mobile/texture2/bigtex/%s.png", skinDef.BackgroundPic)
      end
      if skinDef.BackgroundAnim ~= "" then
        bgPath = string.format("ui/models/%s.omod", skinDef.BackgroundAnim)
        self.playerView:setBackground(bgPath)
      else
        self.playerView:setBackground("")
      end
    end
  end
end

function MiniCenterView:HidePlayerModel()
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.playerView:detachActorBody(self.playerModel)
  else
    self.playerModel:detachUIModelView(self.playerView)
  end
end

function MiniCenterView:TopBarBtnsIsShow(tag, isShow)
  local btn
  if tag == 1 then
    btn = self.topBarBtns.mail
  elseif tag == 3 then
    btn = self.topBarBtns.facebook
  end
  if btn then
    if isShow then
      btn:SetPoint("right", self.topBarLastBtnName, "left", -24, 0)
      btn:Show()
    else
      btn:Hide()
    end
    self.topBarLastBtnName = btn:GetName()
  end
end

function MiniCenterView:RefreshActivityBtns(showBtnsTag)
  if showBtnsTag and 0 < #showBtnsTag then
    self.activityLastBtnName = "MiniCenterActivitysBoxPlus"
    local hideBtnsTag = {
      true,
      true,
      true,
      true,
      true,
      true,
      false
    }
    local tagNum = #showBtnsTag
    for i = 1, tagNum do
      local num = showBtnsTag[i]
      self:ActivityBtnsIsShow(num, true, true)
      if 0 < i and i < 8 then
        hideBtnsTag[num] = false
        print("hideBtnsTag:", i)
      end
    end
    self:ActivityBtnsIsShow(7, true, true)
    for i = 1, 7 do
      if hideBtnsTag[i] == true then
        self:ActivityBtnsIsShow(i, false)
      end
    end
  else
    local hideBtnsTag = {
      true,
      true,
      true,
      true,
      true,
      true,
      true
    }
    for i = 1, 7 do
      if hideBtnsTag[i] == true then
        self:ActivityBtnsIsShow(i, false)
      end
    end
  end
end

function MiniCenterView:ActivityBtnsIsShow(tag, isShow, isLayout)
  print("ActivityBtnsIsShow:", tag)
  local btn
  if tag == 1 then
    btn = self.activityBtns.activity
  elseif tag == 2 then
    btn = self.activityBtns.battlePass
  elseif tag == 3 then
    btn = self.activityBtns.friendsPoints
  elseif tag == 4 then
    btn = self.activityBtns.homeFruit
  elseif tag == 5 then
    btn = self.activityBtns.welfare
  elseif tag == 6 then
    btn = self.activityBtns.match
  elseif tag == 7 then
    btn = self.activityBtns.stretch
  end
  if btn then
    if isShow then
      if isLayout and tag == 7 then
        btn:SetPoint("right", self.activityLastBtnName, "left", -25, 0)
        self.activityBtns.stretch1:SetPoint("right", self.activityLastBtnName, "left", -40, 0)
        self.activityBtns.bgImage:SetPoint("left", btn:GetName(), "left", -50, 0)
        self.activityBtns.bgImage:Show()
        if HasUIFrame("MiniCenterActivitysBox") and not getglobal("MiniCenterActivitysBox"):IsShown() then
          getglobal("MiniCenterActivitysBox"):Show()
        end
        if self.isStretch then
          self.activityBtns.stretch:Show()
          self.activityBtns.stretch1:Hide()
        else
          self.activityBtns.stretch1:Show()
          self.activityBtns.stretch:Hide()
        end
      else
        btn:SetPoint("right", self.activityLastBtnName, "left", 0, 0)
        btn:Show()
      end
    else
      btn:Hide()
      if tag == 7 then
        self.activityBtns.stretch:Hide()
        self.activityBtns.stretch1:Hide()
        self.activityBtns.bgImage:Hide()
      end
    end
  end
  if btn then
    self.activityLastBtnName = btn:GetName()
  end
end

function MiniCenterView:RefreshActivityBtnsRedDot(showRedDotData)
  for i = 1, 6 do
    if showRedDotData[i] == true then
      self:ActivityBtnsRedDotIsShow(i, true)
    else
      self:ActivityBtnsRedDotIsShow(i, false)
    end
  end
end

function MiniCenterView:ActivityBtnsRedDotIsShow(tag, isShow)
  local btn
  if tag == 1 then
    btn = self.activityBtns.activity
  elseif tag == 2 then
    btn = self.activityBtns.battlePass
  elseif tag == 3 then
    btn = self.activityBtns.friendsPoints
  elseif tag == 4 then
    btn = self.activityBtns.homeFruit
  elseif tag == 5 then
    btn = self.activityBtns.welfare
  elseif tag == 6 then
    btn = self.activityBtns.match
  end
  if btn then
    local redDot = getglobal(btn:GetName() .. "RedTag")
    if isShow then
      redDot:Show()
    else
      redDot:Hide()
    end
  end
end

function MiniCenterView:SetMiniCurrency(miniCurrencyData)
  print("SetMiniCurrency", miniCurrencyData)
  if miniCurrencyData then
    self.miniBean:SetText(miniCurrencyData.miniBean)
    self.miniCoin:SetText(miniCurrencyData.miniCoin)
    self.miniPonit:SetText(miniCurrencyData.miniPoint)
  end
end

function MiniCenterView:SetIsStretch(isStretch)
  self.isStretch = isStretch
  if self.isStretch then
    self.activityBtns.stretch:Show()
    self.activityBtns.stretch1:Hide()
  else
    self.activityBtns.stretch1:Show()
    self.activityBtns.stretch:Hide()
  end
end

function MiniCenterView:AnimComplete(animID)
  print("MiniCenterActorAnimComplete:", animID)
  if self.playerView and self.playerView:IsShown() then
    print("MiniCenterActorAnimComplete")
    local body = self.playerView:getActorBody()
    print("MiniCenter")
    if body and animID == 100108 and body.getPlayerIndex and body:getPlayerIndex() > 0 then
      print("MiniCenter1")
      body:setAnimSwitchIsCall(false)
      local skinModel = body:getSkinID()
      if skinModel == 74 or skinModel == 75 or skinModel == 76 then
        local skinDef = DefMgr:getRoleSkinDef(skinModel)
        if skinDef and skinDef.ChangeContact and skinDef.ChangeContact[0] then
          local horse = UIActorBodyManager:getHorseBody(skinDef.ChangeContact[0] + 0, false)
          body:detachUIModelView(self.playerView)
          horse:attachUIModelView(self.playerView)
          self:SetModelScale(horse, skinModel)
          self.playerModel = horse
        end
      end
      self.playerView:setRotateAngle(0)
    end
  end
end
