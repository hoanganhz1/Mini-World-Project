local ActorShopItemDetailCtrl = ClassEx("ActorShopItemDetailCtrl", ClassList.UIBaseCtrl)

function ActorShopItemDetailCtrl:Create(param)
  return ClassList.ActorShopItemDetailCtrl.new(param)
end

function ActorShopItemDetailCtrl:Init(param)
  self.define.titleId = 21711
  self.define.config = {
    TitlePnlCount = 2,
    SliderPnlCount = 4,
    SelectIconCount = 2,
    SwitchPnlCount = 2
  }
end

function ActorShopItemDetailCtrl:Start()
end

function ActorShopItemDetailCtrl:Refresh()
  self.view:SetTitle(self.define.titleId)
  local curIndex = self.model:GetIncomingParam().curIndex
  self.view:UpdateNpcStoreItemSet(curIndex)
  if NpcStoreTable.config.Attr[8] then
    self.define.ADState = NpcStoreTable.config.Attr[8].CurVal
  end
end

function ActorShopItemDetailCtrl:Reset()
end

function ActorShopItemDetailCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("ActorShopItemDetailAutoGen")
end

function ActorShopItemDetailCtrl:SliderLeftBtnClicked(index)
  local slider = self.view.widgets["slider_" .. index]
  local value = slider:getValue()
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
  slider:setValue(value)
  self.view:UpdateSliderChanged(index, value)
  NpcStoreTable.config.Attr[index + 2].CurVal = tonumber(value)
end

function ActorShopItemDetailCtrl:SliderValueChanged(index)
  local slider = self.view.widgets["slider_" .. index]
  local value = slider:getValue()
  self.view:UpdateSliderChanged(index, value)
  NpcStoreTable.config.Attr[index + 2].CurVal = tonumber(value)
end

function ActorShopItemDetailCtrl:SliderRightBtnClicked(index)
  local slider = self.view.widgets["slider_" .. index]
  local value = slider:getValue()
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
  slider:setValue(value)
  self.view:UpdateSliderChanged(index, value)
  NpcStoreTable.config.Attr[index + 2].CurVal = tonumber(value)
end

function ActorShopItemDetailCtrl:SelBtnNumLeftBtnClicked(index, isAdd)
  local t = NpcStoreTable.config.Attr
  local num = t[index].CurNum
  local id = t[index].CurVal
  local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id) or ItemDefCsv:get(101)
  if isAdd then
    if 64 <= num or not itemDef then
      return
    end
    num = num + 1
  else
    if num <= 1 or not itemDef then
      return
    end
    num = num - 1
  end
  t[index].CurNum = num
  self.view.widgets["selectIconTxt_" .. index]:setText(t[index].CurNum)
  if itemDef then
    self.view.widgets["itemDesc" .. index + 1]:setText(itemDef.Name .. "*" .. t[index].CurNum)
  end
end

function ActorShopItemDetailCtrl:SelBtnDelBtnClicked(context, index)
  context:stopPropagation()
  local t = NpcStoreTable.config.Attr[index]
  t.CurVal = 0
  t.CurNum = 0
  self.view.widgets["selectIconSetIcon_" .. index]:setVisible(false)
  self.view.widgets["selectIconAddIcon_" .. index]:setVisible(true)
  self.view.widgets["selectIconDelBtn_" .. index]:setVisible(false)
  self.view.widgets["itemIcon" .. index + 1]:setVisible(false)
  self.view.widgets["itemDesc" .. index + 1]:setVisible(false)
  self.view.widgets["selectIconTxt_" .. index]:setText(t.CurNum)
end

function ActorShopItemDetailCtrl:SelBtnNumRightBtnClicked(index)
  self:SelBtnNumLeftBtnClicked(index, true)
end

function ActorShopItemDetailCtrl:DelBtnClicked()
  local index = NpcStoreTable.CurEditorIndex
  table.remove(NpcStoreTable.itemList, index)
  table.remove(NpcStore.shopItemMap, index)
  UpdateNpcStoreList()
  self:CloseBtnClicked()
end

function ActorShopItemDetailCtrl:OkBtnClicked()
  local index = NpcStoreTable.CurEditorIndex
  NpcStoreTable.itemList[index] = deep_copy_table(NpcStoreTable.config)
  SaveNpcStoreItemList()
  UpdateNpcStoreList()
  self:CloseBtnClicked()
end

function ActorShopItemDetailCtrl:SelBtnClicked(index)
  local function callback(type, val)
    if not tolua.isnull(self.view.root) and self.view.UpdateIconAndDesc then
      self.view:UpdateIconAndDesc(index, val)
    end
  end
  
  SetChooseOriginalFrame("StoreItem", callback)
end

function ActorShopItemDetailCtrl:SwitchBtnClicked(index)
  local state = self.view.widgets["switchBtn_" .. index]:isSelected()
  if index == 1 then
    self:OnADSwitchMouseDown()
  else
    NpcStoreTable.config.Attr[7].CurVal = state
    if state then
      local value = 5
      NpcStoreTable.config.Attr[6].CurVal = value
      NpcStoreTable.config.Attr[7].CurVal = 1
      NpcStoreTable.config.Attr[6].CanShow = true
      self.view.widgets.slider_4:setValue(value)
      self.view.widgets.sliderPnl_4:setVisible(true)
      self.view:UpdateSliderValueTxt(4, value)
    else
      NpcStoreTable.config.Attr[6].CurVal = 0
      NpcStoreTable.config.Attr[7].CurVal = 0
      NpcStoreTable.config.Attr[6].CanShow = false
      self.view.widgets.sliderPnl_4:setVisible(false)
    end
  end
end

function ActorShopItemDetailCtrl:SwitchTitleBtnClicked(index)
  if index == 1 then
    self:ADSwitchNameClicked()
  end
end

function ActorShopItemDetailCtrl:OnADSwitchMouseDown()
  if self.define.ADState == 0 then
    self.define.ADState = 1
  else
    self.define.ADState = 0
  end
  if not NpcStoreTable.config.Attr[8] then
    NpcStoreTable.config.Attr[8] = {}
  end
  NpcStoreTable.config.Attr[8].CurVal = self.define.ADState
end

function ActorShopItemDetailCtrl:ADSwitchNameClicked()
  self.view:ShowADSwitchTips()
end

function ActorShopItemDetailCtrl:TipsMaskClicked()
  self.view:HideADSwitchTips()
end
