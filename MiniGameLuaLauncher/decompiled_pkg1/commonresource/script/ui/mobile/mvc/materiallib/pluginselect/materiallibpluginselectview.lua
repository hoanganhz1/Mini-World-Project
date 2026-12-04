local MaterialLibPluginSelectView = Class("MaterialLibPluginSelectView", ClassList.UIBaseView)

function MaterialLibPluginSelectView:Create(param)
  return ClassList.MaterialLibPluginSelectView.new(param)
end

function MaterialLibPluginSelectView:Init()
  self.m_listView = getglobal("MaterialLibPluginSelectListView")
  self.m_emptyIcon = getglobal("MaterialLibPluginSelectEmptyIcon")
  self.m_emptyTips = getglobal("MaterialLibPluginSelectEmptyTips")
  getglobal(self.define.uiName .. "TitleFrameName"):SetText(GetS(33163))
  self:InitTabs()
  self.m_items = {}
end

function MaterialLibPluginSelectView:InitTabs()
  for i, v in ipairs(self.define.tabConfig) do
    local leftFrameName = "MaterialLibPluginSelectLeftFrame"
    local btn = UIFrameMgr:CreateFrameByTemplate("Button", "MaterialLibPluginSelectTabBtn" .. i, "PluginTabBtnTemplate", leftFrameName)
    btn:SetClientID(v.index)
    if btn then
      self:GetChild("Font", btn):SetText(GetS(v.nameId))
      btn:SetPoint("topleft", leftFrameName, "topleft", 14, 20)
    end
  end
end

function MaterialLibPluginSelectView:ShowEmptyView()
  self.m_emptyIcon:Show()
  self.m_emptyTips:Show()
  self.m_listView:Hide()
end

function MaterialLibPluginSelectView:HideEmptyView()
  self.m_emptyIcon:Hide()
  self.m_emptyTips:Hide()
  self.m_listView:Show()
end

function MaterialLibPluginSelectView:UpdateListView()
  local width = self.m_listView:GetRealWidth2()
  local height = self.m_listView:GetRealHeight2()
  self.m_items = {}
  self.m_listView:initData(width, height, 2, 3)
  self:UpdateItemsSelected(self.define.curPluginIndex)
end

function MaterialLibPluginSelectView:UpdatePluginItem(item, data, index)
  if item and data then
    local content = self:GetChild("Content", item)
    local img = self:GetChild("Image", content)
    local msg = self:GetChild("Message", content)
    local authorTxt = self:GetChild("Author", msg)
    local sizeTxt = self:GetChild("Size", msg)
    local nameTxt = self:GetChild("Name", msg)
    local selected = self:GetChild("Selected", item)
    local size = 0
    if data.size then
      size = GetChangeM(data.size)
    end
    if data.rootDir and ModEditorMgr:checkFileExist(data.rootDir .. "/icon.png_") then
      img:SetTexture(data.rootDir .. "/icon.png_")
    else
      img:SetTexture("ui/mobile/texture0/bigtex/cjk_tydt02.png")
    end
    authorTxt:SetText(data.author or "")
    sizeTxt:SetText(size .. "M")
    nameTxt:SetText(data.name or "")
    if self.define.curPluginIndex == index then
      selected:Show()
    else
      selected:Hide()
    end
  end
end

function MaterialLibPluginSelectView:UpdateItemsSelected(index)
  local lastItem = self.m_listView:cellAtIndex(self.define.curPluginIndex - 1)
  if lastItem then
    local selected = self:GetChild("Selected", lastItem)
    selected:Hide()
  end
  local selectItem = self.m_listView:cellAtIndex(index - 1)
  if selectItem then
    local selected = self:GetChild("Selected", selectItem)
    selected:Show()
  end
  self.define.curPluginIndex = index
end

function MaterialLibPluginSelectListView_tableCellAtIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("MaterialLibPluginSelect"):UpdateCellInfo(tableview, idx)
end

function MaterialLibPluginSelectListView_numberOfCellsInTableView(tableview)
  return GetInst("UIManager"):GetCtrl("MaterialLibPluginSelect"):GetCellCount()
end

function MaterialLibPluginSelectListView_tableCellSizeForIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("MaterialLibPluginSelect"):GetCellSize(idx)
end

function MaterialLibPluginSelectListView_tableCellWillRecycle(tableview, cell)
  return GetInst("UIManager"):GetCtrl("MaterialLibPluginSelect"):RecycleCell(cell)
end
