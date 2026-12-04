local ShopAdvertView = Class("ShopAdvertView", ClassList.UIBaseView)

function ShopAdvertView:Create(param)
  return ClassList.ShopAdvertView.new(param)
end

function ShopAdvertView:Init()
  self.advertView = getglobal("ShopAdvert")
  self.playAdBtn = getglobal("ShopAdvertPage1ActorPlayAdBtn")
  self.watchAdNum = self:GetChild("WatchAdNum", self.playAdBtn)
  self.playAdBtn:setUpdateTime(0.05)
  self.miniPoint = getglobal("ShopAdvertPage1PartViewTopPointText")
  self.actorView = getglobal("ShopAdvertPage1ActorPanelView")
  self.partView = getglobal("ShopAdvertPage1PartViewSliding")
  self.partListView = getglobal("ShopAdvertPage1PartViewListView")
  self.updatePartTime = getglobal("ShopAdvertPage1PartViewTopLabTime")
  self.msgbox = getglobal("MiniPointMsgboxFrame")
  self.playAdBtn1 = getglobal("MiniPointMsgboxFrameGetPointBtn")
  self.playAdNumTxt = getglobal("MiniPointMsgboxFrameReward")
  self.playAdFinger = getglobal("ShopAdvertPage1ActorPlayAdBtnFinger1")
  self.UpIcon = getglobal("ShopAdvertPage1ActorPlayAdBtnUpIcon")
  self.adBtnIconBg = getglobal("ShopAdvertPage1ActorPlayAdBtnIconBg")
  self.adBtnLight = getglobal("ShopAdvertPage1ActorPlayAdBtnLight")
  self.welfarelotteryBtn = getglobal("ShopAdvertBtn2")
  self.expendAwardBtn = getglobal("ShopAdvertPage1ActorConsumeGiftBtn")
end

function ShopAdvertView:InitActor(param)
  self.actorType = 1
  self.goodData = null
  self.actorId = param.actorId
  self.customActor = param
  self.actor = UIActorBodyManager:getAvatarBody(param.actorId, false)
  self.actor:setBodyType(param.actorBodyType)
  self.actor:setScale(param.actorScale)
  self.actor:addAnimModel(param.actorAnimType)
  self.actor:playAnimBySeqId(param.actorAnimId)
  self.actor:addAvatarPartModel(param.actorDefaultSkin[1].partId, param.actorDefaultSkin[1].partType)
  self.actor:addAvatarPartModel(param.actorDefaultSkin[2].partId, param.actorDefaultSkin[2].partType)
  self.actor:addAvatarPartModel(param.actorDefaultSkin[3].partId, param.actorDefaultSkin[3].partType)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.actorView:attachActorBody(self.actor, 0, false)
  else
    self.actor:attachUIModelView(self.actorView, 0, false)
  end
  self.actorView:setCameraWidthFov(param.cameraWidthFov)
  self.actorView:setCameraLookAt(param.cameraLookAt[1], param.cameraLookAt[2], param.cameraLookAt[3], param.cameraLookAt[4], param.cameraLookAt[5], param.cameraLookAt[6])
  self.actorView:setActorPosition(param.actorPosition[1], param.actorPosition[2], param.actorPosition[3])
  self.actorView:setRotateAngle(param.actorRotateAngle)
end

function ShopAdvertView:GetActorView()
  return self.actorView
end

function ShopAdvertView:GetActor()
  return self.actor
end

function ShopAdvertView:PlayAnim(animId)
  self.actor:playAnimBySeqId(animId)
end

function ShopAdvertView:StopAnim(animId)
  self.actor:stopAnimBySeqId(animId)
end

function ShopAdvertView:InitTopTabPosition()
  table.sort(self.define.tabs, function(a, b)
    return a.index < b.index
  end)
  for i = 1, #self.define.tabs do
    local btn = getglobal("ShopAdvertBtn" .. i)
    btn:SetText(GetS(self.define.tabs[i].nameID))
  end
end

function ShopAdvertView:InitPartTab(partTabDta)
  local y = partTabDta.offsetY
  for i = 1, #partTabDta.partTypes do
    local aPartType = partTabDta.partTypes[i]
    local aPartBtn = self:GetChild("Btn" .. i, self.partView)
    local aPartName = self:GetChild("Name", aPartBtn)
    local aPartIcon = self:GetChild("Icon", aPartBtn)
    local aPartCheckedIcon = self:GetChild("CheckedIcon", aPartBtn)
    aPartName:SetText(GetS(aPartType.nameID))
    aPartIcon:SetTexUV(aPartType.icon)
    aPartCheckedIcon:SetTexUV(aPartType.icon)
    if aPartType.bHide == true then
      aPartBtn:Hide()
    else
      if partTabDta.selectTabIndex == self.define.shopPartType.skin then
        standReportEvent("22", "SHOP_WELFARE_SHOP", "DressTab", "view")
      elseif partTabDta.selectTabIndex == self.define.shopPartType.custom then
        standReportEvent("22", "SHOP_WELFARE_SHOP", "AvatarTab", "view")
      elseif partTabDta.selectTabIndex == self.define.shopPartType.mount then
        standReportEvent("22", "SHOP_WELFARE_SHOP", "MountTab", "view")
      elseif partTabDta.selectTabIndex == self.define.shopPartType.role then
        standReportEvent("22", "SHOP_WELFARE_SHOP", "RoleTab", "view")
      elseif partTabDta.selectTabIndex == self.define.shopPartType.prop then
        standReportEvent("22", "SHOP_WELFARE_SHOP", "PronTab", "view")
      end
      aPartBtn:SetPoint("topright", "ShopAdvertPage1PartViewSlidingPlane", "topright", partTabDta.offsetX, y)
      y = y + partTabDta.tabHeight
    end
  end
end

function ShopAdvertView:SelectPartTab(partViewData)
  if partViewData then
    for i = 1, #partViewData.partTypes do
      local aPartType = partViewData.partTypes[i]
      local aPartBtn = self:GetChild("Btn" .. i, self.partView)
      local aPartName = self:GetChild("Name", aPartBtn)
      local aPartIcon = self:GetChild("Icon", aPartBtn)
      local aPartCheckedIcon = self:GetChild("CheckedIcon", aPartBtn)
      local aPartNormal = self:GetChild("Normal", aPartBtn)
      local aPartChecked = self:GetChild("Checked", aPartBtn)
      if i == partViewData.selectTabIndex then
        aPartName:Show()
        aPartIcon:Hide()
        aPartCheckedIcon:Show()
        aPartNormal:Hide()
        aPartChecked:Show()
        if i == self.define.shopPartType.skin then
          standReportEvent("22", "SHOP_WELFARE_SHOP", "DressTab", "click")
        elseif i == self.define.shopPartType.custom then
          standReportEvent("22", "SHOP_WELFARE_SHOP", "AvatarTab", "click")
        elseif i == self.define.shopPartType.mount then
          standReportEvent("22", "SHOP_WELFARE_SHOP", "MountTab", "click")
        elseif i == self.define.shopPartType.role then
          standReportEvent("22", "SHOP_WELFARE_SHOP", "RoleTab", "click")
        elseif i == self.define.shopPartType.prop then
          standReportEvent("22", "SHOP_WELFARE_SHOP", "PronTab", "click")
        end
      else
        aPartName:Hide()
        aPartIcon:Show()
        aPartCheckedIcon:Hide()
        aPartNormal:Show()
        aPartChecked:Hide()
      end
    end
  end
  self:RefreshPartListView(true)
end

function ShopAdvertView:UpdateMiniPoint(miniPoint)
  self.miniPoint:SetText(miniPoint)
end

function ShopAdvertView:RefreshPartListView(isStatic)
  local isStatic = isStatic or false
  local width = self.partListView:GetRealWidth2()
  local height = self.partListView:GetRealHeight2()
  self.partListView:initData(width, height, 0, 3, isStatic)
end

function ShopAdvertView:GetPartListView()
  return self.partListView
end

function ShopAdvertView:RefreshGuide(tipInfo)
  local curAdPos
  if IsAdUseNewLogic(26) then
    curAdPos = ad_data_new.getCanShowAdPosByMainId(26)
  else
    curAdPos = t_ad_data.getCanShowAdPosByList(tipInfo.newAdPos)
  end
  if curAdPos and tipInfo.playAdNum < tipInfo.playAdMaxNum then
    local now = getServerNow()
    local lastTimeAd = getkv(self.define.guide_key) or now
    local day = math.floor((now - lastTimeAd) / 86400)
    if now - lastTimeAd == 0 or 3 <= day then
      self.playAdFinger:Show()
      setkv(self.define.guide_key, now)
    else
      self.playAdFinger:Hide()
    end
  else
    self.playAdFinger:Hide()
  end
end

function ShopAdvertView:HideShownGuideFinger()
  if self.playAdFinger:IsShown() then
    setkv(self.define.guide_key, getServerNow())
    self.playAdFinger:Hide()
  end
end

function ShopAdvertView:UpdateAdTipInfo(tipInfo)
  local adNum_s = "(" .. tipInfo.playAdNum .. "/" .. tipInfo.playAdMaxNum .. ")"
  self.playAdNumTxt:SetText(adNum_s)
  standReportEvent("22", "SHOP_WELFARE_SHOP", "WatchAD", "view", {
    standby1 = tipInfo.playAdMaxNum,
    standby2 = tipInfo.playAdNum
  })
  local curAdPos, isAdCanShow = nil, false
  if IsAdUseNewLogic(26) then
    curAdPos = ad_data_new.getCanShowAdPosByMainId(26)
    isAdCanShow = ad_data_new.canShow(curAdPos, ad_data_new.GetAdInfoByPosId(curAdPos))
  else
    curAdPos = t_ad_data.getCanShowAdPosByList(tipInfo.newAdPos)
    isAdCanShow = t_ad_data.canShow(curAdPos)
  end
  if curAdPos and tipInfo.playAdNum < tipInfo.playAdMaxNum and isAdCanShow then
    if not self.define.playBtnisEnable and not self.playAdBtn:IsEnable() then
      if IsAdUseNewLogic(curAdPos) then
        local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(curAdPos)
        statisticsGameEventNew(1300, id or "", 43, "", "", "", GetCurrentCSRoomId())
        if AccountManager.ad_show then
          AccountManager:ad_show(curAdPos)
        end
        GetInst("AdService"):Ad_Show(curAdPos)
      else
        local curWatchADType, id = t_ad_data.getWatchADIDAndType(curAdPos)
        statisticsGameEventNew(1300, id or "", 43, "", "", "", GetCurrentCSRoomId())
        if AccountManager.ad_show then
          AccountManager:ad_show(curAdPos)
        end
      end
    end
    self.playAdBtn:Enable()
    self.playAdBtn1:Enable()
    self.define.playBtnisEnable = true
  else
    self.define.playBtnisEnable = false
    self.playAdBtn:Disable()
    self.playAdBtn1:Disable()
  end
  self.watchAdNum:SetText(GetS(70568, tipInfo.playAdNum .. "/" .. tipInfo.playAdMaxNum))
  if ns_minidian_lottery_config and ns_minidian_lottery_config.up_icon and check_apiid_ver_conditions(ns_minidian_lottery_config.up_icon) then
    self.UpIcon:Show()
  else
    self.UpIcon:Hide()
  end
end

function ShopAdvertView:UpdateTime(time)
  self.updatePartTime:SetText(time)
end

function ShopAdvertPage1PartViewListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopAdvert"):ListViewCellAtIndex(index)
end

function ShopAdvertPage1PartViewListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopAdvert"):NumberOfCellsInListView()
end

function ShopAdvertPage1PartViewListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopAdvert"):ListViewCellSizeForIndex(index)
end

function ShopAdvertPage1PartViewListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopAdvert"):UpdateCell(index)
end

function ShopAdvertPage1PartViewListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopAdvertView:ListViewCellAtIndex(index)
  local index = index + 1
  local cell, uiIndex = self.partListView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = self.partListView:GetName() .. "Cell" .. uiIndex
    local templateName = "ShopAdvertPartCell"
    local tableViewName = self.partListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  if uiIndex ~= 0 then
    local buyBtn = self:GetChild("Cell" .. uiIndex .. "BuyBtn", self.partListView)
    buyBtn:Show()
  end
  cell:Show()
  return cell
end

function ShopAdvertView:UpdateCell(tabIndex, index, partInfo, parts)
  local templateName = "ShopAdvertPartCell"
  local cell, uiIndex = self.partListView:dequeueCell(0, templateName)
  if not cell then
    local typeName = "Button"
    local itemName = self.partListView:GetName() .. "Cell" .. uiIndex
    local templateName = "ShopAdvertPartCell"
    local tableViewName = self.partListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  local icon = self:GetChild("Icon", cell)
  SetItemIcon(icon, partInfo.ItemID)
  local itemNum = 1
  local taGNum = self:GetChild("TagName", cell)
  if partInfo.Tag == 0 then
    taGNum:SetText(partInfo.Num .. GetS(6282))
    itemNum = partInfo.Num
  elseif partInfo.Tag == 1 then
    taGNum:SetText(GetS(30088))
  elseif partInfo.Tag == 2 then
    taGNum:SetText(GetS(30101))
  elseif partInfo.Tag == 3 then
    taGNum:SetText(GetS(30090))
  end
  local buyBtn = self:GetChild("BuyBtn", cell)
  local useBtn = self:GetChild("UseBtn", cell)
  local redDot = self:GetChild("RedDot", useBtn)
  if redDot then
    redDot:Hide()
  end
  local Cost = self:GetChild("Cost", buyBtn)
  Cost:SetText(partInfo.Cost)
  if tabIndex == 1 then
    local skinTime = AccountManager:getAccountData():getSkinTime(partInfo.Skin)
    if parts and partInfo.ItemID == parts.ItemID then
      self:UpdatePartCellUI(true, cell)
    elseif cell then
      self:UpdatePartCellUI(false, cell)
    end
    if skinTime == 0 and self.define.buyDoneSkinId ~= partInfo.Skin then
      buyBtn:Show()
      useBtn:Hide()
    else
      buyBtn:Hide()
      useBtn:Show()
    end
  elseif tabIndex == 2 then
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partInfo.Avatar)
    if partDef then
      local tryOnPartDef = parts[partDef.Part]
      if tryOnPartDef and tryOnPartDef.partDef and partDef.ModelID == tryOnPartDef.partDef.ModelID and tryOnPartDef.tag and tryOnPartDef.tag == partInfo.Tag then
        self:UpdatePartCellUI(true, cell)
      elseif cell then
        self:UpdatePartCellUI(false, cell)
      end
      if partDef.ownedTime ~= -1 then
        buyBtn:Show()
        useBtn:Hide()
      else
        buyBtn:Hide()
        useBtn:Show()
      end
    end
  else
    buyBtn:Show()
    useBtn:Hide()
    if parts and partInfo.ItemID == parts.ItemID then
      self:UpdatePartCellUI(true, cell)
    else
      self:UpdatePartCellUI(false, cell)
    end
  end
  local redTagBg = self:GetChild("TagBg", cell)
  redTagBg:SetTexUV("label_shop_num")
  cell:Show()
  local freeIcon = self:GetChild("FreeIcon", cell)
  freeIcon:Hide()
  local icon = self:GetChild("Icon", cell)
  icon:Show()
  return cell
end

function ShopAdvertView:TimeTick()
end

function ShopAdvertView:SwitchActor(type, param, partInfo)
  if self.actorType == type and type == 1 then
    return
  elseif self.actorType == type and type == 2 and param.ID == self.actorId then
    type = 1
    if self.goodData and partInfo and self.goodData.ItemID ~= partInfo.ItemID then
      type = 2
    end
  end
  self.goodData = partInfo
  if self.actorType then
    if self.actorType == 1 then
      local actor = UIActorBodyManager:getAvatarBody(self.customActor.actorId, false)
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        self.actorView:detachActorBody(actor)
      else
        actor:detachUIModelView(self.actorView)
      end
    else
      local actor = UIActorBodyManager:getSkinBody(self.actorId, false)
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        self.actorView:detachActorBody(actor)
      else
        actor:detachUIModelView(self.actorView)
      end
    end
  end
  self.actorType = type
  if type == 1 then
    self.actor = UIActorBodyManager:getAvatarBody(self.customActor.actorId, false)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.actorView:attachActorBody(self.actor, 0, false)
    else
      self.actor:attachUIModelView(self.actorView, 0, false)
    end
    self.actor:setScale(1.2)
  elseif type == 2 then
    self.actorId = param.ID
    self.skinActor = param
    self.actor = UIActorBodyManager:getSkinBody(param.ID, false)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.actorView:attachActorBody(self.actor, 0, false)
    else
      self.actor:attachUIModelView(self.actorView, 0, false)
    end
    self.actor:setScale(1.4)
  end
end

function ShopAdvertView:UpdateActor()
  if self.actorType == 1 then
    self.actor:setScale(1.2)
  elseif self.actorType == 2 then
    self.actor:setScale(1.4)
  end
end

function ShopAdvertView:UpdatePartCellUI(selcet, cell)
  local check = self:GetChild("Check", cell)
  local useBtn = self:GetChild("UseBtn", cell)
  if selcet then
    self:GetChild("Name", useBtn):SetText(GetS(3018))
    self:GetChild("Name", useBtn):SetTextColor(54, 53, 53)
    self:GetChild("Bg", useBtn):SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    self:GetChild("Bg", useBtn):SetTexUV("btn_middle_empty")
    check:Show()
  else
    self:GetChild("Name", useBtn):SetText(GetS(9283))
    self:GetChild("Name", useBtn):SetTextColor(51, 55, 55)
    self:GetChild("Bg", useBtn):SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    self:GetChild("Bg", useBtn):SetTexUV("btn_middle_blue")
    check:Hide()
  end
end

function ShopAdvertView:DetachAllActor()
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.actorView:detachActorBody(self.actor)
  else
    self.actor:detachUIModelView(self.actorView)
  end
end

function ShopAdvertView:AttachAllActor()
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.actorView:attachActorBody(self.actor, 0, false)
  else
    self.actor:attachUIModelView(self.actorView, 0, false)
  end
end

function ShopAdvertView:ShowMsgbox(Cost, itemID, itemDes, miniPoint)
  self:GetChild("Name", self.msgbox):SetText(GetS(30115, Cost))
  local icon = self:GetChild("Icon", self.msgbox)
  SetItemIcon(icon, itemID)
  local iconName = self:GetChild("IconName", self.msgbox)
  iconName:SetText(itemDes)
  if miniPoint < Cost then
    self:GetChild("GetBtnIcon", self.msgbox):Show()
    self:GetChild("GetBtnText", self.msgbox):SetText("#cf62d2d" .. miniPoint .. "#n/" .. Cost .. "")
  else
    self:GetChild("GetBtnIcon", self.msgbox):Hide()
    self:GetChild("GetBtnText", self.msgbox):SetText(GetS(3010))
  end
  self.msgbox:Show()
  local data = GetInst("UIManager"):GetCtrl("ShopAdvert"):GetAdInfo()
  local taskCurCount = data.playAdNum
  local taskTotalCount = data.playAdMaxNum
  standReportEvent("22", "SHOP_WELFARE_BUYCONFIRM", "-", "view")
  standReportEvent("22", "SHOP_WELFARE_BUYCONFIRM", "GetMiniPiont", "view", {standby1 = taskCurCount, standby2 = taskTotalCount})
  standReportEvent("22", "SHOP_WELFARE_BUYCONFIRM", "BuyComfirm", "view")
  standReportEvent("22", "SHOP_WELFARE_BUYCONFIRM", "Close", "view")
end

function ShopAdvertView:HideMsgbox()
  self.msgbox:Hide()
end

function ShopAdvertView:UpdateMsgboxBtnText(Cost, miniPoint)
  if getglobal("MiniPointMsgboxFrameGetBtnText"):IsShown() and Cost then
    if Cost <= miniPoint then
      getglobal("MiniPointMsgboxFrameGetBtnText"):SetText("#c373633" .. miniPoint .. "#n/" .. Cost .. "")
    else
      getglobal("MiniPointMsgboxFrameGetBtnText"):SetText("#cf62d2d" .. miniPoint .. "#n/" .. Cost .. "")
    end
  end
end

function ShopAdvertView:UpdateFreeBagCell(redTag)
  local templateName = "ShopAdvertPartCell"
  local cell, uiIndex = self.partListView:dequeueCell(0, templateName)
  if not cell then
    local typeName = "Button"
    local itemName = self.partListView:GetName() .. "Cell" .. uiIndex
    local templateName = "ShopAdvertPartCell"
    local tableViewName = self.partListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  local buyBtn = self:GetChild("BuyBtn", cell)
  local useBtn = self:GetChild("UseBtn", cell)
  buyBtn:Hide()
  useBtn:Show()
  if redTag then
    self:GetChild("RedDot", useBtn):Show()
  else
    self:GetChild("RedDot", useBtn):Hide()
  end
  local redTagBg = self:GetChild("TagBg", cell)
  redTagBg:SetTexUV("label_shop_red")
  local bgText = self:GetChild("TagName", cell)
  bgText:SetText(GetS(362))
  local freeIcon = self:GetChild("FreeIcon", cell)
  freeIcon:Show()
  local icon = self:GetChild("Icon", cell)
  icon:Hide()
  self:GetChild("Bg", useBtn):SetTexUV("btn_middle_yellow")
  self:GetChild("Name", useBtn):SetText(GetS(362))
  return cell
end

function ShopAdvertView:UpdateTab(curTabType)
  for i = 1, #self.define.tabs do
    local btn, name, normal, checked
    btn = self:GetChild("Btn" .. i, self.root)
    name = self:GetChild("Name", btn)
    normal = self:GetChild("Normal", btn)
    checked = self:GetChild("Checked", btn)
    name:SetText(GetS(self.define.tabs[i].nameID))
    if i == curTabType then
      normal:Hide()
      checked:Show()
      name:SetTextColor(self.define.tabs[i].cColor[1], self.define.tabs[i].cColor[2], self.define.tabs[i].cColor[3])
    else
      normal:Show()
      checked:Hide()
      name:SetTextColor(self.define.tabs[i].nColor[1], self.define.tabs[i].nColor[2], self.define.tabs[i].nColor[3])
    end
  end
end

function ShopAdvertView:HidePage(tabType)
  local page = self:GetChild("Page" .. tabType, self.root)
  if page then
    page:Hide()
  end
end

function ShopAdvertView:ShowWelfareShopPage()
  self:ShowPage(1)
end

function ShopAdvertView:ShowPage(tabType)
  local page = self:GetChild("Page" .. tabType, self.root)
  if page then
    page:Show()
  end
end

function ShopAdvertView:ShowTabRedTag(bShow)
  local redTagFrame = self:GetChild("RedFrame0", self.root)
  if redTagFrame then
    if bShow == true then
      redTagFrame:Show()
    else
      redTagFrame:Hide()
    end
  end
end

function ShopAdvertView:ShowLotteryBtnRedTag(bShow)
  local RedFrame = self:GetChild("RedFrame", self.root)
  if RedFrame then
    if bShow == true then
      RedFrame:Show()
    else
      RedFrame:Hide()
    end
  end
end

function ShopAdvertView:ShowLotteryBtn(bShow)
end

function ShopAdvertView:InitTaskAwardPanel()
  local taskGiftBtnName = "ShopAdvertPage1ActorConsumeGiftBtn"
  self.consumeGiftBtn = getglobal(taskGiftBtnName)
  self.consumeGiftRedTag = self:GetChild("RedTag", self.consumeGiftBtn)
  self.consumeGiftRedTag:Hide()
  local btnDesc = self:GetChild("Text", self.consumeGiftBtn)
  local titleStr = ""
  local costType = GetInst("UIManager"):GetCtrl("ShopAdvert"):GetTaskAwardNeedCostType()
  if costType == self.define.taskType.MINI_POINT then
    titleStr = GetS(70576)
  elseif costType == self.define.taskType.WATCH_AD then
    titleStr = GetS(70577)
  end
  btnDesc:SetText(titleStr)
  self.taskAwardPanel = getglobal("ShopAdvertTaskAwardPanel")
  self.taskAwardPanel:SetPoint("topleft", taskGiftBtnName, "topright", 50, 0)
  local frameTitle = self:GetChild("Title", self.taskAwardPanel)
  frameTitle:SetText(titleStr)
  local MAX_AWARD_NUM = 5
  self.taskRefreshDesc = self:GetChild("RefreshTimeDesc", self.taskAwardPanel)
  local width = self.taskRefreshDesc:GetTextExtentWidth(self.taskRefreshDesc:GetText())
  self.taskRefreshDesc:SetWidth(width)
  self.taskRefreshTime = self:GetChild("RefreshTime", self.taskAwardPanel)
  self.qualityIconBgName = {
    "img_icon_custom_gold",
    "img_icon_custom_b",
    "img_icon_custom_v",
    "img_icon_custom_g"
  }
  self.taskAwardItems = {}
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdvert")
  for i = 1, MAX_AWARD_NUM do
    local item = self:GetChild("TaskItem" .. i, self.taskAwardPanel)
    item:Hide()
    self.taskAwardItems[i] = item
    local data = ctrl:GetTaskAwardProgressData(i)
    if data then
      local awardid = data.awardid
      local awardDef = ctrl:GetTaskAwardDataByID(awardid)
      if awardDef then
        item:Show()
        local itemId = awardDef.itemId or 1
        local itemLv = awardDef.level
        local iconBg = self:GetChild("IconBg", item)
        local icon = self:GetChild("Icon", item)
        local light = self:GetChild("Light", item)
        local desc = self:GetChild("TaskCostDesc", item)
        local cost = self:GetChild("TaskCost", item)
        local alreadyGetDesc = self:GetChild("AlreadGetDesc", item)
        local btnGet = self:GetChild("AwardGet", item)
        local awardIconBtn = self:GetChild("AwardItemBtn", item)
        btnGet:SetClientID(i)
        desc:SetText("")
        cost:SetText("")
        alreadyGetDesc:Hide()
        icon:SetGray(true)
        btnGet:Hide()
        SetItemIcon(icon, itemId)
        awardIconBtn:SetClientID(i)
        awardIconBtn:SetClientUserData(0, itemId)
        if 0 < itemLv then
          if itemLv == 1 then
            light:Show()
            light:SetUVAnimation(100, true)
          else
            light:Hide()
          end
          iconBg:SetTextureHuiresXml("ui/mobile/texture0/shop.xml")
          iconBg:SetTexUV(string.format("%s", self.qualityIconBgName[itemLv]))
        end
        item:SetPoint("top", "ShopAdvertTaskAwardPanelBkg", "top", 0, 106 + (i - 1) * 96)
      end
    end
  end
end

function ShopAdvertView:UpdateTaskInfo(data)
  if not self.taskAwardItems then
    return
  end
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdvert")
  local costType = ctrl:GetTaskAwardNeedCostType()
  for i = 1, #self.taskAwardItems do
    local data = ctrl:GetTaskAwardProgressData(i)
    if data then
      local awardid = data.awardid
      local awardDef = ctrl:GetTaskAwardDataByID(awardid)
      local taskCurCount = data.curNum
      local taskTotalCount = data.needNum
      local taskState = data.state
      local item = self:GetChild("TaskItem" .. i, self.taskAwardPanel)
      local icon = self:GetChild("Icon", item)
      local desc = self:GetChild("TaskCostDesc", item)
      local cost = self:GetChild("TaskCost", item)
      local alreadyGetDesc = self:GetChild("AlreadGetDesc", item)
      local btnGet = self:GetChild("AwardGet", item)
      local btnGetNormal = self:GetChild("Normal", btnGet)
      local titleStr = ""
      if costType == self.define.taskType.MINI_POINT then
        titleStr = GetS(70578, taskTotalCount)
      elseif costType == self.define.taskType.WATCH_AD then
        titleStr = GetS(70579, taskTotalCount)
      end
      desc:SetText(titleStr)
      cost:SetText(taskCurCount .. "/" .. taskTotalCount)
      alreadyGetDesc:Hide()
      btnGet:Show()
      if taskState == self.define.taskState.UNFINISH then
        icon:SetGray(true)
        btnGetNormal:SetGray(true)
        btnGet:Disable()
      elseif taskState == self.define.taskState.UNGET then
        icon:SetGray(false)
        btnGetNormal:SetGray(false)
        btnGet:Enable()
        standReportEvent("22", "SHOP_WELFARE_CONSUMEREWARD", "Receive", "view", {
          slot = i,
          standby1 = awardDef.itemId,
          standby2 = costType,
          standby3 = taskCurCount .. "/" .. taskTotalCount
        })
      elseif taskState == self.define.taskState.FINISH_GET then
        icon:SetGray(false)
        btnGetNormal:SetGray(false)
        btnGet:Hide()
        alreadyGetDesc:Show()
      end
      standReportEvent("22", "SHOP_WELFARE_CONSUMEREWARD", "PropButton", "view", {
        slot = i,
        standby1 = awardDef.itemId,
        standby2 = costType,
        standby3 = taskCurCount .. "/" .. taskTotalCount
      })
    end
  end
end

function ShopAdvertView:UpdateTaskAwardRegTag(bView)
  if not self.consumeGiftBtn then
    return
  end
  if not self.awardBtnRedTag then
    self.awardBtnRedTag = self:GetChild("RedTag", self.consumeGiftBtn)
  end
  if bView then
    self.awardBtnRedTag:Show()
  else
    self.awardBtnRedTag:Hide()
  end
end

function ShopAdvertView:SetTaskAwardPanelVisible(bView)
  if not self.taskAwardPanel then
    self.taskAwardPanel = self:GetChild("TaskAwardPanel", self.advertView)
    self:InitTaskAwardPanel()
  end
  if bView then
    self.taskAwardPanel:Show()
  else
    self.taskAwardPanel:Hide()
  end
end

local FingerScale = 1
local ScaleSpeed = 0.05
local ImgAngle, ImgOffsetY, lightAngle = 0, -10, 0
local ImgAngleSpeed, ImgOffsetYSpeed, lightAngleSpeed = 10, 1, 1

function ShopAdvertView:OnUpdate()
  FingerScale = FingerScale + ScaleSpeed
  if 1.3 < FingerScale then
    FingerScale = 1.3
    ScaleSpeed = -0.05
  elseif FingerScale < 1 then
    FingerScale = 1
    ScaleSpeed = 0.05
  end
  local width = 100 * FingerScale
  local height = 100 * FingerScale
  self.playAdFinger:SetSize(width, height)
  ImgOffsetY = ImgOffsetY + ImgOffsetYSpeed
  if -10 < ImgOffsetY then
    ImgOffsetY = -10
    ImgOffsetYSpeed = -1
  elseif ImgOffsetY < -22 then
    ImgOffsetY = -22
    ImgOffsetYSpeed = 1
  end
  if ImgOffsetY <= -18 then
    ImgAngle = ImgAngle + ImgAngleSpeed
    if 20 < ImgAngle then
      ImgAngle = 20
      ImgAngleSpeed = -10
    elseif ImgAngle < -20 then
      ImgAngle = -20
      ImgAngleSpeed = 10
    end
  end
  lightAngle = lightAngle + lightAngleSpeed
  if 360 < lightAngle then
    lightAngle = 0
    lightAngleSpeed = 1
  end
  self.adBtnIconBg:SetAngle(ImgAngle)
  self.adBtnIconBg:SetAnchorOffset(0, ImgOffsetY)
  self.adBtnLight:SetAngle(lightAngle)
end

function ShopAdvertView:OnTaskAwardFrameUpdate()
  if self.taskRefreshTime then
    local timestamp = GetInst("UIManager"):GetCtrl("ShopAdvert"):GetTaskAwardLeftRefreshTime()
    local day = math.floor(timestamp / 60 / 60 / 24)
    local hour = math.floor(timestamp / 60 / 60 % 24)
    local min = math.floor(timestamp / 60 % 60)
    self.taskRefreshTime:SetText(day .. "D" .. hour .. "Hr" .. min .. "Min")
  end
end

function ShopAdvertView:ShowWelfareLottery()
end

function ShopAdvertView:ShowExpendAwardIcon()
  if ns_minidian_lottery_config and ns_minidian_lottery_config.expend_award and check_apiid_ver_conditions(ns_minidian_lottery_config.expend_award) then
    self.expendAwardBtn:Show()
  else
    self.expendAwardBtn:Hide()
  end
end
