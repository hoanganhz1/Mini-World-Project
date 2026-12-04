local InlayView = Class("InlayView", ClassList.UIBaseView)

function InlayView:Create(param)
  return ClassList.InlayView.new(param)
end

function InlayView:Init()
  self.itemList = {}
  self.stuffList = {}
  self.stuffList2 = {}
  self.fuelList = {}
  self.fuelList2 = {}
  self.modelEffects = {}
  self:InitInlayFrame()
  getglobal("InlayTitleName"):SetText(GetS(2091))
end

function InlayView:Refresh()
  for k, v in pairs(self.itemList) do
    v.InlayItem:Hide()
  end
  self.equipIcon:Hide()
  self:DetachView(self:GetModelView())
  self:InitInlayFrame()
end

function InlayView:InitInlayFrame()
  self.equipIcon = getglobal("InlayEquipIcon")
  for i = 1, self.define.InlayGridNum do
    local InlayItem = getglobal("InlayItemGrid" .. i)
    local icon = getglobal(InlayItem:GetName() .. "Icon")
    local num = getglobal(InlayItem:GetName() .. "Count")
    local durbkg = getglobal(InlayItem:GetName() .. "DurBkg")
    local durbar = getglobal(InlayItem:GetName() .. "Duration")
    local lack = getglobal(InlayItem:GetName() .. "Lack")
    local forbid = getglobal(InlayItem:GetName() .. "Forbid")
    local desc = getglobal(InlayItem:GetName() .. "Desc")
    local table = {}
    table.InlayItem = InlayItem
    table.icon = icon
    table.num = num
    table.durbkg = durbkg
    table.durbar = durbar
    table.lack = lack
    table.forbid = forbid
    table.desc = desc
    self.itemList[InlayItem:GetClientID() - 1] = table
  end
  for i = 1, self.define.MaterialGridNum do
    local j = (i - 1) % 4
    local stuffItem = getglobal("InlayStuffListBoxItem" .. i)
    local stuffItemIcon = getglobal("InlayStuffListBoxItem" .. i .. "Icon")
    local stuffItemNum = getglobal("InlayStuffListBoxItem" .. i .. "Count")
    local stuffItemDurbkg = getglobal("InlayStuffListBoxItem" .. i .. "DurBkg")
    local stuffItemDurbar = getglobal("InlayStuffListBoxItem" .. i .. "Duration")
    local stuffItemTexture = getglobal("InlayStuffListBoxItem" .. i .. "BoxTexture")
    local stuffItemFumoEffect1 = getglobal("InlayStuffListBoxItem" .. i .. "IconFumoEffect1")
    local stuffItemFumoEffect2 = getglobal("InlayStuffListBoxItem" .. i .. "IconFumoEffect2")
    local fuelItem = getglobal("InlayFuelListBoxItem" .. i)
    local fuelItemIcon = getglobal("InlayFuelListBoxItem" .. i .. "Icon")
    local fuelItemNum = getglobal("InlayFuelListBoxItem" .. i .. "Count")
    local fuelItemDurbkg = getglobal("InlayFuelListBoxItem" .. i .. "DurBkg")
    local fuelItemDurbar = getglobal("InlayFuelListBoxItem" .. i .. "Duration")
    local fuelItemTexture = getglobal("InlayFuelListBoxItem" .. i .. "Check")
    stuffItem:SetPoint("topleft", "InlayStuffListBoxPlane", "topleft", j * 83, math.floor((i - 1) / 4) * 82)
    fuelItem:SetPoint("topleft", "InlayFuelListBoxPlane", "topleft", j * 83, math.floor((i - 1) / 4) * 82)
    local stuffTable = {}
    stuffTable.stuffItem = stuffItem
    stuffTable.stuffItemIcon = stuffItemIcon
    stuffTable.stuffItemNum = stuffItemNum
    stuffTable.stuffItemDurbkg = stuffItemDurbkg
    stuffTable.stuffItemDurbar = stuffItemDurbar
    stuffTable.stuffItemTexture = stuffItemTexture
    stuffTable.stuffItemFumoEffect1 = stuffItemFumoEffect1
    stuffTable.stuffItemFumoEffect2 = stuffItemFumoEffect2
    self.stuffList[i] = stuffTable
    self.stuffList2[stuffItem:GetName()] = stuffTable
    local fuelTable = {}
    fuelTable.fuelItem = fuelItem
    fuelTable.fuelItemIcon = fuelItemIcon
    fuelTable.fuelItemNum = fuelItemNum
    fuelTable.fuelItemDurbkg = fuelItemDurbkg
    fuelTable.fuelItemDurbar = fuelItemDurbar
    fuelTable.fuelItemTexture = fuelItemTexture
    self.fuelList[i] = fuelTable
    self.fuelList2[fuelItem:GetName()] = fuelTable
  end
  self.modelview = getglobal("InlayActorPanelView")
end

function InlayView:GetFurnaceItemList()
  return self.itemList
end

function InlayView:GetStuffList()
  return self.stuffList
end

function InlayView:GetStuffList2()
  return self.stuffList2
end

function InlayView:GetFuelList()
  return self.fuelList
end

function InlayView:GetFuelList2()
  return self.fuelList2
end

function InlayView:GetModelView()
  return self.modelview
end

function InlayView:DetachView(actorView, grid_index)
  if not actorView then
    return
  end
  local actor = actorView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    for _, v in pairs(self.modelEffects) do
      UIActorBodyManager:stopMotion(actor, v)
    end
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(actor)
    else
      actor:detachUIModelView(actorView)
    end
    self.modelEffects = {}
  end
  actorView:detachRootNode()
end

function InlayView:ShowModelView(itemId)
  local actorView = self:GetModelView()
  if not actorView then
    return
  end
  self:DetachView(actorView)
  local yaw, pitch = 30, 0
  local r = self.define.VIEW_RADIUS
  local y = math.sin(math.rad(pitch)) * r
  local tmpR = math.cos(math.rad(pitch)) * r
  local z = math.cos(math.rad(yaw)) * tmpR
  local x = math.sin(math.rad(yaw)) * tmpR
  actorView:setActorPosition(0, 0, 0)
  actorView:setCameraAngle(yaw, pitch, 0)
  actorView:setCameraPosition(-x, y + 200, -z)
  local actor = UIActorBodyManager:getItemsBody(itemId)
  if actor then
    for _, v in pairs(self.modelEffects) do
      UIActorBodyManager:playMotion(actor, v)
    end
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(actor, 0, false)
    else
      actor:attachUIModelView(actorView, 0, false)
    end
  end
end

function InlayView:UpdateEffects(grid_index)
  local itemid = ClientBackpack:getGridItem(grid_index)
  local toolDef = ToolDefCsv:get(itemid)
  if not toolDef then
    return {}
  end
  local effecttype = math.modf(toolDef.EnchantEffectScale / 10000)
  
  local function getEff()
    local ret = {}
    local numenchant = ClientBackpack:getGridEnchantNum(grid_index)
    if 0 < numenchant then
      for i = 1, numenchant do
        local def = DefMgr:getEnchantDef(ClientBackpack:getGridEnchantId(grid_index, i - 1))
        if def then
          local effect = effecttype == 1 and def.effect2 or def.effect
          if effect then
            table.insert(ret, effect)
          end
        end
      end
    else
      local num = ClientBackpack:getRuneNum(grid_index)
      for i = 1, num do
        local runeItem = ClientBackpack:getRuneItem(grid_index, i - 1)
        if runeItem then
          local def = runeItem:getRuneDef()
          if def then
            local effect = effecttype == 1 and def.effect2 or def.effect
            if effect then
              table.insert(ret, effect)
            end
          end
        end
      end
    end
    return ret
  end
  
  self.modelEffects = getEff() or {}
end

function InlayView:GetFuelList2()
  return self.fuelList2
end

function InlayView:UpdateItemInfo(grid_index)
  if not RuneSubSystem then
    return
  end
  local itemid = ClientBackpack:getGridItem(grid_index)
  local itemDef = ItemDefCsv:get(itemid)
  self.equipIcon:Hide()
  self:DetachView(self:GetModelView())
  if not itemDef then
    return
  end
  if itemDef.Model ~= "" then
    self:UpdateEffects(grid_index)
    self:ShowModelView(itemid)
  else
    SetItemIcon(self.equipIcon, itemid)
    self.equipIcon:Show()
  end
  local stuffNum = getNumOfItemCanAddRune(itemDef.StuffType) or 0
  for k, v in pairs(self.itemList) do
    v.desc:Hide()
    v.forbid:Show()
    v.InlayItem:Hide()
    v.icon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
    if stuffNum > k - RUNE_INLAY_CONTAINER_INDEX then
      v.InlayItem:Show()
    end
  end
  self:UpdateItemCanRune(grid_index)
end

function InlayView:UpdateItemCanRune(grid_index)
  if not RuneSubSystem then
    return
  end
  local itemid = ClientBackpack:getGridItem(grid_index)
  if itemid == 0 then
    return
  end
  local itemDef = ItemDefCsv:get(itemid)
  local stuffNum = getNumOfItemCanAddRune(itemDef.StuffType) or 0
  local runeNum = ClientBackpack:getRuneNum(grid_index) or 0
  local maxNum = math.min(stuffNum, runeNum + 1)
  print("maxNummaxNummaxNummaxNum", maxNum)
  for i = 1, maxNum do
    local index = RUNE_INLAY_CONTAINER_INDEX + i - 1
    local lt = self.itemList[index]
    local id = 0
    local gridRuneItemData
    if i <= runeNum then
      gridRuneItemData = ClientBackpack:getRuneItem(grid_index, i - 1)
      if gridRuneItemData then
        id = gridRuneItemData:getRuneItemId()
      end
    end
    local runeDesc = GetRuneDisplayName(grid_index)
    if 0 < id then
      SetItemIcon(lt.icon, id, ClientBackpack:getGridUserdataStr(grid_index))
      lt.desc:SetText(runeDesc[i] or "")
      lt.desc:Show()
    end
    lt.forbid:Hide()
  end
end
