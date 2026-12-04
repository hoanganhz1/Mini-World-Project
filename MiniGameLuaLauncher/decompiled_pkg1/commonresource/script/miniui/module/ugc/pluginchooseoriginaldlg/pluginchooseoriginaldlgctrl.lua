local PluginChooseOriginalDlgCtrl = Class("PluginChooseOriginalDlgCtrl", ClassList.UIBaseCtrl)

function PluginChooseOriginalDlgCtrl:Create(param)
  return ClassList.PluginChooseOriginalDlgCtrl.new(param)
end

function PluginChooseOriginalDlgCtrl:Init(param)
  self.super:Init(param)
end

function PluginChooseOriginalDlgCtrl:Start()
  self:RegisterEvents()
  self.currentTabIdx = 1
  self.currentPluginIdx = -1
  self.dataType = 0
  self.replaceBlocks = {}
end

function PluginChooseOriginalDlgCtrl:Refresh()
  self.super:Refresh()
  local paramData = self.model:GetIncomingParam()
  if not paramData then
    MiniLog("Not have param data")
    self:CloseUI()
    return
  end
  if paramData.tabListData then
    self.dataType = 1
  elseif paramData.useLibrary and type(paramData.useLibrary) == "number" and paramData.useLibrary > 0 then
    self.dataType = 2
    local curLibrary = self.model:SelectLibraryByType(paramData.useLibrary)
    if not curLibrary then
      MiniLog("Dialog library not find data")
      self:CloseUI()
      return
    end
  else
    MiniLog("Dialog not have effect data")
    self:CloseUI()
    return
  end
  self:SetTitle(paramData.isReplaceBlock)
  self:SetReplaccBlockPage()
  self:SetTickUI()
  self:SetSureBtnDisable(true)
  self:RefreshTabList()
  self:RefreshPluginList()
end

function PluginChooseOriginalDlgCtrl:Reset()
  self.super:Reset()
  self.model:ResetData()
end

function PluginChooseOriginalDlgCtrl:onRemove()
  self:UnRegisterEvents()
  self.model:ResetData()
  self.currentTabIdx = 1
  self.currentPluginIdx = -1
  self.replaceBlocks = {}
end

function PluginChooseOriginalDlgCtrl:RegisterEvents()
  if self.view.widgets.tabList then
    GetInst("MiniUIComponents"):setCallback(self.view.widgets.tabList, "GList.itemRenderer", function(comp, idx, obj)
      if self.TabListCellRenderer then
        self:TabListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_tablist_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tabList, UIEventType_ClickItem, function(obj, context)
      if self.TablistClickItem then
        self:TablistClickItem(obj, context)
      end
      context:stopPropagation()
    end)
  end
  if self.view.widgets.pluginList then
    GetInst("MiniUIComponents"):setCallback(self.view.widgets.pluginList, "GList.itemRenderer", function(comp, idx, obj)
      if self.PluginListCellRenderer then
        self:PluginListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_pluginList_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.pluginList, UIEventType_ClickItem, function(obj, context)
      if self.PluginListClickItem then
        self:PluginListClickItem(obj, context)
      end
      context:stopPropagation()
    end)
  end
  if self.view.widgets.replaceBlockList then
    GetInst("MiniUIComponents"):setCallback(self.view.widgets.replaceBlockList, "GList.itemRenderer", function(comp, idx, obj)
      if self.ReplaceBlockCellRenderer then
        self:ReplaceBlockCellRenderer(comp, idx, obj)
      end
    end)
    self.click_replaceBlockList_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.replaceBlockList, UIEventType_ClickItem, function(obj, context)
      if self.ReplaceBlockListClickItem then
        self:ReplaceBlockListClickItem(obj, context)
      end
      context:stopPropagation()
    end)
  end
  if self.view.widgets.closeBtn then
    self.click_closeBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseUIWithCallBack()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.sureBtn then
    self.click_sureBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sureBtn, UIEventType_Click, function(obj, context)
      self:OnSureBtnClick()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.tickBtn then
    self.click_tickBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tickBtn, UIEventType_Click, function(obj, context)
      self:OnTickBtnClick()
      context:stopPropagation()
    end)
  end
end

function PluginChooseOriginalDlgCtrl:UnRegisterEvents()
  if self.view.widgets.closeBtn and self.click_closeBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.closeBtn, self.click_closeBtn_key)
    self.click_closeBtn_key = nil
  end
  if self.view.widgets.tabList and self.click_tablist_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.tabList, self.click_tablist_key)
    self.click_tablist_key = nil
  end
  if self.view.widgets.pluginList and self.click_pluginList_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.pluginList, self.click_pluginList_key)
    self.click_pluginList_key = nil
  end
  if self.view.widgets.replaceBlockList and self.click_replaceBlockList_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.replaceBlockList, self.click_replaceBlockList_key)
    self.click_replaceBlockList_key = nil
  end
  if self.view.widgets.sureBtn and self.click_sureBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.sureBtn, self.click_sureBtn_key)
    self.click_sureBtn_key = nil
  end
  if self.view.widgets.tickBtn and self.click_tickBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.tickBtn, self.click_tickBtn_key)
    self.click_tickBtn_key = nil
  end
end

function PluginChooseOriginalDlgCtrl:CloseUI()
  GetInst("MiniUIManager"):CloseUI("PluginChooseOriginalDlgAutoGen")
end

function PluginChooseOriginalDlgCtrl:CloseUIWithCallBack()
  local cancelCallBack = self.model:GetIncomingParam().cancelCallBack
  if cancelCallBack then
    cancelCallBack()
  end
  GetInst("MiniUIManager"):CloseUI("PluginChooseOriginalDlgAutoGen")
end

function PluginChooseOriginalDlgCtrl:OnSureBtnClick()
  local okCallBack = self.model:GetIncomingParam().okCallBack
  local param = {}
  param.tabIndex = self.currentTabIdx
  param.pluginIndex = self.currentPluginIdx
  if self.currentPluginIdx > 0 then
    if self.dataType == 1 then
      param.blockID = self.model:GetIncomingParam().tabListData[self.currentTabIdx].BlockList[self.currentPluginIdx].Def.ID
    elseif self.dataType == 2 then
      param.blockID = self.model.curLibrary.Class[self.currentTabIdx].defList[self.currentPluginIdx].ID
    end
  end
  param.IsFillAtmosphere = self.model.isOnlyFillAtmosphere
  local replaceBlockIds = self:GetSelectedReplaceBlocks()
  if replaceBlockIds and 0 < #replaceBlockIds then
    param.replaceIds = replaceBlockIds
  end
  if okCallBack then
    okCallBack(param)
  end
  self:CloseUI()
end

function PluginChooseOriginalDlgCtrl:SetFrameStrataAndLevel(param)
  self.view:SetFrameStrataAndLevel(param)
end

function PluginChooseOriginalDlgCtrl:SetTitle(isReplaceBlock)
  if self.view.widgets.title then
    local nameStr = self.model:GetIncomingParam().titleName
    if nameStr and type(nameStr) == "string" then
      self.view.widgets.title:setText(nameStr)
    else
      local titleName = self.model:GetTitle(isReplaceBlock)
      self.view.widgets.title:setText(titleName)
    end
  end
end

function PluginChooseOriginalDlgCtrl:SetSureBtnDisable(isDisable)
  if self.view.widgets.sureBtn then
    self.view.widgets.sureBtn:setGrayed(isDisable)
    if isDisable then
      self.view.widgets.sureBtn:setTouchable(false)
    else
      self.view.widgets.sureBtn:setTouchable(true)
    end
  end
end

function PluginChooseOriginalDlgCtrl:SetTickUI()
  if self.view.widgets.tickBtn then
    local isTick = self.model:GetIncomingParam().isTick
    if isTick then
      self.view.widgets.tickBtn:setVisible(true)
      self:SetTickState(true)
    else
      self.view.widgets.tickBtn:setVisible(false)
    end
  end
end

function PluginChooseOriginalDlgCtrl:OnTickBtnClick()
  if self.model.isOnlyFillAtmosphere then
    self:SetTickState(false)
  else
    self:SetTickState(true)
  end
end

function PluginChooseOriginalDlgCtrl:SetTickState(isCheck)
  if self.view.widgets.tickBtn then
    local icon = self.view.widgets.tickBtn:getChild("icon")
    if icon then
      icon:setVisible(isCheck)
    end
  end
  self.model.isOnlyFillAtmosphere = isCheck
end

function PluginChooseOriginalDlgCtrl:RefreshTabList()
  local tabListData
  if self.dataType == 1 then
    tabListData = self.model:GetIncomingParam().tabListData
  elseif self.dataType == 2 and self.model.curLibrary and self.model.curLibrary.Class then
    tabListData = self.model.curLibrary.Class
  end
  if not tabListData then
    return
  end
  if self.view.widgets.tabList then
    self.view.widgets.tabList:setNumItems(#tabListData)
    self.view.widgets.tabList:setSelectedIndex(0)
    self.currentTabIdx = 1
  end
end

function PluginChooseOriginalDlgCtrl:TabListCellRenderer(comp, idx, obj)
  local cell = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  if cell then
    local nameText = cell:getChild("lbl_name")
    if nameText then
      if self.dataType == 1 then
        local data = self.model:GetIncomingParam().tabListData[index]
        if data and data.tabName then
          nameText:setText(GetS(data.tabName))
        end
      elseif self.dataType == 2 then
        local data = self.model.curLibrary.Class[index]
        if data and data.TabBtnStrID then
          nameText:setText(GetS(data.TabBtnStrID))
        end
      end
    end
  end
end

function PluginChooseOriginalDlgCtrl:TablistClickItem(obj, context)
  if self.view.widgets.tabList then
    self.currentTabIdx = self.view.widgets.tabList:getSelectedIndex() + 1
    self:RefreshPluginList()
  end
end

function PluginChooseOriginalDlgCtrl:RefreshPluginList()
  local pluginListData, resetScrollOffset
  if self.dataType == 1 then
    resetScrollOffset = self.model:GetIncomingParam().resetScrollOffset
    pluginListData = self.model:GetIncomingParam().tabListData[self.currentTabIdx].BlockList
  elseif self.dataType == 2 then
    pluginListData = self.model.curLibrary.Class[self.currentTabIdx].defList
  end
  if not pluginListData then
    return
  end
  if self.view.widgets.pluginList then
    self.view.widgets.pluginList:setNumItems(#pluginListData)
    self.view.widgets.pluginList:setSelectedIndex(-1)
    self.currentPluginIdx = -1
    if resetScrollOffset and 0 < #pluginListData then
      self.view.widgets.pluginList:scrollToView(0)
    end
    local frameControler = self.view.widgets.mainFrame:getController("c2")
    if frameControler then
      frameControler:setSelectedIndex(0)
      if self.model:GetIncomingParam().tabListData then
        local incomingData = self.model:GetIncomingParam().tabListData[self.currentTabIdx]
        if self.dataType == 1 and #pluginListData == 0 and incomingData.showEmpty and incomingData.emptyString then
          frameControler:setSelectedIndex(1)
          self.view.widgets.emptyTips:setText(incomingData.emptyString)
        end
      end
    end
  end
  self:SetSureBtnDisable(true)
end

function PluginChooseOriginalDlgCtrl:PluginListCellRenderer(comp, idx, obj)
  local cell = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  if cell then
    local icon = cell:getChild("icon")
    if icon then
      if self.dataType == 1 then
        local data = self.model:GetIncomingParam().tabListData[self.currentTabIdx].BlockList[index]
        if data and data.Def and data.Def.ID then
          MiniuiSetItemIcon(data.Def.ID, icon)
        end
      elseif self.dataType == 2 then
        local def = self.model.curLibrary.Class[self.currentTabIdx].defList[index]
        if def and def.SetIconFunc then
          def.SetIconFunc(def, icon)
        end
      end
    end
  end
end

function PluginChooseOriginalDlgCtrl:PluginListClickItem(obj, context)
  if self.view.widgets.pluginList then
    self.currentPluginIdx = self.view.widgets.pluginList:getSelectedIndex() + 1
    if self.dataType == 1 then
      local data = self.model:GetIncomingParam().tabListData[self.currentTabIdx].BlockList[self.currentPluginIdx]
      if data and data.Def and data.Def.Name then
        UpdateTipsFrame(data.Def.Name, 0)
      end
    elseif self.dataType == 2 then
      local def = self.model.curLibrary.Class[self.currentTabIdx].defList[self.currentPluginIdx]
      if def and def.Name then
        UpdateTipsFrame(def.Name, 0)
      end
    end
    self:SetSureBtnDisable(false)
  end
end

function PluginChooseOriginalDlgCtrl:SetReplaccBlockPage()
  local frameControler = self.view.widgets.mainFrame:getController("c1")
  if not frameControler then
    return
  end
  local paramData = self.model:GetIncomingParam()
  if paramData and paramData.isReplaceBlock then
    frameControler:setSelectedIndex(1)
    self:RefreshReplaceBlockList()
  else
    frameControler:setSelectedIndex(0)
  end
end

function PluginChooseOriginalDlgCtrl:RefreshReplaceBlockList()
  local num = MapEditManager:GetCurAreaBlockNum()
  if self.view.widgets.replaceBlockList then
    if num and 0 < num then
      self.view.widgets.replaceBlockList:setVisible(true)
      self.view.widgets.replaceBlockList:setNumItems(num)
      self.view.widgets.replaceBlockList:addSelection(0, false)
    else
      self.view.widgets.replaceBlockList:setVisible(false)
    end
  end
end

function PluginChooseOriginalDlgCtrl:ReplaceBlockCellRenderer(comp, idx, obj)
  local cell = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  if cell then
    local icon = cell:getChild("icon")
    if icon then
      local blockId = MapEditManager:GetCurAreaBlockIdByIndex(idx)
      MiniuiSetItemIcon(blockId, icon)
    end
  end
end

function PluginChooseOriginalDlgCtrl:ReplaceBlockListClickItem(obj, context)
end

function PluginChooseOriginalDlgCtrl:GetSelectedReplaceBlocks()
  local replaceBlockIds = {}
  if self.view.widgets.replaceBlockList then
    local replaceBlockSelections = self.view.widgets.replaceBlockList:getSelection()
    for key, value in pairs(replaceBlockSelections) do
      local blockId = MapEditManager:GetCurAreaBlockIdByIndex(value)
      if blockId then
        table.insert(replaceBlockIds, blockId)
      end
    end
  end
  return replaceBlockIds
end
