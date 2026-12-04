local DeveloperResourceLibCtrl = Class("DeveloperResourceLibCtrl", ClassList.UIBaseCtrl)

function DeveloperResourceLibCtrl:Create(param)
  print("DeveloperResourceLibCtrl:Create:")
  return ClassList.DeveloperResourceLibCtrl.new(param)
end

function DeveloperResourceLibCtrl:Init(param)
  print("DeveloperResourceLibCtrl:Init:")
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

function DeveloperResourceLibCtrl:Start()
end

function DeveloperResourceLibCtrl:Reset()
  self.view:Reset()
end

function DeveloperResourceLibCtrl:Refresh()
  print("DeveloperResourceLibCtrl:Refresh():")
  local param = self.model:GetIncomingParam()
  local LibraryType = param.useLibrary
  print("LibraryType = ", LibraryType)
  self:closeSearchPanel(true)
  if LibraryType and 0 < LibraryType then
    local Library = self.model:SelectLibraryByType(LibraryType)
    local titleName = self.model:GetCurLibraryTitle()
    self.view:UpdateLibraryData(Library, LibraryType)
    self.view:UpdateTitle(titleName)
    self.view:UpdateTabBtnState(1)
  end
end

function DeveloperResourceLibCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function DeveloperResourceLibCtrl:OKBtnClicked()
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
  print("DeveloperResourceLibCtrl:OKBtnClicked: ID ", ID, " transfromID ", transfromID)
  local param = self.model:GetIncomingParam()
  local callback = param.callback
  if transfromID == 0 then
    callback(nil)
  else
    callback(transfromID)
  end
  self:CloseBtnClicked()
end

function DeveloperResourceLibCtrl:TabBtnClicked()
  self:closeSearchPanel()
  local index = this:GetClientID()
  self.model:SetClass(index)
  self.view:UpdateTabBtnState(index)
end

function DeveloperResourceLibCtrl:CellBtnClicked()
  print("DeveloperResourceLibCtrl:CellBtnClicked:")
  local index = this:GetClientID()
  local ID = self.model:SetCurSelectID(index + 1)
end

function DeveloperResourceLibCtrl:SearchBackBtnClicked()
  local index, selectIdx = self.model:GetTmpCurTabIndex()
  self.model:SetClass(index)
  self.view:UpdateTabBtnState(index)
  self:closeSearchPanel()
end

function DeveloperResourceLibCtrl:SearchBtnClicked()
  UIFrameMgr:setCurEditBox(nil)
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

function DeveloperResourceLibCtrl:openSearchPanel()
  self.view:openSearchPanel()
  self.model:SaveTmpCurTabIndex()
  self.model:SetClass(0)
  self.view:UpdateTabBtnState(0)
end

function DeveloperResourceLibCtrl:closeSearchPanel(clear)
  self.view:closeSearchPanel(clear)
  self.model:ClearmpCurTabIndex()
  self.model:SetCurSelectID(0)
end

function DeveloperResourceLibCtrl:showSearchContent(itemIdList)
  local itemdatalist = self.model:getDataByIdList(itemIdList)
  self.view:showSearchContent(itemdatalist)
end

function DeveloperResourceLibCtrl:OnFrameBgMaskClicked()
  self:CloseBtnClicked()
end
