local BirthdayPartyGiftBoxView = Class("BirthdayPartyGiftBoxView", ClassList.UIBaseView)

function BirthdayPartyGiftBoxView:Create(params)
  return ClassList.BirthdayPartyGiftBoxView.new(params)
end

function BirthdayPartyGiftBoxView:Init(param)
  self.super:Init(param)
  print("=======BirthdayPartyGiftBoxView:Init()=======")
  self.widget = {}
  self:InitWidgets()
end

function BirthdayPartyGiftBoxView:InitWidgets()
  self.widget.giftBoxView = getglobal("BirthdayPartyGiftBox")
  self.widget.giftAwardView = getglobal("BirthdayPartyGiftAward")
  self.widget.friendsListView = self:GetChild("FriendListView", self.widget.giftAwardView)
  self.widget.searchEdit = self:GetChild("SearchEdit", self.widget.giftAwardView)
  self.widget.awardBtn = self:GetChild("AwardBtn", self.widget.giftAwardView)
  self:RefreshBt(self.widget.awardBtn, "btn_med_yellow", "btn_med_yellow", GetS(492), {
    r = 174,
    g = 90,
    b = 1
  }, "battlepass", 161, 59, "BlackFont36", 0)
end

function BirthdayPartyGiftBoxView:RefreshBt(bt, nor, sel, desc, color, xml, w, h, fontType, offY)
  if not bt then
    return
  end
  local norImg = self:GetChild("Normal", bt)
  local selImg = self:GetChild("PushedBG", bt)
  local descLabel = self:GetChild("Title", bt)
  local textureHuiresXml = "ui/mobile/texture0/" .. (xml or "birthdaysystem") .. ".xml"
  if norImg and nor then
    norImg:SetTextureHuiresXml(textureHuiresXml)
    norImg:SetTexUV(nor)
  end
  if selImg and sel then
    selImg:SetTextureHuiresXml(textureHuiresXml)
    selImg:SetTexUV(sel)
  end
  if descLabel then
    if fontType then
      descLabel:SetFontType(fontType)
    end
    if desc then
      descLabel:SetText(desc)
    end
    if color then
      descLabel:SetTextColor(color.r, color.g, color.b)
    end
    if offY then
      descLabel:SetPoint("center", descLabel:GetParentFrame():GetName(), "center", 0, offY)
    end
  end
  if w and h then
    bt:SetWidth(w)
    bt:SetHeight(h)
  end
end

function BirthdayPartyGiftBoxView:SetAwardEnable(bGet)
  local color = {
    r = 105,
    g = 105,
    b = 105
  }
  if bGet then
    self:EnableBt(self.widget.awardBtn, false, true)
  else
    color = {
      r = 174,
      g = 90,
      b = 1
    }
    self:EnableBt(self.widget.awardBtn, true, false)
  end
  self:RefreshBt(self.widget.awardBtn, "btn_med_yellow", "btn_med_yellow", GetS(492), color, "battlepass", 161, 59, "BlackFont36", 0)
end

function BirthdayPartyGiftBoxView:SetViewShow(widget)
  if widget and not widget:IsShown() then
    widget:Show()
  end
end

function BirthdayPartyGiftBoxView:SetViewHide(widget)
  if widget and widget:IsShown() then
    widget:Hide()
  end
end

function BirthdayPartyGiftBoxView:IsShown(widget)
  if widget then
    return widget:IsShown()
  end
  return false
end

function BirthdayPartyGiftBoxView:ShowGiftBoxView()
  self:SetViewShow(self.widget.giftBoxView)
end

function BirthdayPartyGiftBoxView:CloseGiftBoxView()
  self:SetViewHide(self.widget.giftBoxView)
end

function BirthdayPartyGiftBoxView:ShowGiftAwardView()
  self:SetViewShow(self.widget.giftAwardView)
end

function BirthdayPartyGiftBoxView:CloseGiftAwardView()
  self:SetViewHide(self.widget.giftAwardView)
end

function BirthdayPartyGiftBoxView:RefreshGiftBoxView(mon, day)
  if not self:IsShown(self.widget.giftBoxView) then
    return
  end
  local desc = self:GetChild("Desc", self.widget.giftBoxView)
  if desc then
    desc:SetText(GetS(110072, mon or "", day or ""))
  end
end

function BirthdayPartyGiftBoxView:RefreshTitleHint(constellation)
  if not self:IsShown(self.widget.giftAwardView) then
    return
  end
  local titleHint = self:GetChild("TitleHint", self.widget.giftAwardView)
  if titleHint then
    titleHint:SetText(GetS(110073, constellation, AccountManager:getNickName()))
  end
end

function BirthdayPartyGiftBoxView:RefreshRightGivingHint(cur, total)
  if not self:IsShown(self.widget.giftAwardView) then
    return
  end
  local rightGivingHint = self:GetChild("RightGivingHint", self.widget.giftAwardView)
  if rightGivingHint then
    rightGivingHint:SetText(GetS(110075, tostring(cur), tostring(total)))
  end
end

function BirthdayPartyGiftBoxView:RefreshAwardView(cfgs)
  if not self:IsShown(self.widget.giftAwardView) then
    return
  end
  cfgs = cfgs or {}
  local awardCfgsNum = #cfgs
  local awardView
  local awardViewIntervalW = 21
  local awardViewW = 192
  local awardViewPosX = 360
  if awardCfgsNum == 2 then
    awardViewPosX = awardViewPosX - awardViewIntervalW / 2 - awardViewW / 2
  elseif awardCfgsNum == 3 then
    awardViewPosX = awardViewPosX - awardViewIntervalW - awardViewW
  end
  for index = 1, self.define.maxAwardNum do
    awardView = self:GetChild("Prize" .. index, self.widget.giftAwardView)
    if awardView then
      if cfgs[index] then
        awardView:Show()
        awardView:SetPoint("center", awardView:GetParentFrame():GetName() .. "ContentBkg", "left", awardViewPosX, 0)
        self:RefreshAwardItem(awardView, cfgs[index])
        awardViewPosX = awardViewPosX + awardViewW + awardViewIntervalW
      else
        awardView:Hide()
      end
    end
  end
end

function BirthdayPartyGiftBoxView:RefreshAwardItem(awardView, cfg)
  if not awardView then
    return
  end
  if not cfg then
    return
  end
  local awardBgName = "Image"
  local awardNameName = "Name"
  local awardBg = self:GetChild(awardBgName, awardView)
  local awardName = self:GetChild(awardNameName, awardView)
  local itemDef = ItemDefCsv:get(tonumber(cfg.itemID or 0))
  if awardBg then
    SetItemIcon(awardBg, cfg.itemID or 0)
  end
  if awardName then
    awardName:SetText(itemDef.Name)
  end
end

function BirthdayPartyGiftBoxView:GetListViewName()
  local name = ""
  if self.widget.friendsListView then
    name = self.widget.friendsListView:GetName()
  end
  return name
end

function BirthdayPartyGiftBoxView:SetSearchEditText(desc)
  if self.widget.searchEdit then
    return self.widget.searchEdit:SetText(desc or "")
  end
end

function BirthdayPartyGiftBoxView:GetSearchEditText()
  if self.widget.searchEdit then
    return self.widget.searchEdit:GetText()
  end
  return ""
end

function BirthdayPartyGiftBoxView:RefreshListView(row)
  if not self.widget.friendsListView then
    return
  end
  local listWidth = self.widget.friendsListView:GetRealWidth2()
  local listHeight = self.widget.friendsListView:GetRealHeight2()
  self.widget.friendsListView:initData(listWidth, listHeight, row, 1)
end

function BirthdayPartyGiftBoxView:RefreshFriendItem(cell, data, bSended)
  if not cell or not data then
    return
  end
  bSended = bSended or false
  local headIcon = self:GetChild("Head", cell)
  local name = self:GetChild("Name", cell)
  local uin = self:GetChild("Uin", cell)
  local sendBt = self:GetChild("SendCakeBtn", cell)
  if data.headurl and data.headurl ~= "" then
    HeadCtrl:SetPlayerHead(headIcon:GetName(), 1, data.headurl)
  else
    local head = GetFriendHeadIconIndex(data)
    HeadCtrl:SetPlayerHeadByUin(headIcon:GetName(), data.uin, data.headmodel, data.headskin, data.HasAvatar)
  end
  if name then
    name:SetText(data.name or "")
  end
  if uin then
    uin:SetText(data.uin or "")
  end
  if sendBt then
    local color = {
      r = 105,
      g = 105,
      b = 105
    }
    local btText = GetS(110076)
    if bSended then
      self:EnableBt(sendBt, false, true)
      btText = GetS(110081)
    else
      color = {
        r = 0,
        g = 90,
        b = 127
      }
      self:EnableBt(sendBt, true, false)
    end
    self:RefreshBt(sendBt, "btn_med_blue", "btn_med_blue", btText, color, "birthdaysystem", 109, 41, "BlackFont18", 10)
  end
end

function BirthdayPartyGiftBoxView:EnableBt(bt, enable, grey)
  grey = grey or false
  if bt then
    enable = enable or false
    if enable then
      bt:Enable(grey)
    else
      bt:Disable(grey)
    end
  end
end

function BirthdayPartyGiftBoxView:Show()
end

function BirthdayPartyGiftBoxView:Refresh()
end

function BirthdayPartyGiftAwardFriendListView_tableCellAtIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("BirthdayPartyGiftBox"):TableCellAtIndex(tableview, idx)
end

function BirthdayPartyGiftAwardFriendListView_numberOfCellsInTableView(tableview)
  return GetInst("UIManager"):GetCtrl("BirthdayPartyGiftBox"):NumberOfCellsInTableView(tableview)
end

function BirthdayPartyGiftAwardFriendListView_tableCellSizeForIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("BirthdayPartyGiftBox"):TableCellSizeForIndex(tableview, idx)
end

function BirthdayPartyGiftAwardFriendListView_tableCellWillRecycle(tableview, cell)
  return GetInst("UIManager"):GetCtrl("BirthdayPartyGiftBox"):TableCellWillRecycle(tableview, cell)
end
