local MapTemplateCommendView = Class("MapTemplateCommendView", ClassList.UIBaseView)

function MapTemplateCommendView:Create(param)
  return ClassList.MapTemplateCommendView.new(param)
end

function MapTemplateCommendView:Init()
  self.m_tipsFrame = self:GetChild("TipsFrame")
  self.m_listview = getglobal("MapTemplateCommendList")
  self.m_filterTypeTxt = getglobal("MapTemplateCommendTopFrameFilterBtnType")
  self.m_buyTypeTxt = getglobal("MapTemplateCommendTopFrameBuyTypeBtnType")
  self.m_sortTypeTxt = getglobal("MapTemplateCommendTopFrameSortBtnType")
  self.m_arrowup = getglobal("MapTemplateCommendTopFrameAscDesOrderBtnUp")
  self.m_arrowdown = getglobal("MapTemplateCommendTopFrameAscDesOrderBtnDown")
  self.m_buyTypeFrame = getglobal("MapTemplateCommendBuyTypeDropFrame")
end

function MapTemplateCommendView:GetFilterItemUI(dropFrame, idx)
  local check = dropFrame:GetName() .. "Filter" .. idx .. "Checked"
  local name = dropFrame:GetName() .. "Filter" .. idx .. "Font"
  return check, name
end

function MapTemplateCommendView:InitView(txtIds)
  for i, v in ipairs(txtIds) do
    local check, name = self:GetFilterItemUI(self.m_buyTypeFrame, i)
    getglobal(name):SetText(GetS(v))
  end
end

function MapTemplateCommendView:RefreshOptionsBtns(curOpt, txtIds, sortText)
  if curOpt == nil then
    return
  end
  local curBuyTypeTxtId = txtIds[curOpt.filterBuy + 1]
  self:SetBuyTypeBtnsText(curBuyTypeTxtId)
  self:UpdateFilterAndSortBtn(curOpt.filterLabel, sortText)
end

function MapTemplateCommendView:RefreshShowOrder(curOrder)
  local isReverse = curOrder == 1
  self.m_arrowup:SetGray(isReverse)
  self.m_arrowdown:SetGray(not isReverse)
end

function MapTemplateCommendView:SetBuyTypeBtnsText(txtId)
  self.m_buyTypeTxt:SetText(GetS(txtId))
end

function MapTemplateCommendView:UpdateBuyTypeFrameDropItemBtns(curBuyType, txtIds)
  for i, v in ipairs(txtIds) do
    local check, name = self:GetFilterItemUI(self.m_buyTypeFrame, i)
    if i == curBuyType + 1 then
      getglobal(check):Show()
      getglobal(name):SetTextColor(255, 255, 255)
      self:SetBuyTypeBtnsText(v)
    else
      getglobal(check):Hide()
      getglobal(name):SetTextColor(185, 185, 185)
    end
  end
end

function MapTemplateCommendView:ShowBuyTypeDropFrame(isShow, curBuyType, txtIds)
  if isShow then
    self:UpdateBuyTypeFrameDropItemBtns(curBuyType, txtIds)
    self.m_buyTypeFrame:Show()
  else
    self.m_buyTypeFrame:Hide()
  end
end

function MapTemplateCommendView:ShowFilterClassDropFrame(...)
  ShowArchiveFilterFrame(...)
  getglobal("ArchiveFilterFrameFilter1"):SetPoint("topleft", "MapTemplateCommendTopFrameFilterBtn", "bottomleft", 0, -5)
  getglobal("ArchiveFilterFrameType1"):SetPoint("top", "MapTemplateCommendTopFrameSortBtn", "bottom", 0, -5)
end

function MapTemplateCommendView:UpdateFilterAndSortBtn(filterType, sortText)
  SetRoomTag(nil, self.m_filterTypeTxt, filterType)
  if sortText and sortText ~= "" then
    self.m_sortTypeTxt:SetText(sortText)
  end
end

function MapTemplateCommendView:ShowNoMapTips(isShow)
  if isShow then
    self.m_tipsFrame:Show()
    self.m_listview:Hide()
  else
    self.m_tipsFrame:Hide()
    self.m_listview:Show()
  end
end

function MapTemplateCommendView:GetListViewSize()
  return self.m_listview:GetRealWidth2(), self.m_listview:GetRealHeight2()
end

function MapTemplateCommendView:GetListViewItemCell(idx)
  return self.m_listview:cellAtIndex(idx)
end

function MapTemplateCommendView:UpdateListView(dataCount, isAreaRefresh)
  dataCount = dataCount or 0
  self:ShowNoMapTips(dataCount == 0)
  local w, h = self:GetListViewSize()
  self.m_listview:initData(w, h, 4, 5, isAreaRefresh or false)
end

function MapTemplateCommendView:UpdateItem(item, data)
  if not item or not data then
    return
  end
  local mapName = data.name or ""
  self:GetChild("Title", item):SetText(ReplaceFilterString(mapName))
  GetMapThumbnail(data, self:GetChild("Pic", item):GetName())
  local authorName = data.author_name or ""
  self:GetChild("AuthorName", item):SetText(ReplaceFilterString(authorName))
  local buyType = data.temptype
  local buyTypeTxtId = self.define.buyTypeNameTxtId[buyType + 1] or 34407
  self:GetChild("PayType", item):SetText(GetS(buyTypeTxtId))
  GetInst("MapKindMgr"):ShowKind(data.label, 1, 1, data.worldtype, self:GetChild("TypeName", item), self:GetChild("TypeIcon", item), nil)
  local size = data.size or 0
  local statusBtn = self:GetChild("DownloadBtn", item)
  self:GetChild("Size", statusBtn):SetText(string.format("%0.2f", size / 1048576) .. "M")
  UpdateDownloadBtnStatus(item:GetName(), data)
end
