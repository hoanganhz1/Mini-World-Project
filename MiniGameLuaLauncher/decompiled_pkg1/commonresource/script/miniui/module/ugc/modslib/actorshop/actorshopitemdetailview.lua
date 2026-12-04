local ActorShopItemDetailView = ClassEx("ActorShopItemDetailView", ClassList.UIBaseView)

function ActorShopItemDetailView:Create(param)
  return ClassList.ActorShopItemDetailView.new(param)
end

function ActorShopItemDetailView:Init()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2900)
end

function ActorShopItemDetailView:SetTitle(titleId)
  self.widgets.title:setText(GetS(titleId))
end

function ActorShopItemDetailView:UpdateSliderValueTxt(index, value)
  if self.widgets["sliderValue_" .. index] and value then
    local valueStr = value
    if index == 3 and 300 < value then
      valueStr = GetS(680)
    elseif index == 4 then
      valueStr = value .. GetS(6283)
    end
    self.widgets["sliderValue_" .. index]:setText(valueStr)
  end
end

function ActorShopItemDetailView:UpdateSliderChanged(index, value)
  local id = NpcStoreTable.config.ItemID
  local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
  if index == 1 then
    local starIcon = self.widgets.itemIcon1
    local starDesc = self.widgets.itemDesc1
    starDesc:setText(GetS(73) .. "*" .. value)
    if value == 0 then
      starDesc:setVisible(false)
      starIcon:setVisible(false)
    else
      starDesc:setVisible(true)
      starIcon:setVisible(true)
    end
  elseif index == 2 and itemDef then
    self.widgets.infoTitle:setText(itemDef.Name .. "*" .. value)
  end
  self:UpdateSliderValueTxt(index, value)
end

function ActorShopItemDetailView:UpdateNpcStoreItemSet(index)
  if #NpcStoreTable.itemList > 0 then
    t = NpcStoreTable.itemList[index].Attr
    NpcStoreTable.config.Attr = deep_copy_table(NpcStoreTable.itemList[index].Attr)
    NpcStoreTable.config.ItemID = NpcStoreTable.itemList[index].ItemID
  end
  local t = NpcStoreTable.config.Attr
  local id = NpcStoreTable.config.ItemID
  local itemDef = ItemDefCsv:getAutoUseForeignID(id) or ModEditorMgr:getBlockItemDefById(id) or ModEditorMgr:getItemDefById(id) or ItemDefCsv:get(101)
  local itemDef1 = ItemDefCsv:getAutoUseForeignID(t[1].CurVal) or ModEditorMgr:getBlockItemDefById(t[1].CurVal) or ModEditorMgr:getItemDefById(t[1].CurVal) or ItemDefCsv:get(101)
  local itemDef2 = ItemDefCsv:getAutoUseForeignID(t[2].CurVal) or ModEditorMgr:getBlockItemDefById(t[2].CurVal) or ModEditorMgr:getItemDefById(t[2].CurVal) or ItemDefCsv:get(101)
  self.widgets.itemIcon2:setVisible(true)
  self.widgets.itemIcon3:setVisible(true)
  self.widgets.itemDesc2:setVisible(true)
  self.widgets.itemDesc3:setVisible(true)
  self.widgets.selectIconSetIcon_1:setVisible(true)
  self.widgets.selectIconSetIcon_2:setVisible(true)
  self.widgets.itemDesc1:setText(GetS(73) .. "*" .. t[3].CurVal)
  self.widgets.infoTitle:setText(itemDef.Name .. "*" .. t[4].CurVal)
  NpcStoreTable.CurEditorIndex = tonumber(index)
  self.widgets.itemDesc2:setText(t[1].CurNum)
  self.widgets.itemDesc3:setText(t[2].CurNum)
  if itemDef and itemDef.ID then
    MiniuiSetItemIcon(itemDef.ID, self.widgets.infoIcon)
  end
  if itemDef1 and 0 < t[1].CurNum then
    self.widgets.itemDesc2:setText(itemDef1.Name .. "*" .. t[1].CurNum)
    MiniuiSetItemIcon(itemDef1.ID, self.widgets.itemIcon2)
    self.widgets.itemIcon2:setVisible(true)
    self.widgets.itemDesc2:setVisible(true)
    self.widgets.selectIconTxt_1:setText(t[1].CurNum)
    self.widgets.selectIconDelBtn_1:setVisible(true)
  else
    self.widgets.itemIcon2:setVisible(false)
    self.widgets.itemDesc2:setVisible(false)
    self.widgets.selectIconTxt_1:setText(0)
    self.widgets.selectIconSetIcon_1:setVisible(false)
    self.widgets.selectIconDelBtn_1:setVisible(false)
  end
  if itemDef2 and 0 < t[2].CurNum then
    self.widgets.itemDesc3:setText(itemDef2.Name .. "*" .. t[2].CurNum)
    MiniuiSetItemIcon(itemDef2.ID, self.widgets.itemIcon3)
    self.widgets.itemIcon3:setVisible(true)
    self.widgets.itemDesc3:setVisible(true)
    self.widgets.selectIconTxt_2:setText(t[2].CurNum)
    self.widgets.selectIconDelBtn_2:setVisible(true)
  else
    self.widgets.itemIcon3:setVisible(false)
    self.widgets.itemDesc3:setVisible(false)
    self.widgets.selectIconTxt_2:setText(0)
    self.widgets.selectIconSetIcon_2:setVisible(false)
    self.widgets.selectIconDelBtn_2:setVisible(false)
  end
  local pY_1 = self.widgets.switchPnl_1:getY()
  local pY_2 = self.widgets.sliderPnl_2:getY()
  if check_apiid_ver_conditions(ns_version.npcShopSwitch) then
    self.widgets.switchPnl_1:setVisible(true)
    self.widgets.sliderPnl_2:setY(pY_2)
    self.widgets.switchTipsTxt:setText(GenerateUBBStr(GetS(21642)))
  else
    self.widgets.switchPnl_1:setVisible(false)
    self.widgets.sliderPnl_2:setY(pY_1)
  end
  for i = 1, #t do
    if t[i].Type == "Selection" then
      if self.widgets["selectIconSetIcon_" .. i] then
        if i == 1 and itemDef1 then
          MiniuiSetItemIcon(itemDef1.ID, self.widgets["selectIconSetIcon_" .. i])
        elseif i == 2 and itemDef2 then
          MiniuiSetItemIcon(itemDef2.ID, self.widgets["selectIconSetIcon_" .. i])
        else
          MiniuiSetItemIcon(t[i].CurVal, self.widgets["selectIconSetIcon_" .. i])
        end
      end
    elseif t[i].Type == "Slider" then
      if self.widgets["sliderPnl_" .. i - 2] then
        local slider = self.widgets["slider_" .. i - 2]
        local title = self.widgets["sliderTitle_" .. i - 2]
        title:setText(GetS(t[i].Name_StringID))
        slider:setMin(t[i].Min)
        slider:setMax(t[i].Max)
        slider:setUseNewCalpre(true)
        slider:setWholeNumbers(true)
        self:UpdateSliderChanged(i - 2, t[i].CurVal)
        slider:setValue(t[i].CurVal)
      end
    elseif t[i].Type == "Switch" then
      local state = false
      if t[i].CurVal == 1 then
        state = true
      end
      self.widgets.switchBtn_2:setSelected(state)
      self.widgets.sliderPnl_4:setVisible(state)
    elseif t[i].Type == "ADSwitch" then
      local state = false
      if t[i].CurVal == 1 then
        state = true
      end
      self.widgets.switchBtn_1:setSelected(state)
    end
  end
end

function ActorShopItemDetailView:ShowADSwitchTips()
  self.widgets.switchTips:setVisible(true)
  self.widgets.tipsMask:setVisible(true)
end

function ActorShopItemDetailView:HideADSwitchTips()
  self.widgets.switchTips:setVisible(false)
  self.widgets.tipsMask:setVisible(false)
end

function ActorShopItemDetailView:UpdateIconAndDesc(index, val)
  local t = NpcStoreTable.config.Attr[index]
  local icon = self.widgets["selectIconSetIcon_" .. index]
  local numTxt = self.widgets["selectIconTxt_" .. index]
  local addIcon = self.widgets["selectIconAddIcon_" .. index]
  local delBtn = self.widgets["selectIconDelBtn_" .. index]
  local leftIcon = self.widgets["itemIcon" .. index + 1]
  local leftDesc = self.widgets["itemDesc" .. index + 1]
  if ModEditorMgr:getCurrentEditModUuid() ~= ModMgr:getMapDefaultModUUID() and ModEditorMgr:getCurrentEditModUuid() ~= ModMgr:getUserDefaultModUUID() then
  elseif val >= USER_MOD_NEWID_BASE and CurrentEditDef then
    local paramDef = ModEditorMgr:getItemDefById(val)
    if paramDef then
      ModEditorMgr:setActorForeignId(CurrentEditDef, val, ModEditorMgr:getItemKey(paramDef))
    end
  end
  t.CurVal = val
  t.CurNum = 1
  local itemDef = ModEditorMgr:getItemDefById(t.CurVal) or ModEditorMgr:getBlockItemDefById(t.CurVal) or ItemDefCsv:get(t.CurVal)
  MiniuiSetItemIcon(t.CurVal, icon)
  MiniuiSetItemIcon(t.CurVal, leftIcon)
  if itemDef then
    leftDesc:setText(itemDef.Name .. "*" .. t.CurNum)
    leftIcon:setVisible(true)
    leftDesc:setVisible(true)
  end
  icon:setVisible(true)
  addIcon:setVisible(false)
  delBtn:setVisible(true)
  numTxt:setText(t.CurNum)
end
