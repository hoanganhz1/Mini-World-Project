local ShopFirstRechargeView = Class("ShopFirstRechargeView", ClassList.UIBaseView)

function ShopFirstRechargeView:Create(param)
  return ClassList.ShopFirstRechargeView.new(param)
end

function ShopFirstRechargeView:Init()
  self.actorView = getglobal("ShopFirstRechargeActorPanelView")
  self.rechargeBG = getglobal("ShopFirstRechargeBg")
  self.rechargeBtn = getglobal("ShopFirstRechargeRechargeBtn")
  self.getAwardBtn = getglobal("ShopFirstRechargeGetAwardBtn")
  self.gotAward = getglobal("ShopFirstRechargeGotAwardBtn")
  self.rechargeMoney = getglobal("ShopFirstRechargeRechargeMoney")
  self.awardParent = getglobal("ShopFirstRechargeAward")
  self.rechargeMoneyTis = getglobal("ShopFirstRechargeTips")
  self.skinName = getglobal("ShopFirstRechargeActorPanelSkinName")
  self.skinNameBg = getglobal("ShopFirstRechargeActorPanelNameBg")
  self.awardItem = {}
  self.awardItemBG = {}
  self.awardItemIcon = {}
  self.awardItemName = {}
  for i = 1, self.define.showtype.awardCount do
    local item = getglobal("ShopFirstRechargeAwardItem" .. i)
    local bg = getglobal("ShopFirstRechargeAwardItem" .. i .. "Bkg")
    local icon = getglobal("ShopFirstRechargeAwardItem" .. i .. "Icon")
    local name = getglobal("ShopFirstRechargeAwardItem" .. i .. "Name")
    table.insert(self.awardItem, item)
    table.insert(self.awardItemBG, bg)
    table.insert(self.awardItemIcon, icon)
    table.insert(self.awardItemName, name)
  end
  self.renewAmountLimitBg = {}
  for i = 1, self.define.renewAmountNum do
    local rechargelimit = getglobal("ShopFirstRechargeLimit" .. i)
    rechargelimit:Hide()
    table.insert(self.renewAmountLimitBg, rechargelimit)
  end
end

function ShopFirstRechargeView:GetActorView()
  return self.actorView
end

function ShopFirstRechargeView:InitActorView()
  local actorViewDef = self.define.actorView
  self.actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
  self.actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  self.actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
  self.actorView:setRotateAngle(actorViewDef.actorAngle)
end

function ShopFirstRechargeView:ShowActorView(awardData)
  local actorViewDef = self.define.actorView
  local actorbody = self.actorView:getActorBody()
  actorbody = tolua.cast(actorbody, "ActorBody")
  if actorbody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.actorView:detachActorBody(actorbody)
    else
      actorbody:detachUIModelView(self.actorView)
    end
  end
  if awardData.ShowItem ~= nil then
    if type(awardData.ShowItem) == "table" then
      actorbody = UIActorBodyManager:getAvatarBody(actorViewDef.actorBodyID, false)
      if actorbody then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          self.actorView:attachActorBody(actorbody, 0, false)
        else
          actorbody:attachUIModelView(self.actorView, 0, false)
        end
        actorbody:setScale(actorViewDef.actorScale1)
      end
      local param = {
        id = awardData.ShowItem,
        body = actorbody,
        actorView = self.actorView,
        isUse = true
      }
      GetInst("AvatarBodyManager"):AddSkinPart(param)
      self.skinName:SetText(GetS(70559))
    elseif type(awardData.ShowItem) == "number" then
      local skinDef = GetInst("ShopDataManager"):GetSkinDefById(awardData.ShowItem)
      if skinDef then
        self.skinName:SetText(skinDef.Name)
      end
      actorbody = UIActorBodyManager:getSkinBody(awardData.ShowItem, false)
      if actorbody then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          self.actorView:attachActorBody(actorbody, 0, false)
        else
          actorbody:attachUIModelView(self.actorView, 0, false)
        end
        actorbody:setScale(actorViewDef.actorScale)
      end
      self:InitActorView()
    end
  end
end

function ShopFirstRechargeView:ShowView(showtype, awardData, charge_status)
  self:ShowActorView(awardData)
  self:ShowFirstRechargeUI(showtype, charge_status, awardData)
  self:ShowAward(showtype, awardData)
end

function ShopFirstRechargeView:ShowFirstRechargeUI(showtype, charge_status, awardData)
  local cur_charge_status
  local showItem = awardData.ShowItem
  if showtype == self.define.showtype.first.id then
    for i = 1, self.define.renewAmountNum do
      self.renewAmountLimitBg[i]:Hide()
    end
    self.skinNameBg:SetTexture("ui/mobile/texture0/bigtex/img_name.png")
    self.rechargeMoney:Hide()
    self.rechargeMoneyTis:Hide()
    self.awardParent:SetPoint("topright", "ShopFirstRechargeBg", "topright", -158, 333)
    for i = 1, self.define.showtype.awardCount do
      self.awardItemBG[i]:SetTexture(self.define.showtype.first.awardItemBg)
      local nameColor = self.define.showtype.first.itemColor
      self.awardItemName[i]:SetTextColor(nameColor[1], nameColor[2], nameColor[3])
    end
    self.rechargeBG:SetTexture(self.define.showtype.first.texturePath)
    self.rechargeBtn:SetPoint("topleft", "ShopFirstRechargeBg", "topleft", 527, 477)
    self.getAwardBtn:SetPoint("topleft", "ShopFirstRechargeBg", "topleft", 527, 477)
    self.gotAward:SetPoint("topleft", "ShopFirstRechargeBg", "topleft", 527, 477)
    cur_charge_status = charge_status.first_charge_status or 0
    local reportdata
    if showItem and type(showItem) == "table" then
      local val = ""
      for key, value in pairs(showItem) do
        val = val .. value .. ","
      end
      reportdata = val
    elseif type(showItem) == "number" then
      reportdata = showItem
    end
    standReportEvent("9908", "FIRSTPAYREWARD_TOP", "-", "view", {standby1 = reportdata})
    standReportEvent("9908", "FIRSTPAYREWARD_TOP", "Close", "view")
  elseif showtype == self.define.showtype.second.id then
    self.skinNameBg:SetTexture("ui/mobile/texture0/bigtex/img_name_2.png")
    self.rechargeMoney:Show()
    self.rechargeMoneyTis:Show()
    self.awardParent:SetPoint("topright", "ShopFirstRechargeBg", "topright", -150, 313)
    self:ShowLimitAmount()
    for i = 1, self.define.showtype.awardCount do
      self.awardItemBG[i]:SetTexture(self.define.showtype.second.awardItemBg)
      local nameColor = self.define.showtype.second.itemColor
      self.awardItemName[i]:SetTextColor(nameColor[1], nameColor[2], nameColor[3])
    end
    self.rechargeBG:SetTexture(self.define.showtype.second.texturePath)
    self.rechargeBtn:SetPoint("topleft", "ShopFirstRechargeBg", "topleft", 518, 479)
    self.getAwardBtn:SetPoint("topleft", "ShopFirstRechargeBg", "topleft", 518, 479)
    self.gotAward:SetPoint("topleft", "ShopFirstRechargeBg", "topleft", 518, 479)
    cur_charge_status = charge_status.second_charge_status or 0
    if charge_status.amount >= self.define.renewAmountlimit then
      charge_status.amount = self.define.renewAmountlimit
    end
    self.rechargeMoney:SetText(GetS(70552, charge_status.amount, self.define.renewAmountlimit))
    local reportdata
    if showItem and type(showItem) == "table" then
      local val = ""
      for key, value in pairs(showItem) do
        val = val .. value .. ","
      end
      reportdata = val
    elseif type(showItem) == "number" then
      reportdata = showItem
    end
    standReportEvent("9909", "PAYREWARDAGAIN_TOP", "-", "view", {
      standby1 = reportdata,
      standby2 = string.format("%d/%d", charge_status.amount, self.define.renewAmountlimit)
    })
    standReportEvent("9909", "PAYREWARDAGAIN_TOP", "Close", "view")
  end
  if cur_charge_status == 0 then
    self.rechargeBtn:Show()
    self.getAwardBtn:Hide()
    self.gotAward:Hide()
    if showtype == self.define.showtype.first.id then
      standReportEvent("9908", "FIRSTPAYREWARD_TOP", "RechargeImmediately", "view")
    elseif showtype == self.define.showtype.second.id then
      standReportEvent("9909", "PAYREWARDAGAIN_TOP", "RechargeImmediately", "view")
    end
  elseif cur_charge_status == 1 then
    self.rechargeBtn:Hide()
    self.getAwardBtn:Show()
    self.gotAward:Hide()
    local reportdata
    local awardItems = awardData.items
    if awardItems and type(awardItems) == "table" then
      local val = ""
      for key, value in pairs(awardItems) do
        local itemID = value[1] or 0
        val = val .. itemID .. ","
      end
      reportdata = val
    elseif type(awardItems) == "number" then
      reportdata = awardItems
    end
    if showtype == self.define.showtype.first.id then
      standReportEvent("9908", "FIRSTPAYREWARD_TOP", "ReceiveReward", "view", {standby1 = reportdata})
    elseif showtype == self.define.showtype.second.id then
      standReportEvent("9909", "PAYREWARDAGAIN_TOP", "ReceiveReward", "view", {standby1 = reportdata})
    end
  elseif cur_charge_status == 2 then
    self.gotAward:Show()
    self.rechargeBtn:Hide()
    self.getAwardBtn:Hide()
    if showtype == self.define.showtype.first.id then
      standReportEvent("9908", "FIRSTPAYREWARD_TOP", "Received", "view")
    elseif showtype == self.define.showtype.second.id then
      standReportEvent("9909", "PAYREWARDAGAIN_TOP", "Received", "view")
    end
  end
end

function ShopFirstRechargeView:ShowAward(showtype, awardData)
  local award = awardData.items
  if award ~= nil and next(award) then
    local index = 1
    for k, v in pairs(award) do
      local itemID = v[1] or 0
      local itemNum = v[2] or 0
      SetItemIcon(self.awardItemIcon[index], itemID)
      self.awardItem[index]:SetClientID(itemID)
      local itemDef = DefMgr:getItemDef(itemID)
      if itemDef then
        if tonumber(itemNum) == 1 then
          self.awardItemName[index]:SetText(itemDef.Name)
        else
          self.awardItemName[index]:SetText(itemDef.Name .. " x" .. itemNum)
        end
      end
      if showtype == self.define.showtype.first.id then
        standReportEvent("9908", "FIRSTPAYREWARD_TOP", "RewardButton", "view", {slot = index, standby1 = itemID})
      elseif showtype == self.define.showtype.second.id then
        standReportEvent("9909", "PAYREWARDAGAIN_TOP", "RewardButton", "view", {slot = index, standby1 = itemID})
      end
      index = index + 1
    end
    for i = 1, self.define.showtype.awardCount do
      if i < index then
        self.awardItem[i]:Show()
      else
        self.awardItem[i]:Hide()
      end
    end
  end
end

function ShopFirstRechargeView:UpdateBtnStatus(showtype, charge_status)
  local cur_charge_status
  if showtype == self.define.showtype.first.id then
    cur_charge_status = charge_status.first_charge_status or 0
  elseif showtype == self.define.showtype.second.id then
    cur_charge_status = charge_status.second_charge_status or 0
  end
  if cur_charge_status == 0 then
    self.rechargeBtn:Show()
    self.getAwardBtn:Hide()
    self.gotAward:Hide()
  elseif cur_charge_status == 1 then
    self.rechargeBtn:Hide()
    self.getAwardBtn:Show()
    self.gotAward:Hide()
  elseif cur_charge_status == 2 then
    self.gotAward:Show()
    self.rechargeBtn:Hide()
    self.getAwardBtn:Hide()
    if showtype == self.define.showtype.first.id then
      standReportEvent("9908", "FIRSTPAYREWARD_TOP", "Received", "view")
    elseif showtype == self.define.showtype.second.id then
      standReportEvent("9909", "PAYREWARDAGAIN_TOP", "Received", "view")
    end
  end
end

function ShopFirstRechargeView:ShowLimitAmount()
  local limittab = {}
  local leftval = 0
  local val1 = math.modf(self.define.renewAmountlimit / 100)
  leftval = self.define.renewAmountlimit - val1 * 100
  local val2 = math.modf(leftval / 10)
  local val3 = leftval - val2 * 10
  table.insert(limittab, val1)
  table.insert(limittab, val2)
  table.insert(limittab, val3)
  for i = 1, self.define.renewAmountNum do
    if i <= #limittab then
      self.renewAmountLimitBg[i]:Show()
      self.renewAmountLimitBg[i]:SetTexture("ui/mobile/texture0/bigtex/img_recharge_" .. limittab[i] .. ".png")
    else
      self.renewAmountLimitBg[i]:Hide()
    end
  end
end
