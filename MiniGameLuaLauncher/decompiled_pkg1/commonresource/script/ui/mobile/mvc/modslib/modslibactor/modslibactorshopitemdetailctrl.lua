local ModsLibActorShopItemDetailCtrl = Class("ModsLibActorShopItemDetailCtrl", ClassList.UIBaseCtrl)

function ModsLibActorShopItemDetailCtrl:Create(param)
  return ClassList.ModsLibActorShopItemDetailCtrl.new(param)
end

function ModsLibActorShopItemDetailCtrl:Init(param)
  self.define.titleId = 21711
end

function ModsLibActorShopItemDetailCtrl:Start()
end

function ModsLibActorShopItemDetailCtrl:Refresh()
  self.view:SetTitle(self.define.titleId)
  local curIndex = self.model:GetIncomingParam().curIndex
  self.view:UpdateNpcStoreItemSet(curIndex)
  if NpcStoreTable.config.Attr[8] then
    self.define.ADState = NpcStoreTable.config.Attr[8].CurVal
  end
end

function ModsLibActorShopItemDetailCtrl:Reset()
end

function ModsLibActorShopItemDetailCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ModsLibActorShopItemDetailCtrl:SliderLeftBtnClicked()
  local value = getglobal(this:GetParent() .. "Bar"):GetValue()
  local index = this:GetParentFrame():GetClientID()
  if index == 4 then
    value = value - 5
  else
    value = value - 1
  end
  if value < 0 then
    value = 0
  elseif index == 2 or index == 3 then
    if value < 1 then
      value = 1
    end
  elseif index == 4 and value < 5 then
    value = 5
  end
  getglobal(this:GetParent() .. "Bar"):SetValue(value)
  NpcStoreTable.config.Attr[index + 2].CurVal = tonumber(value)
end

function ModsLibActorShopItemDetailCtrl:SliderValueChanged()
  local value = this:GetValue()
  local ratio = (value - this:GetMinValue()) / (this:GetMaxValue() - this:GetMinValue())
  if 1 < ratio then
    ratio = 1
  end
  if ratio < 0 then
    ratio = 0
  end
  local width = math.floor(328 * ratio)
  getglobal(this:GetName() .. "Pro"):ChangeTexUVWidth(width)
  getglobal(this:GetName() .. "Pro"):SetWidth(width)
  local index = this:GetParentFrame():GetClientID()
  local valFont = getglobal(this:GetParent() .. "Desc")
  local id = NpcStoreTable.config.ItemID
  local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
  if index + 2 == 3 then
    local starDesc = getglobal("ModsLibActorShopItemDetailLeftPanelStarDesc")
    local starIcon = getglobal("ModsLibActorShopItemDetailLeftPanelStarIcon")
    starDesc:SetText(GetS(73) .. "*" .. value)
    if value == 0 then
      starDesc:Hide()
      starIcon:Hide()
    else
      starDesc:Show()
      starIcon:Show()
    end
  elseif index + 2 == 4 and itemDef then
    getglobal("ModsLibActorShopItemDetailLeftPanelFeatureTitle"):SetText(itemDef.Name .. "*" .. value)
  elseif index + 2 == 5 and 300 < value then
    getglobal("ModsLibActorShopItemDetailSlidingFrameSlider3Desc"):SetText(GetS(680))
    NpcStoreTable.config.Attr[index + 2].CurVal = tonumber(value)
    return
  elseif index + 2 == 6 then
    getglobal("ModsLibActorShopItemDetailSlidingFrameSlider4Desc"):SetText(value .. GetS(6283))
    NpcStoreTable.config.Attr[index + 2].CurVal = tonumber(value)
    return
  end
  valFont:SetText(value)
  NpcStoreTable.config.Attr[index + 2].CurVal = tonumber(value)
end

function ModsLibActorShopItemDetailCtrl:SliderRightBtnClicked()
  local value = getglobal(this:GetParent() .. "Bar"):GetValue()
  local index = this:GetParentFrame():GetClientID()
  if index == 4 then
    value = value + 5
  else
    value = value + 1
  end
  if 3600 < value then
    value = 3600
  elseif index == 1 and 999 < value then
    value = 999
  elseif index == 2 and 64 < value then
    value = 64
  end
  getglobal(this:GetParent() .. "Bar"):SetValue(value)
  NpcStoreTable.config.Attr[index + 2].CurVal = tonumber(value)
end

function ModsLibActorShopItemDetailCtrl:SelBtnNumLeftBtnClicked(isAdd, index)
  Log("NpcTaskSingleSelBtnTemplateNumLeftBtn_OnClick:")
  if index then
  else
    index = this:GetParentFrame():GetParentFrame():GetClientID()
  end
  local t = NpcStoreTable.config.Attr
  local btnIndex = this:GetParentFrame():GetParentFrame():GetClientID()
  local num = t[btnIndex].CurNum
  local id = t[btnIndex].CurVal
  local leftDesc = getglobal("ModsLibActorShopItemDetailLeftPanelItemDesc" .. btnIndex)
  local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id) or ItemDefCsv:get(101)
  if isAdd then
    Log("Add:")
    if 64 <= num or not itemDef then
      return
    end
    num = num + 1
  else
    Log("Sub:")
    if num <= 1 or not itemDef then
      return
    end
    num = num - 1
  end
  t[btnIndex].CurNum = num
  getglobal("ModsLibActorShopItemDetailSlidingFrameBuyItemSet" .. btnIndex .. "NumVal"):SetText(t[btnIndex].CurNum)
  if itemDef then
    leftDesc:SetText(itemDef.Name .. "*" .. t[btnIndex].CurNum)
  end
end

function ModsLibActorShopItemDetailCtrl:SelBtnDelBtnClicked()
  Log("NpcStoreSingleSelBtnTemplateDel_OnClick:")
  local btnIndex = this:GetParentFrame():GetClientID()
  local t = NpcStoreTable.config.Attr[btnIndex]
  t.CurVal = 0
  t.CurNum = 0
  local icon = getglobal("ModsLibActorShopItemDetailSlidingFrameBuyItemSet" .. btnIndex .. "Icon")
  local addIcon = getglobal("ModsLibActorShopItemDetailSlidingFrameBuyItemSet" .. btnIndex .. "AddIcon")
  local val = getglobal("ModsLibActorShopItemDetailSlidingFrameBuyItemSet" .. btnIndex .. "NumVal")
  local delBtn = getglobal("ModsLibActorShopItemDetailSlidingFrameBuyItemSet" .. btnIndex .. "Del")
  local leftIcon = getglobal("ModsLibActorShopItemDetailLeftPanelItemIcon" .. btnIndex)
  local leftDesc = getglobal("ModsLibActorShopItemDetailLeftPanelItemDesc" .. btnIndex)
  delBtn:Hide()
  icon:Hide()
  addIcon:Show()
  leftIcon:Hide()
  leftDesc:Hide()
  val:SetText(t.CurNum)
end

function ModsLibActorShopItemDetailCtrl:SelBtnNumRightBtnClicked()
  local index = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID()
  self:SelBtnNumLeftBtnClicked(true, index)
end

function ModsLibActorShopItemDetailCtrl:DelBtnClicked()
  local index = NpcStoreTable.CurEditorIndex
  table.remove(NpcStoreTable.itemList, index)
  table.remove(NpcStore.shopItemMap, index)
  UpdateNpcStoreList()
  self:CloseBtnClicked()
end

function ModsLibActorShopItemDetailCtrl:OkBtnClicked()
  local index = NpcStoreTable.CurEditorIndex
  NpcStoreTable.itemList[index] = deep_copy_table(NpcStoreTable.config)
  SaveNpcStoreItemList()
  UpdateNpcStoreList()
  self:CloseBtnClicked()
end

function ModsLibActorShopItemDetailCtrl:SelBtnClicked()
  CurEditorUIName = this:GetName()
  SetChooseOriginalFrame("StoreItem")
end

function ModsLibActorShopItemDetailCtrl:SwitchBtnClicked(switchName, state)
  NpcStoreTable.config.Attr[7].CurVal = state
  if state == 1 then
    getglobal("ModsLibActorShopItemDetailSlidingFrameSlider4"):Show()
    NpcStoreTable.config.Attr[6].CurVal = 5
    NpcStoreTable.config.Attr[7].CurVal = 1
    NpcStoreTable.config.Attr[6].CanShow = true
    getglobal("ModsLibActorShopItemDetailSlidingFrameSlider4Bar"):SetValue(1)
  else
    getglobal("ModsLibActorShopItemDetailSlidingFrameSlider4"):Hide()
    NpcStoreTable.config.Attr[6].CurVal = 0
    NpcStoreTable.config.Attr[7].CurVal = 0
    NpcStoreTable.config.Attr[6].CanShow = false
  end
end

function ModsLibActorShopItemDetailCtrl:OnADSwitchMouseDown()
  if self.define.ADState == 0 then
    self.define.ADState = 1
  else
    self.define.ADState = 0
  end
  if not NpcStoreTable.config.Attr[8] then
    NpcStoreTable.config.Attr[8] = {}
  end
  NpcStoreTable.config.Attr[8].CurVal = self.define.ADState
  self.view:ShowSwitch(self.define.ADState)
end

function ModsLibActorShopItemDetailCtrl:OnADSwitchNameClick()
  self.view:ShowADSwitchTips()
end

function ModsLibActorShopItemDetailCtrl:OnADSwitchTipsClick()
  self.view:HideADSwitchTips()
end
