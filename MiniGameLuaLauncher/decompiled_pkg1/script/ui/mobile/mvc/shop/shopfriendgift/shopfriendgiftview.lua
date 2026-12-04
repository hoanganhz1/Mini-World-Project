local ShopFriendGiftView = Class("ShopFriendGiftView", ClassList.UIBaseView)

function ShopFriendGiftView:Create(param)
  return ClassList.ShopFriendGiftView.new(param)
end

function ShopFriendGiftView:Init(param)
  self.actor = nil
  self.BlessingTipsTitleIcon = getglobal("ShopFriendGiftBlessingTipsTitleIcon")
  self.BestowalTitleIcon = getglobal("ShopFriendGiftBestowalTitleFrameIcon")
  self.BestowalTitle = getglobal("ShopFriendGiftBestowalTitleFrameTitle")
  self.BlessingTipsTitle = getglobal("ShopFriendGiftBlessingTipsTitleName")
  self.Bestowal = getglobal("ShopFriendGiftBestowal")
  self.BlessingTips = getglobal("ShopFriendGiftBlessingTips")
  self.actorView = self:GetChild("ExhibitionModelView", self.Bestowal)
  self.miniCoinNum = self:GetChild("ExhibitionMiniCoinNum", self.Bestowal)
  self.SearchEdit = getglobal("ShopFriendGiftBestowalFriendSearchEdit")
  self.BlessingSList = self:GetChild("SelectList", self.BlessingTips)
  self.BlessingSListChild = {
    [1] = self:GetChild("1Text", self.BlessingSList),
    [2] = self:GetChild("2Text", self.BlessingSList),
    [3] = self:GetChild("3Text", self.BlessingSList)
  }
  self.CancelBtn = self:GetChild("Cancel", self.BlessingTips)
  self.ConfirmBtn = self:GetChild("Confirm", self.BlessingTips)
  self.WechatBtn = self:GetChild("Wechat", self.BlessingTips)
  self.WechatBtn2 = self:GetChild("Wechat", self.Bestowal)
  self.WantGiftBtn = self:GetChild("WantGift", self.BlessingTips)
  self.itemParent = self:GetChild("Exhibition", self.Bestowal)
  self.itemShadow = self:GetChild("ExhibitionShadow", self.Bestowal)
  self.itemBkg = self:GetChild("ExhibitionBkg", self.Bestowal)
  self.itemNode = self:GetChild("ExhibitionItem", self.Bestowal)
  self.itemIcon = self:GetChild("ExhibitionItemIcon", self.Bestowal)
  self.selectNum = self:GetChild("ExhibitionItemSelectNum", self.Bestowal)
  self.bar = self:GetChild("ExhibitionItemBar", self.Bestowal)
  self.MinNum = self:GetChild("ExhibitionItemMinNum", self.Bestowal)
  self.MaxNum = self:GetChild("ExhibitionItemMaxNum", self.Bestowal)
  self.Str = self:GetChild("ExhibitionItemStr", self.Bestowal)
  local actorViewDef = self.define.ActorView
  self.actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
  self.actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  self.actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
  self.notfriendTips = getglobal("ShopFriendGiftBestowalFriendNotNet")
  self.notfriendTipsTxt = getglobal("ShopFriendGiftBestowalFriendNullTitle")
end

function ShopFriendGiftView:InitactorViewDef()
  local actorViewDef = self.define.ActorView
  self.actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
  self.actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  self.actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
end

function ShopFriendGiftView:HideWechatWant()
  self.WechatBtn:Hide()
  self.WechatBtn2:Hide()
end

function ShopFriendGiftView:Refresh(frameType, skinId, hasfriend, frienduin)
  if self.define.FrameType.BESTOWAL == frameType then
    self:InitFriendListData(hasfriend)
    self.Bestowal:Show()
    self.BestowalTitle:SetText(self.define.UIConfig[frameType].Title)
    self.BestowalTitleIcon:Show()
    self.BestowalTitle:SetPoint("topleft", self.BestowalTitleIcon:GetName(), "topright", 14, 24)
  elseif self.define.FrameType.BLESSINGTIPS == frameType then
    local btipe = self.define.UIConfig[frameType].Tips
    for i = 1, 3 do
      self.BlessingSListChild[i]:SetText(btipe[i])
    end
    self:GetChild("NickName", self.BlessingTips):SetText(GetS(self.define.TipsStr.From, " #c3D4546" .. AccountManager:getNickName()))
    self.BlessingTips:Show()
    self.BlessingTipsTitle:SetText(self.define.UIConfig[frameType].Title)
    self.ConfirmBtn:Show()
    self.WantGiftBtn:Hide()
    self.BlessingTipsTitleIcon:Show()
    standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "Close", "view", {standby1 = 0})
    standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "-", "view", {standby1 = 0})
    standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "Cancel", "view", {standby1 = frienduin, standby2 = 0})
    standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "GiveOrAsk2", "view", {standby1 = frienduin, standby2 = 0})
    for index = 1, 3 do
      standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "Options", "view", {
        slot = index,
        standby1 = btipe[index],
        standby2 = 0
      })
    end
  elseif self.define.FrameType.WANTGIFT == frameType then
    self:InitFriendListData(hasfriend)
    self.Bestowal:Show()
    self.BestowalTitle:SetText(self.define.UIConfig[frameType].Title)
    self.BestowalTitleIcon:Hide()
    self.BestowalTitle:SetPoint("topleft", self.BestowalTitleIcon:GetName(), "topright", -74, 24)
    if if_show_friend_wechat_want() then
      self.WechatBtn2:Show()
      standReportEvent("2203", "SHOP_GiVEORASKFOR_TOFRIEND", "WeChatAsk", "view", {standby1 = skinId, standby2 = 1})
    else
      self.WechatBtn2:Hide()
    end
  elseif self.define.FrameType.WANTGIFTTIPS == frameType then
    local btipe = self.define.UIConfig[frameType].Tips
    for i = 1, 3 do
      self.BlessingSListChild[i]:SetText(btipe[i])
    end
    self:GetChild("NickName", self.BlessingTips):SetText(GetS(self.define.TipsStr.From, " #c3D4546" .. AccountManager:getNickName()))
    self.BlessingTips:Show()
    self.BlessingTipsTitle:SetText(self.define.UIConfig[frameType].Title)
    self.ConfirmBtn:Hide()
    self.WantGiftBtn:Show()
    self.BlessingTipsTitleIcon:Hide()
    if if_show_friend_wechat_want() then
      self.WechatBtn:Show()
      self.CancelBtn:Hide()
      standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "WeChatAsk", "view")
    else
      self.WechatBtn:Hide()
      self.CancelBtn:Show()
    end
    standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "Close", "view", {standby1 = 1})
    standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "-", "view", {standby1 = 1})
    standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "Cancel", "view", {standby1 = frienduin, standby2 = 1})
    standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "GiveOrAsk2", "view", {standby1 = frienduin, standby2 = 1})
    local skinDef, skinName = nil, ""
    if skinId then
      skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
      if skinDef then
        skinName = skinDef and skinDef.Name and skinDef.Name or ""
      end
    end
    local temp = copy_table(self.define.UIConfig[frameType].Tips)
    for i = 1, 3 do
      local random = math.random(1, #temp)
      self.BlessingSListChild[i]:SetText(GetS(temp[random], "#cFA7A0F" .. skinName .. "#n"))
      standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "Options", "view", {
        slot = i,
        standby1 = GetS(temp[random], skinName),
        standby2 = 1
      })
      table.remove(temp, random)
    end
  end
end

function ShopFriendGiftView:InitFriendListData(hasfriend)
  local list = getglobal("ShopFriendGiftBestowalFriendListBox")
  local listWidth = list:GetRealWidth2()
  local listHeight = list:GetRealHeight2()
  list:initData(listWidth, listHeight, 5, 1)
  print("ShopFriendGiftView:InitFriendListData")
  if hasfriend ~= nil then
    if hasfriend == true then
      self.notfriendTips:Hide()
      self.notfriendTipsTxt:Hide()
    else
      self.notfriendTips:Show()
      self.notfriendTipsTxt:Hide()
    end
  end
end

function ShopFriendGiftView:Reset()
end

function ShopFriendGiftView:Close(actor)
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.actorView:detachActorBody(actor, 0)
    else
      actor:detachUIModelView(self.actorView, 0)
    end
  end
end

function ShopFriendGiftView:SetActorbody(gtype, gdata, actor)
  self.itemBkg:SetTexture("ui/mobile/texture0/bigtex/dtxx_beijingtu.png")
  self.itemBkg:SetDrawType(3)
  self.itemIcon:SetPoint("left", self.itemNode:GetName(), "left", 73, -42)
  self.itemShadow:SetWidth(208)
  self.itemShadow:SetHeight(45)
  self.bar:Show()
  self.actorView:Show()
  self.selectNum:Show()
  self.MinNum:Show()
  self.MaxNum:Show()
  self.Str:Show()
  if g_enum_comm.FriendGiftType.SKIN == gtype then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.actorView:attachActorBody(actor, 2, false)
    else
      actor:attachUIModelView(self.actorView, 2, false)
    end
    if gdata.Effect ~= nil then
      self.actorView:playEffect(gdata.Effect, 0)
    end
    self.miniCoinNum:SetText(gdata.Price[2])
    self.itemNode:Hide()
  elseif g_enum_comm.FriendGiftType.CUSTOM_SKIN == gtype then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.actorView:attachActorBody(actor, 0, false)
    else
      actor:attachUIModelView(self.actorView, 0, false)
    end
    local miniCoin = 0
    for k, v in pairs(gdata.PartModleList) do
      local modelDef = GetInst("ShopDataManager"):GetSkinPartDefById(v)
      if modelDef then
        miniCoin = miniCoin + modelDef.Num
      end
    end
    self.miniCoinNum:SetText(miniCoin)
    self.itemNode:Hide()
  elseif g_enum_comm.FriendGiftType.ITEM_SHOP == gtype then
    if gdata then
      SetItemIcon(self.itemIcon, gdata.ID)
      self.miniCoinNum:SetText(gdata.COST)
      self.bar:SetValue(-100)
      self.itemNode:Show()
    end
  elseif g_enum_comm.FriendGiftType.LOTTERT_GIFT == gtype then
    self.bar:Hide()
    self.actorView:Hide()
    self.selectNum:Hide()
    self.MinNum:Hide()
    self.MaxNum:Hide()
    self.Str:Hide()
    self.itemIcon:SetPoint("top", self.itemParent:GetName(), "top", 0, 104)
    self.itemShadow:SetWidth(146)
    self.itemShadow:SetHeight(32)
    SetItemIcon(self.itemIcon, gdata.ID)
    self.miniCoinNum:SetText(gdata.COST or 0)
    self.itemBkg:SetDrawType(0)
    self.itemBkg:SetTexture("ui/mobile/texture2/bigtex/img_icon_man.png")
  end
  self:RefreshCoinByConvertTokenMall()
end

function ShopFriendGiftView:RefreshCoinByConvertTokenMall()
  local buyConfig = self.define.buyConfig
  if buyConfig then
    self.miniCoinNum:SetText(buyConfig.unitPrice)
  end
end

function ShopFriendGiftView:UpdateFriendList(uiobj, info)
  local flobj = uiobj
  local finfo = info
  local nameObj = self:GetChild("NickName", flobj)
  nameObj:SetText(finfo.name)
  local miniNumObj = self:GetChild("MiniNum", flobj)
  miniNumObj:SetText(GetS(self.define.TipsStr.MiniNum, finfo.uin))
  UpdateFriendHead(self:GetChild("HeadIcon", flobj):GetName(), self:GetChild("HeadNormal", flobj):GetName(), finfo)
end

function ShopFriendGiftView:UpdateBlessingTipsList(index)
  for i = 1, 3 do
    if i == index then
      self:GetChild(i .. "Label", self.BlessingSList):Show()
    else
      self:GetChild(i .. "Label", self.BlessingSList):Hide()
    end
  end
end

function ShopFriendGiftView:UpdateBarSelectNum(num, cost)
  self.selectNum:SetText(num)
  self.miniCoinNum:SetText(cost)
  self:RefreshCoinByConvertTokenMall()
end

function ShopFriendGiftView:ShowWantGiftSuccessFrame(isshow, friendname)
  if isshow then
    getglobal("ShopFriendGiftMessageBox"):Show()
    getglobal("ShopFriendGiftMessageBoxDesc1"):SetText(GetS(30194, friendname))
  else
    getglobal("ShopFriendGiftMessageBox"):Hide()
  end
end

function ShopFriendGiftView:GetActorView()
  return self.actorView
end
