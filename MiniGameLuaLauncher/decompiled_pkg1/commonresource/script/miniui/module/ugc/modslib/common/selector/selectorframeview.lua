local SelectorFrameView = ClassEx("SelectorFrameView", ClassList.UIBaseView)

function SelectorFrameView:Create(param)
  return ClassList.SelectorFrameView.new(param)
end

function SelectorFrameView:Init()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(3000)
end

function SelectorFrameView:RefreshUI(model)
  self.model = model
  local incomingParam = self.model:GetIncomingParam()
  self.incomingParam = incomingParam
  if incomingParam.viewType == self.define.viewType.tab then
    self.mainController:setSelectedIndex(0)
  elseif incomingParam.viewType == self.define.viewType.tabAndDesc then
    self.mainController:setSelectedIndex(1)
  else
    self.mainController:setSelectedIndex(2)
  end
  self:SetSelectorInfoIconFunc(incomingParam.SetSelectorInfoIcon)
  self:SetTitleName(incomingParam.titlename)
  self:UpdateTabBtn(incomingParam.tablist)
end

function SelectorFrameView:SetTitleName(titlename)
  self.widgets.titleTxt:setText(titlename)
end

function SelectorFrameView:UpdateTabBtn(tablist)
  local count = 0
  if tablist then
    count = #tablist
  end
  self.widgets.tabList:setNumItems(count)
  self.widgets.tabList:setSelectedIndex(0)
end

function SelectorFrameView:TabListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if not self.incomingParam.tablist or not self.incomingParam.tablist[index] then
    return
  end
  local btn = tolua.cast(obj, "miniui.GButton")
  if btn then
    local btnname = self.incomingParam.tablist[index].btnname
    if btnname then
      local name = btn:getChild("text")
      name:setText(btnname)
    end
  end
end

function SelectorFrameView:UpdateTabBtnChecked(index)
  self.widgets.tabList:setSelectedIndex(index - 1)
end

function SelectorFrameView:InitListView()
  local count = 0
  local curTabList = self.model:GetCurSelectedTabList()
  if curTabList.datalist then
    count = #curTabList.datalist
  end
  self.widgets.itemList:setNumItems(count)
  self.widgets.itemList:setSelectedIndex(0)
  local incomingParam = self.incomingParam
  if incomingParam.viewType == self.define.viewType.tabAndDesc then
    self:UpdateDescInfo(curTabList.datalist[1].def)
  end
end

function SelectorFrameView:ListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local curTabList = self.model:GetCurSelectedTabList()
  if not curTabList or not curTabList.datalist[index] then
    return
  end
  local data = curTabList.datalist[index]
  local btn = tolua.cast(obj, "miniui.GButton")
  if btn then
    local incomingParam = self.incomingParam
    if incomingParam and incomingParam.SetIcon then
      local icon = btn:getChild("icon")
      local curTabIndex = self.model:GetCurTabIndex()
      incomingParam.SetIcon(icon, curTabIndex, index)
    end
  end
end

function SelectorFrameView:UpdateDescInfo(def, none)
  if def then
    if type(self.SetSelectorInfoIcon) == "function" then
      self.SetSelectorInfoIcon(self.widgets.infoIcon, def.Status and def.Status.IconID and def.Status.IconID or 0)
    elseif def.IconName then
      self.widgets.infoIcon:setIcon("ui/bufficons/" .. def.IconName .. ".png")
    end
    if def.Name then
      self.widgets.infoName:setText(def.Name)
    end
    if def.DescTreatment then
      self.widgets.infoDesc:setText(GenerateUBBStr(def.DescTreatment))
    elseif def.Desc then
      self.widgets.infoDesc:setText(GenerateUBBStr(def.Desc))
    end
  end
  if none then
    self.widgets.infoIcon:setIcon("ui/bufficons/unknown.png")
    self.widgets.infoName:setText("")
    self.widgets.infoDesc:setText("")
  end
end

function SelectorFrameView:SetSelectorInfoIconFunc(func)
  self.SetSelectorInfoIcon = func
end

function SelectorFrameView:openSearchPanel()
  self.widgets.itemList:setVisible(false)
  self.widgets.resultNode:setVisible(true)
end

function SelectorFrameView:closeSearchPanel(clear)
  self.widgets.itemList:setVisible(true)
  self.widgets.resultNode:setVisible(false)
  if clear then
  end
end

function SelectorFrameView:getSearchEditInput()
  return self.widgets.searchIlb:getText()
end

function SelectorFrameView:ShowSearchText(inputText)
  self.widgets.resultTitle:setText(GenerateUBBStr(GetS(21737, inputText)))
end

function SelectorFrameView:showSearchContent(itemdatalist)
  local datasize = #itemdatalist
  if datasize <= 0 then
    self.widgets.nullImg:setVisible(true)
    self.widgets.nullTitle:setVisible(true)
  else
    self.widgets.nullImg:setVisible(false)
    self.widgets.nullTitle:setVisible(false)
  end
  self.search_data = itemdatalist
  self.widgets.resultList:setNumItems(datasize)
  self.widgets.resultList:setSelectedIndex(0)
end

function SelectorFrameView:ResultListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if not self.search_data[index] then
    return
  end
  local data = self.search_data[index]
  local btn = tolua.cast(obj, "miniui.GButton")
  if btn then
    local incomingParam = self.incomingParam
    if incomingParam and incomingParam.SetIcon then
      local icon = btn:getChild("icon")
      incomingParam.SetIcon(icon, data.index1, data.index2)
    end
  end
end

function SelectorFrameView:UpdateSearchCell(index)
  local node = self.search_data[index]
  if not node then
    return
  end
  local def = node.def
  if node.Name and #node.Name then
    local modpacketid, gamemod
    if def and def.ModDescInfo and def.ModDescInfo.uuid then
      modpacketid = def.ModDescInfo.uuid
    end
    if modpacketid and ModMgr and ModMgr.getMapModByUUID then
      gamemod = ModMgr:getMapModByUUID(modpacketid)
    end
    if gamemod and gamemod:isExportMod() then
      UpdateTipsFrame(node.Name .. "-#cFFFFFF" .. gamemod:getName(), 0)
    else
      UpdateTipsFrame(node.Name, 0)
    end
  elseif node.btnname then
    UpdateTipsFrame(node.btnname .. index, 0)
  end
  local incomingParam = self.incomingParam
  if incomingParam.viewType == self.define.viewType.tabAndDesc then
    self:UpdateDescInfo(def)
  end
  return node
end
