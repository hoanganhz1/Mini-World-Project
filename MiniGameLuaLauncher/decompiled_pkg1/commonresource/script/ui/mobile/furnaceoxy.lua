FURNACE_GRID_MAX = 30
CurAttachedFurnace = nil

function FurnaceOxyFrame_OnLoad()
  FurnaceOxyFrame_AddGameEvent()
  for i = 1, 3 do
    local bkg = getglobal("FurnaceOxyFrameFurnaceItem" .. i .. "Bkg")
    bkg:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    bkg:SetTexUV("img_icon_lignt.png")
  end
  for i = 1, FURNACE_GRID_MAX / 6 do
    for j = 1, 6 do
      local itembtn = getglobal("FurnaceOxyStuffBoxItem" .. (i - 1) * 6 + j)
      itembtn:SetPoint("topleft", "FurnaceOxyStuffBoxPlane", "topleft", (j - 1) * 85, (i - 1) * 83)
    end
  end
  for i = 1, FURNACE_GRID_MAX / 6 do
    for j = 1, 6 do
      local itembtn = getglobal("FurnaceOxyFuelBoxItem" .. (i - 1) * 6 + j)
      itembtn:SetPoint("topleft", "FurnaceOxyFuelBoxPlane", "topleft", (j - 1) * 85, (i - 1) * 83)
    end
  end
  OxygenKeDuLayout()
end

function OxygenKeDuLayout()
  local longNum = 3
  local shortNum = 16
  local firstName = ""
  local offsetY = 13
  local bottomOff = 0
  local y = 0
  local sum = longNum + shortNum
  local indexL = 0
  local indexS = 0
  for i = 1, sum do
    local y = -i * offsetY - bottomOff
    if i % 5 == 0 and i ~= sum then
      indexL = indexL + 1
      getglobal("OxygenDegreeFrameProgressBarL" .. indexL):SetPoint("bottomleft", "OxygenDegreeFrameProgressBar", "bottomleft", 0, y)
    else
      indexS = indexS + 1
      getglobal("OxygenDegreeFrameProgressBarS" .. indexS):SetPoint("bottomleft", "OxygenDegreeFrameProgressBar", "bottomleft", 0, y)
    end
  end
end

function FurnaceOxyFrameCloseBtn_OnClick()
  getglobal("FurnaceOxyFrame"):Hide()
end

function FurnaceOxyFrame_OnShow()
  HideAllFrame("FurnaceOxyFrame", true)
  UpdateFurnaceOxyLeftFrame()
  if CurWorld:getOWID() == NewbieWorldId then
    local taskId = AccountManager:getCurNoviceGuideTask()
    if taskId == 18 then
      HideGuideFingerFrame()
    end
  end
  if not getglobal("FurnaceOxyFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
end

function FurnaceOxyFrame_OnHide()
  ShowMainFrame()
  if CurAttachedFurnace ~= nil then
    ClientBackpack:detachContainer(CurAttachedFurnace)
  end
  getglobal("FurnaceOxyStuffBox"):resetOffsetPos()
  getglobal("FurnaceOxyFuelBox"):resetOffsetPos()
  CurMainPlayer:closeContainer()
  if not getglobal("EnchantFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
  if CurWorld:getOWID() == NewbieWorldId then
    local taskId = AccountManager:getCurNoviceGuideTask()
    if taskId == 18 then
      ShowCurNoviceGuideTask()
    end
  end
end

function FurnaceOxyFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    FurnaceOxyFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.BackPackAttribChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackAttribChange, context)
    arg1 = GameEventType.BackPackAttribChange
    FurnaceOxyFrame_OnEvent()
  end)
end

function FurnaceOxyFrame_OnEvent()
  if arg1 == "GE_BACKPACK_ATTRIB_CHANGE" and OpenContainer ~= nil then
    getglobal("FurnaceOxyFrameFuelProgressBar"):SetValue(OpenContainer:getAttrib(0))
    getglobal("FurnaceOxyFrameArrowProgressBar"):SetValue(OpenContainer:getAttrib(1))
    local oxyValue = OpenContainer:getAttrib(2)
    local valueTxt = "" .. oxyValue .. "/300"
    local OxyDegree = OpenContainer:getAttrib(3)
    getglobal("OxygenDegreeFrameValueTxt"):SetText(valueTxt)
    getglobal("OxygenDegreeFrameProgressBar"):SetValue(OxyDegree)
    local bIsExisted = OpenContainer:getAttrib(4)
    if 0 == bIsExisted then
      getglobal("testOxyCover"):SetText("#B\230\176\167\230\176\148\231\189\169\228\184\141\229\173\152\229\156\168")
    else
      getglobal("testOxyCover"):SetText("#R\230\176\167\230\176\148\231\189\169\229\173\152\229\156\168")
    end
  end
  if arg1 == "GE_BACKPACK_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    local grid_index = ge.body.backpack.grid_index
    if grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 1008 then
      UpdateFurnaceOxyLeftFrame()
    elseif grid_index >= FURNACE_OXY_START_INDEX and grid_index < FURNACE_OXY_START_INDEX + 3 then
      UpdateFurnaceOxyRightFrame(grid_index)
    end
  end
end

function UpdateFurnaceOxyLeftFrame()
  local t_furnaceStuff = {}
  local t_furnaceFuel = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local furnaceDef = DefMgr:getFurnaceDefByMaterialID(itemId)
    if furnaceDef ~= nil then
      if furnaceDef.Heat > 0 then
        table.insert(t_furnaceFuel, grid_index)
      end
      if 0 < furnaceDef.Type and 0 < furnaceDef.OxyValue then
        table.insert(t_furnaceStuff, grid_index)
      end
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local furnaceDef = DefMgr:getFurnaceDefByMaterialID(itemId)
    if furnaceDef ~= nil then
      if furnaceDef.Heat > 0 then
        table.insert(t_furnaceFuel, grid_index)
      end
      if 0 < furnaceDef.Type and 0 < furnaceDef.OxyValue then
        table.insert(t_furnaceStuff, grid_index)
      end
    end
  end
  for i = 1, FURNACE_GRID_MAX do
    local stuffItem = getglobal("FurnaceOxyStuffBoxItem" .. i)
    local stuffItemIcon = getglobal("FurnaceOxyStuffBoxItem" .. i .. "Icon")
    local stuffItemNum = getglobal("FurnaceOxyStuffBoxItem" .. i .. "Count")
    local stuffItemDurbkg = getglobal("FurnaceOxyStuffBoxItem" .. i .. "DurBkg")
    local stuffItemDurbar = getglobal("FurnaceOxyStuffBoxItem" .. i .. "Duration")
    if i <= #t_furnaceStuff then
      stuffItem:SetClientID(t_furnaceStuff[i] + 1)
      UpdateGridContent(stuffItemIcon, stuffItemNum, stuffItemDurbkg, stuffItemDurbar, t_furnaceStuff[i])
    else
      stuffItem:SetClientID(0)
      stuffItemIcon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
      stuffItemNum:SetText("")
      stuffItemDurbar:Hide()
      stuffItemDurbkg:Hide()
    end
  end
  for i = 1, FURNACE_GRID_MAX do
    local fuelItem = getglobal("FurnaceOxyFuelBoxItem" .. i)
    local fuelItemIcon = getglobal("FurnaceOxyFuelBoxItem" .. i .. "Icon")
    local fuelItemNum = getglobal("FurnaceOxyFuelBoxItem" .. i .. "Count")
    local fuelItemDurbkg = getglobal("FurnaceOxyFuelBoxItem" .. i .. "DurBkg")
    local fuelItemDurbar = getglobal("FurnaceOxyFuelBoxItem" .. i .. "Duration")
    if i <= #t_furnaceFuel then
      fuelItem:SetClientID(t_furnaceFuel[i] + 1)
      UpdateGridContent(fuelItemIcon, fuelItemNum, fuelItemDurbkg, fuelItemDurbar, t_furnaceFuel[i])
    else
      fuelItem:SetClientID(0)
      fuelItemIcon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
      fuelItemNum:SetText("")
      fuelItemDurbar:Hide()
      fuelItemDurbkg:Hide()
    end
  end
end

function UpdateFurnaceOxyRightFrame(grid_index)
  for i = 1, 3 do
    local furnaceItem = getglobal("FurnaceOxyFrameFurnaceItem" .. i)
    local icon = getglobal(furnaceItem:GetName() .. "Icon")
    local num = getglobal(furnaceItem:GetName() .. "Count")
    local durbkg = getglobal(furnaceItem:GetName() .. "DurBkg")
    local durbar = getglobal(furnaceItem:GetName() .. "Duration")
    local lack = getglobal(furnaceItem:GetName() .. "Lack")
    if furnaceItem:GetClientID() - 1 == grid_index then
      UpdateGridContent(icon, num, durbkg, durbar, grid_index)
    end
    if i == 3 then
      local itemId = ClientBackpack:getGridItem(FURNACE_OXY_START_INDEX)
      local furnaceDef = DefMgr:getFurnaceDefByMaterialID(itemId)
      if furnaceDef ~= nil and ClientBackpack:getGridItem(FURNACE_OXY_START_INDEX + 2) == 0 then
        SetItemIcon(icon, furnaceDef.Result)
        icon:SetGray(true)
        lack:Show()
      elseif furnaceDef == nil and ClientBackpack:getGridItem(FURNACE_OXY_START_INDEX + 2) == 0 then
        icon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
        num:SetText("")
        durbar:Hide()
        lack:Hide()
      else
        icon:SetGray(false)
        lack:Hide()
      end
    end
  end
  local FurnaceFrameName = getglobal("FurnaceOxyFrameName")
  local FurnaceFrameItemDesc = getglobal("FurnaceOxyFrameItemDesc")
  if ClientBackpack:getGridItem(FURNACE_OXY_START_INDEX + 2) > 0 then
    FurnaceFrameName:SetText(ClientBackpack:getGridItemName(FURNACE_OXY_START_INDEX + 2))
    local itemDef = ItemDefCsv:get(ClientBackpack:getGridItem(FURNACE_OXY_START_INDEX + 2))
    FurnaceFrameItemDesc:SetText(itemDef.Desc, 101, 116, 118)
  else
    FurnaceFrameName:SetText("")
    FurnaceFrameItemDesc:Clear()
  end
end

function FurnaceOxyItemOnclick(grid_index)
  local itemId = ClientBackpack:getGridItem(grid_index)
  local num = ClientBackpack:getGridNum(grid_index)
  if itemId < 1 then
    return
  end
  if grid_index == 9002 then
    if ClientBackpack:getGridEnough(9002) == 0 then
      return
    end
    local name = ClientBackpack:getGridItemName(grid_index)
    local tipsContent = GetS(487, num, name)
    ShowGameTips(tipsContent, 1)
    BackPackAddItem(grid_index, num, 1)
  else
    UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 0)
    local durable = ClientBackpack:getGridDuration(grid_index)
    BackPackAddItem(grid_index, num, 1)
  end
  if not (grid_index == 9000 and ClientBackpack:getGridItem(9002) > 0) or ClientBackpack:getGridEnough(9002) == 0 then
  end
end
