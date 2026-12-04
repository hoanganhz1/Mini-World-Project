local NewBPBuyLevelView = Class("NewBPBuyLevelView", ClassList.UIBaseView)

function NewBPBuyLevelView:Create(param)
  return ClassList.NewBPBuyLevelView.new(param)
end

function NewBPBuyLevelView:Init(param)
  self.bpCardIndex = GetInst("NewBattlePassPay").bpCardIndex
  self.BuyPack = getglobal("NewBPBuyLevelBuyPack")
  self.BuyLevel = getglobal("NewBPBuyLevelBuyLevel")
  self.BuyCountText = getglobal("NewBPBuyLevelChangeLevelCountText")
  self.role = getglobal("NewBPBuyLevelRole")
  self.roleTexture = getglobal("NewBPBuyLevelRoleRole")
  self.BuyPackBtn = getglobal("NewBPBuyLevelBuyPackBtn")
  self.BuyLevelBtn = getglobal("NewBPBuyLevelBuyLevelBtn")
  self.BuyLevelBtnPriceText = getglobal("NewBPBuyLevelBuyLevelBtnPriceText")
  self.TipText = getglobal("NewBPBuyLevelTipText")
  self.Title = getglobal("NewBPBuyLevelTitle")
  self.TitleName = getglobal("NewBPBuyLevelTitleName")
  self.Bg = getglobal("NewBPBuyLevelBg")
  self.BuyPackBtnDisBg = getglobal("NewBPBuyLevelBuyPackBtnDisBg")
  self.BuyPackBtnDisText1 = getglobal("NewBPBuyLevelBuyPackBtnDisText1")
  self.BuyPackBtnDisText2 = getglobal("NewBPBuyLevelBuyPackBtnDisText2")
  self.BuyPackBtnPriceText = getglobal("NewBPBuyLevelBuyPackBtnPriceText")
  self.BuyPackBtnOrigText = getglobal("NewBPBuyLevelBuyPackBtnOrigText")
  self.BuyPackBtnOrigLine = getglobal("NewBPBuyLevelBuyPackBtnOrigLine")
  self.BuyPackBtnIcon = getglobal("NewBPBuyLevelBuyPackBtnIcon")
  self.BuyPackBtnPriceText2 = getglobal("NewBPBuyLevelBuyPackBtnPriceText2")
  self.BuyPackChildren = self:GetSubPanelChildren(self.BuyPack)
  self.BuyLevelChildren = self:GetSubPanelChildren(self.BuyLevel)
  self.AskForLevelPkgBtn = getglobal("NewBPBuyLevelAskForLevelPkgBtn")
  self.BuyLevelTitle = getglobal("NewBPBuyLevelBuyLevelTitle")
  self.BuyPackTitle = getglobal("NewBPBuyLevelBuyPackTitle")
  self.BuyPackTitleText = self:GetChild("TitleName", self.BuyPack)
  self.BuyLevelTitleText = self:GetChild("TitleName", self.BuyLevel)
end

function NewBPBuyLevelView:GetSubPanelChildren(parent)
  local children = {
    Bg = self:GetChild("Bg", parent),
    Title = self:GetChild("Title", parent),
    Content = self:GetChild("Content", parent),
    ContentText = self:GetChild("ContentText", parent),
    ContentTextUp = self:GetChild("ContentTextUp", parent),
    ContentTextCurLevel = self:GetChild("ContentTextCurLevel", parent),
    ContentTextToLevel = self:GetChild("ContentTextToLevel", parent),
    AwardTitle = self:GetChild("AwardTitle", parent),
    List = self:GetChild("List", parent),
    ListPlane = self:GetChild("ListPlane", parent)
  }
  return children
end

function NewBPBuyLevelView:SetBuyCountText(nCount)
  self:setTextSize(self.BuyCountText, tostring(nCount) .. StringDefCsv:get(479))
end

function NewBPBuyLevelView:SetBuyLevelContentTextCurLevelText(nCurLevel, nCount)
  local nextLevel = nCurLevel + nCount
  self:setTextSize(self.BuyLevelChildren.ContentTextCurLevel, tostring(nCurLevel) .. StringDefCsv:get(479))
  self:setTextSize(self.BuyLevelChildren.ContentTextToLevel, tostring(nextLevel) .. StringDefCsv:get(479))
end

function NewBPBuyLevelView:SetBuyPackContentTextCurLevelText(nCurLevel, nCount)
  local nextLevel = nCurLevel + nCount
  self:setTextSize(self.BuyPackChildren.ContentTextCurLevel, tostring(nCurLevel) .. StringDefCsv:get(479))
  self:setTextSize(self.BuyPackChildren.ContentTextToLevel, tostring(nextLevel) .. StringDefCsv:get(479))
end

function NewBPBuyLevelView:setTextSize(text, string)
  text:SetText(string)
  local width = text:GetTextExtentWidth(string)
  local height = text:GetTextExtentHeight(string)
  text:SetSize(width, height)
end

function NewBPBuyLevelView:SetBuyPackPanel()
  local childrenDic = self.BuyPackChildren
  self:setTextSize(childrenDic.ContentText, "#cFFFFFF" .. StringDefCsv:get(70412) .. "#cFFF000" .. StringDefCsv:get(70413) .. StringDefCsv:get(479))
  childrenDic.ContentText:SetPoint("top", childrenDic.Content:GetName(), "top", 0, 10)
  self:setTextSize(childrenDic.ContentTextUp, "")
end

function NewBPBuyLevelView:SetBuyLevelPanel()
  local childrenDic = self.BuyLevelChildren
  childrenDic.Bg:SetTexture("ui/mobile/texture0/bigtex/board_frame_bule.png")
  self:setTextureXml(childrenDic.Title, "ui/mobile/texture0/battlepass.xml", "board_title_djk")
  childrenDic.Title:SetSize(122, 33)
  childrenDic.Content:SetColor(54, 105, 175)
  self:setTextSize(childrenDic.ContentText, StringDefCsv:get(70431))
  childrenDic.ContentText:SetPoint("top", childrenDic.Content:GetName(), "top", 0, 10)
  self:setTextSize(childrenDic.ContentTextUp, "")
  self:setTextureXml(childrenDic.AwardTitle, "ui/mobile/texture0/battlepass.xml", "label_lin_bule")
end

function NewBPBuyLevelView:SetCurLevelText(nLevel)
  local packChildrenDic = self:GetSubPanelChildren(self.BuyPack)
  packChildrenDic.ContentTextCurLevel:SetText(tostring(nLevel))
  local levelChildrenDic = self:GetSubPanelChildren(self.BuyLevel)
  levelChildrenDic.ContentTextCurLevel:SetText(tostring(nLevel))
end

function NewBPBuyLevelView:setListSize(list, plane, length, size, gap)
  local width = size.width * length + gap * (length - 1)
  local pWidth = size.width * length + gap * (length - 1)
  local showMaxount = 3
  if length >= showMaxount then
    width = size.width * showMaxount + gap * (showMaxount - 1)
  end
  list:SetWidth(width)
  local listWidth = list:GetRealWidth2()
  local listHeight = list:GetRealHeight2()
  list:initData(listWidth, listHeight, 1, length, false)
  plane:SetWidth(pWidth)
  plane:SetPoint("topleft", plane:GetParent(), "topleft", 0, 0)
end

function NewBPBuyLevelView:SetListItem(list, param, bChangeTex)
  local count = #param
  local cellSize = {width = 70, height = 70}
  local gapWidth = 8
  local plane = self:GetChild("Plane", list)
  self:setListSize(list, plane, count, cellSize, gapWidth)
  threadpool:work(function()
    for i = 1, 30 do
      local item = self:GetChild("Cell" .. i, list)
      if item then
        item:Hide()
      else
        break
      end
    end
    for i = 1, count do
      local item = UIFrameMgr:CreateFrameByTemplate("Frame", list:GetName() .. "Cell" .. i, "NewBPBuyLevelListCellTemplate", list:GetName())
      item:SetPoint("topleft", list:GetName() .. "Plane", "topleft", (i - 1) * 78, 0)
      self:ResetCellData(item, param[i], bChangeTex)
      item:Show()
    end
  end)
end

function NewBPBuyLevelView:Refresh()
  self:SetBuyPackPanel()
  self:SetBuyLevelPanel()
  self:SetLevelBtnText(25)
end

function NewBPBuyLevelView:SetRoleTexture(name)
  if not name or name == "" then
    return
  end
  self.roleTexture:SetTexture("ui/mobile/texture0/bigtex/" .. name .. ".png")
end

function NewBPBuyLevelView:RefreshList(param)
  self:RefreshPackList(param.pack)
  self:RefreshLevelList(param.level)
end

function NewBPBuyLevelView:RefreshPackList(param)
  self:SetListItem(self.BuyPackChildren.List, param)
end

function NewBPBuyLevelView:RefreshLevelList(param)
  self:SetListItem(self.BuyLevelChildren.List, param, true)
end

function NewBPBuyLevelView:RefreshView(bHaveBuyLevelPkg)
  if not check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    return
  end
  self.Title:Hide()
  self.TitleName:Show()
  self.BuyLevelTitle:Hide()
  self.BuyPackTitle:Hide()
  self.BuyPackTitleText:Show()
  self.BuyLevelTitleText:Show()
  self.BuyPackTitleText:SetText(GetS(50357))
  self.BuyLevelTitleText:SetText(GetS(50358))
  if GetInst("NewBattlePassPay"):EnableCashBuy() then
    self.BuyPackBtnDisBg:Show()
    self.BuyPackBtnDisText1:Show()
    self.BuyPackBtnDisText2:Show()
    self.BuyPackBtnPriceText:Show()
    self.BuyPackBtnOrigText:Show()
    self.BuyPackBtnOrigLine:Show()
    self.BuyPackBtnIcon:Hide()
    self.BuyPackBtnPriceText2:Hide()
  else
    self.BuyPackBtnDisBg:Hide()
    self.BuyPackBtnDisText1:Hide()
    self.BuyPackBtnDisText2:Hide()
    self.BuyPackBtnPriceText:Hide()
    self.BuyPackBtnOrigText:Hide()
    self.BuyPackBtnOrigLine:Hide()
    self.BuyPackBtnIcon:Show()
    self.BuyPackBtnPriceText2:Show()
    local priceCfg = ns_shop_config2.battle_pass_sell.price
    local lvupPrice = priceCfg and priceCfg[self.bpCardIndex.BP_LEVEL_UP] or 0
    self.BuyPackBtnPriceText2:SetText(tostring(lvupPrice))
  end
  self:RefreshAskForMenu(bHaveBuyLevelPkg)
  if not bHaveBuyLevelPkg then
    self.TipText:Show()
    self.BuyPack:Show()
    self.BuyPackBtn:Show()
    self.BuyLevel:SetPoint("bottomright", "NewBPBuyLevelBgBottom", "bottomright", -100, -93)
    self.role:SetPoint("topright", "NewBPBuyLevelBuyLevel", "topleft", -336, 45)
    self.Title:SetPoint("bottomright", "NewBPBuyLevelBgBottom", "bottomright", -40, -371)
    self.Bg:SetSize(886, 415)
  else
    self.TipText:Hide()
    self.BuyPack:Hide()
    self.BuyPackBtn:Hide()
    self.BuyLevel:SetPoint("center", self.BuyLevel:GetParent(), "center", 0, 13)
    self.role:SetPoint("right", "NewBPBuyLevelBuyLevel", "left", 25, 0)
    self.Title:SetPoint("top", "NewBPBuyLevelBuyLevel", "top", -10, -125)
    self.Bg:SetSize(558.18, 415)
  end
end

function NewBPBuyLevelView:SetLevelBtnText(upCost)
  self:setTextSize(self.BuyLevelBtnPriceText, tostring(upCost))
end

function NewBPBuyLevelView:ResetCellData(cell, data, bChangeTex)
  local cellBack = self:GetChild("Bkg", cell)
  local cellicon = self:GetChild("Icon", cell)
  local cellnum = self:GetChild("Num", cell)
  local celleffect = self:GetChild("Effect", cell)
  local path = "particles/item_ui_get1.ent"
  if gFunc_isFileExist(path) then
    celleffect:deleteBackgroundEffect(path)
    celleffect:addBackgroundEffect(path, 0, 100, -450)
  end
  SetItemIcon(cellicon, data.ItemId)
  self:setTextSize(cellnum, "x" .. data.ItemNum)
  if bChangeTex then
    self:setTextureXml(cellBack, "ui/mobile/texture0/battlepass.xml", "img_icon_act_award_bule")
  end
end

function NewBPBuyLevelView:setTextureXml(frame, xmlPath, uvName)
  frame:SetTextureHuiresXml(xmlPath)
  frame:SetTexUV(uvName)
end

function NewBPBuyLevelView:RefreshAskForMenu(bHaveBuyLevelPkg)
  if if_show_BPCard_friendPay() and not bHaveBuyLevelPkg then
    self.AskForLevelPkgBtn:Show()
    standReportEvent("55", "NEW_BP_BUYBP", "Friend_pay", "view", {standby1 = 50, standby2 = 2})
  else
    self.AskForLevelPkgBtn:Hide()
  end
end
