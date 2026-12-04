local DeveloperEditTriggerItemCtrl = Class("DeveloperEditTriggerItemCtrl", ClassList.UIBaseCtrl)

function DeveloperEditTriggerItemCtrl:Create(param)
  return ClassList.DeveloperEditTriggerItemCtrl.new(param)
end

function DeveloperEditTriggerItemCtrl:Init(param)
  self.define.tabList = {
    count = 30,
    height = 70,
    planeBaseWidth = 162,
    planeBaseHeight = 620
  }
  self.define.optionList = {
    row = 9,
    col = 4,
    width = 268,
    height = 76,
    planeBaseWidth = 1070,
    planeBaseHeight = 620,
    OptionViewName = "DeveloperEditTriggerItemOptionList",
    OptionItemName = "DeveloperEditTriggerOptionBtnTemplate",
    OptionCfgTmp = {},
    params = {}
  }
  self.define.idBase = 100
  self.define.enumTitle = GetS(13023)
end

function DeveloperEditTriggerItemCtrl:Start()
end

function DeveloperEditTriggerItemCtrl:openSearchPanel()
  self.view:openSearchPanel()
  self.model:SaveTmpCurTabIndex()
  self:SelectTab(0)
end

function DeveloperEditTriggerItemCtrl:closeSearchPanel()
  self.view:closeSearchPanel()
  self.model:ClearmpCurTabIndex()
end

function DeveloperEditTriggerItemCtrl:SearchBackBtnClicked()
  local index = self.model:GetTmpCurTabIndex()
  self:SelectTab(index)
  self:closeSearchPanel()
end

function DeveloperEditTriggerItemCtrl:SearchBtnClicked()
  UIFrameMgr:setCurEditBox(nil)
  local text = self.view:getSearchEditInput()
  if text == "" or text == nil then
    ShowGameTips(GetS(21739))
    return
  end
  local data = self.model:loadSearchData()
  if string.len(text) > 45 then
    text = string.sub(text, 1, 45)
  end
  self.view:ShowSearchText(text)
  self:openSearchPanel()
  local itemIdList = SearchAlgorithm.Search(text, data, true)
  self:showSearchContent(itemIdList)
  local param = self.model:GetIncomingParam()
  local curType = GetInst("UIManager"):GetCtrl("DeveloperEditTrigger"):GetOpenFrom()
  if curType == UGCENUM.TRIGGER_FROM.TRIGGER then
    standReportEvent("5001", "TRIGGER", "StartSearch", "view", {
      cid = tostring(G_GetFromMapid()),
      standby1 = tostring(param.type)
    })
    standReportEvent("5001", "TRIGGER", "StartSearch", "click", {
      cid = tostring(G_GetFromMapid()),
      standby1 = tostring(param.type)
    })
    standReportEvent("5001", "TRIGGER", "StartSearch", "search", {
      cid = tostring(G_GetFromMapid()),
      standby1 = tostring(param.type)
    })
  elseif curType == UGCENUM.TRIGGER_FROM.UIEDITOR then
    standReportEvent("3402", "TRIGGER", "StartSearch", "view", {
      cid = tostring(G_GetFromMapid()),
      standby1 = tostring(param.type)
    })
    standReportEvent("3402", "TRIGGER", "StartSearch", "click", {
      cid = tostring(G_GetFromMapid()),
      standby1 = tostring(param.type)
    })
    standReportEvent("3402", "TRIGGER", "StartSearch", "search", {
      cid = tostring(G_GetFromMapid()),
      standby1 = tostring(param.type)
    })
  end
end

function DeveloperEditTriggerItemCtrl:OnSearcgFocusLost()
  local text = self.view:getSearchEditInput() or ""
  local param = self.model:GetIncomingParam()
  local curType = GetInst("UIManager"):GetCtrl("DeveloperEditTrigger"):GetOpenFrom()
  if curType == UGCENUM.TRIGGER_FROM.TRIGGER then
    standReportEvent("5001", "TRIGGER", "InputBox", "view", {
      cid = tostring(G_GetFromMapid()),
      standby1 = tostring(param.type),
      standby2 = text
    })
    standReportEvent("5001", "TRIGGER", "InputBox", "click", {
      cid = tostring(G_GetFromMapid()),
      standby1 = tostring(param.type),
      standby2 = text
    })
  elseif curType == UGCENUM.TRIGGER_FROM.UIEDITOR then
    standReportEvent("3402", "TRIGGER", "InputBox", "view", {
      cid = tostring(G_GetFromMapid()),
      standby1 = tostring(param.type),
      standby2 = text
    })
    standReportEvent("3402", "TRIGGER", "InputBox", "click", {
      cid = tostring(G_GetFromMapid()),
      standby1 = tostring(param.type),
      standby2 = text
    })
  end
end

function DeveloperEditTriggerItemCtrl:Refresh()
  local title = self.model:GetIncomingParam().title or ""
  self.view:UpdateTitle(title)
  self:closeSearchPanel()
  local firstTabIndex = self.view:UpdateTabList(self.model:GetIncomingParam())
  self:SelectTab(firstTabIndex)
end

function DeveloperEditTriggerItemCtrl:Reset()
  self.model:SetCurTabIndex(0)
end

function DeveloperEditTriggerItemCtrl:SelectTab(tabIndex)
  local curTabIndex = self.model:GetCurTabIndex()
  if curTabIndex ~= tabIndex then
    self.model:SetCurTabIndex(tabIndex)
    self.view:UpdateTabState(tabIndex)
    self.view:UpdateOptionList(tabIndex, self.model:GetIncomingParam())
  end
end

function DeveloperEditTriggerItemCtrl:SelectOption(optionIndex)
  self.model:SetCurOptionIndex(optionIndex)
  local curTabIndex = self.model:GetCurTabIndex()
  local curOptionIndex = optionIndex + 1
  local tabConfig = self.model:GetIncomingParam().typeConfig
  local triggerCtrl = self.model:GetIncomingParam().triggerCtrl
  local triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
  local useEnum = self.model:GetIncomingParam().useEnum
  if triggerCtrl then
    local type = self.model:GetIncomingParam().type
    local aOptionConfig = tabConfig[curTabIndex][curOptionIndex]
    local isInsert = self.model:GetIncomingParam().isInsert
    if not isInsert then
      triggerCtrl:AddItemData(type, aOptionConfig.ID)
    else
      triggerCtrl:AddItemDataByInsert(type, aOptionConfig.ID)
    end
    triggerCtrl.model:RemoveNewTriggerItemDef(aOptionConfig)
    self:SelectOptionUpData(aOptionConfig.ID)
    self.view:UpdateTabBtnNewTagCount(curTabIndex, self.model:GetIncomingParam(), aOptionConfig.ChildType)
  elseif triggerDetailCtrl then
    local aOptionConfig = tabConfig[curTabIndex][curOptionIndex]
    if not useEnum then
      triggerDetailCtrl:AddFucParam(aOptionConfig.ID)
    else
      triggerDetailCtrl:AddEnumParam(aOptionConfig.ID)
    end
    self:SelectOptionUpData(aOptionConfig.ID, true, not useEnum)
    triggerDetailCtrl:RefreshDescView()
    local selectCtrl = self.model:GetIncomingParam().selectCtrl
    if selectCtrl then
      selectCtrl.model:RemoveNewTriggerFuncDef(aOptionConfig)
      self.view:UpdateTabBtnNewTagCount(curTabIndex, self.model:GetIncomingParam(), aOptionConfig.ChildType)
    end
  end
  self:CloseBtnClicked()
end

function DeveloperEditTriggerItemCtrl:SelectOptionBySearch(order)
  local curTabIndex, curOptionIndex = self.model:getIndexByOrder(order)
  local tabConfig = self.model:GetIncomingParam().typeConfig
  local triggerCtrl = self.model:GetIncomingParam().triggerCtrl
  local triggerDetailCtrl = self.model:GetIncomingParam().triggerDetailCtrl
  local useEnum = self.model:GetIncomingParam().useEnum
  if triggerCtrl then
    local type = self.model:GetIncomingParam().type
    local aOptionConfig = tabConfig[curTabIndex][curOptionIndex]
    local isInsert = self.model:GetIncomingParam().isInsert
    if not isInsert then
      triggerCtrl:AddItemData(type, aOptionConfig.ID)
    else
      triggerCtrl:AddItemDataByInsert(type, aOptionConfig.ID)
    end
    triggerCtrl.model:RemoveNewTriggerItemDef(aOptionConfig)
    self:SelectOptionUpData(aOptionConfig.ID)
    self.view:UpdateTabBtnNewTagCount(curTabIndex, self.model:GetIncomingParam(), aOptionConfig.ChildType)
  elseif triggerDetailCtrl then
    local aOptionConfig = tabConfig[curTabIndex][curOptionIndex]
    if not useEnum then
      triggerDetailCtrl:AddFucParam(aOptionConfig.ID)
    else
      triggerDetailCtrl:AddEnumParam(aOptionConfig.ID)
    end
    self:SelectOptionUpData(aOptionConfig.ID, true, not useEnum)
    triggerDetailCtrl:RefreshDescView()
    local selectCtrl = self.model:GetIncomingParam().selectCtrl
    if selectCtrl then
      selectCtrl.model:RemoveNewTriggerFuncDef(aOptionConfig)
      self.view:UpdateTabBtnNewTagCount(curTabIndex, self.model:GetIncomingParam(), aOptionConfig.ChildType)
    end
  end
  self:CloseBtnClicked()
end

function DeveloperEditTriggerItemCtrl:SelectOptionUpData(itemid, isDetail, isFn)
  local curType = GetInst("UIManager"):GetCtrl("DeveloperEditTrigger"):GetOpenFrom()
  if curType == UGCENUM.TRIGGER_FROM.TRIGGER then
    if isDetail then
      local id = self.model:GetIncomingParam().configId
      if isFn then
        standReportEvent("5001", "TRIGGER", "AddFunction", "click", {
          cid = tostring(G_GetFromMapid()),
          standby1 = tostring(id),
          standby2 = tostring(itemid)
        })
      else
        standReportEvent("5001", "TRIGGER", "AddEnum", "click", {
          cid = tostring(G_GetFromMapid()),
          standby1 = tostring(id),
          standby2 = tostring(itemid)
        })
      end
    else
      standReportEvent("5001", "TRIGGER", "AddItem", "click", {
        cid = tostring(G_GetFromMapid()),
        standby1 = tostring(itemid)
      })
    end
  elseif curType == UGCENUM.TRIGGER_FROM.UIEDITOR then
    if isDetail then
      local id = self.model:GetIncomingParam().configId
      if isFn then
        standReportEvent("3402", "TRIGGER", "AddFunction", "click", {
          cid = tostring(G_GetFromMapid()),
          standby1 = tostring(id),
          standby2 = tostring(itemid)
        })
      else
        standReportEvent("3402", "TRIGGER", "AddEnum", "click", {
          cid = tostring(G_GetFromMapid()),
          standby1 = tostring(id),
          standby2 = tostring(itemid)
        })
      end
    else
      standReportEvent("3402", "TRIGGER", "AddItem", "click", {
        cid = tostring(G_GetFromMapid()),
        standby1 = tostring(itemid)
      })
    end
  end
end

function DeveloperEditTriggerItemCtrl:TabBtnClicked()
  local index = this:GetClientID()
  self:SelectTab(index)
  self:closeSearchPanel()
end

function DeveloperEditTriggerItemCtrl:OptionBtnClicked()
  local index = this:GetClientID()
  if 1000 < index then
    self:SelectOptionBySearch(index)
  else
    self:SelectOption(index)
  end
end

function DeveloperEditTriggerItemCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  local triggerCtrl = self.model:GetIncomingParam().triggerCtrl
  local selectCtrl = self.model:GetIncomingParam().selectCtrl
  if triggerCtrl then
    local isInsert = self.model:GetIncomingParam().isInsert
    if isInsert then
      triggerCtrl:ExitOptionInsertMode()
    end
    triggerCtrl.model:SaveClickNewTriggerItemPro()
  elseif selectCtrl then
    selectCtrl.model:SaveClickNewTriggerFuncPro()
  end
end

function DeveloperEditTriggerItemCtrl:showSearchContent(itemIdList)
  local lastloadnum = #self.model.data.loadSearchData
  local itemdatalist = self.model:getDataByIdList(itemIdList)
  self.view:showSearchContent(lastloadnum, itemdatalist)
end
