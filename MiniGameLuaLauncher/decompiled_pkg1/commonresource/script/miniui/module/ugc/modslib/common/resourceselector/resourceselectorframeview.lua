local ResourceSelectorFrameView = ClassEx("ResourceSelectorFrameView", ClassList.UIBaseView)

function ResourceSelectorFrameView:Create(param)
  return ClassList.ResourceSelectorFrameView.new(param)
end

function ResourceSelectorFrameView:Init()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(3000)
end

function ResourceSelectorFrameView:RefreshUI(model, Library, LibraryType)
  self.model = model
  self.curLibrary = {}
  self.curLibrary = Library
  self.curLibraryType = LibraryType
  self:UpdateTabBtn(self.curLibrary.Class)
end

function ResourceSelectorFrameView:SetTitleName(titlename)
  self.widgets.titleTxt:setText(titlename)
end

function ResourceSelectorFrameView:UpdateTabBtn(tablist)
  local count = 0
  if tablist then
    count = #tablist
  end
  self.widgets.tabList:setNumItems(count)
  self.widgets.tabList:setSelectedIndex(0)
end

function ResourceSelectorFrameView:TabListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if not self.curLibrary.Class or not self.curLibrary.Class[index] then
    return
  end
  local btn = tolua.cast(obj, "miniui.GButton")
  if btn then
    local tabBtnStrID = self.curLibrary.Class[index].TabBtnStrID
    if tabBtnStrID then
      local name = btn:getChild("text")
      name:setText(GetS(tabBtnStrID))
    end
  end
end

function ResourceSelectorFrameView:UpdateTabBtnChecked(index)
  self.tabIndex = index
  self.widgets.tabList:setSelectedIndex(index - 1)
end

function ResourceSelectorFrameView:InitListView()
  local table_data = {}
  if self.curLibraryType and self.curLibrary then
    local selIndex = self.model:GetClass()
    if self.curLibrary.Class[selIndex] then
      table_data = self.curLibrary.Class[selIndex].defList
    end
  end
  local count = #table_data
  self.widgets.itemList:setNumItems(count)
  self.widgets.itemList:setSelectedIndex(0)
end

function ResourceSelectorFrameView:ListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local table_data = {}
  if self.curLibraryType and self.curLibrary then
    local selIndex = self.model:GetClass()
    if self.curLibrary.Class[selIndex] then
      table_data = self.curLibrary.Class[selIndex].defList
    end
  end
  local datainfo = table_data[index]
  if not datainfo then
    return
  end
  local btn = tolua.cast(obj, "miniui.GButton")
  if btn then
    local icon = btn:getChild("icon")
    if datainfo.SetIconFunc then
      datainfo:SetIconFunc(icon)
    end
    local itemDef = ItemDefCsv:get(datainfo.ID)
    if itemDef and itemDef.UnlockFlag > 0 then
      if not isItemUnlockByItemId(datainfo.ID) then
        icon:setGrayed(true)
      else
        icon:setGrayed(false)
      end
    else
      icon:setGrayed(false)
    end
  end
end

function ResourceSelectorFrameView:UpdateDescInfo(def, none)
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

function ResourceSelectorFrameView:openSearchPanel()
  self.widgets.itemList:setVisible(false)
  self.widgets.resultNode:setVisible(true)
end

function ResourceSelectorFrameView:closeSearchPanel(clear)
  self.widgets.itemList:setVisible(true)
  self.widgets.resultNode:setVisible(false)
  if clear then
  end
end

function ResourceSelectorFrameView:getSearchEditInput()
  return self.widgets.searchIlb:getText()
end

function ResourceSelectorFrameView:ShowSearchText(inputText)
  self.widgets.resultTitle:setText(GenerateUBBStr(GetS(21737, inputText)))
end

function ResourceSelectorFrameView:showSearchContent(itemdatalist)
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

function ResourceSelectorFrameView:ResultListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if not self.search_data[index] then
    return
  end
  local data = self.search_data[index]
  local btn = tolua.cast(obj, "miniui.GButton")
  if btn then
    local icon = btn:getChild("icon")
    if data.SetIconFunc then
      data:SetIconFunc(icon)
    end
    local itemDef = ItemDefCsv:get(data.ID)
    if itemDef and itemDef.UnlockFlag > 0 then
      if not isItemUnlockByItemId(data.ID) then
        icon:setGrayed(true)
      else
        icon:setGrayed(false)
      end
    else
      icon:setGrayed(false)
    end
  end
end

function ResourceSelectorFrameView:UpdateSearchCell(index)
  local def = self.search_data[index]
  if not def then
    return
  end
  local itemDef = ItemDefCsv:get(def.ID)
  if itemDef and itemDef.UnlockFlag > 0 then
    local unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
    if not unlock then
      ShowItemUnLockTips(hasUnlockInfo)
      return
    end
  end
  if def then
    self.model:SetCurSelectID(def.ID)
    if def.objDef and def.objDef.gamemod and def.objDef.gamemod:isExportMod() then
      UpdateTipsFrame(def.Name .. "-#cFFFFFF" .. def.objDef.gamemod:getName(), 0)
    else
      UpdateTipsFrame(def.Name, 0)
    end
  end
end
