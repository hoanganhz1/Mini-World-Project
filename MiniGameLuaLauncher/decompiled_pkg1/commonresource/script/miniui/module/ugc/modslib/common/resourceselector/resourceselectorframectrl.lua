local ResourceSelectorFrameCtrl = ClassEx("ResourceSelectorFrameCtrl", ClassList.UIBaseCtrl)

function ResourceSelectorFrameCtrl:Create(param)
  return ClassList.ResourceSelectorFrameCtrl.new(param)
end

function ResourceSelectorFrameCtrl:Init(param)
  self.define.libraryType = {
    {configName = "itemdef"},
    {configName = "itemdef"},
    {configName = "itemdef"},
    {configName = "monster"},
    {configName = "buffdef"},
    {configName = "triggeract"},
    {
      configName = "particledef"
    },
    {configName = "sounddef"},
    {configName = "itemdef"}
  }
end

function ResourceSelectorFrameCtrl:Start()
end

function ResourceSelectorFrameCtrl:Reset()
end

function ResourceSelectorFrameCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  local LibraryType = param.useLibrary
  self:closeSearchPanel(true)
  if LibraryType and 0 < LibraryType then
    local Library = self.model:SelectLibraryByType(LibraryType)
    self.curLibrary = Library
    self.curLibraryType = LibraryType
    local titleName = self.model:GetCurLibraryTitle()
    self.view:RefreshUI(self.model, Library, LibraryType)
    self.view:SetTitleName(titleName)
    self:TabBtnOnClick(0)
  end
end

function ResourceSelectorFrameCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("ResourceSelectorFrameAutoGen")
end

function ResourceSelectorFrameCtrl:OKBtnClicked()
  local ID = self.model:GetCurSelectID()
  local transfromID = ID or 0
  local typeix = self.model:GetCurLibraryType()
  if typeix and 0 < typeix then
    local configName = self.define.libraryType[typeix].configName
    if configName == "buffdef" or configName == "itemdef" or configName == "monster" then
      local typename = configName == "buffdef" and "status" or configName == "itemdef" and "item" or "actor"
      if typeix == 1 then
        typename = "block"
      end
      local PluginAllocate = SSMgrResource:GetPluginAllocate()
      if PluginAllocate then
        local modpacketid
        local sstype = self.model:GetIncomingParam().sstype
        if sstype and sstype.modpacketid then
          modpacketid = sstype.modpacketid
        end
        transfromID = PluginAllocate:TransfomCurrent2Origin(modpacketid, typename, transfromID, true)
      end
    end
  end
  local param = self.model:GetIncomingParam()
  local callback = param.callback
  if transfromID == 0 then
    callback(nil)
  else
    callback(transfromID)
  end
  self:CloseBtnClicked()
end

function ResourceSelectorFrameCtrl:TabBtnOnClick(index)
  if index == 0 then
    index = index + 1
  else
    self:closeSearchPanel()
  end
  self.model:SetClass(index)
  self.view:UpdateTabBtnChecked(index)
  self.view:InitListView()
end

function ResourceSelectorFrameCtrl:TabListClickItem(context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = self.view.widgets.tabList:getChildIndex(item)
  index = index + 1
  self:TabBtnOnClick(index)
end

function ResourceSelectorFrameCtrl:CellBtnClicked()
  local index = this:GetClientID()
  local ID = self.model:SetCurSelectID(index + 1)
end

function ResourceSelectorFrameCtrl:ItemListClickItem(context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = self.view.widgets.itemList:getChildIndex(item)
  index = index + 1
  local table_data = {}
  if self.curLibraryType and self.curLibrary then
    local selIndex = self.model:GetClass()
    if self.curLibrary.Class[selIndex] then
      table_data = self.curLibrary.Class[selIndex].defList
    end
  end
  local def = table_data[index]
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
  self.model:SetCurSelectID(def.ID)
  if def.objDef and def.objDef.gamemod and def.objDef.gamemod:isExportMod() then
    UpdateTipsFrame(def.Name .. "-#cFFFFFF" .. def.objDef.gamemod:getName(), 0)
  else
    UpdateTipsFrame(def.Name, 0)
  end
end

function ResourceSelectorFrameCtrl:SearchBackBtnClicked()
  local index, selectIdx = self.model:GetTmpCurTabIndex()
  self.model:SetClass(index)
  self.view:UpdateTabBtnChecked(index)
  self.view.widgets.itemList:setSelectedIndex(index - 1)
  self:closeSearchPanel()
end

function ResourceSelectorFrameCtrl:SearchBtnClicked()
  local text = self.view:getSearchEditInput()
  if text == "" or text == nil then
    ShowGameTips(GetS(21739))
    return
  end
  if string.len(text) > 45 then
    text = string.sub(text, 1, 45)
  end
  local data = self.model:loadSearchData()
  self.view:ShowSearchText(text)
  self:openSearchPanel()
  local itemIdList = SearchAlgorithm.Search(text, data, true)
  self:showSearchContent(itemIdList)
end

function ResourceSelectorFrameCtrl:SearchIlbLostFocus(context)
  local text = self.view.widgets.searchIlb:getText()
  text = DefMgr:filterString(text)
  self.view.widgets.searchIlb:setText(text)
end

function ResourceSelectorFrameCtrl:SearchIlbKeyReturn(context)
  self:SearchBtnClicked()
end

function ResourceSelectorFrameCtrl:SearchIlbTextChange(context)
  local text = self.view.widgets.searchIlb:getText()
  text = DefMgr:filterString(text)
  self.view.widgets.searchIlb:setText(text)
end

function ResourceSelectorFrameCtrl:openSearchPanel()
  self.view:openSearchPanel()
  self.model:SaveTmpCurTabIndex()
  self.model:SetClass(0)
  self.view:UpdateTabBtnChecked(-1)
end

function ResourceSelectorFrameCtrl:closeSearchPanel(clear)
  self.view:closeSearchPanel(clear)
  self.model:ClearmpCurTabIndex()
  self.model:SetCurSelectID(0)
end

function ResourceSelectorFrameCtrl:showSearchContent(itemIdList)
  local itemdatalist = self.model:getDataByIdList(itemIdList)
  self.view:showSearchContent(itemdatalist)
end

function ResourceSelectorFrameCtrl:ResultListClickItem(context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = self.view.widgets.resultList:getChildIndex(item)
  index = index + 1
  self.view:UpdateSearchCell(index)
end

function ResourceSelectorFrameCtrl:OnFrameBgMaskClicked()
  self:CloseBtnClicked()
end
