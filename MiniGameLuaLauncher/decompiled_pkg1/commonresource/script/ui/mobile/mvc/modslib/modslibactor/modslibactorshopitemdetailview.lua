local ModsLibActorShopItemDetailView = Class("ModsLibActorShopItemDetailView", ClassList.UIBaseView)

function ModsLibActorShopItemDetailView:Create(param)
  return ClassList.ModsLibActorShopItemDetailView.new(param)
end

function ModsLibActorShopItemDetailView:Init()
end

function ModsLibActorShopItemDetailView:SetTitle(titleId)
  getglobal("ModsLibActorShopItemDetailTitleFrameName"):SetText(GetS(titleId))
  getglobal("ModsLibActorShopItemDetailSlidingFrameADSwitchName"):SetText(GetS(21641), 77, 112, 117)
end

function ModsLibActorShopItemDetailView:UpdateNpcStoreItemSet(index)
  local title = getglobal("ModsLibActorShopItemDetailLeftPanelFeatureTitle")
  local icon = getglobal("ModsLibActorShopItemDetailLeftPanelIcon")
  local starDesc = getglobal("ModsLibActorShopItemDetailLeftPanelStarDesc")
  local itemIcon1 = getglobal("ModsLibActorShopItemDetailLeftPanelItemIcon1")
  local itemDesc1 = getglobal("ModsLibActorShopItemDetailLeftPanelItemDesc1")
  local ItemNum1 = getglobal("ModsLibActorShopItemDetailSlidingFrameBuyItemSet1NumVal")
  local buyItemIcon1 = getglobal("ModsLibActorShopItemDetailSlidingFrameBuyItemSet1Icon")
  local buyItemIcon2 = getglobal("ModsLibActorShopItemDetailSlidingFrameBuyItemSet2Icon")
  local itemIcon2 = getglobal("ModsLibActorShopItemDetailLeftPanelItemIcon2")
  local itemDesc2 = getglobal("ModsLibActorShopItemDetailLeftPanelItemDesc2")
  local ItemNum2 = getglobal("ModsLibActorShopItemDetailSlidingFrameBuyItemSet2NumVal")
  local del1 = getglobal("ModsLibActorShopItemDetailSlidingFrameBuyItemSet1Del")
  local del2 = getglobal("ModsLibActorShopItemDetailSlidingFrameBuyItemSet2Del")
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
  itemIcon1:Show()
  itemIcon2:Show()
  itemDesc1:Show()
  itemDesc2:Show()
  buyItemIcon1:Show()
  buyItemIcon2:Show()
  starDesc:SetText(GetS(73) .. "*" .. t[3].CurVal)
  title:SetText(itemDef.Name .. "*" .. t[4].CurVal)
  NpcStoreTable.CurEditorIndex = tonumber(index)
  ItemNum1:SetText(t[1].CurNum)
  ItemNum2:SetText(t[2].CurNum)
  if itemDef and 0 < t[1].CurNum then
    SetItemIcon(icon, itemDef.ID)
  end
  if itemDef1 then
    itemDesc1:SetText(itemDef1.Name .. "*" .. t[1].CurNum)
    SetItemIcon(itemIcon1, itemDef1.ID)
    del1:Show()
    itemIcon1:Show()
    itemDesc1:Show()
  else
    ItemNum1:SetText(0)
    buyItemIcon1:Hide()
    itemIcon1:Hide()
    itemDesc1:Hide()
    del1:Hide()
  end
  if itemDef2 and 0 < t[2].CurNum then
    itemDesc2:SetText(itemDef2.Name .. "*" .. t[2].CurNum)
    SetItemIcon(itemIcon2, itemDef2.ID)
    del2:Show()
    itemIcon2:Show()
    itemDesc2:Show()
  else
    ItemNum2:SetText(0)
    buyItemIcon2:Hide()
    itemDesc2:Hide()
    itemIcon2:Hide()
    del2:Hide()
  end
  if check_apiid_ver_conditions(ns_version.npcShopSwitch) then
    getglobal("ModsLibActorShopItemDetailSlidingFrameADSwitch"):Show()
    getglobal("ModsLibActorShopItemDetailSlidingFrameSlider2"):SetPoint("top", "ModsLibActorShopItemDetailSlidingFrameADSwitch", "bottom", 0, 42)
  else
    getglobal("ModsLibActorShopItemDetailSlidingFrameADSwitch"):Hide()
    getglobal("ModsLibActorShopItemDetailSlidingFrameSlider2"):SetPoint("top", "ModsLibActorShopItemDetailSlidingFrameSlider1", "bottom", 0, 165)
  end
  self:ShowSwitch(0)
  for i = 1, #t do
    if t[i].Type == "Selection" then
      local btn = getglobal("ModsLibActorShopItemDetailSlidingFrameBuyItemSet" .. i)
      local icon = getglobal("ModsLibActorShopItemDetailSlidingFrameBuyItemSet" .. i .. "Icon")
      btn:SetClientID(i)
      if i == 1 and itemDef1 then
        SetItemIcon(icon, itemDef1.ID)
      elseif i == 2 and itemDef2 then
        SetItemIcon(icon, itemDef2.ID)
      else
        SetItemIcon(icon, t[i].CurVal)
      end
    elseif t[i].Type == "Slider" then
      local slider = getglobal("ModsLibActorShopItemDetailSlidingFrameSlider" .. i - 2)
      local name = getglobal("ModsLibActorShopItemDetailSlidingFrameSlider" .. i - 2 .. "Name")
      local bar = getglobal("ModsLibActorShopItemDetailSlidingFrameSlider" .. i - 2 .. "Bar")
      slider:SetClientID(i - 2)
      name:SetText(GetS(t[i].Name_StringID))
      bar:SetMaxValue(t[i].Max)
      bar:SetMinValue(t[i].Min)
      bar:SetValue(t[i].CurVal)
    elseif t[i].Type == "Switch" then
      SetSwitchBtnState("ModsLibActorShopItemDetailSlidingFrameAddItemSwitchBtn", t[i].CurVal)
      if t[i].CurVal == 0 then
        getglobal("ModsLibActorShopItemDetailSlidingFrameSlider4"):Hide()
      else
        getglobal("ModsLibActorShopItemDetailSlidingFrameSlider4"):Show()
      end
    elseif t[i].Type == "ADSwitch" then
      local state = t[i].CurVal
      self:ShowSwitch(state)
    end
  end
  getglobal("ModsLibActorShopItemDetail"):Show()
end

function ModsLibActorShopItemDetailView:ShowSwitch(state)
  local switchName = "ModsLibActorShopItemDetailSlidingFrameADSwitchBtn"
  TemplateSwitchBtn_SetState(switchName, state, true)
  local bkg = getglobal(switchName .. "Bkg")
  if state == 0 then
    bkg:Hide()
  else
    bkg:Show()
  end
end

function ModsLibActorShopItemDetailView:ShowADSwitchTips()
  local ADSwitchTips = getglobal("ModsLibActorShopItemDetailADSwitchTips")
  ADSwitchTips:Show()
  local ADSwitchTipsBkg = getglobal("ModsLibActorShopItemDetailADSwitchTipsBkg")
  ADSwitchTipsBkg:SetPoint("top", "ModsLibActorShopItemDetailSlidingFrameADSwitchName", "bottomright", 20, 8)
end

function ModsLibActorShopItemDetailView:HideADSwitchTips()
  local ADSwitchTips = getglobal("ModsLibActorShopItemDetailADSwitchTips")
  ADSwitchTips:Hide()
end
