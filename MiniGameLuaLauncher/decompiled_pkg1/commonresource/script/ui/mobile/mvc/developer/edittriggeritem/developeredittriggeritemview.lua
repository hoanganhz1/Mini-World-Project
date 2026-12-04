local DeveloperEditTriggerItemView = Class("DeveloperEditTriggerItemView", ClassList.UIBaseView)

function DeveloperEditTriggerItemView:Create(param)
  return ClassList.DeveloperEditTriggerItemView.new(param)
end

function DeveloperEditTriggerItemView:Init()
  self.titleText = getglobal("DeveloperEditTriggerItemTitle")
  self.tabList = getglobal("DeveloperEditTriggerItemTabList")
  self.optionList = getglobal("DeveloperEditTriggerItemOptionList")
  self.searchContent = getglobal("DeveloperEditTriggerItemSearchContent")
  self.editText = getglobal("DeveloperEditTriggerItemSearchEdit")
  self.searchTitle = getglobal("DeveloperEditTriggerItemSearchContentTitle")
  self.searchNull = getglobal("DeveloperEditTriggerItemSearchContentNull")
  self.searchNullTitle = getglobal("DeveloperEditTriggerItemSearchContentNullTitle")
  self.listFrame = getglobal("DeveloperEditTriggerItemSearchContentOptionList")
  self.listPanel = getglobal("DeveloperEditTriggerItemSearchContentOptionListPlane")
  self.tagItemTab = {}
end

function DeveloperEditTriggerItemView:getSearchEditInput()
  return self.editText:GetText()
end

function DeveloperEditTriggerItemView:ShowSearchText(inputText)
  PEC_Tools.SetUiTextSelfAdaptionWidth(self.searchTitle, GetS(21737, inputText))
  self.searchTitle:Show()
end

function DeveloperEditTriggerItemView:openSearchPanel()
  self.optionList:Hide()
  self.searchContent:Show()
end

function DeveloperEditTriggerItemView:closeSearchPanel()
  self.optionList:Show()
  self.searchContent:Hide()
end

function DeveloperEditTriggerItemView:UpdateTitle(title)
  self.titleText:SetText(title)
end

function DeveloperEditTriggerItemView:UpdateTabList(params)
  local tabConfig = params.typeConfig
  local firstTabIndex = 0
  local y = 7
  for i = 1, self.define.tabList.count do
    local tab = self:GetChild("Tab" .. i, self.tabList)
    local tabTitle = self:GetChild("Title", tab)
    if tabConfig[i] then
      if firstTabIndex == 0 then
        firstTabIndex = i
      end
      if tabConfig[i][1] then
        tab:Show()
        tabTitle:SetText(tabConfig[i][1].ChildName or tabConfig[i][1].TypeName or self.define.enumTitle)
        tab:SetPoint("top", "DeveloperEditTriggerItemTabListPlane", "top", 0, y)
        y = y + self.define.tabList.height
        self:UpdateTabBtnNewTagCount(i, params, tabConfig[i][1].ChildType)
      else
        tab:Hide()
      end
    else
      tab:Hide()
    end
  end
  if y > self.define.tabList.planeBaseHeight then
    self:GetChild("Plane", self.tabList):SetSize(self.define.tabList.planeBaseWidth, y)
  else
    self:GetChild("Plane", self.tabList):SetSize(self.define.tabList.planeBaseWidth, self.define.tabList.planeBaseHeight)
  end
  return firstTabIndex
end

function DeveloperEditTriggerItemView:UpdateTabBtnNewTagCount(index, params, childType)
  local tab = self:GetChild("Tab" .. index, self.tabList)
  if not tab then
    return
  end
  local triggerCtrl = params.triggerCtrl
  local selectCtrl = params.selectCtrl
  local NewRedTag = self:GetChild("NewRedTag", tab)
  local NewNumberTag = self:GetChild("NewNumberTag", tab)
  if triggerCtrl then
    local count = triggerCtrl.model:GetNewTriggerItemDefCount(params.type, childType)
    if 0 < count then
      NewRedTag:Show()
      NewNumberTag:Show()
      NewNumberTag:SetText(count)
    else
      NewRedTag:Hide()
      NewNumberTag:Hide()
    end
  elseif selectCtrl then
    local count = selectCtrl.model:GetNewTriggerFuncDefCount(index)
    if 0 < count then
      NewRedTag:Show()
      NewNumberTag:Show()
      NewNumberTag:SetText(count)
    else
      NewRedTag:Hide()
      NewNumberTag:Hide()
    end
  else
    NewRedTag:Hide()
    NewNumberTag:Hide()
  end
end

function DeveloperEditTriggerItemView:UpdateTabState(tabIndex)
  for i = 1, self.define.tabList.count do
    local tab = self:GetChild("Tab" .. i, self.tabList)
    local tabNormal = self:GetChild("Normal", tab)
    local tabChecked = self:GetChild("Checked", tab)
    local tabName = self:GetChild("Title", tab)
    if i == tabIndex then
      tabNormal:Hide()
      tabChecked:Show()
      tabName:SetTextColor(55, 54, 49)
    else
      tabNormal:Show()
      tabChecked:Hide()
      tabName:SetTextColor(55, 54, 48)
    end
  end
end

function DeveloperEditTriggerItemView:UpdateOptionList(tabIndex, params)
  local tabConfig = params.typeConfig
  self.define.optionList.OptionCfgTmp = params.typeConfig[tabIndex]
  self.define.optionList.params = params
  self:ReloadTableView(0)
end

function DeveloperEditTriggerItemView:ReloadTableView(selIndex)
  local defoption = self.define.optionList
  self.optionList:initData(defoption.planeBaseWidth, defoption.planeBaseHeight, defoption.row, defoption.col)
  self.optionList:setCurOffsetY(0)
end

function DeveloperEditTriggerItemView:UpdateCellNewTag(cell, itemDef)
  local params = self.define.optionList.params
  local triggerCtrl = params.triggerCtrl
  local selectCtrl = params.selectCtrl
  local NewTagBG = self:GetChild("NewTagBG", cell)
  local NewTag = self:GetChild("NewTag", cell)
  if triggerCtrl then
    if triggerCtrl.model:IsNewTriggerItemDef(itemDef) then
      NewTagBG:Show()
      NewTag:Show()
      if get_game_lang() == 4 then
        NewTagBG:SetSize(65, 25)
        NewTag:SetSize(50, 19)
      end
    else
      NewTagBG:Hide()
      NewTag:Hide()
    end
  elseif selectCtrl then
    if selectCtrl.model:IsNewTriggerFuncDef(itemDef) then
      NewTagBG:Show()
      NewTag:Show()
      if get_game_lang() == 4 then
        NewTagBG:SetSize(65, 25)
        NewTag:SetSize(50, 19)
      end
    else
      NewTagBG:Hide()
      NewTag:Hide()
    end
  else
    NewTagBG:Hide()
    NewTag:Hide()
  end
end

function DeveloperEditTriggerItemView:ResetCellItemData(cell, idx)
  local optionTitle = self:GetChild("Title", cell)
  local OptionCfg = self.define.optionList.OptionCfgTmp
  local itemDef = OptionCfg[idx + 1]
  if itemDef and optionTitle then
    cell:Show()
    optionTitle:SetText(itemDef.Name or itemDef.EnumName)
    self:UpdateCellNewTag(cell, itemDef)
  else
    cell:Hide()
  end
end

function DeveloperEditTriggerItemOptionList_tableCellAtIndex(tableview, idx)
  local self = DeveloperEditTriggerItemView
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    local cell_name = self.define.optionList.OptionViewName .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Button", cell_name, self.define.optionList.OptionItemName, self.define.optionList.OptionViewName)
  end
  self:ResetCellItemData(cell, idx)
  return cell
end

function DeveloperEditTriggerItemOptionList_tableCellTouched(tableview, cell)
  local index = cell:GetClientID()
end

function DeveloperEditTriggerItemOptionList_numberOfCellsInTableView(tableview)
  if not DeveloperEditTriggerItemView.define.optionList.OptionCfgTmp then
    return 0
  end
  return #DeveloperEditTriggerItemView.define.optionList.OptionCfgTmp
end

function DeveloperEditTriggerItemOptionList_tableCellSizeForIndex(tableview, idx)
  local colidx = math.mod(idx, 4)
  return DeveloperEditTriggerItemView.define.optionList.width * colidx, 0, DeveloperEditTriggerItemView.define.optionList.width, DeveloperEditTriggerItemView.define.optionList.height
end

function DeveloperEditTriggerItemOptionList_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function DeveloperEditTriggerItemView:showSearchContent(lastloadnum, itemdatalist)
  for key, tagItem in ipairs(self.tagItemTab) do
    tagItem:Hide()
  end
  local datasize = #itemdatalist
  if datasize <= 0 then
    self.searchNull:Show()
    self.searchNullTitle:Show()
  else
    self.searchNull:Hide()
    self.searchNullTitle:Hide()
  end
  self.tag = 0
  self.listHeight = 0
  self.tagHeight = 0
  self.curIdx = nil
  local tagIndex = 0
  
  local function listviewCallBack(idx, name)
    local listitem = getglobal(name)
    if idx > datasize then
      listitem:Hide()
      return
    end
    local itemwidth, itemheight = 268, 76
    local itemdata = itemdatalist[idx]
    local tag = math.floor(itemdata.order / 1000)
    if tag ~= self.tag then
      self.tag = tag
      if self.curIdx ~= nil and math.mod(self.curIdx, 4) ~= 3 then
        self.listHeight = self.listHeight + itemheight
      end
      tagIndex = tagIndex + 1
      local name = "DeveloperEditTriggerSearchItem" .. tagIndex .. "Tag"
      local tagItem
      if self.tagItemTab[tagIndex] then
        tagItem = self.tagItemTab[tagIndex]
      else
        tagItem = UIFrameMgr:CreateFrameByTemplate("Frame", name, "DeveloperEditTriggerOptionTagTemplate", "DeveloperEditTriggerItemSearchContentOptionList")
        table.insert(self.tagItemTab, tagItem)
      end
      tagItem:SetPoint("topleft", "DeveloperEditTriggerItemSearchContentOptionListPlane", "topleft", 10, self.listHeight + self.tagHeight)
      tagItem:Show()
      local text = getglobal(name .. "Title")
      text:SetText(itemdata.title .. ":")
      self.tagHeight = self.tagHeight + tagItem:GetHeight()
      self.curIdx = 0
    else
      self.curIdx = self.curIdx + 1
    end
    local x = math.mod(self.curIdx, 4) * itemwidth
    listitem:SetPoint("topleft", "DeveloperEditTriggerItemSearchContentOptionListPlane", "topleft", x, self.listHeight + self.tagHeight)
    listitem:Show()
    local cell = getglobal("DeveloperEditTriggerSearchItem" .. idx)
    local text = self:GetChild("Title", cell)
    text:SetText(itemdata.name)
    listitem:SetClientID(itemdata.order)
    self:UpdateCellNewTag(cell, itemdata.def)
    if math.mod(self.curIdx, 4) == 3 then
      self.listHeight = self.listHeight + itemheight
    elseif idx == datasize then
      self.listHeight = self.listHeight + itemheight
    end
    if idx == datasize then
      self.listHeight = self.listHeight + self.tagHeight
      if self.listHeight < self.listFrame:GetHeight() then
        self.listHeight = self.listFrame:GetHeight()
      end
      self.listPanel:SetHeight(self.listHeight)
      self.listFrame:scrollToTop()
    end
  end
  
  lastloadnum = math.max(datasize, lastloadnum)
  local onceload, functab = 4, {}
  for i = 1, lastloadnum do
    table.insert(functab, {
      name = "DeveloperEditTriggerSearchItem" .. i,
      tmpname = self.define.optionList.OptionItemName,
      parentname = "DeveloperEditTriggerItemSearchContentOptionList",
      tmptypename = "Button",
      clientid = i,
      idx = i,
      func = listviewCallBack
    })
    if i % onceload == 0 or i == lastloadnum then
      listviewMgr:createListItemsAsync(functab)
      functab = {}
    end
  end
end
