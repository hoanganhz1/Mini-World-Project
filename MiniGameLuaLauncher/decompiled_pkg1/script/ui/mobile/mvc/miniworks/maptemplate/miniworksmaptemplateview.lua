local MiniWorksMapTemplateView = Class("MiniWorksMapTemplateView", ClassList.UIBaseView)

function MiniWorksMapTemplateView:Create(param)
  return ClassList.MiniWorksMapTemplateView.new(param)
end

function MiniWorksMapTemplateView:Init()
  self.m_listView = self:GetChild("ListView")
  self.m_tipsFrame = self:GetChild("TipsFrame")
  self.m_buyTypeFrame = self:GetChild("BuyTypeFrame")
  self.m_filterTxt = getglobal("MiniWorksMapTemplateTopFrameFilterBtnType")
  self.m_sortTxt = getglobal("MiniWorksMapTemplateTopFrameSortBtnType")
  self.m_listPlane = self:GetChild("Plane", self.m_listView)
  local strtxt = self.define.commendTxt
  local scale = UIFrameMgr:GetScreenScale()
  local title = getglobal("MiniWorksMapTemplateTopFrameQualityTemplateBtnText")
  local more = getglobal("MiniWorksMapTemplateTopFrameQualityTemplateBtnMore")
  title:SetText(strtxt)
  more:SetPoint("left", "MiniWorksMapTemplateTopFrameQualityTemplateBtnText", "left", math.min(title:GetWidth(), title:GetTextExtentWidth(strtxt) / scale) + 8, -4)
end

function MiniWorksMapTemplateView:GetListView()
  return self.m_listView
end

function MiniWorksMapTemplateView:ShowNoMapTips(isShow)
  if isShow then
    self.m_tipsFrame:Show()
    self.m_listView:Hide()
  else
    self.m_tipsFrame:Hide()
    self.m_listView:Show()
  end
end

function MiniWorksMapTemplateView:GetFilterTxt()
  return self.m_filterTxt
end

function MiniWorksMapTemplateView:UpdateSortTxt(txt)
  if txt and txt ~= "" then
    self.m_sortTxt:SetText(txt)
  end
end

function MiniWorksMapTemplateView:InitBuyTypeFrameBtns(id)
  for i, v in ipairs(self.define.buyTypeNameId) do
    local check = self.m_buyTypeFrame:GetName() .. "Filter" .. i .. "Checked"
    local name = self.m_buyTypeFrame:GetName() .. "Filter" .. i .. "Font"
    getglobal(name):SetText(GetS(v))
    if i == id then
      getglobal(check):Show()
      getglobal("MiniWorksMapTemplateTopFrameBuyTypeBtnType"):SetText(GetS(v))
    end
  end
end

function MiniWorksMapTemplateView:ShowBuyTypeFrame(isShow)
  if isShow then
    self.m_buyTypeFrame:Show()
  else
    self.m_buyTypeFrame:Hide()
  end
end

function MiniWorksMapTemplateView:UpdateBuyTypeFrameBtns(id)
  for i, v in ipairs(self.define.buyTypeNameId) do
    local check = self.m_buyTypeFrame:GetName() .. "Filter" .. i .. "Checked"
    local name = self.m_buyTypeFrame:GetName() .. "Filter" .. i .. "Font"
    if i == id then
      getglobal(check):Show()
      getglobal(name):SetTextColor(255, 255, 255)
      getglobal("MiniWorksMapTemplateTopFrameBuyTypeBtnType"):SetText(GetS(v))
    else
      getglobal(check):Hide()
      getglobal(name):SetTextColor(185, 185, 185)
    end
  end
end

function MiniWorksMapTemplateView:UpdateItem(item, data)
  if not item or not data then
    return
  end
  local mapName = data.name or ""
  self:GetChild("Title", item):SetText(ReplaceFilterString(mapName))
  GetMapThumbnail(data, self:GetChild("Pic", item):GetName())
  local authorname = self:GetChild("AuthorName", item)
  if authorname then
    local authorName = data.author_name or ""
    local authorUin = data.author_uin
    G_VipNamePreFixEntrency(authorname, authorUin, authorName, {
      r = 255,
      g = 255,
      b = 255
    })
  end
  local temptype = data.temptype
  if temptype then
    local typeNameId = 34407
    if self.define.buyTypeNameId[temptype + 1] then
      typeNameId = self.define.buyTypeNameId[temptype + 1]
    end
    self:GetChild("PayType", item):SetText(GetS(typeNameId))
  end
  GetInst("MapKindMgr"):ShowKind(data.label, 1, 1, data.worldtype, self:GetChild("TypeName", item), self:GetChild("TypeIcon", item), nil)
  local size = data.size or 0
  local statusBtn = self:GetChild("DownloadBtn", item)
  self:GetChild("Size", statusBtn):SetText(string.format("%0.2f", size / 1048576) .. "M")
  UpdateDownloadBtnStatus(item:GetName(), data)
end

function MiniWorksMapTemplateView:UpdateListView(isStatic)
  local isStatic = isStatic or false
  local listWidth = self.m_listView:GetRealWidth2()
  local listHeight = self.m_listView:GetRealHeight2()
  self.m_listView:initData(listWidth, listHeight, 2, 4, isStatic)
end

function MiniWorksMapTemplateView:SetPlaneHeight(h)
  if h then
    self.m_listPlane:SetHeight(h)
  end
end

function MiniWorksMapTemplateView:SetPlanePos(x, y)
  if x and y then
    self.m_listPlane:SetAnchorOffset(x, y)
  end
end
