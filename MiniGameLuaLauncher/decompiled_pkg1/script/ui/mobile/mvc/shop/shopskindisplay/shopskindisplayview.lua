local ShopSkinDisplayView = Class("ShopSkinDisplayView", ClassList.UIBaseView)

function ShopSkinDisplayView:Create(param)
  return ClassList.ShopSkinDisplayView.new(param)
end

function ShopSkinDisplayView:Init()
  self.actorView = getglobal("ShopSkinDisplayActorPanelView")
  self.actorInviteView = getglobal("ShopSkinDisplayActorPanelInviteView")
  self.actorSummonView = getglobal("ShopSkinDisplayActorPanelSummonView")
  self.beanPanel = getglobal("ShopSkinDisplayMiniBeanPanel")
  self.coinPanel = getglobal("ShopSkinDisplayMiniCoinPanel")
  self.bg = getglobal("ShopSkinDisplayBg")
  self.descBg = getglobal("ShopSkinDisplayDescPanelBg")
  self.useBtn = getglobal("ShopSkinDisplayDescPanelUseBtn")
  self.remainTime = getglobal("ShopSkinDisplayRemainTime")
  self.timeText = getglobal("ShopSkinDisplayRemainTimeTime")
  self.nameText = getglobal("ShopSkinDisplayDescPanelName")
  self.limitPanel = getglobal("ShopSkinDisplayLimitPanel")
  self.descPanel = getglobal("ShopSkinDisplayDescPanel")
  self.pointPanel = getglobal("ShopSkinDisplayMiniPointPanel")
  self.pointBuyBtn = getglobal("ShopSkinDisplayDescPanelPointBuyBtn")
  self.wantGiftBtn = getglobal("ShopSkinDisplayDescPanelWantGiftBtn")
  self.ProductShopBtn = getglobal("ShopSkinDisplayProductShopBtn")
  self.MapBtn = getglobal("ShopSkinDisplayMapBtn")
  self.ShareBtn = getglobal("ShopSkinDisplayShareBtn")
  self.ProductShopPanel = getglobal("ProductShopPanel")
  self.ProductShopPanelSkin = getglobal("ProductShopPanelSkin")
  self.ProductShopPanelSkinTip = getglobal("ProductShopPanelSkinTip")
  getglobal("ProductShopPanelGotoBtnNormal"):SetUVAnimation(100, true)
  getglobal("ProductShopPanelGotoBtnPushedBG"):SetUVAnimation(100, true)
  self.childActorView = {}
  for i = 1, 4 do
    self.childActorView[i] = getglobal("ShopSkinDisplayActorPanelChildView" .. i)
  end
  self:InitChangeSkinUI()
  self.BuyBtn3 = getglobal("ShopSkinDisplayDescPanelBuyDay3Btn")
  self.globalJumpBtn = getglobal("ShopSkinDisplayDescPanelJumpBtn")
  self.globalJumpBtnText = getglobal("ShopSkinDisplayDescPanelJumpBtnName")
  self.JumpToPageBtn = getglobal("ShopSkinDisplayDescPanelJumpToPageBtn")
  self.JumpToPageBtnText = getglobal("ShopSkinDisplayDescPanelJumpToPageBtnName")
  self.jumpBtn = self:GetChild("JumpURLBtn", self.descPanel)
end

function ShopSkinDisplayView:InitActorView()
  local actorViewDef = self.define.actorView
  for k, v in ipairs(self.childActorView) do
    v:setCameraWidthFov(actorViewDef.cameraWidthFov)
    v:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
    v:setActorPosition(actorViewDef.childActorPosition[k][1], actorViewDef.childActorPosition[k][2], actorViewDef.childActorPosition[k][3], self.define.attachIdx.horse)
  end
  self.actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
  self.actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  self:setActorViewPos()
end

function ShopSkinDisplayView:InitDescBgBlendAlpha()
  self.descBg:SetBlendAlpha(self.define.descBgBlendAlpha)
end

function ShopSkinDisplayView:SetCoinAndBean()
  self:GetChild("Font", self.beanPanel):SetText(AccountManager:getAccountData():getMiniBean())
  self:GetChild("Font", self.coinPanel):SetText(AccountManager:getAccountData():getMiniCoin())
end

function ShopSkinDisplayView:SetMiniPoint(pointNum)
  self:GetChild("Font", self.pointPanel):SetText(pointNum)
end

function ShopSkinDisplayView:SetShowMiniPoint(bool)
  local x = 0
  local y = 0
  local z = 0
  local actorViewDef = self.define.actorView
  if bool then
    self.beanPanel:SetPoint("left", "ShopSkinDisplay", "topleft", 570, 29)
    self.coinPanel:SetPoint("left", "ShopSkinDisplayMiniBeanPanel", "right", 32, 0)
    self.beanPanel:SetSize(160, 36)
    self.coinPanel:SetSize(160, 36)
    self.pointPanel:Show()
    self:GetChild("AddIcon", self.beanPanel):SetSize(38, 39)
    self:GetChild("AddIcon", self.coinPanel):SetSize(38, 39)
    self:GetChild("AddIcon", self.pointPanel):SetSize(38, 39)
    self:GetChild("AddIcon", self.beanPanel):SetTextureHuiresXml("ui/mobile/texture2/minilobby.xml")
    self:GetChild("AddIcon", self.beanPanel):SetTexUV("icon_add_btn_money_s.png")
    self:GetChild("AddIcon", self.coinPanel):SetTextureHuiresXml("ui/mobile/texture2/minilobby.xml")
    self:GetChild("AddIcon", self.coinPanel):SetTexUV("icon_add_btn_money_s.png")
    self:GetChild("BuyDay2Btn", self.descPanel):SetPoint("top", "ShopSkinDisplayDescPanelBg", "bottom", 0, 36)
    self.pointBuyBtn:Show()
    x = actorViewDef.actorPosition[1]
    y = actorViewDef.actorPosition[2] + 10
    z = actorViewDef.actorPosition[3]
  else
    self.beanPanel:SetPoint("left", "ShopSkinDisplay", "topleft", 630, 29)
    self.coinPanel:SetPoint("left", "ShopSkinDisplayMiniBeanPanel", "right", 80, 0)
    self.beanPanel:SetSize(201, 36)
    self.coinPanel:SetSize(201, 36)
    self.pointPanel:Hide()
    self:GetChild("AddIcon", self.beanPanel):SetSize(40, 43)
    self:GetChild("AddIcon", self.coinPanel):SetSize(40, 43)
    self:GetChild("AddIcon", self.beanPanel):SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
    self:GetChild("AddIcon", self.beanPanel):SetTexUV("icon_add_btn_money.png")
    self:GetChild("AddIcon", self.coinPanel):SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
    self:GetChild("AddIcon", self.coinPanel):SetTexUV("icon_add_btn_money.png")
    self:GetChild("BuyDay2Btn", self.descPanel):SetPoint("top", "ShopSkinDisplayDescPanelBg", "bottom", 35, 10)
    self.pointBuyBtn:Hide()
    x = actorViewDef.actorPosition[1]
    y = actorViewDef.actorPosition[2]
    z = actorViewDef.actorPosition[3]
  end
  self.actorView:setActorPosition(x, y, z, self.define.attachIdx.actor)
  self.actorView:setActorPosition(x, y, z, self.define.attachIdx.horse)
end

function ShopSkinDisplayView:SetBg(skinDef)
  local bgPath = self.define.bgDefaultPath
  if skinDef and skinDef.BackgroundPic ~= "" then
    local bgPath2 = string.format(self.define.bgConfigPath, skinDef.BackgroundPic)
    if gFunc_isFileExist(bgPath2) then
      bgPath = bgPath2
    end
  end
  self.bg:SetTexture(bgPath)
end

function ShopSkinDisplayView:SetBeanAndCoinState(state)
  if state then
    self.beanPanel:Show()
    self.coinPanel:Show()
  else
    self.beanPanel:Hide()
    self.coinPanel:Hide()
  end
end

function ShopSkinDisplayView:isPlayingEnterAnim()
  return self.m_isPlayingEnterAnim
end

function ShopSkinDisplayView:setPlayingEnterAnim(bValue)
  self.m_isPlayingEnterAnim = bValue
end

function ShopSkinDisplayView:isPlayingActInviteAnim()
  return self.m_isPlayingActInviteAnim
end

function ShopSkinDisplayView:setPlayingActInviteAnim(bValue)
  self.m_isPlayingActInviteAnim = bValue
end

function ShopSkinDisplayView:setPlayingActSummonAnim(bValue)
  self.m_isPlayingActSummonAnim = bValue
end

function ShopSkinDisplayView:isPlayingActSummonAnim()
  return self.m_isPlayingActSummonAnim
end

function ShopSkinDisplayView:PlayActorInviteView(skinDef)
  if not skinDef then
    return
  end
  local mainSkinId = skinDef.ID
  local inviteSkinId = skinDef.ID
  local mainActId = self.define.actorView.actorAnim
  local inviteActId = self.define.actorView.actorAnim
  local EffectId, EffectSkinID
  local Sound = ""
  local SkinScle = 1
  local PosDirect = 0
  local SkinOffset = 0
  local Distance = 0
  local Pixel = 75
  local actorViewDef = self.define.actorView
  local num = DefMgr:getPlayActDefNum()
  for i = num, 1, -1 do
    local def = DefMgr:getPlayActDef(i)
    if def and def.ID == skinDef.ActID then
      mainSkinId = def.SkinID3
      inviteSkinId = def.SkinID4
      mainActId = def.ActID
      inviteActId = def.ActID * 10 + 1
      EffectId = def.Effect
      EffectSkinID = def.EffectSkinID
      Sound = def.Sound
      SkinScle = def.SkinScale or 1
      PosDirect = def.PosDirect2
      Distance = def.Distance2 or 150
      SkinOffset = def.SkinOffset or 0
      break
    end
  end
  if PosDirect == 5 then
    Distance = SkinOffset + Pixel * Distance
  elseif PosDirect == 6 then
    Distance = SkinOffset - Pixel * Distance
  end
  local x = actorViewDef.actorPosition[1] + SkinOffset
  local y = actorViewDef.actorPosition[2] + 20
  local z = actorViewDef.actorPosition[3]
  self.actorView:setActorPosition(x, y, z, self.define.attachIdx.actor)
  self.actorView:setActorPosition(x, y, z, self.define.attachIdx.horse)
  self:setActorBodyView(mainSkinId, SkinScle)
  self.actorInviteView:setCameraWidthFov(actorViewDef.cameraWidthFov)
  self.actorInviteView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  self.actorInviteView:setActorPosition(actorViewDef.actorPosition[1] + Distance, actorViewDef.actorPosition[2] + 20, actorViewDef.actorPosition[3])
  self:removeActorInviteView()
  self:setActorInviteView(inviteSkinId, SkinScle)
  threadpool:work(function()
    threadpool:wait(0.11)
    self.actorView:playActorAnim(mainActId, self.define.attachIdx.actor)
    self.actorInviteView:playActorAnim(inviteActId, 0)
  end)
  if EffectId then
    if not EffectSkinID then
      self.actorView:playEffect(EffectId, 0)
      self.actorInviteView:playEffect(EffectId, 0)
    elseif EffectSkinID == mainSkinId then
      self.actorView:playEffect(EffectId, 0)
    elseif EffectSkinID == inviteSkinId then
      self.actorInviteView:playEffect(EffectId, 0)
    end
  end
  if Sound then
    local SoundArr = split(Sound, ".")
    local SoundUrl = 1 < #SoundArr and SoundArr[1] .. "/" .. SoundArr[2] or SoundArr[1]
    GetMusicManager():PlayStoreSound2D(string.format(self.define.actorView.actSoundPath, SoundUrl))
  end
  self:setPlayingActInviteAnim(true)
end

function ShopSkinDisplayView:SetCurSummonID(id)
  self.m_curSummonID = id
end

function ShopSkinDisplayView:GetCurSummonID(id)
  return self.m_curSummonID
end

function ShopSkinDisplayView:ShowSummonView(def, skindef)
  local summonID = def.SummonID
  local summonAct = def.SummonAction
  local summonEffect = def.SummonEffect
  local summonSound = def.SummonSound
  if not summonID then
    return
  end
  self.actorView:stopActorAnim(self.define.actorView.actorAnim, self.define.attachIdx.actor)
  self.actorView:stopEffect(skindef.ShowTimeEffect, self.define.attachIdx.actor)
  self:SetCurSummonID(summonID)
  self:setPlayingActSummonAnim(true)
  if summonEffect and summonEffect ~= "" then
    self.actorView:playEffect(summonEffect, self.define.attachIdx.actor)
  end
  if summonAct and summonAct ~= "" then
    threadpool:work(function()
      threadpool:wait(0.01)
      self.actorView:playActorAnim(summonAct, self.define.attachIdx.actor)
    end)
  end
  if summonSound and summonSound ~= "" then
    GetMusicManager():PlayStoreSound2D(string.format(self.define.actorView.summonSoundPath, summonSound))
  end
end

function ShopSkinDisplayView:HideSummonView()
  self:removeActorSummonView()
end

function ShopSkinDisplayView:ShopTimelinePlayEnd(skinDef)
  if not skinDef or not skinDef.ID then
    return nil
  end
  local rootGameObject = self.actorView:getTimelineRootObject()
  if rootGameObject ~= nil then
    self.actorView:detachActorBody(nil, -1)
    self.actorView:ResetTimelineActorPosition(rootGameObject, self.define.attachIdx.actor)
    local actor = UIActorBodyManager:getRoleBodyByGameObject(rootGameObject)
    self.actorView:attachActorBodyGameObject(actor, self.define.attachIdx.actor, false)
  end
  self:setPlayingEnterAnim(false)
end

function ShopSkinDisplayView:SetTimelineView(skinDef)
  local shopEnterTimelineID = skinDef.ShopEnterTimelineID
  if shopEnterTimelineID ~= -1 then
    self.actorView:setTimeLine(skinDef.Model, shopEnterTimelineID)
    self.actorView:setTimelinePlayDoneCallbackFlag(true)
    self:setPlayingEnterAnim(true)
    return true
  end
  self:InitActorView()
  self.actorView:setTimeLine(0, 0)
  return false
end

function ShopSkinDisplayView:SetActorView(skinDef, selectAni)
  if not skinDef then
    return
  end
  if self:SetTimelineView(skinDef) then
    return
  end
  local bgPath = self.define.actorViewBgDefaultPath
  if skinDef.BackgroundAnim ~= "" then
    bgPath = string.format(self.define.actorViewBgConfigPath, skinDef.BackgroundAnim)
  end
  self.actorView:setBackground(bgPath, true)
  self.actorView:setBackgroundPosition(skinDef.Backanim_x, 0, 0)
  self.actorView:playBackgroundAnim(self.define.actorView.actorAnim)
  self.actorView:setRotateAngle(self.define.actorView.actorAngleDifference, self.define.attachIdx.actor)
  self:setActorBodyView(skinDef.ID)
  if skinDef.ChangeType and skinDef.ChangeType == 2 then
    local child = skinDef.ChangeContact
    self.children = {}
    for i = 1, 5 do
      local skinId = child and child[i - 1] or 0
      if 0 < skinId then
        table.insert(self.children, skinId)
        if 2 <= i then
          local index = i - 1
          local actorView = self.childActorView[index]
          actorView:detachActorBody(nil, -1)
          local body = self.childActorView[index]:getActorBody(self.define.attachIdx.horse)
          actorView:setAutoFreeModel(false)
          if not body then
            body = UIActorBodyManager:getSkinBodyWithoutCache(skinId)
            body:setScale(self.define.actorView.childActorScale[index])
            actorView:attachActorBody(body, self.define.attachIdx.horse, false)
          end
          body:setAnimSwitchIsCall(true)
          body:show(false, false, true)
          actorView:setAutoFreeModel(false)
          actorView:Hide()
        end
      end
    end
  end
  if self:isPlayingActInviteAnim() or self:isPlayingActSummonAnim() then
    return
  end
  threadpool:work(function()
    threadpool:wait(0.01)
    self.actorView:playActorAnim(selectAni or self.define.actorView.actorAnim, self.define.attachIdx.actor)
  end)
  self.actorView:playEffect(self.define.actorView.actorEffect, self.define.attachIdx.actor)
  if skinDef.ShowTimeEffect ~= nil then
    self.actorView:playEffect(skinDef.ShowTimeEffect, self.define.attachIdx.actor)
  end
  GetMusicManager():PlayStoreSound2D(string.format(self.define.actorView.soundPath, skinDef.Sound))
  self:setPlayingEnterAnim(true)
end

function ShopSkinDisplayView:setActorBodyView(mainSkinId, ViewScale)
  self.actorView:detachActorBody(nil, -1)
  MiniLog("invoke getSkinBodyWithoutCache ", gDebugTraceback())
  local actor = UIActorBodyManager:getSkinBodyWithoutCache(mainSkinId)
  self.actorView:attachActorBody(actor, self.define.attachIdx.actor, false)
  actor:setScale(ViewScale or self.define.actorView.actorScale)
  actor:setAnimSwitchIsCall(true)
end

function ShopSkinDisplayView:setActorViewPos()
  local actorViewDef = self.define.actorView
  self.actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3], self.define.attachIdx.actor)
  if SdkManager:isCollapsableDevice() then
    self.actorView:setActorPosition(actorViewDef.actorPosition[1] + 70, actorViewDef.actorPosition[2] + 50, actorViewDef.actorPosition[3], self.define.attachIdx.actor)
    for k, v in ipairs(self.childActorView) do
      v:setActorPosition(actorViewDef.childActorPosition[k][1] + 70, actorViewDef.childActorPosition[k][2] + 50, actorViewDef.childActorPosition[k][3], self.define.attachIdx.horse)
    end
  end
end

function ShopSkinDisplayView:removeActorSummonView()
  self.actorSummonView:detachActorBody(nil, -1)
end

function ShopSkinDisplayView:setActorSummonView(ViewScale)
  self.actorSummonView:detachActorBody(nil, -1)
  self.actorSummonView:attachActorBody(self.actorSummon, 1, false)
  self.actorSummon:setScale(ViewScale)
  self.actorSummon:setAnimSwitchIsCall(true)
end

function ShopSkinDisplayView:removeActorInviteView()
  self.actorInviteView:detachActorBody(nil, -1)
end

function ShopSkinDisplayView:setActorInviteView(inviteSkinId, ViewScale)
  if not self.actorInviteView then
    return
  end
  local actorbody = self.actorInviteView:getActorBody()
  if not actorbody then
    MiniLog("invoke getSkinBodyWithoutCache ", gDebugTraceback())
    actorbody = UIActorBodyManager:getSkinBodyWithoutCache(inviteSkinId)
    actorbody:setScale(ViewScale)
    self.actorInviteView:attachActorBody(actorbody, 0, false)
  end
  actorbody:setAnimSwitchIsCall(true)
end

function ShopSkinDisplayView:SetLimitBuyState(skinDef)
  if skinDef ~= nil then
    if skinDef.LimitBeginTime > 0 then
      local limiteDay = 999
      local curTime = os.time()
      if curTime > skinDef.LimitEndTime then
        local def = self.define.limit.over
        self:GetChild("Title", self.limitPanel):SetText(GetS(def.textId))
        self:GetChild("Title", self.limitPanel):SetTextColor(def.color[1], def.color[2], def.color[3])
      elseif curTime < skinDef.LimitBeginTime then
        local def = self.define.limit.noStart
        self:GetChild("Title", self.limitPanel):SetText(GetS(def.textId))
        self:GetChild("Title", self.limitPanel):SetTextColor(def.color[1], def.color[2], def.color[3])
      else
        local def = self.define.limit.canBuy
        local limitTime = skinDef.LimitEndTime - curTime
        local day, hour, minute = GetDayTime(limitTime)
        local text = GetS(612, day, hour, minute)
        self:GetChild("Title", self.limitPanel):SetText(text)
        limiteDay = day
      end
      self.limitPanel:Show()
      return limiteDay
    else
      self.limitPanel:Hide()
      return 999
    end
  end
end

function ShopSkinDisplayView:SetUseBtnState(skinDef)
  if not skinDef or not skinDef.ID then
    self.useBtn:Hide()
    return
  end
  local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
  if skinTime == 0 then
    self.useBtn:Hide()
  else
    self.useBtn:Show()
    local curUseSkinId = AccountManager:getRoleSkinModel()
    if curUseSkinId == skinDef.ID then
      self:GetChild("Name", self.useBtn):SetTextColor(54, 53, 53)
      self:GetChild("Name", self.useBtn):SetText(GetS(self.define.useBtn.cancel[1]))
      self:GetChild("Bg", self.useBtn):SetTexUV(self.define.useBtn.cancel[2])
      standReportEvent("2202", "SHOP_SKIN_DETAILS", "Use", "view", {
        standby1 = skinDef.ID,
        button_state = "\229\143\150\230\182\136",
        standby2 = self.fromby
      })
    else
      self:GetChild("Name", self.useBtn):SetTextColor(51, 55, 55)
      self:GetChild("Name", self.useBtn):SetText(GetS(self.define.useBtn.use[1]))
      self:GetChild("Bg", self.useBtn):SetTexUV(self.define.useBtn.use[2])
      standReportEvent("2202", "SHOP_SKIN_DETAILS", "Use", "view", {
        standby1 = skinDef.ID,
        button_state = "\228\189\191\231\148\168",
        standby2 = self.fromby
      })
    end
  end
  self:SetUseTime(skinDef)
end

function ShopSkinDisplayView:SetUseTime(skinDef)
  if skinDef ~= nil then
    local time = AccountManager:getAccountData():getSkinTime(skinDef.ID)
    local dayTimeDef = self.define.dayTime
    local text = ""
    if 0 < time then
      time = time - AccountManager:getSvrTime()
      if 0 < time then
        local day, hour, minute = GetDayTime(time)
        text = GetS(624, day, hour, minute)
      else
        text = ""
      end
    elseif time == 0 then
      text = ""
    else
      text = GetS(dayTimeDef.forever)
      local id_costDefs = AccountManager:get_skincostdef()[skinDef.ID]
      if id_costDefs then
        local key, costDef = next(id_costDefs)
        if costDef.VipType == 1 then
          text = GetS(70821)
        end
      end
    end
    if time ~= 0 then
      self.timeText:SetText(text)
      self.remainTime:Show()
    else
      self.remainTime:Hide()
    end
    local scale = UIFrameMgr:GetScreenScaleY()
  end
end

function ShopSkinDisplayView:SetPointBuyBtnState(pointSkinDef, pointNum, adInfo)
  if pointSkinDef == nil then
    return
  end
  local costNum = pointSkinDef.cost
  costNum = self:GetCostNum(costNum)
  local costText = self:GetChild("Cost", self.pointBuyBtn)
  local buyDef = self.define.buy
  costText:SetText(costNum, buyDef.costTextColor[1], buyDef.costTextColor[2], buyDef.costTextColor[3])
  if pointNum < costNum then
    if adInfo then
      if adInfo.finish and adInfo.num_total and adInfo.finish.count < adInfo.num_total and adInfo.num_total ~= 0 then
        self.pointBuyBtn:Enable()
      else
        self.pointBuyBtn:Disable()
      end
    else
      self.pointBuyBtn:Disable()
    end
  else
    self.pointBuyBtn:Enable()
  end
end

function ShopSkinDisplayView:GetCostNum(skinCfgCost)
  local buyConfig = self.define.buyConfig
  if not buyConfig then
    MiniLog("not have buy config")
    return skinCfgCost
  end
  return buyConfig.unitPrice
end

function ShopSkinDisplayView:SetBuyBtnState(skinDef, ishide)
  local giftBtnState = 0
  local wantGiftBtnState = 0
  self.alignWidget = nil
  
  local function setState(buyType)
    local days = skinDef.UseDays[buyType - 1]
    local costType = skinDef.MoneyType[buyType - 1]
    local costId = skinDef.ItemID[buyType - 1]
    local cost = skinDef.Price[buyType - 1]
    cost = self:GetCostNum(cost)
    local buyBtn = self:GetChild("BuyDay" .. buyType .. "Btn", self.descPanel)
    local buyDef = self.define.buy
    local costTypeDef = self.define.costType
    local icon = self:GetChild("Icon", buyBtn)
    local costText = self:GetChild("Cost", buyBtn)
    local nameText = self:GetChild("Name", buyBtn)
    if costType == costTypeDef.prop_exCoin or costType == costTypeDef.prop or costType == costTypeDef.prop_exBean then
      SetItemIcon(icon, costId)
      local hasNum = AccountManager:getAccountData():getAccountItemNum(costId)
      cost = hasNum .. " / " .. cost
    elseif costType == costTypeDef.coin then
      icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      icon:SetTexUV("icon_coin")
    elseif costType == costTypeDef.bean then
      icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      icon:SetTexUV("icon_bean")
    end
    costText:SetText(cost, buyDef.costTextColor[1], buyDef.costTextColor[2], buyDef.costTextColor[3])
    local name = ""
    if days < 0 then
      name = GetS(buyDef.foreverId)
    else
      name = GetS(buyDef.dayId, days)
    end
    nameText:SetText(name)
    if days < 0 then
      local buyDiscount = getglobal("ShopSkinDisplayDescPanelBuyDay3BtnDiscount")
      local discountline = self:GetChild("Line", buyDiscount)
      local discountcostText = self:GetChild("Cost", buyDiscount)
      local discountText = self:GetChild("DiscountCost", buyDiscount)
      local discount = 0
      if MiniLobby_FindLimitSkinDiscount then
        discount = MiniLobby_FindLimitSkinDiscount(skinDef.ID)
      end
      if discount ~= 0 then
        discountText:SetText(discount)
        discountline:SetBlendAlpha(0.3)
        discountcostText:SetBlendAlpha(0.3)
        discountcostText:SetText(cost)
        costText:Hide()
        buyDiscount:Show()
      else
        costText:Show()
        buyDiscount:Hide()
      end
    end
    if days == 0 or skinDef.MoneyType[0] == buyDef.specialMoneyType or skinDef.MoneyType[1] == buyDef.specialMoneyType or skinDef.MoneyType[2] == buyDef.specialMoneyType then
      buyBtn:Hide()
    else
      buyBtn:Show()
      self.alignWidget = buyBtn
      if buyType == self.define.buy.type.forever then
        wantGiftBtnState = 1
        standReportEvent("2202", "SHOP_SKIN_DETAILS", "PermanentPurchase", "view", {
          standby1 = skinDef.ID,
          standby2 = self.fromby
        })
      elseif buyType == self.define.buy.type.thirtyDay then
        standReportEvent("2202", "SHOP_SKIN_DETAILS", "30DaysPurchase", "view", {
          standby1 = skinDef.ID,
          standby2 = self.fromby
        })
      elseif buyType == self.define.buy.type.sevenDay then
        standReportEvent("2202", "SHOP_SKIN_DETAILS", "7DaysPurchase", "view", {
          standby1 = skinDef.ID,
          standby2 = self.fromby
        })
      end
    end
    local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
    local curTime = AccountManager:getSvrTime()
    if 0 <= skinTime then
      if 0 < skinDef.LimitEndTime and (curTime > skinDef.LimitEndTime or curTime < skinDef.LimitBeginTime) then
        buyBtn:Disable()
        costText:SetText(cost, 55, 54, 50)
        self:GetChild("Normal", buyBtn):SetGray(true)
      else
        buyBtn:Enable()
        self:GetChild("Normal", buyBtn):SetGray(false)
        if costType == costTypeDef.coin and buyBtn:IsShown() then
          giftBtnState = giftBtnState + 1
          wantGiftBtnState = wantGiftBtnState + 2
        end
      end
      self:GetChild("ShareBtn", self.descPanel):Hide()
    else
      buyBtn:Hide()
      buyBtn:Disable()
      self.pointBuyBtn:Hide()
      self:GetChild("Normal", buyBtn):SetGray(true)
      if buyType == buyDef.type.forever then
        self:GetChild("ShareBtn", self.descPanel):Show()
        self.alignWidget = self:GetChild("ShareBtn", self.descPanel)
        standReportEvent("2202", "SHOP_SKIN_DETAILS", "Share", "view", {
          standby1 = skinDef.ID
        })
      else
        self:GetChild("ShareBtn", self.descPanel):Hide()
      end
      if costType ~= costTypeDef.coin or 0 < skinDef.LimitEndTime and (curTime > skinDef.LimitEndTime or curTime < skinDef.LimitBeginTime) then
      else
        giftBtnState = 4
      end
    end
    if skinDef.ID == buyDef.specialSkinId then
      buyBtn:Disable()
    end
  end
  
  if not ishide then
    if skinDef then
      setState(self.define.buy.type.sevenDay)
      setState(self.define.buy.type.thirtyDay)
      setState(self.define.buy.type.forever)
    end
  else
    local sevenDay = self:GetChild("BuyDay" .. self.define.buy.type.sevenDay .. "Btn", self.descPanel)
    sevenDay:Hide()
    local thirtyDay = self:GetChild("BuyDay" .. self.define.buy.type.thirtyDay .. "Btn", self.descPanel)
    thirtyDay:Hide()
    local forever = self:GetChild("BuyDay" .. self.define.buy.type.forever .. "Btn", self.descPanel)
    forever:Hide()
  end
  local btnFriendGift = self:GetChild("FriendGiftBtn", self.descPanel)
  local hasFrontSkinChangeColorSkin = false
  if skinDef and skinDef.ChangeSkinID and skinDef.ChangeSkinID ~= "" and skinDef.FrontID and 0 < skinDef.FrontID then
    hasFrontSkinChangeColorSkin = true
  end
  if 0 ~= giftBtnState and if_open_friendgift() and not hasFrontSkinChangeColorSkin then
    btnFriendGift:Show()
    if 4 == giftBtnState then
      local buyBtn = self:GetChild("BuyDay" .. 3 .. "Btn", self.descPanel)
      btnFriendGift:SetPoint("right", buyBtn:GetName(), "left", "-11", 0)
    elseif 1 == giftBtnState then
      local buyBtn = self:GetChild("BuyDay" .. 3 .. "Btn", self.descPanel)
      btnFriendGift:SetPoint("right", buyBtn:GetName(), "left", "-11", 0)
    else
      local buyBtn = self:GetChild("BuyDay" .. 1 .. "Btn", self.descPanel)
      btnFriendGift:SetPoint("right", buyBtn:GetName(), "left", "-11", 0)
    end
    self.alignWidget = btnFriendGift
    standReportEvent("2202", "SHOP_SKIN_DETAILS", "GiveAway", "view", {
      standby1 = skinDef and skinDef.ID
    })
  else
    btnFriendGift:Hide()
  end
  local buyConfig = self.define.buyConfig
  if buyConfig and buyConfig.allowGive ~= 1 then
    btnFriendGift:Hide()
  end
  if wantGiftBtnState == 3 and if_open_wantgift() then
    self.wantGiftBtn:Show()
    if self.alignWidget then
      self.wantGiftBtn:SetPoint("right", self.alignWidget:GetName(), "left", "-11", 0)
    end
    self.alignWidget = self.wantGiftBtn
    standReportEvent("2202", "SHOP_SKIN_DETAILS", "Askfor", "view", {
      standby1 = skinDef and skinDef.ID
    })
  else
    self.wantGiftBtn:Hide()
  end
  if skinDef then
    local bVisible = wantGiftBtnState == 3
    self:RefreshQRCodePayBtnState(skinDef.ID, bVisible)
    self:RefreshGlobaJumpBtnState(skinDef.ID)
    self:UpdateJumpToPageBtn(skinDef.ID)
  end
end

function ShopSkinDisplayView:RefreshQRCodePayBtnState(skinId, bVisible)
  local btnQRCodePay = self:GetChild("QRCodeWantGiftBtn", self.descPanel)
  if not btnQRCodePay then
    return
  end
  if if_show_friend_wechat_want() and bVisible then
    btnQRCodePay:Show()
    if self.alignWidget then
      btnQRCodePay:SetPoint("right", self.alignWidget:GetName(), "left", "-11", 0)
    end
    self.alignWidget = btnQRCodePay
  else
    btnQRCodePay:Hide()
  end
  self:RefreshQRCodePayBtnRedTag()
end

function ShopSkinDisplayView:RefreshQRCodePayBtnRedTag()
  local btnQRCodePay = self:GetChild("QRCodeWantGiftBtn", self.descPanel)
  local imgRedTag = self:GetChild("RedTag", btnQRCodePay)
  if imgRedTag then
    if not getkv(self.define.KEY_QRCODE_PAY_GUIDE) then
      imgRedTag:Show()
    else
      imgRedTag:Hide()
    end
  end
end

function ShopSkinDisplayView:SetJumpBtnState(skinDef)
  local jumpBtn = self:GetChild("JumpURLBtn", self.descPanel)
  if ns_version.skinIDJumpUrlist and skinDef and skinDef.ID ~= nil and check_apiid_ver_conditions(ns_version.skinIDJumpUrlist) and ns_version.skinIDJumpUrlist[skinDef.ID] then
    local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
    if skinTime ~= 0 then
      jumpBtn:SetPoint("topright", self.descPanel:GetName() .. "UseBtn", "topleft", self.define.jump.pos1[1], self.define.jump.pos1[2])
    else
      jumpBtn:SetPoint("topright", self.descPanel:GetName() .. "Bg", "topright", self.define.jump.pos2[1], self.define.jump.pos2[2])
    end
    jumpBtn:Show()
  else
    jumpBtn:Hide()
  end
end

function ShopSkinDisplayView:SetChangeBtnState(skinDef)
  local changeBtn = self:GetChild("ChangeBtn", self.descPanel)
  local iconName, effectDesc = self:GetEffectInfo(skinDef, 4)
  if iconName ~= "" and effectDesc ~= "" and skinDef.ChangeType > 0 then
    changeBtn:Show()
  else
    changeBtn:Hide()
  end
end

function ShopSkinDisplayView:SetChangeBtnIconState(isChanged)
  local tips = self:GetChild("FeatureTips" .. 4, self.descPanel)
  local normal = self:GetChild("BtnNormal", tips)
  local pushedBG = self:GetChild("BtnPushedBG", tips)
  if isChanged then
    normal:SetTexUV("btn_circle_gray")
    pushedBG:SetTexUV("btn_circle_gray")
  else
    normal:SetTexUV("btn_circle_blue")
    pushedBG:SetTexUV("btn_circle_blue")
  end
end

function ShopSkinDisplayView:SetDesc(skinDef)
  if not skinDef or not skinDef.ID then
    return
  end
  local descDef = self.define.desc
  self.ChangeSkinUI.TitleName:SetText(skinDef.Name)
  self:GetChild("Name", self.descPanel):SetText(skinDef.Name)
  self:GetChild("Desc", self.descPanel):SetText(skinDef.Desc, descDef.descColor[1], descDef.descColor[2], descDef.descColor[3])
  local gifLogo = self.define.gifLogoPath .. "/" .. skinDef.GifLogo .. ".gif"
  if skinDef.GifLogo and skinDef.GifLogo ~= "" then
    self:GetChild("IP1", self.descPanel):SetTexture(gifLogo)
    self:GetChild("IP1", self.descPanel):Show()
  else
    self:GetChild("IP1", self.descPanel):Hide()
  end
  local height = descDef.featureHeight
  local y = descDef.featureOffset
  for i = 1, descDef.maxFeatureNum do
    local tips = self:GetChild("FeatureTips" .. i, self.descPanel)
    tips:SetPoint("topleft", self.descPanel:GetName() .. "FeatureTips", "topleft", 0, y)
    local iconName, effectDesc = self:GetEffectInfo(skinDef, i)
    if iconName ~= nil and iconName ~= "" then
      y = y + height
      tips:Show()
      self:ShowFeature(skinDef, tips, i)
    else
      tips:Hide()
    end
  end
end

function ShopSkinDisplayView:ShowChangeColorBtn(skinDef, idx)
  if skinDef and skinDef.ChangeSkinID and skinDef.ChangeSkinID ~= "" then
    local changeSkinTab = split(skinDef.ChangeSkinID, ",")
    local linkSkin = {}
    for _, value in ipairs(changeSkinTab) do
      local splitData = split(value, "_")
      local _index = 0
      local _skinID = 0
      if next(splitData) and splitData[1] and splitData[2] then
        _index = tonumber(splitData[1]) or 0
        _skinID = tonumber(splitData[2]) or 0
      end
      table.insert(linkSkin, {index = _index, skinID = _skinID})
    end
    for _, v in ipairs(linkSkin) do
      if v.index == idx then
        return true, v.skinID
      end
    end
  end
  return false, 0
end

function ShopSkinDisplayView:ShowFeature(skinDef, tips, index)
  if not skinDef or not skinDef.ID then
    return
  end
  local icon = self:GetChild("Icon", tips)
  local desc = self:GetChild("Desc", tips)
  local Btn = self:GetChild("Btn", tips)
  local BtnIcon = self:GetChild("BtnIcon", tips)
  local iconName, effectDesc = self:GetEffectInfo(skinDef, index)
  icon:SetSize(30, 30)
  icon:SetPoint("topleft", tips:GetName(), "topleft", 0, 0)
  BtnIcon:SetSize(30, 30)
  BtnIcon:SetPoint("topleft", tips:GetName(), "topleft", 0, 0)
  local Animact = false
  if skinDef.Animact and skinDef.Animact ~= "" then
    Animact = true
  end
  local isShowChangeColorBtn, changeColorSkinID = self:ShowChangeColorBtn(skinDef, index)
  local ft = skinDef["FeatureType" .. index]
  if ft and 0 < ft then
    if iconName == "acticon" then
      BtnIcon:SetSize(22, 17)
      BtnIcon:SetPoint("topleft", tips:GetName(), "topleft", 4, 8)
    end
    if ft == 4 then
      if not getkv("SkinSoundPlay" .. index) then
        self:PlayGuideClickAni(true, index)
      else
        self:PlayGuideClickAni(false, index)
      end
    elseif ft == 5 then
      if not getkv("SkinActGuide") or not IsSameDay(getServerTime(), getkv("SkinActGuide")) then
        self:PlayGuideClickAni(true, index)
      else
        self:PlayGuideClickAni(false, index)
      end
      standReportEvent("2202", "SHOP_SKIN_DETAILS", "ShopSkinAnimation", "view", {
        standby1 = skinDef.ID
      })
    elseif ft == 8 then
      if not getkv("SummonGuide") or not IsSameDay(getServerTime(), getkv("SummonGuide")) then
        self:PlayGuideClickAni(true, index)
      else
        self:PlayGuideClickAni(false, index)
      end
      standReportEvent("2202", "SHOP_SKIN_DETAILS", "ShopSummon", "view", {
        standby1 = skinDef.ID
      })
    elseif ft == 11 then
      if not getkv("CustomBindGuide") or not IsSameDay(getServerTime(), getkv("CustomBindGuide")) then
        self:PlayGuideClickAni(true, index)
      else
        self:PlayGuideClickAni(false, index)
      end
      standReportEvent("2202", "SHOP_SKIN_DETAILS", "ShopCustomize", "view", {
        standby1 = skinDef.ID
      })
    elseif not getkv("ChangeInviteSkin" .. index) then
      self:PlayGuideClickAni(true, index)
    else
      self:PlayGuideClickAni(false, index)
    end
    if ft == 6 then
      standReportEvent("2202", "SHOP_SKIN_DETAILS", "ShopSkinIllusion", "view", {
        standby1 = skinDef.ID or 0
      })
    elseif ft == 7 then
      standReportEvent("2202", "SHOP_SKIN_DETAILS", "ShopSkinExplain", "view", {
        standby1 = skinDef.ID or 0
      })
    end
    BtnIcon:SetTexture("ui/skineffecticons/" .. iconName .. ".png")
    Btn:Show()
    icon:Hide()
    if isShowChangeColorBtn then
      Btn:SetClientID(changeColorSkinID)
      standReportEvent("2202", "SHOP_SKIN_DETAILS", "ShopSkinChange", "view", {
        standby1 = skinDef.ID or 0
      })
    else
      Btn:SetClientID(0)
    end
    Btn:SetClientUserData(0, ft)
  else
    Btn:Hide()
    Btn:SetClientUserData(0, 0)
    icon:Show()
  end
  icon:SetTexture("ui/skineffecticons/" .. iconName .. ".png")
  desc:SetText(effectDesc)
end

function ShopSkinDisplayView:GetEffectInfo(skinDef, index)
  if not skinDef or not skinDef.ID then
    return nil
  end
  return skinDef["EffectIcon" .. index], skinDef["EffectDesc" .. index]
end

function ShopSkinDisplayView:ShowHorse(skinDef)
  if not skinDef or not skinDef.ID then
    return nil
  end
  if self:IsSkinSwitch(skinDef) then
    if self:HasChildSwitch() then
      local horse = self:GetActorBody(self.define.attachIdx.horse)
      if not horse then
        horse = UIActorBodyManager:getSkinBody(self.children[1] + 0, false)
        horse:setScale(self.define.actorView.splitScale)
        self.actorView:setRotateAngle(self.define.actorView.actorAngleDifference)
        self.actorView:attachActorBody(horse, self.define.attachIdx.horse, false)
      end
      horse:show(true, false, true)
    end
  else
    local changeRideId = skinDef.ChangeContact and skinDef.ChangeContact[0] or 0
    local horse = self:GetActorBody(self.define.attachIdx.horse)
    if not horse then
      if self:IsSpecificSkin(skinDef.ID) then
        horse = UIActorBodyManager:getHorseBodyWithoutCache(changeRideId + 0)
      else
        horse = UIActorBodyManager:getHorseBody(changeRideId + 0, false)
      end
      horse:show(false, false, true)
      self.actorView:attachActorBody(horse, self.define.attachIdx.horse, false)
    end
    if self:IsSpecificSkin(skinDef.ID) then
      if changeRideId and changeRideId ~= 0 then
        horse:setAnimSwitchIsCall(true)
      else
        self.actorView:setRotateAngle(self.define.actorView.actorAngleDifference)
      end
      horse:setScale(self.define.actorView.actorScale)
      horse:show(true, false, true)
    else
      if changeRideId and changeRideId ~= 0 then
        horse:show(true, false, true)
      end
      if skinDef.ID == 103 or skinDef.ID == 196 or skinDef.ID == 197 then
        horse:setScale(self.define.actorView.actorScale)
      else
        horse:setScale(self.define.actorView.actorHorseScale)
      end
    end
  end
end

function ShopSkinDisplayView:HideHorser(skinDef)
  if not skinDef or not skinDef.ID then
    return nil
  end
  local body = self:GetActorBody(self.define.attachIdx.horse)
  if not body then
    return
  end
  if self:IsSkinSwitch(skinDef) then
    if self:HasChildSwitch() then
      body:show(false, false, true)
    end
  else
    body:show(false, false, true)
  end
end

function ShopSkinDisplayView:ActorAnimComplete(skinDef, animID, isChanging)
  if not skinDef or not skinDef.ID then
    return nil
  end
  self:setPlayingEnterAnim(false)
  local roleview = getglobal("ShopSkinDisplayActorPanelView")
  if roleview:IsShown() and not isChanging then
    local changeRideId = self:GetSqlitMainActorID(skinDef)
    if self:IsSpecificSkin(skinDef.ID) and changeRideId and changeRideId ~= 0 then
      ActorAnimCtrl.IsAngle = true
      self:HideActor()
      local horse = self:GetActorBody(self.define.attachIdx.horse)
      if not horse then
        horse = UIActorBodyManager:getHorseBodyWithoutCache(changeRideId + 0)
        self.actorView:attachActorBody(horse, self.define.attachIdx.horse, false)
        horse:setScale(self.define.actorView.actorScale)
        self.actorView:setRotateAngle(self.define.actorView.actorAngleDifference)
      end
      horse:show(true, false, true)
      ActorAnimCtrl:ActorAngle("LobbyFrameRoleView")
    end
  end
  if self:isPlayingActInviteAnim() then
    self:setActorViewPos()
    self:SetActorView(skinDef)
    if self.actorInviteView:IsShown() then
      local body2 = self.actorInviteView:getActorBody()
      if body2 then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          self.actorInviteView:detachActorBody(body2, 0)
        else
          body2:detachUIModelView(self.actorInviteView, 0)
        end
      end
    end
    self:setPlayingActInviteAnim(false)
  end
  if self:isPlayingActSummonAnim() then
    local summonID = self:GetCurSummonID()
    if not summonID then
      self:setPlayingActSummonAnim(false)
      return
    end
    local def = SummonDefCsv:get(summonID)
    local summonTip = def.SummonTip
    local detailLocation = def.DetailLocation
    local locationList = string.split(detailLocation, ",")
    ShowGameTips(summonTip)
    local actorViewDef = self.define.actorView
    self.actorSummonView:setCameraWidthFov(actorViewDef.cameraWidthFov)
    self.actorSummonView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
    self.actorSummonView:setActorPosition(actorViewDef.actorPosition[1] + tonumber(locationList[1]), actorViewDef.actorPosition[2] + tonumber(locationList[2]), actorViewDef.actorPosition[3] + tonumber(locationList[3]))
    self.actorSummon = UIActorBodyManager:getSummonBodyWithoutCache(summonID)
    self:setActorSummonView(1)
    self:setPlayingActSummonAnim(false)
  end
end

function ShopSkinDisplayView:ReleaseHoser()
  self.actorView:detachActorBody(nil, self.define.attachIdx.horse)
  for _, actorView in pairs(self.childActorView) do
    actorView:detachActorBody(nil, self.define.attachIdx.horse)
  end
end

function ShopSkinDisplayView:HasChildSwitch()
  if self.children and self.children[1] ~= 0 then
    return true
  end
  return false
end

function ShopSkinDisplayView:IsSpecificSkin(id)
  if id == 74 or id == 75 or id == 76 then
    return true
  end
  return false
end

function ShopSkinDisplayView:IsSkinSwitch(switchType)
  if switchType and switchType.ChangeType == 2 then
    return true
  end
  return false
end

function ShopSkinDisplayView:IsHorseSwitch(switchType)
  if switchType and switchType == 3 then
    return true
  end
  return false
end

function ShopSkinDisplayView:ReleaseActor()
  self.actorView:detachActorBody(nil, self.define.attachIdx.actor)
  self.actorInviteView:detachActorBody(nil, -1)
  self:setPlayingActInviteAnim(false)
  if self.actorSummon then
    self.actorSummonView:detachActorBody(nil, -1)
    self.actorSummon = nil
  end
  self:setPlayingActSummonAnim(false)
  for _, actorView in pairs(self.childActorView) do
    actorView:detachActorBody(nil, -1)
  end
end

function ShopSkinDisplayView:HideActor()
  local actorbody = self:GetActorBody(self.define.attachIdx.actor)
  if actorbody then
    actorbody:show(false, false, true)
  end
  self:HideInviteActor()
  self:HideSummonActor()
end

function ShopSkinDisplayView:getInviteActor()
  if not self.actorInviteView then
    return nil
  end
  return self.actorInviteView:getActorBody()
end

function ShopSkinDisplayView:HideInviteActor()
  local actorbody = self.actorInviteView:getActorBody()
  if actorbody then
    actorbody:show(false, false, true)
  end
  self:setPlayingActInviteAnim(false)
end

function ShopSkinDisplayView:HideSummonActor()
  if self.actorSummon then
    self.actorSummonView:detachActorBody(nil, -1)
    self.actorSummon = nil
  end
  self.m_curSummonID = nil
  self:setPlayingActSummonAnim(false)
end

function ShopSkinDisplayView:ShowActor(isSplit)
  local actorbody = self:GetActorBody(self.define.attachIdx.actor)
  if actorbody then
    actorbody:show(true, false, true)
    actorbody:setScale(isSplit and self.define.actorView.splitScale or self.define.actorView.actorScale)
  end
  self.actorView:setRotateAngle(self.define.actorView.actorAngleDifference)
end

function ShopSkinDisplayView:GetActorBody(index)
  if not self.actorView then
    return
  end
  index = index or 0
  local body = tolua.cast(self.actorView:getActorBody(index), "ActorBody")
  return body
end

function ShopSkinDisplayView:GetActorView()
  return self.actorView
end

function ShopSkinDisplayView:GetAvatarSummonView()
  return self.actorSummonView
end

function ShopSkinDisplayView:ShowChangeEffect(isChanged, id, skinDef)
  if id == 80 then
    if self.animTag then
      threadpool:kick(self.animTag)
      self.animTag = nil
    end
    if self.animWait then
      threadpool:kick(self.animWait)
      self.animWait = nil
    end
    if not isChanged then
      if not self.animTag then
        self.animTag = threadpool:delay(3, function()
          self.actorView:deleteBackgroundEffect("particles/skin80_bs.ent")
          self.animTag = nil
        end)
      end
      if not self.animWait then
        self.animWait = threadpool:timer(0.8, 1, nil, function()
          self.actorView:addBackgroundEffect("particles/skin80_bs.ent", -250, -20, 0)
          self.animWait = nil
        end)
      end
    end
    self.actorView:deleteBackgroundEffect("particles/skin80_bs.ent")
  elseif id == 103 then
    if self.animTag then
      threadpool:kick(self.animTag)
      self.animTag = nil
    end
    self.actorView:deleteBackgroundEffect("particles/110083_1.ent")
    self.actorView:deleteBackgroundEffect("particles/110083_2.ent")
    if not self.animTag then
      self.animTag = threadpool:delay(3, function()
        self.actorView:deleteBackgroundEffect("particles/110083_1.ent")
        self.actorView:deleteBackgroundEffect("particles/110083_2.ent")
        self.animTag = nil
      end)
    end
    local particleName = "particles/110083_1.ent"
    if isChanged then
      particleName = "particles/110083_2.ent"
    end
    self.actorView:addBackgroundEffect(particleName, -180, 0, -320)
  else
    if self.animTag then
      threadpool:kick(self.animTag)
      self.animTag = nil
    end
    if not self.animTag then
      self.animTag = threadpool:delay(0.1, function()
        local changeRideId = self:GetSqlitMainActorID(skinDef)
        if changeRideId and changeRideId ~= 0 then
          local mobdef = DefMgr:getMonsterDef(changeRideId)
          if mobdef then
            if isChanged then
              self.actorView:stopEffect(mobdef.Effect, self.define.attachIdx.horse)
              self.actorView:playEffect(skinDef.Effect, self.define.attachIdx.actor)
            else
              self.actorView:stopEffect(skinDef.Effect, self.define.attachIdx.actor)
              self.actorView:playEffect(mobdef.Effect, self.define.attachIdx.horse)
            end
          end
        end
      end)
    end
  end
end

function ShopSkinDisplayView:SetChildHorseVisible(bool)
  for index, actorView in pairs(self.childActorView) do
    local body = actorView:getActorBody(self.define.attachIdx.horse)
    body = tolua.cast(body, "ActorBody")
    if body then
      body:show(bool, false, true)
      body:setScale(self.define.actorView.childActorScale[index])
      actorView:setRotateAngle(self.define.actorView.childActorAngleDifference[index])
      if bool then
        actorView:Show()
      else
        actorView:Hide()
      end
    end
  end
end

function ShopSkinDisplayView:InitChangeSkinUI()
  local parentName = "ShopSkinDisplayChangeSkinPanel"
  self.changeSkinPanel = getglobal(parentName)
  self.changeSkinBtn = getglobal("ShopSkinDisplayChangeSkinBtn")
  self.changeSkinBtnEffect = getglobal("ShopSkinDisplayChangeSkinBtnEffect")
  self.ChangeSkinUI = {
    TitleName = getglobal(parentName .. "Name"),
    IP1 = getglobal(parentName .. "IP1"),
    SkinBkg = getglobal(parentName .. "SkinBkg"),
    Skin = getglobal(parentName .. "Skin"),
    SkinName = getglobal(parentName .. "SkinName"),
    TagBg = getglobal(parentName .. "TagBg"),
    TagName = getglobal(parentName .. "Tag"),
    ChangeLogo = getglobal(parentName .. "ChangeLogo"),
    HeadIcon = getglobal(parentName .. "HeadIcon"),
    HeadFrame = getglobal(parentName .. "HeadFrame"),
    BuyBtn = getglobal(parentName .. "BuyBtn"),
    UseBtn = getglobal(parentName .. "UseBtn"),
    UnLockBtn = getglobal(parentName .. "UnLockBtn"),
    GiftBtn = getglobal(parentName .. "GiftBtn"),
    FeatureBtn1 = getglobal(parentName .. "FeatureBtn1"),
    FeatureBtn2 = getglobal(parentName .. "FeatureBtn2"),
    FeatureBtn3 = getglobal(parentName .. "FeatureBtn3"),
    FeatureBtn4 = getglobal(parentName .. "FeatureBtn4"),
    FeatureBtn5 = getglobal(parentName .. "FeatureBtn5"),
    PreChangeSkinBtn = getglobal(parentName .. "PreChangeSkinBtn"),
    NextChangeSkinBtn = getglobal(parentName .. "NextChangeSkinBtn")
  }
  self.buyChangeSkinPanel = getglobal("BuyChangeSkinPanel")
  self.buyChangeSkinTips = getglobal("BuyChangeSkinPanelTips")
  self.buyChangeSkinSkinIcon = getglobal("BuyChangeSkinPanelSkinIcon")
  self.buyChangeSkinSkinBuyBtnIcon = getglobal("BuyChangeSkinPanelBuyBtnIcon")
  self.buyChangeSkinSkinBuyBtnCost = getglobal("BuyChangeSkinPanelBuyBtnCost")
  self.changeSkinBuyBtn = getglobal("BuyChangeSkinPanelBuyBtn")
  self.changeSkinGotoBtn = getglobal("BuyChangeSkinPanelGoToBtn")
end

function ShopSkinDisplayView:SetChangePanelBuyBtnState(state)
  if state then
    self.ChangeSkinUI.BuyBtn:Show()
  else
    self.ChangeSkinUI.BuyBtn:Hide()
  end
end

function ShopSkinDisplayView:SetChangeSkinBtnState(changeSkinList)
  if changeSkinList and changeSkinList[1] then
    self.changeSkinBtn:Show()
    if not getkv("ChangeSkinStep") then
      self:NewPlayerGuide(true)
    end
  else
    self.changeSkinBtn:Hide()
  end
end

function ShopSkinDisplayView:SetChangeSkinBtnUI(isSelect)
  if isSelect then
    self:GetChild("Normal", self.changeSkinBtn):SetTexUV("btn_big_circle_blue")
    self:GetChild("PushedBG", self.changeSkinBtn):SetTexUV("btn_big_circle_blue")
  else
    self:GetChild("Normal", self.changeSkinBtn):SetTexUV("btn_big_circle_gray")
    self:GetChild("PushedBG", self.changeSkinBtn):SetTexUV("btn_big_circle_gray")
  end
end

function ShopSkinDisplayView:IsChangeSkinPanelShow()
  return self.changeSkinPanel:IsShown()
end

function ShopSkinDisplayView:ChangeSkinViewState(isShowDesc)
  if isShowDesc then
    self.descPanel:Show()
    self.changeSkinPanel:Hide()
  else
    self.descPanel:Hide()
    self.changeSkinPanel:Show()
  end
end

function ShopSkinDisplayView:ResetChangeSkinUI()
  self.ChangeSkinUI.TagBg:Hide()
  self.ChangeSkinUI.TagName:Hide()
  self.ChangeSkinUI.ChangeLogo:Hide()
  self.ChangeSkinUI.BuyBtn:Hide()
  self.ChangeSkinUI.UseBtn:Hide()
  self.ChangeSkinUI.UnLockBtn:Hide()
  self.ChangeSkinUI.GiftBtn:Hide()
  self.ChangeSkinUI.FeatureBtn1:Hide()
  self.ChangeSkinUI.FeatureBtn2:Hide()
  self.ChangeSkinUI.FeatureBtn3:Hide()
  self.ChangeSkinUI.FeatureBtn4:Hide()
  self.ChangeSkinUI.FeatureBtn5:Hide()
end

function ShopSkinDisplayView:UpdateChangeSkinUI(skinDef)
  if not skinDef then
    return
  end
  self:UpdateSkinTag(skinDef)
  self.ChangeSkinUI.SkinName:SetText(skinDef.Name)
  local parentName = "ShopSkinDisplayChangeSkinPanel"
  local HeadIcon = parentName .. "HeadIcon"
  local HeadFrame = parentName .. "HeadFrame"
  HeadCtrl:SetPlayerHead(HeadIcon, 2, skinDef.Head)
  HeadFrameCtrl:SetPlayerheadFrameName(HeadFrame, skinDef.HeadFrames or 1)
  if skinDef.GifLogo and skinDef.GifLogo ~= "" then
    self.ChangeSkinUI.IP1:SetTexture(self.define.gifLogoPath .. "/" .. skinDef.GifLogo .. ".gif")
    self.ChangeSkinUI.IP1:Show()
  else
    self.ChangeSkinUI.IP1:Hide()
  end
  if skinDef and skinDef.Pitcure then
    self.ChangeSkinUI.Skin:SetTexture("ui/mobile/texture0/bigtex/" .. skinDef.Pitcure .. ".png")
  end
  if skinDef and skinDef.Animact and skinDef.Animact ~= "" then
    self.ChangeSkinUI.FeatureBtn1:Show()
    standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "FunctionButton", "view", {
      standby1 = skinDef.ID,
      standby2 = "\232\161\168\230\131\133",
      standby3 = self.fromby
    })
  end
  if skinDef.BackgroundPic and skinDef.BackgroundPic ~= "" then
    self.ChangeSkinUI.FeatureBtn2:Show()
    standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "FunctionButton", "view", {
      standby1 = skinDef.ID,
      standby2 = "\232\131\140\230\153\175",
      standby3 = self.fromby
    })
  end
  for i = 1, 3 do
    if skinDef["EffectIcon" .. i] == "bodyeffcet" then
      self.ChangeSkinUI.FeatureBtn3:Show()
      standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "FunctionButton", "view", {
        standby1 = skinDef.ID,
        standby2 = "\231\137\185\230\149\136",
        standby3 = self.fromby
      })
    elseif skinDef["EffectIcon" .. i] == "footprint" then
      self.ChangeSkinUI.FeatureBtn4:Show()
      standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "FunctionButton", "view", {
        standby1 = skinDef.ID,
        standby2 = "\232\182\179\232\191\185",
        standby3 = self.fromby
      })
    end
  end
  if skinDef.ChangeType and skinDef.ChangeType > 0 then
    self.ChangeSkinUI.FeatureBtn5:Show()
    standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "FunctionButton", "view", {
      standby1 = skinDef.ID,
      standby2 = "\229\143\152\229\189\162",
      standby3 = self.fromby
    })
  end
  local featureUI
  local relativeTo = "ShopSkinDisplayChangeSkinPanelSkinBkg"
  local x, y = 0, 0
  for i = 1, 5 do
    featureUI = self.ChangeSkinUI["FeatureBtn" .. i]
    if featureUI:IsShown() then
      featureUI:SetPoint("topleft", relativeTo, "right", 30 + 78 * x, 40 + 85 * y)
      x = x + 1
      if x % 3 == 0 then
        x = 0
        y = y + 1
      end
    end
  end
end

function ShopSkinDisplayView:UpdateSkinTag(skinDef)
  if not skinDef or not skinDef.ID then
    return nil
  end
  local tag = self.ChangeSkinUI.TagBg
  local tagName = self.ChangeSkinUI.TagName
  local tagDef = GetInst("ShopDataManager").define
  local tagTypeDef = GetInst("ShopConfig").define.skinTagType
  if skinDef.Tag == tagDef.skinLimitSaleTag then
    local curTime = AccountManager:getSvrTime()
    if skinDef.LimitBeginTime > 0 and curTime < skinDef.LimitEndTime and curTime > skinDef.LimitBeginTime then
      local limitTime = skinDef.LimitEndTime - curTime
      local day = math.floor(limitTime / self.define.limit.canBuy.baseTime)
      tag:SetTexUV(tagTypeDef[skinDef.Tag].pic)
      tagName:SetText(GetS(tagTypeDef[skinDef.Tag].nameId, day))
      self.ChangeSkinUI.TagBg:Show()
      self.ChangeSkinUI.TagName:Show()
    end
  elseif skinDef.Tag == tagDef.skinHotSaleTag or skinDef.Tag == tagDef.skinSpecialPriceTag or skinDef.Tag == tagDef.skinCollectionTag then
    tag:SetTexUV(tagTypeDef[skinDef.Tag].pic)
    tagName:SetText(GetS(tagTypeDef[skinDef.Tag].nameId))
    self.ChangeSkinUI.TagBg:Show()
    self.ChangeSkinUI.TagName:Show()
  end
  local changeLogo = self.ChangeSkinUI.ChangeLogo
  if skinDef.ChangeLogo and skinDef.ChangeLogo ~= "" then
    if skinDef.ChangeLogo == "icon_59" then
      changeLogo:SetSize(87, 36)
    else
      changeLogo:SetSize(45, 45)
    end
    changeLogo:SetTexUV(skinDef.ChangeLogo)
    changeLogo:Show()
  end
end

function ShopSkinDisplayView:ResetUseBtnState(isUsed)
  if isUsed then
    self:GetChild("Name", self.ChangeSkinUI.UseBtn):SetTextColor(54, 53, 53)
    self:GetChild("Name", self.ChangeSkinUI.UseBtn):SetText(GetS(self.define.useBtn.cancel[1]))
    self:GetChild("Bg", self.ChangeSkinUI.UseBtn):SetTexUV(self.define.useBtn.cancel[2])
  else
    self:GetChild("Name", self.ChangeSkinUI.UseBtn):SetTextColor(51, 55, 55)
    self:GetChild("Name", self.ChangeSkinUI.UseBtn):SetText(GetS(self.define.useBtn.use[1]))
    self:GetChild("Bg", self.ChangeSkinUI.UseBtn):SetTexUV(self.define.useBtn.use[2])
  end
end

function ShopSkinDisplayView:BuyChangeSkinSuccessed()
  self.ChangeSkinUI.UseBtn:Show()
  self.ChangeSkinUI.BuyBtn:Hide()
  standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "UseButton", "view", {
    button_state = "\228\189\191\231\148\168",
    standby3 = self.fromby
  })
end

function ShopSkinDisplayView:UpdateChangeSkinBtnState(skinDef)
  if not skinDef or not skinDef.ID then
    return nil
  end
  local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
  if skinTime ~= 0 then
    self.ChangeSkinUI.UseBtn:Show()
    local curUseSkinId = AccountManager:getRoleSkinModel()
    local isUsed = curUseSkinId == skinDef.ID
    self:ResetUseBtnState(isUsed)
    local str_btn_state = isUsed and "\229\143\150\230\182\136" or "\228\189\191\231\148\168"
    standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "UseButton", "view", {
      button_state = str_btn_state,
      standby3 = self.fromby
    })
  else
    self.ChangeSkinUI.BuyBtn:Show()
    standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "PurchaseButton", "view", {
      standby1 = skinDef.ID,
      standby2 = self.fromby
    })
    local buyType = self.define.buy.type.forever
    local costType = skinDef.MoneyType[buyType - 1]
    local costId = skinDef.ItemID[buyType - 1]
    local cost = skinDef.Price[buyType - 1]
    cost = self:GetCostNum(cost)
    local costTypeDef = self.define.costType
    local icon = self:GetChild("Icon", self.ChangeSkinUI.BuyBtn)
    local costText = self:GetChild("Cost", self.ChangeSkinUI.BuyBtn)
    if costType == costTypeDef.prop_exCoin or costType == costTypeDef.prop or costType == costTypeDef.prop_exBean then
      SetItemIcon(icon, costId)
      local hasNum = AccountManager:getAccountData():getAccountItemNum(costId)
      cost = hasNum .. "/" .. cost
    elseif costType == costTypeDef.coin then
      icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      icon:SetTexUV("icon_coin")
    elseif costType == costTypeDef.bean then
      icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      icon:SetTexUV("icon_bean")
    end
    costText:SetText(cost)
    local width = costText:GetTextExtentWidth(cost)
    width = width / 2 * -1
    icon:SetPoint("right", self.ChangeSkinUI.BuyBtn:GetName(), "center", width, 0)
    local curTime = getServerTime()
    if 0 < skinDef.LimitEndTime and (curTime > skinDef.LimitEndTime or curTime < skinDef.LimitBeginTime) then
      self.ChangeSkinUI.BuyBtn:Disable()
      icon:SetGray(true)
      self:GetChild("Normal", self.ChangeSkinUI.BuyBtn):SetGray(true)
    else
      self.ChangeSkinUI.BuyBtn:Enable()
      icon:SetGray(false)
      self:GetChild("Normal", self.ChangeSkinUI.BuyBtn):SetGray(false)
    end
  end
end

function ShopSkinDisplayView:SetPreChangeSkinBtnState(isEnable)
  if isEnable then
    self.ChangeSkinUI.PreChangeSkinBtn:Show()
  else
    self.ChangeSkinUI.PreChangeSkinBtn:Hide()
  end
end

function ShopSkinDisplayView:SetNextChangeSkinBtnState(isEnable)
  if isEnable then
    self.ChangeSkinUI.NextChangeSkinBtn:Show()
  else
    self.ChangeSkinUI.NextChangeSkinBtn:Hide()
  end
end

function ShopSkinDisplayView:PlayAnim(animId)
  local actor = self:GetActorBody(self.define.attachIdx.actor)
  actor:playAnimBySeqId(animId, 0)
end

function ShopSkinDisplayView:StopAnim(animId)
  local actor = self:GetActorBody(self.define.attachIdx.actor)
  actor:stopAnimBySeqId(animId)
end

function ShopSkinDisplayView:SetBuyChangeSkinPanelState(state, skinDef, orginalSkinDef, ischangeColor, isUse)
  if state and skinDef and orginalSkinDef then
    local str = ""
    local strID = 0
    if orginalSkinDef.ID == self.define.offline_skiniD then
      strID = 30511
    elseif ischangeColor then
      if isUse then
        strID = 30514
      else
        strID = 30513
      end
    else
      strID = 30501
    end
    str = GetS(strID, orginalSkinDef.Name, skinDef.Name, orginalSkinDef.Name)
    self.buyChangeSkinTips:SetText(str)
    local headPath = "ui/roleicons/" .. orginalSkinDef.Head .. ".png"
    self.buyChangeSkinSkinIcon:SetTexture(headPath, true)
    local buyType = self.define.buy.type.forever
    local costType = orginalSkinDef.MoneyType[buyType - 1]
    local costId = orginalSkinDef.ItemID[buyType - 1]
    local cost = orginalSkinDef.Price[buyType - 1]
    cost = self:GetCostNum(cost)
    local costTypeDef = self.define.costType
    local icon = self.buyChangeSkinSkinBuyBtnIcon
    local costText = self.buyChangeSkinSkinBuyBtnCost
    if costType == costTypeDef.prop_exCoin or costType == costTypeDef.prop or costType == costTypeDef.prop_exBean then
      SetItemIcon(icon, costId)
      local hasNum = AccountManager:getAccountData():getAccountItemNum(costId)
      cost = hasNum .. " / " .. cost
    elseif costType == costTypeDef.coin then
      icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      icon:SetTexUV("icon_coin")
    elseif costType == costTypeDef.bean then
      icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      icon:SetTexUV("icon_bean")
    end
    costText:SetText(cost)
    local width = costText:GetTextExtentWidth(cost)
    width = width / 2 * -1
    icon:SetPoint("right", "BuyChangeSkinPanelBuyBtn", "center", width, 0)
    self.buyChangeSkinPanel:Show()
    if orginalSkinDef.ID == self.define.offline_skiniD then
      self.changeSkinBuyBtn:Hide()
      self.changeSkinGotoBtn:Show()
    else
      self.changeSkinBuyBtn:Show()
      self.changeSkinGotoBtn:Hide()
    end
    standReportEvent("2202", "SHOP_SKIN_TRANSFORM_BUY", "-", "view", {
      standby1 = orginalSkinDef.ID,
      standby2 = skinDef.ID,
      standby3 = self.fromby
    })
    standReportEvent("2202", "SHOP_SKIN_TRANSFORM_BUY", "Comfrim", "view", {
      standby1 = orginalSkinDef.ID,
      standby2 = skinDef.ID,
      standby3 = self.fromby
    })
    standReportEvent("2202", "SHOP_SKIN_TRANSFORM_BUY", "Close", "view", {
      standby1 = orginalSkinDef.ID,
      standby2 = skinDef.ID
    })
  else
    self.buyChangeSkinPanel:Hide()
  end
end

function ShopSkinDisplayView:NewPlayerGuide(isShow)
  if isShow then
    self.changeSkinBtnEffect:Show()
    self.changeSkinBtnEffect:SetUVAnimation(100, true)
  else
    self.changeSkinBtnEffect:Hide()
  end
end

function ShopSkinDisplayView:PlayGuideClickAni(isShow, index)
  local tips = self:GetChild("FeatureTips" .. index, self.descPanel)
  local Ani = self:GetChild("BtnTipsAni", tips)
  if isShow then
    Ani:Show()
    Ani:SetUVAnimation(120, true)
  else
    Ani:Hide()
  end
end

function ShopSkinDisplayView:GetProductShopPanel()
  return self.ProductShopPanel
end

function ShopSkinDisplayView:SetProductShopPic(texName)
  if texName then
    self.ProductShopPanelSkinTip:Hide()
    self.ProductShopPanelSkin:ReleaseTexture(texName)
    self.ProductShopPanelSkin:SetTexture(texName)
  else
    self.ProductShopPanelSkinTip:Show()
    self.ProductShopPanelSkin:SetTexture("ui/white.png")
  end
end

function ShopSkinDisplayView:SetCommonBtnState(skinDef)
  if not skinDef or not skinDef.ID then
    return nil
  end
  if self:IsChangeSkinPanelShow() then
    local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
    if skinTime ~= 0 then
      self.ShareBtn:Show()
    else
      self.ShareBtn:Hide()
    end
  else
    self.ShareBtn:Hide()
  end
  if ns_shop_config2.skin_self_product and check_apiid_ver_conditions(ns_shop_config2.skin_self_product) then
    local product_config = ns_shop_config2.skin_self_product.product_config
    if product_config and skinDef and product_config[skinDef.ID] then
      self.ProductShopBtn:Show()
    else
      self.ProductShopBtn:Hide()
    end
  end
  local height = -51
  if self.ProductShopBtn:IsShown() then
    height = height - 80
  end
  if ns_shop_config2.skin_self_map_config and check_apiid_ver_conditions(ns_shop_config2.skin_self_map_config) then
    local map_config = ns_shop_config2.skin_self_map_config.map_config
    if map_config and skinDef and map_config[skinDef.ID] then
      self.MapBtn:SetPoint("bottomleft", "ShopSkinDisplay", "bottomleft", 23, height)
      self.MapBtn:Show()
    else
      self.MapBtn:Hide()
    end
  end
end

function ShopSkinDisplayView:GetMapAndShopShowState()
  return self.MapBtn:IsShown(), self.ProductShopBtn:IsShown()
end

function ShopSkinDisplayView:UpdateTreasureSkinInfo(skinId)
  local data = GetInst("ShopDataManager"):GetTreasureSkinData()
  if data[skinId] then
    getglobal("ShopSkinDisplayTreasureSkinInfoLayer"):Show()
    local numStr = string.gsub(data[skinId].seq, "#", "##")
    getglobal("ShopSkinDisplayTreasureSkinInfoLayerSeq"):SetText(numStr)
    getglobal("ShopSkinDisplayTreasureSkinInfoLayerSeqBg"):SetTexture("ui/mobile/texture0/bigtex/img_treasure_board2.gif")
    getglobal("ShopSkinDisplayTreasureSkinInfoLayerUuid"):SetText(GetS(30401) .. data[skinId].uuid32)
    getglobal("ShopSkinDisplayTreasureSkinInfoLayerUuidBg"):SetTexture("ui/mobile/texture0/bigtex/img_treasure_board.gif")
  else
    getglobal("ShopSkinDisplayTreasureSkinInfoLayer"):Hide()
  end
end

function ShopSkinDisplayView:GetSqlitMainActorID(def)
  local skinId = self.children and self.children[1]
  if not skinId and def then
    skinId = def.ChangeContact and def.ChangeContact[0]
  end
  return skinId or 0
end

function ShopSkinDisplayView:RefreshGlobaJumpBtnState(skinId)
  local config = GetRoleSkinDisplayJumpConfig(skinId)
  if config then
    self.globalJumpBtn:Show()
    local text = config.title or ""
    self.globalJumpBtnText:SetText(text)
    if self.alignWidget then
      self.globalJumpBtn:SetPoint("right", self.alignWidget:GetName(), "left", "-11", 0)
    else
      self.globalJumpBtn:SetPoint("top", "ShopSkinDisplayDescPanelBg", "bottom", 200, 10)
    end
    self.alignWidget = self.globalJumpBtn
  else
    self.globalJumpBtn:Hide()
  end
end

function ShopSkinDisplayView:SetParamFromBy(fromBy)
  self.fromby = fromBy
end

function ShopSkinDisplayView:UpdateJumpToPageBtn(skinId)
  local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
  if skinTime ~= 0 then
    self.JumpToPageBtn:Hide()
    return
  end
  local config = GetRoleSkinJumpConfig(skinId)
  if config and config.action then
    standReportEvent("22", "SHOP_SKIN_DRESSHOUSE", "Detailsjump", "view")
    self.JumpToPageBtn:Show()
    local text = config.title or ""
    self.JumpToPageBtnText:SetText(text)
    if self.alignWidget then
      self.JumpToPageBtn:SetPoint("right", self.alignWidget:GetName(), "left", "-11", 0)
    else
      self.JumpToPageBtn:SetPoint("top", "ShopSkinDisplayDescPanelBg", "bottom", 200, 10)
    end
    self.alignWidget = self.JumpToPageBtn
  else
    self.JumpToPageBtn:Hide()
  end
end

return ShopSkinDisplayView
