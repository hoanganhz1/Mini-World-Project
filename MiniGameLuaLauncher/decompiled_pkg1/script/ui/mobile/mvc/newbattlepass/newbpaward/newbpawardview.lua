local NewBPAwardView = Class("NewBPAwardView", ClassList.UIBaseView)

function NewBPAwardView:Create(param)
  return ClassList.NewBPAwardView.new(param)
end

function NewBPAwardView:Init()
  self.Bg = getglobal("NewBPAwardBg")
  self.subNoneBp = getglobal("NewBPAwardNoneBP")
  self.subNoneBp:Hide()
  self.awardList = getglobal("NewBPAwardNoneBPList")
  self.awardListPlane = getglobal("NewBPAwardNoneBPListPlane")
  self.subBP = getglobal("NewBPAwardBP")
  self.subBP:Hide()
  self.awardBPList = getglobal("NewBPAwardBPList")
  self.awardBPListPlane = getglobal("NewBPAwardBPListPlane")
  self.awardBPCardList = getglobal("NewBPAwardBPCardList")
  self.awardBPCardListPlane = getglobal("NewBPAwardBPCardListPlane")
  self.line = getglobal("NewBPAwardLine")
  self.lineTip = getglobal("NewBPAwardLineTip")
  self.lineCoinIcon = getglobal("NewBPAwardLineCoinIcon")
  self.linePrice = getglobal("NewBPAwardLinePrice")
  self.lineTipEnd = getglobal("NewBPAwardLineTipEnd")
  self.ReturnBtn = getglobal("NewBPAwardReturnBtn")
  self.BuyBtn = getglobal("NewBPAwardBuyBtn")
  self.leftArrow = getglobal("NewBPAwardLeftArrow")
  self.righttArrow = getglobal("NewBPAwardRightArrow")
  self.titleEffect = getglobal("NewBPAwardEffect")
  local path = "particles/item_ui_get.ent"
  if gFunc_isFileExist(path) then
    self.titleEffect:addBackgroundEffect(path, 0, 100, -400)
  end
end

function NewBPAwardView:RefreshList(awardData)
  self.leftArrow:Hide()
  self.righttArrow:Hide()
  self.line:Hide()
  self.subNoneBp:Hide()
  self.subBP:Hide()
  if not awardData.AddedReward or #awardData.AddedReward == 0 then
    self.subNoneBp:Show()
    self:setAwardList(awardData)
    standReportEvent("55", "NEW_BP_ALLRECEIVE", "Sure", "view")
  else
    self.subBP:Show()
    self.line:Show()
    self:SetTotalPrice(awardData.TotleRewardValue)
    self:setPBCardAwardList(awardData)
    standReportEvent("55", "NEW_BP_ALLRECEIVE", "Sure", "view")
    standReportEvent("55", "NEW_BP_ALLRECEIVE", "BuyBP", "view")
  end
end

function NewBPAwardView:setViewBottons(bCanBuy)
  self.ReturnBtn:Hide()
  self.BuyBtn:Hide()
  if bCanBuy then
    self:setTextureXml(self:GetChild("Normal", self.ReturnBtn), "ui/mobile/texture0/battlepass.xml", "btn_big_blue")
    self:setTextureXml(self:GetChild("PushedBG", self.ReturnBtn), "ui/mobile/texture0/battlepass.xml", "btn_big_blue")
    self:GetChild("Name", self.ReturnBtn):SetText("#c016c98" .. DefMgr:getStringDef(70581))
    self.ReturnBtn:SetPoint("top", self.Bg:GetName(), "bottom", -160, 1)
    self.ReturnBtn:Show()
    self.BuyBtn:Show()
  else
    self:setTextureXml(self:GetChild("Normal", self.ReturnBtn), "ui/mobile/texture0/battlepass.xml", "btn_big_yellow")
    self:setTextureXml(self:GetChild("PushedBG", self.ReturnBtn), "ui/mobile/texture0/battlepass.xml", "btn_big_yellow")
    self:GetChild("Name", self.ReturnBtn):SetText("#cae5a00" .. DefMgr:getStringDef(70581))
    self.ReturnBtn:SetPoint("top", self.Bg:GetName(), "bottom", 0, 1)
    self.ReturnBtn:Show()
  end
end

function NewBPAwardView:SetTotalPrice(nPrice)
  self:setTips(nPrice)
end

function NewBPAwardView:setTextSize(text, string)
  text:SetText(string)
  local width = text:GetTextExtentWidth(string)
  local height = text:GetTextExtentHeight(string)
  text:SetSize(width, height)
  return width, height
end

function NewBPAwardView:setTips(nPrice)
  local tWidth = 30
  tWidth = tWidth + self:setTextSize(self.lineTip, StringDefCsv:get(70432))
  tWidth = tWidth + self:setTextSize(self.linePrice, tostring(nPrice))
  tWidth = tWidth + self:setTextSize(self.lineTipEnd, StringDefCsv:get(70433))
  local padOffset = 0
  local screenW = GetScreenWidth()
  local screenH = GetScreenHeight()
  if screenW * 1 / screenH < 1.53 then
    padOffset = 25
  end
  self.lineTip:SetPoint("left", self.line:GetName(), "center", -tWidth / 2, 25 + padOffset)
  self.lineCoinIcon:SetPoint("left", self.lineTip:GetName(), "right", 0, 0)
  self.linePrice:SetPoint("left", self.lineCoinIcon:GetName(), "right", 0, 0)
  self.lineTipEnd:SetPoint("left", self.linePrice:GetName(), "right", 0, 0)
end

function NewBPAwardView:setListSize(list, plane, length, size, gap)
  local width = size.width * length + gap * (length - 1)
  local pWidth = size.width * length + gap * (length - 1)
  local showMaxount = 6
  if length >= showMaxount then
    width = size.width * (showMaxount + 0.5) + gap * showMaxount
  end
  list:SetWidth(width)
  local listWidth = list:GetRealWidth2()
  local listHeight = list:GetRealHeight2()
  list:initData(listWidth, listHeight, 1, length, false)
  plane:SetWidth(pWidth)
  plane:SetPoint("topleft", plane:GetParent(), "topleft", 0, 0)
end

function NewBPAwardView:seArrowActive(length)
  if 6 <= length then
    self.leftArrow:Show()
    self.righttArrow:Show()
  end
end

function NewBPAwardView:Refresh()
end

function NewBPAwardView:setAwardList(param)
  local count = #param.LevelReward
  local cellSize = {width = 150, height = 150}
  local gapWidth = 20
  self:setListSize(self.awardList, self.awardListPlane, count, cellSize, gapWidth)
  self:seArrowActive(count)
  threadpool:work(function()
    for i = 1, count do
      local item = UIFrameMgr:CreateFrameByTemplate("Frame", "NewBPAwardNoneBPListCell" .. i, "NewBPAwardListCellTemplate", "NewBPAwardNoneBPList")
      item:SetPoint("topleft", "NewBPAwardNoneBPListPlane", "topleft", (i - 1) * (cellSize.width + gapWidth), 0)
      self:ResetCellData(item, param.LevelReward[i], cellSize.height)
    end
  end)
end

function NewBPAwardView:setPBCardAwardList(param)
  local count = #param.LevelReward
  local cellSize = {width = 106, height = 84}
  local gapWidth = 0
  local bpCount = #param.AddedReward
  local bpCellSize = {width = 83, height = 68}
  local bpGapWidth = 0
  self:setListSize(self.awardBPList, self.awardBPListPlane, count, cellSize, gapWidth)
  self:setListSize(self.awardBPCardList, self.awardBPCardListPlane, bpCount, bpCellSize, bpGapWidth)
  threadpool:work(function()
    for i = 1, count do
      local item = UIFrameMgr:CreateFrameByTemplate("Frame", "NewBPAwardBPListCell" .. i, "NewBPAwardListCellMediumTemplate", "NewBPAwardBPList")
      item:SetPoint("topleft", "NewBPAwardBPListPlane", "topleft", (i - 1) * (cellSize.width + gapWidth), 0)
      self:ResetCellData(item, param.LevelReward[i], 84)
    end
    for i = 1, bpCount do
      local item = UIFrameMgr:CreateFrameByTemplate("Frame", "NewBPAwardBPCardListCell" .. i, "NewBPAwardListCellSmallTemplate", "NewBPAwardBPCardList")
      item:SetPoint("topleft", "NewBPAwardBPCardListPlane", "topleft", (i - 1) * (bpCellSize.width + bpGapWidth), 0)
      self:ResetCellData(item, param.AddedReward[i], 68)
    end
  end)
end

function NewBPAwardView:ResetCellData(cell, data, nameMaxWidth)
  local cellicon = self:GetChild("Icon", cell)
  local cellname = self:GetChild("Name", cell)
  local cellnum = self:GetChild("Num", cell)
  local celleffect = self:GetChild("Effect", cell)
  local path = "particles/item_ui_get1.ent"
  if gFunc_isFileExist(path) then
    celleffect:deleteBackgroundEffect(path)
    celleffect:addBackgroundEffect(path, 0, 100, -450)
  end
  self:setTextSize(cellnum, "x" .. data.ItemNum)
  SetItemIcon(cellicon, data.ItemId)
  local itemdef = ItemDefCsv:get(data.ItemId)
  if itemdef then
    cell:SetClientUserData(0, data.ItemId)
  end
end

function NewBPAwardView:setTextureXml(frame, xmlPath, uvName)
  frame:SetTextureHuiresXml(xmlPath)
  frame:SetTexUV(uvName)
end
