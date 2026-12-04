local noviceWelfareView = Class("noviceWelfareView", ClassList.UIBaseView)

function noviceWelfareView:Create(param)
  return ClassList.noviceWelfareView.new(param)
end

function noviceWelfareView:Init()
  self.title = getglobal("noviceWelfareTitleFrameName")
  self.actTime = getglobal("noviceWelfareTitleFrameTime")
  self:InitTabBtn()
  self:InitLimitDiscount()
end

function noviceWelfareView:InitTabBtn()
  self.tabBtnGroup = {}
  self.tabBtnChecked = {}
  self.tabBtnNormal = {}
  self.tabBtnName = {}
  self.tabBtnTag = {}
  self.tabBtnTagName = {}
  for i = 1, self.define.tabCount do
    local tabBtn = getglobal("noviceWelfareTabstab" .. i)
    local tabChecked = self:GetChild("CheckBkg", tabBtn)
    local tabNormal = self:GetChild("Bkg", tabBtn)
    local tabName = self:GetChild("Name", tabBtn)
    local tabTagName = self:GetChild("TagName", tabBtn)
    local tabTag = self:GetChild("Tag", tabBtn)
    table.insert(self.tabBtnGroup, tabBtn)
    table.insert(self.tabBtnChecked, tabChecked)
    table.insert(self.tabBtnNormal, tabNormal)
    table.insert(self.tabBtnName, tabName)
    table.insert(self.tabBtnTag, tabTag)
    table.insert(self.tabBtnTagName, tabTagName)
  end
end

function noviceWelfareView:InitLimitDiscount()
  self.limitDuscount = getglobal("noviceWelfareLimitDiscount")
  self.limitSkin = getglobal("noviceWelfareLimitDiscountSkin")
  self.skinModelView = {}
  for i = 1, self.define.maxSkinCount do
    local actorItem = self:GetChild("Item" .. i, self.limitSkin)
    local actorView = self:GetChild("ActorView", actorItem)
    table.insert(self.skinModelView, actorView)
  end
end

function noviceWelfareView:IsNovice()
  local isnovice = 0
  if MiniLobby_IsNoviceWelfare then
    isnovice = MiniLobby_IsNoviceWelfare()
  end
  return isnovice
end

function noviceWelfareView:ShowTitle(data)
  local isnovice = self:IsNovice()
  if isnovice == 1 then
    if data.title_all then
      self.title:SetText(GetS(data.title_all))
    end
  elseif isnovice == 2 and data.title then
    self.title:SetText(GetS(data.title))
  end
end

function noviceWelfareView:GetTodayTimeStamp(curTime)
  local cDateCurrectTime = os.date("*t", curTime)
  local cDateTodayTime = os.time({
    year = cDateCurrectTime.year,
    month = cDateCurrectTime.month,
    day = cDateCurrectTime.day,
    hour = 0,
    min = 0,
    sec = 0
  })
  return cDateTodayTime
end

function noviceWelfareView:ShowTime(data)
  local day = 0
  local HOUR24 = 86400
  local HOUR8 = 28800
  local endTime = 0
  local startTime = 0
  local isnovice = self:IsNovice()
  local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
  if isnovice == 1 then
    startTime = self:GetTodayTimeStamp(MiniLobby_NoviceWelfare_GetStartTime())
  elseif isnovice == 2 then
    startTime = self:GetTodayTimeStamp(createTime)
  end
  endTime = startTime + MiniLobby_NoviceWelfare_GetDays() * HOUR24
  local curTime = AccountManager:getSvrTime()
  local leftTime = endTime - curTime
  if HOUR24 < leftTime then
    day = math.floor(leftTime / HOUR24)
  end
  leftTime = leftTime - day * HOUR24
  leftTime = leftTime - HOUR8
  if leftTime < 0 then
    leftTime = leftTime + HOUR24
  end
  local formatTime = os.date("%H:%M:%S", leftTime)
  if formatTime then
    local showTxt = GetS(9009, day) .. " " .. formatTime
    self.actTime:SetText(GetS(data.lasttingtime, showTxt))
  end
end

function noviceWelfareView:IniteTabBtn(data)
  for i = 1, self.define.tabCount do
    local name, tagName, tag
    name = self.tabBtnName[i]
    tagName = self.tabBtnTagName[i]
    tag = self.tabBtnTag[i]
    if i == 1 then
      if data.tag_title then
        name:SetText(GetS(data.tag_title))
      end
      if data.tag then
        if data.tag == 1 then
          tag:Show()
          tagName:Show()
          tagName:SetText(GetS(71035))
        elseif data.tag == 2 then
          tag:Show()
          tagName:Show()
          tagName:SetText(GetS(71036))
        else
          tag:Hide()
          tagName:Hide()
        end
      end
    end
  end
end

function noviceWelfareView:UpdateTabBtnState(index)
  for i = 1, self.define.tabCount do
    local normal, checked
    normal = self.tabBtnNormal[i]
    checked = self.tabBtnChecked[i]
    if i == index then
      normal:Hide()
      checked:Show()
    else
      normal:Show()
      checked:Hide()
    end
  end
end

function noviceWelfareView:UpdateContent(tabIndex, data)
  standReportEvent("2102", "LIMITED_DISCOUNT", "-", "view")
  if tabIndex == 1 and data then
    self.limitDuscount:Show()
    local skinData = data.skin_discount
    if skinData then
      standReportEvent("2102", "LIMITED_DISCOUNT", "WelfarePit", "view", {
        cid = tostring(1),
        ctype = tostring(0)
      })
      self:UpdateItemGroupItem(self.limitSkin, skinData, 1, data.content1)
    end
  else
    self.limitDuscount:Hide()
  end
end

function noviceWelfareView:UpdateItemGroupItem(content, data, discountType, contentID)
  local title = self:GetChild("Title", self.limitSkin)
  local moreBtn = self:GetChild("MoreBtn", content)
  if discountType == 1 and contentID then
    title:SetText(GetS(contentID))
  end
  local newSkinData = {}
  local isnovice = self:IsNovice()
  local startTime = 0
  local endTime = 0
  local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
  if isnovice == 1 then
    startTime = self:GetTodayTimeStamp(data.start_time)
  elseif isnovice == 2 then
    startTime = self:GetTodayTimeStamp(createTime)
  end
  local curTime = AccountManager:getSvrTime()
  for i = 1, #data do
    endTime = startTime + data[i][3] * 86400
    local leftTime = endTime - curTime
    if 0 < leftTime then
      table.insert(newSkinData, data[i])
    end
  end
  local num = #newSkinData or 0
  for i = 1, self.define.maxSkinCount do
    local actorItem = self:GetChild("Item" .. i, content)
    if i <= num then
      actorItem:Show()
      self:UpdateActorItem(actorItem, newSkinData[i], i, discountType)
    else
      actorItem:Hide()
    end
  end
  if 4 <= num then
    moreBtn:Show()
    standReportEvent("2102", "LIMITED_DISCOUNT", "More", "view", {cid = "1", ctype = "0"})
  else
    moreBtn:Hide()
  end
end

function noviceWelfareView:UpdateActorItem(item, data, index, discountType)
  local actorViewDef = self.define.actorView
  local actorName = self:GetChild("Name", item)
  local buyBtn = self:GetChild("BuyBtn", item)
  local ownerBtn = self:GetChild("OwnerBtn", item)
  local buyBtnCost = self:GetChild("OriginalCost", buyBtn)
  local buyBtnLine = self:GetChild("Line", buyBtn)
  local buyBtnDiscountCost = self:GetChild("DiscountCost", buyBtn)
  local discountText = self:GetChild("Discount", item)
  local discountIcon = self:GetChild("DiscountIcon", item)
  local actor = self.skinModelView[index]:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.skinModelView[index]:detachActorBody(actor)
    else
      actor:detachUIModelView(self.skinModelView[index])
    end
    actor = nil
  end
  self.skinModelView[index]:setCameraWidthFov(actorViewDef.cameraWidthFov)
  self.skinModelView[index]:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  self.skinModelView[index]:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
  if discountType == 1 then
    local skinTime = AccountManager:getAccountData():getSkinTime(data[1])
    local skinDef = RoleSkinCsv:get(data[1])
    if skinTime == 0 then
      buyBtn:Show()
      discountText:Show()
      discountIcon:Show()
      standReportEvent("2102", "LIMITED_DISCOUNT", "PayButton", "view", {
        cid = "1",
        ctype = "0",
        slot = tostring(index),
        standby1 = tostring(skinDef.Price[2]),
        standby2 = tostring(data[2])
      })
      if skinDef then
        buyBtnCost:SetText(skinDef.Price[2])
      end
      buyBtnDiscountCost:SetText(data[2])
      buyBtnLine:SetBlendAlpha(0.3)
      buyBtnCost:SetBlendAlpha(0.3)
      ownerBtn:Hide()
    else
      buyBtn:Hide()
      ownerBtn:Show()
      discountText:Hide()
      discountIcon:Hide()
      standReportEvent("2102", "LIMITED_DISCOUNT", "Already", "view", {
        cid = "1",
        ctype = "0",
        slot = tostring(index),
        standby1 = tostring(data[1])
      })
    end
    actor = UIActorBodyManager:getSkinBody(data[1], false)
    if actor then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        self.skinModelView[index]:attachActorBody(actor, 0, false)
      else
        actor:attachUIModelView(self.skinModelView[index], 0, false)
      end
      actor:setScale(actorViewDef.actorScale)
      if skinDef then
        actorName:SetText(skinDef.Name)
      end
    end
    local discountRate = tonumber(data[2]) / tonumber(skinDef.Price[2]) * 10
    discountText:SetText(GetS(3523, string.format("%0.1f", discountRate)))
    standReportEvent("2102", "LIMITED_DISCOUNT", "Exhibition", "view", {
      cid = "1",
      ctype = "0",
      slot = tostring(index),
      standby1 = tostring(data[1])
    })
  else
  end
end

function noviceWelfareView:DetachUIModelView()
  for i = 1, self.define.maxSkinCount do
    local actor = self.skinModelView[i]:getActorBody()
    actor = tolua.cast(actor, "ActorBody")
    if actor then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        self.skinModelView[i]:detachActorBody(actor)
      else
        actor:detachUIModelView(self.skinModelView[i])
      end
    end
  end
end

function noviceWelfareView:UpdateSkinItemBtnState(index, skinid)
  local actorItem = self:GetChild("Item" .. index, self.limitSkin)
  local buyBtn = self:GetChild("BuyBtn", actorItem)
  local ownerBtn = self:GetChild("OwnerBtn", actorItem)
  local discountText = self:GetChild("Discount", actorItem)
  local discountIcon = self:GetChild("DiscountIcon", actorItem)
  local skinTime = AccountManager:getAccountData():getSkinTime(skinid)
  if skinTime == 0 then
    buyBtn:Show()
    ownerBtn:Hide()
    discountText:Show()
    discountIcon:Show()
  else
    buyBtn:Hide()
    ownerBtn:Show()
    discountText:Hide()
    discountIcon:Hide()
  end
end
