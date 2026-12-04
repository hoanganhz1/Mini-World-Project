selectBackpackGrid = -1
selectProductId = -1
productSortId = -1
selectNormalProductId = -1
normalProductSortId = -1
tipsDisplayTime = 1
shortcutBoxDisplayTime = 0
itemTipsAlpha = 1
tipsItemId = nil
tipsGridIndex = -1
tipsColor = -1
IsBackpackLongPress = false
IsShortcutLongPress = false
IsStorageBoxLongPress = false
IsFurnaceLongPress = false
selectCreateItemId = -1
selectItemSid = ""
bSelectPaintGrid = false
local LongPressGridIndex = -1
local IsLongPressGrid
local InstructionParserFrame = 0

function GetLongPressGridIndex()
  return LongPressGridIndex
end

function SetLongPressGridIndex(index)
  LongPressGridIndex = index
end

function GetIsLongPressGrid()
  return IsLongPressGrid
end

function SetIsLongPressGrid(is)
  IsLongPressGrid = is
end

EquipSlotTypes = {
  8,
  9,
  10,
  11,
  16
}
TAMED_MOB_START_INDEX = 41000

function ToolType2EquipSlot(tooltype)
  if 8 <= tooltype and tooltype <= 11 then
    return tooltype - 8 + EQUIP_START_INDEX
  elseif tooltype == 16 then
    return tooltype - 12 + EQUIP_START_INDEX
  else
    return -1
  end
end

function UpdateTipsFrame(tipsContent, type, itemId, gridIndex, btnName, color)
  getglobal("TipsFrame"):SetWidth(325)
  if type == 0 then
    getglobal("TipsFrameType2Font"):SetBlendAlpha(1)
    getglobal("TipsFrameBkg"):SetBlendAlpha(1)
    getglobal("TipsFrame"):Show()
    getglobal("TipsFrameType1"):Hide()
    getglobal("TipsFrameType2"):Show()
    tipsDisplayTime = 1
    tipsColor = color
    if tipsColor then
      getglobal("TipsFrameType2Icon"):Show()
    else
      getglobal("TipsFrameType2Icon"):Hide()
    end
    local width = string.len(tipsContent) * 10 + 100
    getglobal("TipsFrame"):SetWidth(width)
    getglobal("TipsFrameType2Font"):SetText(tipsContent)
  elseif type == 1 and tipsContent ~= "" then
    getglobal("TipsFrameType1Font"):SetText(tipsContent)
    getglobal("TipsFrame"):Show()
    getglobal("TipsFrameType2"):Hide()
    getglobal("TipsFrameType1"):Show()
    tipsDisplayTime = 1
    tipsItemId = itemId
    tipsGridIndex = gridIndex
  end
  if btnName ~= nil and itemId ~= nil and 0 < itemId and IsRoomOwner() and (not IsInHomeLandMap or not IsInHomeLandMap()) then
    getglobal("TipsFrameBan"):Show()
    getglobal("TipsFrameBan"):SetClientID(itemId)
    getglobal("TipsFrameBan"):SetClientString(btnName)
  else
    getglobal("TipsFrameBan"):Hide()
  end
end

function GetMultiItemTips(itemJson)
  local arr = JSON:decode(itemJson)
  threadpool:work(function()
    for index, value in ipairs(arr) do
      GetItemTips(value.itemid, value.num)
      threadpool:wait(0.5)
    end
  end)
end

function UpdateSimpleTipsFrame(tipsContent, type, itemId, gridIndex, btnName)
  getglobal("TipsFrame"):SetWidth(325)
  if type == 0 then
    getglobal("TipsFrameType2Font"):SetText(tipsContent)
    getglobal("TipsFrame"):Show()
    getglobal("TipsFrameType1"):Hide()
    getglobal("TipsFrameType2"):Show()
    tipsDisplayTime = 1
    return
  elseif type == 1 and tipsContent ~= "" then
    getglobal("TipsFrameType1Font"):SetText(tipsContent)
    getglobal("TipsFrame"):Show()
    getglobal("TipsFrameType2"):Hide()
    getglobal("TipsFrameType1"):Show()
    tipsDisplayTime = 1
    getglobal("TipsFrame"):SetClientUserData(0, itemId)
    getglobal("TipsFrame"):SetClientUserData(1, gridIndex)
    getglobal("TipsFrame"):SetClientString(btnName)
  end
end

function CheckBtnTemplate_OnClick()
  local btnName = this:GetName()
  local tick = getglobal(this:GetName() .. "Tick")
  if tick:IsShown() then
    tick:Hide()
  else
    tick:Show()
  end
  if string.find(btnName, "AutoUseCoinSwitch") then
    if tick:IsShown() then
      setkv("autousecoin", 1)
    else
      setkv("autousecoin", 0)
    end
  elseif string.find(btnName, "RemindSwitch") then
    if tick:IsShown() then
      GetIWorldConfig():setGameData("isremind", 1)
    else
      GetIWorldConfig():setGameData("isremind", 0)
    end
  elseif string.find(btnName, "ConfirmAgainOpenFruitFrameSwitch") then
    local opType = this:GetClientID()
    local val = 0
    if tick:IsShown() then
      val = 1
    end
    if opType == 4 then
      GetIWorldConfig():setGameData("againnottips", val)
    else
      GetIWorldConfig():setGameData("againnottips2", val)
    end
  end
end

function SetOnclikItemBoxTexture(btnName)
  if btnName == "" or btnName == nil then
    return
  end
  if string.find(btnName, "PackFrame") then
    HidePackFrameAllItemBoxTexture()
    local boxTexture = getglobal(btnName .. "BoxTexture")
    boxTexture:Show()
  elseif string.find(btnName, "MiniProduct") then
    HideMakeFrameAllItemBoxTexture()
    local boxTexture = getglobal(btnName .. "BoxTexture")
    boxTexture:Show()
  elseif string.find(btnName, "NormalProduct") then
    if GetInst("UIManager"):GetCtrl("Craft") then
      GetInst("UIManager"):GetCtrl("Craft"):HideCraftGridBoxTex()
    end
    HideCraftingFrameAllItemBoxTexture()
    local boxTexture = getglobal(btnName .. "BoxTexture")
    boxTexture:Show()
  elseif string.find(btnName, "CreateBoxItem") then
    HideCreateBoxItemBoxTexture(btnName)
  elseif string.find(btnName, "HomeProducerTabInfo") then
    GetInst("UIManager"):GetCtrl("HomeProducer"):HideProducerItemBoxTexture(btnName)
  elseif string.find(btnName, "BPSearchBoxItem") then
    HideBPSearchBoxItemBoxTexture(btnName)
  elseif string.find(btnName, "ModelListBoxItem") then
    HideModelListBoxItemTexture(btnName)
  elseif string.find(btnName, "ResourceCenterResource") then
    GetInst("UIManager"):GetCtrl("ResourceCenter"):HideResourceListBoxItemTexture(btnName)
  elseif string.find(btnName, "ToolShortcut") then
    ShortCutFrame_UpdateAllGrids()
  elseif string.find(btnName, "PotProductBox") then
    if GetInst("UIManager"):GetCtrl("Pot") then
      GetInst("UIManager"):GetCtrl("Pot"):HidePotGridBoxTex()
    end
    local boxTexture = getglobal(btnName .. "BoxTexture")
    boxTexture:Show()
  elseif string.find(btnName, "MergeListInfoBox") then
    if GetInst("UIManager"):GetCtrl("Merge") then
      GetInst("UIManager"):GetCtrl("Merge"):HideRuneGridBoxTex()
    end
    local boxTexture = getglobal(btnName .. "BoxTexture")
    boxTexture:Show()
  elseif string.find(btnName, "LdentifyListInfoBox") then
    if GetInst("UIManager"):GetCtrl("Ldentify") then
      GetInst("UIManager"):GetCtrl("Ldentify"):HideRuneGridBoxTex()
    end
    local boxTexture = getglobal(btnName .. "BoxTexture")
    boxTexture:Show()
  elseif string.find(btnName, "Furnace") then
    if GetInst("UIManager"):GetCtrl("Furnace") then
      GetInst("UIManager"):GetCtrl("Furnace"):HideRuneGridBoxTex()
    end
    local boxTexture = getglobal(btnName .. "BoxTexture")
    boxTexture:Show()
  end
end

function IsEquip(index)
  if ClientBackpack then
    local type = ClientBackpack:getGridToolType(index)
    for i = 1, #EquipSlotTypes do
      if EquipSlotTypes[i] == type then
        return true
      end
    end
  end
  return false
end

function CanSwapItem(grid_index)
  local selectItemId = ClientBackpack:getGridItem(selectBackpackGrid)
  local itemId = ClientBackpack:getGridItem(grid_index)
  if 0 < selectItemId or 0 < itemId then
    return true
  else
    return false
  end
end

function GetBtnNameForSelectGrid()
  if selectBackpackGrid == -1 then
    return nil
  end
  if not ClientBackpack:isHomeLandGameMakerMode() and selectBackpackGrid >= BACKPACK_START_INDEX and selectBackpackGrid < SHORTCUT_START_INDEX + 1000 then
    for i = 1, BACK_PACK_GRID_MAX do
      local btn = getglobal("RoleFrameBackpackGrid" .. i)
      if btn:GetClientID() > 0 and btn:GetClientID() == selectBackpackGrid + 1 then
        return btn:GetName()
      end
    end
  elseif ClientBackpack:isHomeLandGameMakerMode() and (selectBackpackGrid >= BACKPACK_START_INDEX and selectBackpackGrid < SHORTCUT_START_INDEX or selectBackpackGrid >= SHORTCUTEX_START_INDEX and selectBackpackGrid < SHORTCUTEX_START_INDEX + 1000) then
    for i = 1, BACK_PACK_GRID_MAX do
      local btn = getglobal("RoleFrameBackpackGrid" .. i)
      if btn:GetClientID() > 0 and btn:GetClientID() == selectBackpackGrid + 1 then
        return btn:GetName()
      end
    end
  elseif selectBackpackGrid >= ClientBackpack:getShortcutStartIndex() and selectBackpackGrid < ClientBackpack:getShortcutStartIndex() + 1000 then
    for i = 1, MAX_SHORTCUT do
      local btn = getglobal("RoleFrameShortcutGrid" .. i)
      if btn:GetClientID() > 0 and btn:GetClientID() == selectBackpackGrid + 1 then
        return btn:GetName()
      end
    end
  end
end

IsMoveFinish = false

function isStorageFrameShow()
  if getglobal("StorageBoxFrame"):IsShown() or GetInst("MiniUIManager"):IsShown("storageBoxFrameAutoGen") or GetInst("MiniUIManager"):IsShown("inductionFrameAutoGen") then
    return true
  end
  return false
end

function MItemButton_OnMouseDownUpdate()
  if isStorageFrameShow() == true and not IsMoveFinish then
    local clientId = this:GetClientID()
    if clientId == 0 then
      return
    end
    local btnName = this:GetName()
    local grid_index = clientId - 1
    local MoveProgressBarFrame = getglobal("MoveProgressBarFrame")
    local MoveProgressBar = getglobal("MoveProgressBar")
    local MoveProgressBarFrameDesc = getglobal("MoveProgressBarFrameDesc")
    if arg1 > 0.2 and 0 < ClientBackpack:getGridItem(grid_index) then
      if string.find(btnName, "ToolShortcut") and not IsShortcutLongPress then
        IsShortcutLongPress = true
        SetMoveStorageItemIndex(grid_index)
        MoveProgressBarFrame:Show()
        MoveProgressBarFrame:SetPoint("bottom", btnName, "top", 0, 0)
        longPressTime = arg1
      end
      local itemNum = ClientBackpack:getGridNum(grid_index)
      if CurWorld:isGodMode() then
        itemNum = ClientBackpack:getGridMaxStack(grid_index)
      end
      if 1 < arg1 - longPressTime then
        MoveProgressBar:SetValue(1)
        MoveProgressBarFrameDesc:SetText(GetS(651, itemNum, ClientBackpack:getGridItemName(grid_index)))
        MoveProgressBarFrame:Hide()
        longPressTime = 0
        IsMoveFinish = true
      else
        MoveProgressBar:SetValue(arg1 - longPressTime)
        local num = math.floor(itemNum * (arg1 - longPressTime))
        MoveProgressBarFrameDesc:SetText(GetS(651, num, ClientBackpack:getGridItemName(grid_index)))
      end
    end
  elseif not getglobal("CreateBackpackFrame"):IsShown() then
    if arg1 < 0.6 or IsShortcutLongPress then
      return
    end
    if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
      return
    end
    local name = this:GetName()
    if string.find(name, "ToolShortcut") and not CurWorld:isGodMode() then
      if CurWorld:getOWID() == NewbieWorldId then
      end
      if CurMainPlayer.checkActionAttrState and not CurMainPlayer:checkActionAttrState(ENABLE_DISCARDITEM) then
        ShowGameTips(GetS(14009))
        return
      end
      local grid_index = this:GetClientID() - 1
      if 0 < ClientBackpack:getGridItem(grid_index) then
        local tipsContent = GetS(652, ClientBackpack:getGridItemName(grid_index), ClientBackpack:getGridNum(grid_index))
        UpdateTipsFrame(tipsContent, 0)
      end
      CurMainPlayer:discardItem(grid_index, ClientBackpack:getGridNum(grid_index))
      IsShortcutLongPress = true
    end
  end
end

function MItemButton_OnMouseDown()
  IsShortcutLongPress = false
  IsMoveFinish = false
end

function MItemButton_OnMouseUp()
  if isStorageFrameShow() == true and IsShortcutLongPress then
    getglobal("MoveProgressBarFrame"):Hide()
    longPressTime = 0
  end
end

function MItemButton_OnClick()
  if IsShortcutLongPress then
    return
  end
  local clientId = this:GetClientID()
  if clientId == 0 then
    return
  end
  local btnName = this:GetName()
  if string.find(btnName, "ToolShortcut") then
    local curSelectGridIndex = clientId - 1
    if getglobal("BackpackFramePackFrame"):IsShown() then
      if selectBackpackGrid ~= -1 then
        local index = 0
        local boxTexture
        if selectBackpackGrid >= ClientBackpack:getShortcutStartIndex() and selectBackpackGrid < ClientBackpack:getShortcutStartIndex() + 1000 then
          index = selectBackpackGrid - ClientBackpack:getShortcutStartIndex() + 1
          boxTexture = getglobal("ToolShortcut" .. index .. "BoxTexture")
        else
          index = selectBackpackGrid - BACKPACK_START_INDEX + 1
          boxTexture = getglobal("BackpackFramePackFrameItem" .. index .. "BoxTexture")
        end
        if boxTexture ~= nil then
          boxTexture:Hide()
        end
      end
      if CanSwapItem(curSelectGridIndex) then
        local grid_index = selectBackpackGrid
        if 0 < ClientBackpack:getGridItem(selectBackpackGrid) then
          SwapBlinkBtnName = btnName
        else
          SwapBlinkBtnName = GetBtnNameForSelectGrid()
        end
        if ClientBackpack:getGridItem(grid_index) == ClientBackpack:getGridItem(curSelectGridIndex) then
          CurMainPlayer:mergeItem(grid_index, curSelectGridIndex)
        else
          CurMainPlayer:swapItem(grid_index, curSelectGridIndex)
        end
        selectBackpackGrid = -1
        ShortCut_SelectedIndex = curSelectGridIndex - ClientBackpack:getShortcutStartIndex()
        if getglobal("MItemTipsFrame"):IsShown() then
          getglobal("MItemTipsFrame"):Hide()
        end
      else
        selectBackpackGrid = curSelectGridIndex
        SetOnclikItemBoxTexture(this:GetName())
        SetMTipsInfo(curSelectGridIndex, btnName, false)
      end
      return
    elseif getglobal("CreateBackpackFrame"):IsShown() and 0 < selectCreateItemId then
      local itemDef = ItemDefCsv:get(selectCreateItemId)
      if 0 < itemDef.UnlockFlag then
        local unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
        if not unlock then
          ShowItemUnLockTips(hasUnlockInfo)
          return
        end
      end
      if GetShortcutItem(selectCreateItemId) == nil then
        CurMainPlayer:setItem(selectCreateItemId, curSelectGridIndex)
        CurMainPlayer:setCurShortcut(clientId - ClientBackpack:getShortcutStartIndex() - 1)
        SwapBlinkBtnName = btnName
      end
      shortcutBoxDisplayTime = 2
      curSelectGridIndex = -1
      selectCreateItemId = -1
      HideCreateBoxItemBoxTexture()
      return
    elseif isStorageFrameShow() == true then
      local itemId = ClientBackpack:getGridItem(curSelectGridIndex)
      local enchantNum = ClientBackpack:getGridEnchantNum(curSelectGridIndex)
      if 0 < itemId then
        if 0 < enchantNum then
          SetMTipsInfo(curSelectGridIndex, btnName, false)
          SetToolShortcutTexture(btnName)
        else
          if getglobal("MItemTipsFrame"):IsShown() then
            getglobal("MItemTipsFrame"):Hide()
            SetToolShortcutTexture(nil)
          end
          CurMainPlayer:storeItem(curSelectGridIndex, 1)
        end
      end
    else
      if CurWorld:getOWID() == NewbieWorldId then
        local curItemId = 0
        if 0 <= ShortCut_SelectedIndex then
          curItemId = ClientBackpack:getGridItem(ShortCut_SelectedIndex + ClientBackpack:getShortcutStartIndex())
        end
        local taskId = AccountManager:getCurNoviceGuideTask()
        local itemId = ClientBackpack:getGridItem(clientId - 1)
        local GuideTipsFrame = getglobal("GuideTipsFrame")
        if taskId == 12 or taskId == 13 then
          if itemId == 800 and curItemId ~= 800 then
            GuideTipsFrame:Hide()
            HideAllFrame(nil, false)
            AccountManager:setNoviceGuideState("chooseCT", true)
            AccountManager:setCurNoviceGuideTask(13)
            ShowCurNoviceGuideTask()
          elseif itemId ~= 800 and curItemId == 800 then
            GuideTipsFrame:Hide()
            AccountManager:setNoviceGuideState("chooseCT", false)
            AccountManager:setCurNoviceGuideTask(12)
            ShowCurNoviceGuideTask()
          end
        elseif taskId == 17 or taskId == 18 then
          if itemId == 12502 and curItemId ~= 12502 then
            HideGuideFingerFrame()
            AccountManager:setNoviceGuideState("chooseBread", true)
            AccountManager:setCurNoviceGuideTask(18)
            ShowCurNoviceGuideTask()
          elseif itemId ~= 12502 and curItemId == 12502 then
            HideGuideFingerFrame()
            AccountManager:setNoviceGuideState("chooseBread", false)
            AccountManager:setCurNoviceGuideTask(17)
            ShowCurNoviceGuideTask()
          end
        end
      end
      UpdateTipsFrame(ClientBackpack:getGridItemName(curSelectGridIndex), 1, ClientBackpack:getGridItem(curSelectGridIndex), curSelectGridIndex)
      CurMainPlayer:setCurShortcut(clientId - ClientBackpack:getShortcutStartIndex() - 1)
    end
  end
end

function PackGridBtn_OnMouseDownUpdate()
  if arg1 < 0.6 then
    return
  end
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
    return
  end
  if this:GetClientID() == 0 then
    return
  end
  local grid_index = this:GetClientID() - 1
  local name = this:GetName()
  if string.find(name, "PackFrameItem") then
    if CurWorld:getOWID() == NewbieWorldId then
      return
    end
    if CurMainPlayer.checkActionAttrState and not CurMainPlayer:checkActionAttrState(ENABLE_DISCARDITEM) then
      ShowGameTips(GetS(14009))
      return
    end
    if 0 < ClientBackpack:getGridItem(grid_index) then
      local tipsContent = GetS(652, ClientBackpack:getGridItemName(grid_index), ClientBackpack:getGridNum(grid_index))
      UpdateTipsFrame(tipsContent, 0)
      if selectBackpackGrid ~= -1 and selectBackpackGrid == grid_index then
        local index = selectBackpackGrid - BACKPACK_START_INDEX + 1
        local boxTexture = getglobal("BackpackFramePackFrameItem" .. index .. "BoxTexture")
        boxTexture:Hide()
        selectBackpackGrid = -1
      end
    end
    CurMainPlayer:discardItem(grid_index, ClientBackpack:getGridNum(grid_index))
  elseif string.find(name, "Repair") then
    if string.find(name, "RepairBtn") then
      return
    end
    if 0 < ClientBackpack:getGridItem(grid_index) then
      SetMTipsInfo(-1, name, true, ClientBackpack:getGridItem(grid_index))
    end
  elseif string.find(name, "EquipBoxItem") or string.find(name, "RoleFrameEquip") then
  elseif string.find(name, "Furnace") then
    if 0 < ClientBackpack:getGridItem(grid_index) then
      SetMTipsInfo(-1, name, true, ClientBackpack:getGridItem(grid_index))
    end
  elseif string.find(name, "VehicleEdit") and 0 < ClientBackpack:getGridItem(grid_index) then
    SetMTipsInfo(-1, name, true, ClientBackpack:getGridItem(grid_index))
  end
end

function PackGridBtn_OnMouseUp()
  local name = this:GetName()
  local MItemTipsFrame = getglobal("MItemTipsFrame")
  if string.find(name, "EquipBoxItem") or string.find(name, "RoleFrameEquip") then
    if MItemTipsFrame:IsShown() and IsLongPressTips then
      MItemTipsFrame:Hide()
    end
  elseif string.find(name, "Furnace") and MItemTipsFrame:IsShown() and IsLongPressTips then
    MItemTipsFrame:Hide()
  end
  if IsBackpackLongPress then
    IsBackpackLongPress = false
  end
end

function PackGridBtn_OnClick()
  local btnName = this:GetName()
  local clientId = this:GetClientID()
  if clientId == 0 then
    return
  end
  local grid_index = clientId - 1
  local MItemTipsFrame = getglobal("MItemTipsFrame")
  if string.find(btnName, "PackFrameItem") then
    if 30 <= grid_index then
      return
    end
    if selectBackpackGrid ~= -1 then
      local index = 0
      local boxTexture
      if selectBackpackGrid >= ClientBackpack:getShortcutStartIndex() and selectBackpackGrid < ClientBackpack:getShortcutStartIndex() + 1000 then
        index = selectBackpackGrid - ClientBackpack:getShortcutStartIndex() + 1
        boxTexture = getglobal("ToolShortcut" .. index .. "BoxTexture")
      else
        index = selectBackpackGrid - BACKPACK_START_INDEX + 1
        boxTexture = getglobal("BackpackFramePackFrameItem" .. index .. "BoxTexture")
      end
      if boxTexture ~= nil then
        boxTexture:Hide()
      end
    end
    if CanSwapItem(grid_index) then
      if 0 < ClientBackpack:getGridItem(selectBackpackGrid) then
        SwapBlinkBtnName = btnName
      else
        SwapBlinkBtnName = GetBtnNameForSelectGrid()
      end
      if ClientBackpack:getGridItem(selectBackpackGrid) == ClientBackpack:getGridItem(grid_index) then
        CurMainPlayer:mergeItem(selectBackpackGrid, grid_index)
      else
        CurMainPlayer:swapItem(selectBackpackGrid, grid_index)
      end
      selectBackpackGrid = -1
      if MItemTipsFrame:IsShown() then
        MItemTipsFrame:Hide()
      end
    else
      selectBackpackGrid = clientId - 1
      SetOnclikItemBoxTexture(this:GetName())
      local itemDef = ItemDefCsv:get(clientId)
      UpdateTipsFrame(itemDef.Name, 1, clientId, grid_index, btnName)
    end
  elseif string.find(btnName, "EquipBoxItem") then
    local itemId = ClientBackpack:getGridItem(grid_index)
    if 0 < itemId then
      local param = {
        id = itemId,
        index = grid_index,
        isOutSideCall = true,
        mousePx = 0,
        mousePy = 0
      }
      SetNewTips(param)
    end
    SetRoleFrameBoxTexture(btnName)
    if CurWorld:getOWID() == NewbieWorldId then
      local taskId = AccountManager:getCurNoviceGuideTask()
      if taskId == 22 then
        HideGuideFingerFrame()
        AccountManager:setNoviceGuideState("wearEP3", true)
        AccountManager:setCurNoviceGuideTask(23)
        ShowCurNoviceGuideTask()
      end
    end
  elseif string.find(btnName, "RoleFrameEquip") then
    local itemId = ClientBackpack:getGridItem(grid_index)
    if 0 < itemId then
      local ScreenWidth = GetScreenWidth() or 0
      local ScreenHeight = GetScreenHeight() or 0
      local param = {
        id = itemId,
        index = grid_index,
        isOutSideCall = true,
        mousePx = 3 * ScreenWidth / 4 + 50,
        mousePy = ScreenHeight / 4 - 50
      }
      SetNewTips(param)
    end
    SetRoleFrameBoxTexture(btnName)
  elseif string.find(btnName, "EquipRideBoxItem") then
    if GetClientInfo():isPC() then
      EquipRideBoxItemPlace(grid_index)
    else
      local itemId = ClientBackpack:getGridItem(grid_index)
      if 0 < itemId then
        local param = {
          id = itemId,
          index = grid_index,
          isOutSideCall = true,
          mousePx = 0,
          mousePy = 0
        }
        SetNewTips(param)
      end
      SetRideFrameBoxTexture(btnName)
    end
  elseif string.find(btnName, "MiniProduct") then
    if CurWorld:getOWID() == NewbieWorldId and AccountManager:getCurNoviceGuideTask() == 10 then
      local checkIndex = CheckProductId(800, 0)
      if grid_index == checkIndex then
        if ClientBackpack:getGridEnough(checkIndex) == 0 then
          getglobal("GuideFingerFrame"):Hide()
        else
          SetGuideFingerInfo(1117, 410, 0, 5, true, 100)
        end
      elseif 0 < checkIndex then
        if ClientBackpack:getGridEnough(checkIndex) == 0 then
          getglobal("GuideFingerFrame"):Hide()
        else
          local index = checkIndex + 1 - PRODUCT_LIST_TWO_INDEX
          local indexX = index - math.floor((index - 1) / 5) * 5
          local indexY = math.floor((index - 1) / 5)
          x = 200 + (indexX - 1) * 106
          y = 150 + indexY * 106
          SetGuideFingerInfo(x, y, 0, 5, true, 100)
        end
      end
    end
    local itemId = ClientBackpack:getGridItem(grid_index)
    if 0 < itemId then
      SetOnclikItemBoxTexture(this:GetName())
      local craftingId = ClientBackpack:getGridSortId(grid_index)
      local enough = ClientBackpack:getGridEnough(grid_index)
      selectProductId = itemId
      productSortId = craftingId
      local num = ClientBackpack:updateCraftContainer(craftingId, MINICRAFT_START_INDEX, enough)
      UpdateMakeFrameRight(grid_index, num)
      if 0 < ClientBackpack:getGridItem(grid_index) then
        if not GetClientInfo():isPC() then
          local itemId = ClientBackpack:getGridItem(grid_index)
          if 0 < itemId then
            local param = {
              id = itemId,
              index = grid_index,
              isOutSideCall = true,
              mousePx = 0,
              mousePy = 0
            }
            SetNewTips(param)
          end
        end
      else
        MItemTipsFrame:Hide()
      end
      PackFrameMake_OnProductClick()
    end
  elseif string.find(btnName, "MakeFrameStuffGrid") then
    if not GetClientInfo():isPC() then
      if MItemTipsFrame:IsShown() then
        MItemTipsFrame:Hide()
      end
      UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 1, ClientBackpack:getGridItem(grid_index), grid_index)
    end
  elseif string.find(btnName, "CreateBoxItem") then
    grid_index = this:GetClientID()
    clientId = this:GetClientUserData(0)
    SetOnclikItemBoxTexture(this:GetName())
    local itemDef = ItemDefCsv:get(clientId)
    selectCreateItemId = clientId
    UpdateTipsFrame(itemDef.Name, 1, clientId, grid_index)
    if SwapBlinkBtnName ~= nil then
      local blinkTexture = getglobal(SwapBlinkBtnName .. "BlinkTexture")
      blinkTexture:Hide()
    end
    SwapBlinkBtnName = GetShortcutItem(selectCreateItemId)
  elseif string.find(btnName, "FurnaceStuffBoxItem") then
    UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 0)
    GetInst("UIManager"):GetCtrl("Furnace"):FurnaceStuffItemOnClick(grid_index, FURNACE_START_INDEX)
  elseif string.find(btnName, "FurnaceFuelBoxItem") then
    UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 0)
  elseif string.find(btnName, "FurnaceItem") then
    Log("FurnaceItem:")
    if string.find(btnName, "FurnaceOxyFrame") then
      FurnaceOxyItemOnclick(grid_index)
    else
      GetInst("UIManager"):GetCtrl("Furnace"):FurnaceItemOnclick(grid_index)
    end
  elseif string.find(btnName, "FurnaceOxyStuffBox") then
    Log("PackGrid: FurnaceOxyFuelBox: grid_index = " .. grid_index)
    UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 0)
    CurMainPlayer:swapItem(grid_index, FURNACE_OXY_START_INDEX)
  elseif string.find(btnName, "FurnaceOxyFuelBox") then
    Log("PackGrid: FurnaceOxyFuelBox: grid_index = " .. grid_index)
    UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 0)
    CurMainPlayer:swapItem(grid_index, FURNACE_OXY_START_INDEX + 1)
  elseif string.find(btnName, "FurnaceOxyFrame") then
  elseif string.find(btnName, "BlueprintFrameTopBoxItem") then
    Log("BlueprintFrameTopBoxItem:111:")
    CurMainPlayer:swapItem(grid_index, BLUEPRINT_START_INDEX)
  elseif string.find(btnName, "BlueprintFrameBottomSheet") then
    Log("BlueprintFrameBottomSheet:")
    BlueprintItemOnClick(grid_index)
  elseif string.find(btnName, "CustomModelFrameTopBoxItem") then
    Log("CustomModelFrameTopBoxItem:111:")
    CurMainPlayer:swapItem(grid_index, CUSTOMMODEL_START_INDEX)
  elseif string.find(btnName, "CustomModelFrameBottomSheet") then
    Log("CustomModelFrameBottomSheet:")
    CustomModelItemOnClick(grid_index)
  elseif string.find(btnName, "InstructionStuffBoxItem") then
    for i = 1, 4 do
      if ClientBackpack:getGridItem(24999 + i) == 0 then
        if InstructionParserFrame < 4 then
          InstructionParserFrame = InstructionParserFrame + 1
        end
        CurMainPlayer:swapItem(grid_index, getglobal("InstructionParserFrameInstructionItem" .. i):GetClientID() - 1)
        UpdateInstructionParserFrame()
        return
      end
    end
  elseif string.find(btnName, "InstructionParserFrameInstructionItem") then
    if ClientBackpack:getGridItem(grid_index) == 0 then
      return
    end
    UpdateInstructionParserRightFrame(grid_index, 1)
    UpdateInstructionParserFrame()
    if 0 < InstructionParserFrame then
      InstructionParserFrame = tonumber(string.sub(btnName, -1)) - 1
    end
  elseif string.find(btnName, "WaitRepairBoxItem") then
    UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 0)
    WaitRepairItemOnclick(grid_index)
  elseif string.find(btnName, "RepairStuffBoxItem") then
    UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 0)
    RepairStuffItemOnclick(grid_index)
  elseif string.find(btnName, "RepairItem") then
    RepairItemOnclick(btnName)
  elseif string.find(btnName, "VehicleEditFrameLoadTopBoxItem") then
    VehicleEditFrameTopItemOnClick(grid_index)
  elseif string.find(btnName, "VehicleEditFrameLoadBottomItem") then
    VehicleEditFrameBottomItemOnClick(grid_index)
  end
end

local longPressTime = 0

function GetlongPressTime()
  return longPressTime
end

function SetlongPressTime(time)
  longPressTime = time
end

function CraftingTableGridBtn_OnMouseDown()
  local btnName = this:GetName()
  IsMoveFinish = false
  if string.find(btnName, "StorageLeftBox") or string.find(btnName, "BluePrintLeftBox") then
    IsBackpackLongPress = false
  elseif string.find(btnName, "StorageRightBox") then
    IsStorageBoxLongPress = false
  elseif string.find(btnName, "Furnace") then
    IsFurnaceLongPress = false
    if string.find(btnName, "FurnaceStuffBoxItem") then
      setFurnaceGridIndex(9001)
    elseif string.find(btnName, "FurnaceFuelBoxItem") then
      setFurnaceGridIndex(9002)
    elseif string.find(btnName, "FurnaceItem") then
      setFurnaceGridIndex(-1)
    end
  end
end

function CraftingTableGridBtn_OnMouseUp()
  local btnName = this:GetName()
  local MoveProgressBarFrame = getglobal("MoveProgressBarFrame")
  if string.find(btnName, "StorageLeftBox") or string.find(btnName, "BluePrintLeftBox") then
    if IsBackpackLongPress then
      MoveProgressBarFrame:Hide()
      longPressTime = 0
    end
  elseif string.find(btnName, "StorageRightBox") then
    if IsStorageBoxLongPress then
      MoveProgressBarFrame:Hide()
      longPressTime = 0
    end
  elseif string.find(btnName, "Furnace") and IsFurnaceLongPress then
    MoveProgressBarFrame:Hide()
    longPressTime = 0
  end
end

function CraftingTableGridBtn_OnMouseDownUpdate()
  local clientId = this:GetClientID()
  if clientId == 0 then
    return
  end
  local btnName = this:GetName()
  local grid_index = clientId - 1
  local MoveProgressBarFrame = getglobal("MoveProgressBarFrame")
  local MoveProgressBar = getglobal("MoveProgressBar")
  local MoveProgressBarFrameDesc = getglobal("MoveProgressBarFrameDesc")
  if (string.find(btnName, "StorageLeftBox") or string.find(btnName, "StorageRightBox") or string.find(btnName, "BluePrintLeftBox") or string.find(btnName, "Furnace") and not IsMoveFinish) and arg1 > 0.2 and 0 < ClientBackpack:getGridItem(grid_index) then
    if string.find(btnName, "StorageLeftBox") and not IsBackpackLongPress then
      IsBackpackLongPress = true
      SetMoveStorageItemIndex(grid_index)
      MoveProgressBarFrame:Show()
      MoveProgressBarFrame:SetPoint("bottom", btnName, "top", 0, 0)
      longPressTime = arg1
    elseif string.find(btnName, "StorageRightBox") and not IsStorageBoxLongPress then
      IsStorageBoxLongPress = true
      SetMoveStorageItemIndex(grid_index)
      MoveProgressBarFrame:Show()
      MoveProgressBarFrame:SetPoint("bottom", btnName, "top", 0, 0)
      longPressTime = arg1
    elseif string.find(btnName, "BluePrintLeftBox") and not IsBackpackLongPress then
      IsBackpackLongPress = true
      BF_SetDrawingBtnClickSign(true)
      SetMoveStorageItemIndex(grid_index)
      MoveProgressBarFrame:Show()
      MoveProgressBarFrame:SetPoint("bottom", btnName, "top", 0, 0)
      longPressTime = arg1
    elseif string.find(btnName, "Furnace") and not IsFurnaceLongPress then
      IsFurnaceLongPress = true
      FF_SetFurnaceBtnClickSign(true)
      SetMoveStorageItemIndex(grid_index)
      MoveProgressBarFrame:Show()
      MoveProgressBarFrame:SetPoint("bottom", btnName, "top", 0, 0)
      longPressTime = arg1
    end
    local itemNum = ClientBackpack:getGridNum(grid_index)
    if CurWorld:isGodMode() then
      itemNum = ClientBackpack:getGridMaxStack(grid_index)
    end
    if 1 < arg1 - longPressTime then
      MoveProgressBar:SetValue(1)
      MoveProgressBarFrameDesc:SetText(GetS(651, itemNum, ClientBackpack:getGridItemName(grid_index)))
      MoveProgressBarFrame:Hide()
      longPressTime = 0
      IsMoveFinish = true
    else
      MoveProgressBar:SetValue(arg1 - longPressTime)
      local num = math.floor(itemNum * (arg1 - longPressTime))
      MoveProgressBarFrameDesc:SetText(GetS(651, num, ClientBackpack:getGridItemName(grid_index)))
    end
  end
end

CraftingTipsCloseWait = false

function CraftingTableGridBtn_OnClick(clientId, btnName)
  local clientId = clientId or this:GetClientID()
  local btnName = btnName or this:GetName()
  if string.find(btnName, "CraftNormalProductBox") then
    GetInst("UIManager"):GetCtrl("Craft"):OnProductItemClick(clientId)
    return
  end
  if clientId == 0 then
    return
  end
  local grid_index = clientId - 1
  CraftingTipsCloseWait = true
  if string.find(btnName, "NormalProduct") then
    if CurWorld:getOWID() == NewbieWorldId and AccountManager:getCurNoviceGuideTask() == 15 then
      local checkIndex = CheckNormalProductId(11011, 0)
      if grid_index == checkIndex then
        if ClientBackpack:getGridEnough(checkIndex) == 0 then
          getglobal("GuideFingerFrame"):Hide()
        else
          SetGuideFingerInfo(1080, 435, 0, 5, true, 120)
        end
      elseif 0 < checkIndex then
        if ClientBackpack:getGridEnough(checkIndex) == 0 then
          getglobal("GuideFingerFrame"):Hide()
        else
          local index = checkIndex + 1 - COMMON_PRODUCT_LIST_INDEX
          local indexX = index - math.floor((index - 1) / 5) * 5
          local indexY = math.floor((index - 1) / 5)
          x = 240 + (indexX - 1) * 92
          y = 115 + indexY * 92
          SetGuideFingerInfo(x, y, 0, 5, true, 100)
        end
      end
    end
    SetOnclikItemBoxTexture(this:GetName())
    local itemId = ClientBackpack:getGridItem(grid_index)
    local craftingId = ClientBackpack:getGridSortId(grid_index)
    local enough = ClientBackpack:getGridEnough(grid_index)
    normalProductSortId = craftingId
    selectNormalProductId = itemId
    local makeNum = 1
    local num = ClientBackpack:updateCraftContainer(craftingId, CRAFT_START_INDEX, enough, makeNum)
    if UpdateCraftingFrameRight then
      UpdateCraftingFrameRight(grid_index, num)
    end
    if 0 < ClientBackpack:getGridItem(grid_index) and not GetClientInfo():isPC() then
      SetMTipsInfo(grid_index, btnName, false)
    else
      getglobal("MItemTipsFrame"):Hide()
    end
  elseif string.find(btnName, "CraftingFrameStuffGrid") then
    UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 1, ClientBackpack:getGridItem(grid_index), grid_index)
  elseif string.find(btnName, "StorageLeftBox") then
    if IsBackpackLongPress then
      return
    end
    local itemId = ClientBackpack:getGridItem(grid_index)
    local enchantNum = ClientBackpack:getGridEnchantNum(grid_index)
    if 0 < itemId then
      if 0 < enchantNum and not GetClientInfo():isPC() then
        local param = {
          id = itemId,
          index = grid_index,
          isOutSideCall = true,
          mousePx = 0,
          mousePy = 0
        }
        SetNewTips(param)
        SetStorageBoxTexture(btnName)
      else
        if getglobal("MItemTipsFrame"):IsShown() then
          getglobal("MItemTipsFrame"):Hide()
          SetStorageBoxTexture(nil)
        end
        CurMainPlayer:storeItem(grid_index, 1)
      end
    end
  elseif string.find(btnName, "StorageRightBox") then
    if IsStorageBoxLongPress then
      return
    end
    local itemId = ClientBackpack:getGridItem(grid_index)
    local enchantNum = ClientBackpack:getGridEnchantNum(grid_index)
    if 0 < itemId then
      if 0 < enchantNum and not GetClientInfo():isPC() then
        local param = {
          id = itemId,
          index = grid_index,
          isOutSideCall = true,
          mousePx = 0,
          mousePy = 0
        }
        SetNewTips(param)
        SetStorageBoxTexture(btnName)
      else
        if getglobal("MItemTipsFrame"):IsShown() then
          getglobal("MItemTipsFrame"):Hide()
          SetStorageBoxTexture(nil)
        elseif GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
          GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
          SetStorageBoxTexture(nil)
        end
        if WorldMgr and WorldMgr:isGodMode() then
          local toindex = -1
          local start = ClientBackpack and ClientBackpack:getShortcutStartIndex() or SHORTCUT_START_INDEX
          for i = start, start + 7 do
            local num = ClientBackpack:getGridNum(i)
            if num <= 0 then
              toindex = i
              break
            end
          end
          if toindex <= -1 then
            for i = 1, 30 do
              local num = ClientBackpack:getGridNum(BACKPACK_START_INDEX + i - 1)
              if num <= 0 then
                toindex = BACKPACK_START_INDEX + i - 1
                break
              end
            end
          end
          if -1 < toindex then
            CurMainPlayer:moveItem(grid_index, toindex, 1)
          else
            ShowGameTips(GetS(2119))
          end
        else
          BackPackAddItem(grid_index, 1, 2)
        end
        UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 1, ClientBackpack:getGridItem(grid_index), grid_index)
      end
    end
  elseif string.find(btnName, "FurnaceStuffBoxItem") then
    if IsFurnaceLongPress then
      return
    end
    UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 0)
    GetInst("UIManager"):GetCtrl("Furnace"):FurnaceStuffItemOnClick(grid_index, FURNACE_START_INDEX)
  elseif string.find(btnName, "FurnaceFuelBoxItem") then
    if IsFurnaceLongPress then
      return
    end
    UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 0)
    GetInst("UIManager"):GetCtrl("Furnace"):FurnaceFuelItemOnClick(grid_index, FURNACE_START_INDEX + 1, btnName)
  elseif string.find(btnName, "FurnaceItem") then
    if IsFurnaceLongPress then
      return
    end
    Log("FurnaceItem:")
    if string.find(btnName, "FurnaceOxyFrame") then
      FurnaceOxyItemOnclick(grid_index)
    else
      GetInst("UIManager"):GetCtrl("Furnace"):FurnaceItemOnclick(grid_index)
    end
  elseif string.find(btnName, "BluePrintLeftBox") then
    if IsBackpackLongPress then
      return
    end
    local itemId = ClientBackpack:getGridItem(grid_index)
    local enchantNum = ClientBackpack:getGridEnchantNum(grid_index)
    if 0 < itemId then
      if 0 < enchantNum and not GetClientInfo():isPC() then
        SetMTipsInfo(grid_index, btnName, false)
        SetStorageBoxTexture(btnName)
      else
        if getglobal("MItemTipsFrame"):IsShown() then
          getglobal("MItemTipsFrame"):Hide()
          SetStorageBoxTexture(nil)
        end
        BF_PutinGridMobile(grid_index, 1)
      end
    end
  elseif string.find(btnName, "BluePrintRightBox") then
    local itemId = ClientBackpack:getGridItem(grid_index)
    local itemDef = ItemDefCsv:get(itemId)
    if 0 < itemId and itemDef then
      local param = {
        id = itemId,
        index = grid_index,
        isOutSideCall = true,
        mousePx = 0,
        mousePy = 0
      }
      SetNewTips(param)
    end
  elseif string.find(btnName, "AltarAwardsEdit") then
    local itemId = ClientBackpack:getGridItem(grid_index)
    local enchantNum = ClientBackpack:getGridEnchantNum(grid_index)
    if 0 < itemId then
      if 0 < enchantNum and not GetClientInfo():isPC() then
        SetMTipsInfo(grid_index, btnName, false)
      else
        if getglobal("MItemTipsFrame"):IsShown() then
          getglobal("MItemTipsFrame"):Hide()
        end
        GetInst("UIManager"):GetCtrl("AltarAwardsEdit"):PutbackGridMobile(grid_index)
      end
    end
  elseif string.find(btnName, "PotProductBox") then
    if not GetInst("UIManager"):GetCtrl("Pot"):CanChangeCraftIndex(grid_index) then
      return
    end
    SetOnclikItemBoxTexture(this:GetName())
    local itemId = ClientBackpack:getGridItem(grid_index)
    local craftingId = ClientBackpack:getGridSortId(grid_index)
    local enough = ClientBackpack:getGridEnough(grid_index)
    normalProductSortId = craftingId
    selectNormalProductId = itemId
    local makeNum = 1
    GetInst("UIManager"):GetCtrl("Pot"):SetSelectCraftID(grid_index)
    makeNum = GetInst("UIManager"):GetCtrl("Pot"):GetMakeNum()
    local num = ClientBackpack:updateCraftContainer(craftingId, CRAFT_START_INDEX, enough, makeNum)
    if UpdateCraftingFrameRight then
      UpdateCraftingFrameRight(grid_index, num)
    end
    if 44000 <= grid_index and grid_index < 44999 then
      GetInst("UIManager"):GetCtrl("Pot"):RefreshMaterialGrid(true)
    end
    if 0 < ClientBackpack:getGridItem(grid_index) and not GetClientInfo():isPC() then
      SetMTipsInfo(grid_index, btnName, false)
    else
      getglobal("MItemTipsFrame"):Hide()
    end
  elseif string.find(btnName, "LdentifyListInfoBox") then
    if 0 < ClientBackpack:getGridItem(grid_index) and not GetClientInfo():isPC() then
      SetMTipsInfo(grid_index, btnName, false)
    else
      getglobal("MItemTipsFrame"):Hide()
    end
    GetInst("UIManager"):GetCtrl("Ldentify"):RuneListInfoItemOnClick(grid_index)
    SetOnclikItemBoxTexture(this:GetName())
  elseif string.find(btnName, "LdentifyStuffGrid") then
    GetInst("UIManager"):GetCtrl("Ldentify"):RuneStuffItemOnClick(grid_index)
  elseif string.find(btnName, "MergeListInfoBox") then
    if 0 < ClientBackpack:getGridItem(grid_index) and not GetClientInfo():isPC() then
      SetMTipsInfo(grid_index, btnName, false)
    else
      getglobal("MItemTipsFrame"):Hide()
    end
    GetInst("UIManager"):GetCtrl("Merge"):RuneListInfoItemOnClick(grid_index)
    SetOnclikItemBoxTexture(this:GetName())
  elseif string.find(btnName, "MergeStuffGrid") then
    GetInst("UIManager"):GetCtrl("Merge"):RuneStuffItemOnClick(grid_index)
  elseif string.find(btnName, "CraftNormalProductBox") then
    SetOnclikItemBoxTexture(this:GetName())
    local itemId = ClientBackpack:getGridItem(grid_index)
    local craftingId = ClientBackpack:getGridSortId(grid_index)
    local enough = ClientBackpack:getGridEnough(grid_index)
    normalProductSortId = craftingId
    selectNormalProductId = itemId
    local makeNum = 1
    if getglobal("Craft") and getglobal("Craft"):IsShown() then
      GetInst("UIManager"):GetCtrl("Craft"):SetSelectCraftID(grid_index)
      makeNum = GetInst("UIManager"):GetCtrl("Craft"):GetMakeNum()
    end
    local num = ClientBackpack:updateCraftContainer(craftingId, CRAFT_START_INDEX, enough, makeNum)
    if getglobal("Craft") and getglobal("Craft"):IsShown() then
      GetInst("UIManager"):GetCtrl("Craft"):RefreshMaterialGrid()
    end
    if 0 < ClientBackpack:getGridItem(grid_index) and not GetClientInfo():isPC() then
      SetMTipsInfo(grid_index, btnName, false)
    else
      getglobal("MItemTipsFrame"):Hide()
    end
  end
end

function HideCurSelectGridCheck()
  local gridBtn = GetBtnNameForSelectGrid()
  if gridBtn ~= nil then
    local check = getglobal(gridBtn .. "Check")
    check:Hide()
  end
end

function SwapGridItem(fromIdx, toIndex, btnName)
  if fromIdx == toIndex then
    return false
  end
  if fromIdx >= TAMED_MOB_START_INDEX and fromIdx < TAMED_MOB_START_INDEX + 1000 or toIndex >= TAMED_MOB_START_INDEX and toIndex < TAMED_MOB_START_INDEX + 1000 then
    if toIndex <= SHORTCUT_START_INDEX + 1000 and toIndex >= BACKPACK_START_INDEX and fromIdx > SHORTCUT_START_INDEX + 1000 then
      local pickitem = ClientBackpack:getGridItem(fromIdx)
      if pickitem == 12617 then
        local dataStr = ClientBackpack:getGridUserdata(fromIdx)
        SurviveReport_TreasureGetReport(dataStr, CurMainPlayer:getUin(), 1)
      end
    end
    return CurMainPlayer:InteractMobItem(fromIdx, toIndex)
  end
  if fromIdx ~= -1 and CanSwapItem(toIndex) then
    if toIndex <= SHORTCUT_START_INDEX + 1000 and toIndex >= BACKPACK_START_INDEX and fromIdx > SHORTCUT_START_INDEX + 1000 then
      local pickitem = ClientBackpack:getGridItem(fromIdx)
      if pickitem == 12617 then
        local dataStr = ClientBackpack:getGridUserdata(fromIdx)
        SurviveReport_TreasureGetReport(dataStr, CurMainPlayer:getUin(), 1)
      end
    end
    HideCurSelectGridCheck()
    if ClientBackpack:getGridItem(fromIdx) > 0 then
      SwapBlinkBtnName = btnName
    else
      SwapBlinkBtnName = GetBtnNameForSelectGrid()
    end
    if ClientBackpack:getGridItem(fromIdx) == ClientBackpack:getGridItem(toIndex) then
      CurMainPlayer:mergeItem(fromIdx, toIndex)
    else
      CurMainPlayer:swapItem(fromIdx, toIndex)
    end
    selectBackpackGrid = -1
    getglobal("MItemTipsFrame"):Hide()
    return true
  end
  return false
end

function GridButtonTemplate1_OnClick()
  local btnName = this:GetName()
  local clientId = this:GetClientID()
  if clientId == 0 then
    return
  end
  local grid_index = clientId - 1
  if string.find(btnName, "RoleFrameEquipGrid") then
    if clientId == 8006 then
      if 0 < AccountManager:getAccountData():getHorseNum() then
        AccRideCallBtn_OnClick()
      end
    else
      HideCurSelectGridCheck(nil)
      selectBackpackGrid = -1
      SetEquipCheckGrid(this:GetName())
      local itemId = ClientBackpack:getGridItem(grid_index)
      if 0 < itemId then
        local param = {
          id = itemId,
          index = grid_index,
          isOutSideCall = true,
          mousePx = 0,
          mousePy = 0
        }
        SetNewTips(param)
      end
    end
  end
end

function UpdateItemtipsFrame(grid_index)
  if ClientBackpack:getGridItem(grid_index) == 0 then
    return
  end
  name = ClientBackpack:getGridItemName(grid_index)
  systips = getglobal("MItemTipsFrameDesc")
  if systips.Clear then
    systips:Clear()
  end
  systips:AddText(name, 255, 255, 255)
  systips:SetDispPos(systips:GetStartDispPos())
end

function CanPutEquipItem(from_index, grid_index)
  local dragitemtype = ClientBackpack:getGridToolType(from_index)
  local offset = grid_index - EQUIP_START_INDEX + 1
  if EquipSlotTypes[offset] ~= dragitemtype then
    return false
  end
  local itemid = ClientBackpack:getGridItem(from_index)
  local itemDef = ItemDefCsv:get(itemid)
  if itemDef ~= nil and itemDef.UnlockFlag > 0 then
    local unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
    if not unlock then
      ShowItemUnLockTips(hasUnlockInfo)
      return false
    end
  end
  return true
end

function CanSwapMousePickItem(grid_index)
  if not ClientBackpack:canPutItem(grid_index) then
    return false
  end
  if IsGridIndexType(grid_index, EQUIP_START_INDEX) and not CanPutEquipItem(MOUSE_PICKITEM_INDEX, grid_index) then
    return false
  end
  local itemnum = ClientBackpack:getGridNum(grid_index)
  local itemid = ClientBackpack:getGridItem(grid_index)
  local dragitemid = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  local dragitemnum = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
  if 0 < dragitemnum and 0 < itemnum and itemid ~= dragitemid then
    return true
  end
  return false
end

function ShiftMoveItem(grid_index)
  local destindex = 0
  local boxframe = getglobal("StorageBoxFrame")
  local drawingframe = getglobal("BluePrintDrawingFrame")
  if boxframe:IsShown() then
    local num
    if IsGridIndexType(grid_index, BACKPACK_START_INDEX) or IsGridIndexType(grid_index, ClientBackpack:getShortcutStartIndex()) then
      destindex, num = GetStorageBoxInfo(boxframe)
      if destindex == 0 then
        return
      end
    else
      destindex = BACKPACK_START_INDEX
      num = ClientBackpack:getGridCount(BACKPACK_START_INDEX)
    end
    local pickitem = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
    if IsGridIndexType(grid_index, BACKPACK_START_INDEX) and 0 < pickitem then
      for i = 1, num do
        if pickitem == ClientBackpack:getGridItem(BACKPACK_START_INDEX + i - 1) then
          CurMainPlayer:moveItem(BACKPACK_START_INDEX + i - 1, destindex, 0)
          UpdateItemtipsFrame(BACKPACK_START_INDEX + i - 1)
        end
      end
      return
    elseif IsGridIndexType(grid_index, STORAGE_START_INDEX) and 0 < pickitem then
      for i = 1, num do
        if pickitem == ClientBackpack:getGridItem(STORAGE_START_INDEX + i - 1) then
          CurMainPlayer:moveItem(STORAGE_START_INDEX + i - 1, destindex, 0)
          UpdateItemtipsFrame(STORAGE_START_INDEX + i - 1)
        end
      end
      return
    end
  elseif drawingframe:IsShown() then
    if IsGridIndexType(grid_index, BACKPACK_START_INDEX) or IsGridIndexType(grid_index, ClientBackpack:getShortcutStartIndex()) then
      BF_ShiftMoveItem(grid_index)
      Log("\230\137\167\232\161\140")
    end
    return
  else
    local toolslot = ToolType2EquipSlot(ClientBackpack:getGridToolType(grid_index))
    if 0 <= toolslot then
      local itemid = ClientBackpack:getGridItem(grid_index)
      local itemDef = ItemDefCsv:get(itemid)
      if itemDef and 0 < itemDef.UnlockFlag then
        local unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
        if not unlock then
          ShowItemUnLockTips(hasUnlockInfo)
          return
        end
      end
      if IsGridIndexType(grid_index, BACKPACK_START_INDEX) or IsGridIndexType(grid_index, ClientBackpack:getShortcutStartIndex()) then
        CurMainPlayer:swapItem(grid_index, toolslot)
      elseif IsGridIndexType(grid_index, EQUIP_START_INDEX) then
        DeEquip2Grid(grid_index)
      end
      return
    end
    if IsGridIndexType(grid_index, BACKPACK_START_INDEX) then
      destindex = ClientBackpack:getShortcutStartIndex()
    else
      destindex = BACKPACK_START_INDEX
    end
  end
  CurMainPlayer:moveItem(grid_index, destindex, 0)
  UpdateItemtipsFrame(grid_index)
end

function CtrlMoveItem(grid_index)
  local destindex = 0
  local boxframe = getglobal("StorageBoxFrame")
  if boxframe:IsShown() then
    local num
    if IsGridIndexType(grid_index, BACKPACK_START_INDEX) or IsGridIndexType(grid_index, ClientBackpack:getShortcutStartIndex()) then
      destindex, num = GetStorageBoxInfo(boxframe)
      if destindex == 0 then
        return
      end
    else
      destindex = BACKPACK_START_INDEX
      num = ClientBackpack:getGridCount(BACKPACK_START_INDEX)
    end
    local pickitem = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
    if IsGridIndexType(grid_index, BACKPACK_START_INDEX) and 0 < pickitem then
      for i = 1, num do
        if pickitem == ClientBackpack:getGridItem(BACKPACK_START_INDEX + i - 1) then
          CurMainPlayer:moveItem(BACKPACK_START_INDEX + i - 1, destindex, 0)
          UpdateItemtipsFrame(BACKPACK_START_INDEX + i - 1)
        end
      end
      return
    elseif IsGridIndexType(grid_index, STORAGE_START_INDEX) and 0 < pickitem then
      for i = 1, num do
        if pickitem == ClientBackpack:getGridItem(STORAGE_START_INDEX + i - 1) then
          CurMainPlayer:moveItem(STORAGE_START_INDEX + i - 1, destindex, 0)
          UpdateItemtipsFrame(STORAGE_START_INDEX + i - 1)
        end
      end
      return
    end
  else
    local toolslot = ToolType2EquipSlot(ClientBackpack:getGridToolType(grid_index))
    if 0 <= toolslot then
      if IsGridIndexType(grid_index, BACKPACK_START_INDEX) or IsGridIndexType(grid_index, ClientBackpack:getShortcutStartIndex()) then
        CurMainPlayer:swapItem(grid_index, toolslot)
      elseif IsGridIndexType(grid_index, EQUIP_START_INDEX) then
        DeEquip2Grid(grid_index)
      end
      return
    end
    if IsGridIndexType(grid_index, BACKPACK_START_INDEX) then
      destindex = ClientBackpack:getShortcutStartIndex()
    else
      destindex = BACKPACK_START_INDEX
    end
  end
  CurMainPlayer:moveItem(grid_index, destindex, 0)
  UpdateItemtipsFrame(grid_index)
end

function UpdatePickItemInfo()
  local name = "MousePickItem"
  local iconbtn = getglobal(name .. "Icon")
  local numtext = getglobal(name .. "Count")
  local durbar = getglobal(name .. "Duration")
  local durBkg = getglobal(name .. "DurBkg")
  getglobal(name .. "Bkg"):Hide()
  getglobal(name .. "Ban"):Hide()
  UpdateGridContent(iconbtn, numtext, durBkg, durbar, MOUSE_PICKITEM_INDEX)
  getglobal(iconbtn:GetName() .. "FumoEffect1"):Hide()
  getglobal(iconbtn:GetName() .. "FumoEffect2"):Hide()
end

IsMapModelLibGrid = false
local isFormOtherGrid = false

function PickGridItem(grid_index, rbutton)
  isFormOtherGrid = false
  MOUSE_PICKITEM_SRC_INDEX = grid_index
  if grid_index >= TAMED_MOB_START_INDEX and grid_index < TAMED_MOB_START_INDEX + 1000 then
    CurMainPlayer:PickMobBackpack(grid_index, 2)
  else
    IsMapModelLibGrid = false
    local movenum = ClientBackpack:getGridNum(grid_index)
    if movenum == 0 then
      return
    end
    if rbutton and (not IsInHomeLandMap or not IsInHomeLandMap()) then
      movenum = math.floor((movenum + 1) / 2)
    end
    if grid_index ~= SHORTCUT_START_INDEX and grid_index ~= BACKPACK_START_INDEX then
      isFormOtherGrid = true
    end
    CurMainPlayer:moveItem(grid_index, MOUSE_PICKITEM_INDEX, movenum)
  end
end

function PutGridItem(grid_index, rbutton, cleardst)
  if IsGridIndexType(grid_index, EQUIP_START_INDEX) and not CanPutEquipItem(MOUSE_PICKITEM_INDEX, grid_index) then
    return
  end
  local movenum = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
  if rbutton and (not IsInHomeLandMap or not IsInHomeLandMap()) then
    movenum = 1
  end
  local pickitem = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  if true then
    repeat
      do break end -- pseudo-goto
      CurMainPlayer:setItem(pickitem, grid_index, movenum)
      CurMainPlayer:setItem(0, MOUSE_PICKITEM_INDEX, 0)
    until true
  else
    if (grid_index == SHORTCUT_START_INDEX or grid_index == BACKPACK_START_INDEX) and isFormOtherGrid then
      userTaskReportedGlobal(-1, UserTaskReportType_ITEMGET, pickitem, movenum, -1)
    end
    if grid_index <= SHORTCUT_START_INDEX + 1000 and grid_index >= BACKPACK_START_INDEX and isFormOtherGrid and pickitem == 12617 then
      local dataStr = ClientBackpack:getGridUserdata(grid_index)
      SurviveReport_TreasureGetReport(dataStr, CurMainPlayer:getUin(), 1)
    end
    if grid_index >= TAMED_MOB_START_INDEX and grid_index < TAMED_MOB_START_INDEX + 1000 then
      local moveType = 1
      if rbutton then
        moveType = 2
      end
      CurMainPlayer:PickMobBackpack(grid_index, moveType)
      return
    end
    local dstitem = ClientBackpack:getGridItem(grid_index)
    if grid_index < BUILDBLUEPRINT_START_INDEX + 1000 and grid_index >= BUILDBLUEPRINT_START_INDEX then
      local num = BF_LimitPutinNum(grid_index, movenum)
      if num == -1 then
        Log("Data calculation error :BF_LimitPutinNum(grid_index,movenum) ")
        return
      else
        movenum = num
      end
    end
    if IsInHomeLandMap and IsInHomeLandMap() then
      if pickitem == ITEM_BLUEPRINT then
        pickitem = ClientBackpack:getGridUserdata(MOUSE_PICKITEM_INDEX)
      end
      if dstitem == ITEM_BLUEPRINT then
        dstitem = ClientBackpack:getGridUserdata(grid_index)
      end
    end
    if dstitem == 0 or dstitem == pickitem then
      if IsInHomeLandMap and IsInHomeLandMap() then
        if dstitem == pickitem then
          local sid = ClientBackpack:getGridSidStr(MOUSE_PICKITEM_INDEX) or ""
          CurMainPlayer:setItem(pickitem, grid_index, movenum, sid)
        else
          CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, movenum)
        end
      elseif dstitem == pickitem then
        local clickItemNum = 0
        if 0 < dstitem then
          clickItemNum = ClientBackpack:getGridNum(grid_index)
        end
        local MaxStack = ClientBackpack:getGridMaxStack(grid_index)
        local tNum = movenum + clickItemNum
        if MaxStack >= tNum then
          CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, movenum)
        elseif MaxStack < tNum then
          local tmp_movenum = MaxStack - clickItemNum
          if 0 < tmp_movenum then
            CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, tmp_movenum)
          else
            CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, grid_index)
          end
        end
      else
        CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, movenum)
      end
    else
      CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, grid_index)
    end
    if IsMapModelLibGrid then
      statisticsUIInGame(30018, EnterRoomType)
      IsMapModelLibGrid = false
    end
  end
  MOUSE_PICKITEM_SRC_INDEX = 0
end

function PickGridItemCreate(itemid, rbutton, shiftpressed, isBackPack)
  IsMapModelLibGrid = false
  local pickid = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  local itemDef = ItemDefCsv:get(itemid)
  local unlock = true
  local hasUnlockInfo = true
  if itemDef and itemDef.UnlockFlag > 0 then
    unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
  end
  local bPicked = false
  if 0 < pickid then
    if pickid ~= itemid then
      CurMainPlayer:setItem(0, MOUSE_PICKITEM_INDEX, 0)
      bPicked = false
    else
      if not unlock or isBackPack then
        return
      end
      local num = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
      if rbutton then
        CurMainPlayer:setItem(itemid, MOUSE_PICKITEM_INDEX, num - 1)
        bPicked = 0 < num - 1
      else
        local stackmax = ClientBackpack:getGridMaxStack(MOUSE_PICKITEM_INDEX)
        if num >= stackmax then
          return
        end
        if shiftpressed then
          num = stackmax
        else
          num = num + 1
        end
        CurMainPlayer:setItem(itemid, MOUSE_PICKITEM_INDEX, num)
        bPicked = 0 < num
      end
    end
  else
    if not unlock then
      ShowItemUnLockTips(hasUnlockInfo)
      return
    end
    if shiftpressed then
      local num = itemDef.StackMax
      CurMainPlayer:setItem(itemid, MOUSE_PICKITEM_INDEX, num)
      bPicked = 0 < num
    else
      CurMainPlayer:setItem(itemid, MOUSE_PICKITEM_INDEX, 1)
      bPicked = true
    end
  end
  return bPicked
end

function PickGridItemHomeland(itemid, rbutton, sid, num)
  IsMapModelLibGrid = false
  local pickid = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  local itemDef = ItemDefCsv:get(itemid)
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemid, true)
  if not homeItemDef then
    ShowGameTips(GetS(4028))
    return
  end
  local unlock = true
  local hasUnlockInfo = true
  if itemDef then
    unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
  end
  sid = sid or ""
  local hasNum = num or GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(itemid)
  local isUnlimit = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(itemid, GetInst("HomeLandConfig").define.functionIdCfg.UnLimitUse)
  local isBlueprint = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(itemid, GetInst("HomeLandConfig").define.functionIdCfg.Blueprint)
  if isUnlimit or isBlueprint then
    hasNum = 1
  end
  if 0 < pickid then
    if pickid ~= itemid then
      CurMainPlayer:setItem(0, MOUSE_PICKITEM_INDEX, 0, "")
    else
      if not unlock then
        return
      end
      if rbutton then
        CurMainPlayer:setItem(0, MOUSE_PICKITEM_INDEX, 0, "")
      else
        CurMainPlayer:setItem(itemid, MOUSE_PICKITEM_INDEX, hasNum, sid)
      end
    end
  else
    if not unlock then
      ShowItemUnLockTips(hasUnlockInfo)
      return
    end
    CurMainPlayer:setItem(itemid, MOUSE_PICKITEM_INDEX, hasNum, sid)
  end
end

function newShiftMoveItem(grid_index)
  local destindex = 0
  if GetInst("MiniUIManager"):IsShown("storageBoxFrameAutoGen") then
    local num
    if IsGridIndexType(grid_index, BACKPACK_START_INDEX) or IsGridIndexType(grid_index, ClientBackpack:getShortcutStartIndex()) then
      destindex, num = storageBoxFrameAutoGen:newGetStorageBoxInfo(storageBoxFrameAutoGen.rightIndex)
      if destindex == 0 then
        return
      end
    else
      destindex = BACKPACK_START_INDEX
      num = ClientBackpack:getGridCount(BACKPACK_START_INDEX)
    end
    CurMainPlayer:moveItem(grid_index, destindex, 0)
    storageBoxFrameAutoGen:updateItem()
  elseif GetInst("MiniUIManager"):IsShown("inductionFrameAutoGen") then
    local num
    if IsGridIndexType(grid_index, BACKPACK_START_INDEX) or IsGridIndexType(grid_index, ClientBackpack:getShortcutStartIndex()) then
      destindex = SENSOR_START_INDEX
      num = SENSOR_GRID_MAX
      if destindex == 0 then
        return
      end
    else
      destindex = BACKPACK_START_INDEX
      num = ClientBackpack:getGridCount(BACKPACK_START_INDEX)
    end
    CurMainPlayer:moveItem(grid_index, destindex, 0)
    inductionFrameAutoGen:updateItem()
  end
end

function GridButtonTemplate2_OnMouseDown_PC(clientId, btnName)
  if IsInHomeLandMap() then
    Homeland_StandReport_MainUIView("QuickBackpack", "click")
  end
  local clientId = clientId or this:GetClientID()
  local btnName = btnName or this:GetName()
  local isBackPack = string.find(btnName, "CreateBoxItem") or string.find(btnName, "SelectItemList")
  if string.find(btnName, "BackItemList") or string.find(btnName, "PlayerItem") then
    GetInst("UIManager"):GetCtrl("BasicSettingItemSetting"):PutItem()
    return
  elseif string.find(btnName, "SelectItemList") then
    GetInst("UIManager"):GetCtrl("BasicSettingItemSetting"):PickItem(clientId)
  elseif string.find(btnName, "HomeProducerTabInfo") then
    return
  elseif string.find(btnName, "FurnaceFuelBoxItem") then
    GetInst("UIManager"):GetCtrl("Furnace"):FurnaceFuelBoxItem_OnClick(clientId, btnName)
    return
  elseif string.find(btnName, "InlayFuelListBoxItem") then
    GetInst("UIManager"):GetCtrl("Inlay"):InlayStuffItem_OnClick(clientId, btnName)
    return
  elseif string.find(btnName, "InlayItemGrid") then
    GetInst("UIManager"):GetCtrl("Inlay"):InlayItemGrid_OnClick(clientId, btnName)
    return
  elseif string.find(btnName, "FurnaceItemGrid") and GetInst("UIManager"):GetCtrl("Furnace"):CheckInputFuelGrid(clientId) == false then
    return
  end
  if not isBackPack and clientId <= 0 then
    return
  end
  local shiftpressed = string.find(arg2, "S") ~= nil
  local controlpressed = string.find(arg2, "C") ~= nil
  if clientId == 8006 then
    return
  end
  if isBackPack or string.find(btnName, "BPSearchBoxItem") then
    if isBackPack then
      clientId = this:GetClientUserData(0)
    end
    if clientId < 0 then
      local folderIndex = this:GetClientUserData(1)
      local itemName = this:GetClientString()
      clientId = GetResourceModelGridClientID(itemName, RES_MODEL_CLASS, CUSTOM_MODEL_TYPE, folderIndex, true)
      this:SetClientUserData(0, clientId)
    end
    if clientId < 0 then
      return
    end
    PickGridItemCreate(clientId, arg1 == VK_RBUTTON, shiftpressed, string.find(btnName, "SelectItemList"))
    if InCreateNewItemTag(clientId) then
      RemoveCreateNewItemTag(itemid)
      getglobal(btnName .. "RedTag"):Hide()
      if not AccountManager:getNoviceGuideState("guidenewitem") then
        AccountManager:setNoviceGuideState("guidenewitem", true)
      end
    elseif InCreateBackPackNewItemVersionTag(clientId) then
      RemoveCreateBackPackNewItemVersionTag(clientId)
      getglobal(btnName .. "NewTag"):Hide()
      getglobal(btnName .. "NewTagBG"):Hide()
      SetSubTypeRedTag()
      SetCreateTypeRedTag()
    end
    SearchMgr.UseSearchBackpackStat()
  else
    local guideControl = GetInst("ForceGuideStepControl")
    if guideControl and guideControl:IsGuiding() then
      return
    end
    local grid_index = clientId - 1
    if shiftpressed then
      newShiftMoveItem(grid_index)
      ShiftMoveItem(grid_index)
      return
    end
    if ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX) == 0 then
      if grid_index < BUILDBLUEPRINT_START_INDEX + 1000 and grid_index >= BUILDBLUEPRINT_START_INDEX then
      else
        PickGridItem(grid_index, arg1 == VK_RBUTTON)
      end
    else
      local cleardst = string.find(btnName, "CreateBackpackFrameShortcutGrid")
      PutGridItem(grid_index, arg1 == VK_RBUTTON, cleardst)
    end
    if string.find(btnName, "BackpackGrid") then
      local redTag = getglobal(btnName .. "RedTag")
      CheckExtractPropTag(grid_index, redTag, "hide")
    end
  end
end

function GridButtonTemplate2_OnMouseUp_PC()
  local grid_index = this:GetClientID() - 1
end

CurSelectGridIndex = -1

function GridButtonTemplate2_OnMouseEnter_PC()
  local clientId = this:GetClientID()
  local btnName = this:GetName()
  local isBackPack = string.find(btnName, "CreateBoxItem")
  if not isBackPack and clientId <= 0 then
    return
  end
  local grid_index = clientId - 1
  if isBackPack then
    grid_index = this:GetClientUserData(0) - 1
  end
  if grid_index == 8005 then
    return
  end
  CurSelectGridIndex = grid_index
  if ClientCurGame:isInGame() and CurWorld:isGodMode() and not isBackPack then
    CurSelectGridIndex = -1
  end
end

_tipsCheckIndex = -1

function checkCanShowTips_PC()
  return _tipsCheckIndex == -1
end

function setCanShowTips_PC(value)
  _tipsCheckIndex = value and -1 or 1
end

function GridButtonTemplate2_OnEnterUpdate_PC()
  if arg1 > 0.4 and checkCanShowTips_PC() then
    if getglobal("MItemTipsFrame"):GetClientID() > 0 then
      return
    end
    local clientId = this:GetClientID()
    local btnName = this:GetName()
    local isBackPack = string.find(btnName, "CreateBoxItem")
    local isRepairStuff = string.find(btnName, "RepairStuffBoxItem")
    local grid_index = clientId - 1
    if string.find(btnName, "CraftNormalProductBoxBtn") then
      grid_index = GetInst("UIManager"):GetCtrl("Craft"):GetBaseIndex() + grid_index + 1
      SetMTipsInfo(grid_index, btnName, true)
      return
    elseif string.find(btnName, "UnlockCraftItemNormalProductBoxBtn") then
      SetMTipsInfo(grid_index + COMMON_PRODUCT_LIST_INDEX + 1, btnName, true)
      return
    end
    if not isRepairStuff and not isBackPack and clientId <= 0 then
      return
    end
    if isBackPack then
      grid_index = clientId
    end
    if grid_index == 8005 then
      return
    end
    if isBackPack or string.find(btnName, "PokedexSeries") or string.find(btnName, "BPSearchBoxItem") or string.find(btnName, "EnchantFrameEnchantItem") or string.find(btnName, "RepairFrameRepairItem") then
      if isBackPack then
        clientId = this:GetClientUserData(0)
        if clientId < 0 then
          return
        end
      end
      local itemDef = ItemDefCsv:get(clientId)
      if string.find(btnName, "EnchantFrameEnchantItem") then
        grid_index = getEnchantGridIndex(btnName)
        if 0 <= grid_index then
          SetMTipsInfo(grid_index, btnName, true, clientId)
        else
          SetMTipsInfo(-1, btnName, true, clientId)
        end
      elseif string.find(btnName, "RepairFrameRepairItem") then
        local grid_idx = this:GetClientUserData(4)
        if grid_idx and 0 < grid_idx then
          SetMTipsInfo(grid_idx, btnName, true)
        else
          SetMTipsInfo(-1, btnName, true, clientId)
        end
      else
        if clientId <= 0 or grid_index < 0 then
          return
        end
        if 150000 < grid_index then
          grid_index = 0
        end
        local param = {
          id = clientId,
          index = grid_index,
          isOutSideCall = false,
          mousePx = 0,
          mousePy = 0
        }
        SetNewTips(param)
      end
      CurSelectGridIndexType = 1
    elseif string.find(btnName, "FurnaceFurnaceItem3") then
      local itemId = ClientBackpack:getGridItem(9000)
      local furnaceDef = DefMgr:getFurnaceDefByMaterialID(itemId)
      if furnaceDef ~= nil then
        local itemId = furnaceDef.Result
        SetMTipsInfo(-1, btnName, true, itemId)
      end
    elseif string.find(btnName, "HomeProducerTabInfo") then
      clientId = this:GetClientUserData(0)
      SetMTipsInfo(-1, btnName, true, clientId)
    elseif isRepairStuff then
      local itemId = this:GetClientUserData(4)
      if itemId and 0 < itemId then
        SetMTipsInfo(-1, btnName, true, itemId)
        return
      end
      SetMTipsInfo(grid_index, btnName, true)
    else
      if grid_index < 0 then
        return
      end
      local itemid = ClientBackpack:getGridItem(grid_index)
      if itemid <= 0 then
        return
      end
      local param = {
        id = itemid,
        index = grid_index,
        isOutSideCall = false,
        mousePx = 0,
        mousePy = 0
      }
      SetNewTips(param)
    end
    if string.find(btnName, "BackpackGrid") then
      local redTag = getglobal(btnName .. "RedTag")
      CheckExtractPropTag(grid_index, redTag, "hide")
    end
    getglobal(btnName):setMouseInTime(-1)
  end
end

function GridButtonTemplate2_OnMouseLeave_PC()
  if getglobal("MItemTipsFrame"):GetClientID() > 0 then
    return
  end
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown == true then
    return
  end
  CurSelectGridIndex = -1
  if checkCanShowTips_PC() then
    if getglobal("MItemTipsFrame"):Hide() then
      HideMTipsInfo()
    elseif GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
      GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
    end
  end
end

function GridButtonTemplate2_OnClick()
  if 0 <= LongPressGridIndex then
    return
  end
  if IsLongPressGrid then
    return
  end
  local clientId = this:GetClientID()
  local btnName = this:GetName()
  local isBackPack = string.find(btnName, "CreateBoxItem") or string.find(btnName, "SelectItemList")
  if string.find(btnName, "BackItemList") or string.find(btnName, "PlayerItem") then
    GetInst("UIManager"):GetCtrl("BasicSettingItemSetting"):PutItem()
    return
  elseif string.find(btnName, "SelectItemList") then
    GetInst("UIManager"):GetCtrl("BasicSettingItemSetting"):PickItem_OnMobile(clientId)
  elseif string.find(btnName, "FurnaceFuelBoxItem") then
    GetInst("UIManager"):GetCtrl("Furnace"):FurnaceFuelBoxItem_OnClick(clientId, btnName)
    return
  elseif string.find(btnName, "FurnaceItemGrid") then
    if GetInst("UIManager"):GetCtrl("Furnace"):CheckInputFuelGrid(clientId) == false then
      return
    end
  elseif string.find(btnName, "InlayFuelListBoxItem") then
    GetInst("UIManager"):GetCtrl("Inlay"):InlayFuelListBoxItem_OnClickMobile(clientId, btnName)
    return
  elseif string.find(btnName, "InlayItemGrid") then
    GetInst("UIManager"):GetCtrl("Inlay"):InlayItemGrid_OnClickMobile(clientId, btnName)
    return
  end
  local grid_index = clientId - 1
  if isBackPack then
    grid_index = clientId
  end
  if string.find(btnName, "BackpackGrid") then
    if 0 < selectCreateItemId and CurWorld:isGodMode() then
      local itemDef = ItemDefCsv:get(selectCreateItemId)
      if 0 < itemDef.UnlockFlag then
        local unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
        if not unlock then
          ShowItemUnLockTips(hasUnlockInfo)
          return
        end
      end
      CurMainPlayer:setItem(selectCreateItemId, grid_index)
      CurMainPlayer:setCurShortcut(clientId - ClientBackpack:getShortcutStartIndex() - 1)
      selectCreateItemId = -1
      HideCreateBoxItemBoxTexture()
    elseif bSelectPaintGrid then
      if ClientBackpack:getGridItem(grid_index) == 0 then
        CurMainPlayer:setItem(ITEM_PAINTTANK, grid_index, 1)
      else
        SetEquipCheckGrid(nil)
        SetBackpackCheckGrid(this:GetName())
        local itemId = ClientBackpack:getGridItem(grid_index)
        selectBackpackGrid = grid_index
        local itemDef = ItemDefCsv:get(itemId)
        if 0 < itemId and itemDef then
          UpdateTipsFrame(itemDef.Name, 1, itemId, grid_index, btnName)
        end
      end
      SetBackpackCheckPaintGrid(false)
    elseif not SwapGridItem(selectBackpackGrid, grid_index, btnName) then
      SetEquipCheckGrid(nil)
      SetBackpackCheckGrid(this:GetName())
      local itemId = ClientBackpack:getGridItem(grid_index)
      selectBackpackGrid = grid_index
      local itemDef = ItemDefCsv:get(itemId)
      if 0 < itemId and itemDef then
        if itemDef.OriginEditType and itemDef.OriginEditType == 31 then
          local ScreenWidth = GetScreenWidth() or 0
          local ScreenHeight = GetScreenHeight() or 0
          local param = {
            id = itemId,
            index = grid_index,
            isOutSideCall = true,
            mousePx = ScreenWidth / 4 - 50,
            mousePy = ScreenHeight / 4 - 50
          }
          SetNewTips(param)
        else
          UpdateTipsFrame(itemDef.Name, 1, itemId, grid_index, btnName)
        end
      end
    end
    local redTag = getglobal(btnName .. "RedTag")
    CheckExtractPropTag(grid_index, redTag, "hide")
  elseif isBackPack or string.find(btnName, "BPSearchBoxItem") then
    if isBackPack then
      clientId = this:GetClientUserData(0)
    end
    if clientId < 0 then
      local folderIndex = this:GetClientUserData(1)
      local itemName = this:GetClientString()
      clientId = GetResourceModelGridClientID(itemName, RES_MODEL_CLASS, CUSTOM_MODEL_TYPE, folderIndex, true)
      this:SetClientUserData(0, clientId)
    end
    if clientId < 0 then
      return
    end
    SetOnclikItemBoxTexture(this:GetName())
    local itemDef = ItemDefCsv:get(clientId)
    selectCreateItemId = clientId
    UpdateTipsFrame(itemDef.Name, 1, clientId, grid_index, btnName)
    if SwapBlinkBtnName ~= nil then
      local blinkTexture = getglobal(SwapBlinkBtnName .. "Check")
      blinkTexture:Hide()
    end
    SwapBlinkBtnName = GetShortcutItem(selectCreateItemId)
    if InCreateNewItemTag(clientId) then
      RemoveCreateNewItemTag(clientId)
      getglobal(btnName .. "RedTag"):Hide()
    elseif InCreateBackPackNewItemVersionTag(clientId) then
      RemoveCreateBackPackNewItemVersionTag(clientId)
      getglobal(btnName .. "NewTag"):Hide()
      getglobal(btnName .. "NewTagBG"):Hide()
      SetSubTypeRedTag()
      SetCreateTypeRedTag()
    end
    SearchMgr.UseSearchBackpackStat()
  elseif string.find(btnName, "MobPack") then
    if not SwapGridItem(selectBackpackGrid, grid_index, btnName) then
      SetBackpackCheckGrid(btnName, "MobInteractBackpackMobPackGrid")
      SetBackpackCheckGrid(nil, "MobInteractBackpackOwnerPackGrid")
      SetShortcutCheckGrid(nil, "MobInteractBackpackShortcutGrid")
      local itemId = ClientBackpack:getGridItem(grid_index)
      selectBackpackGrid = grid_index
      if 0 < itemId then
        local param = {
          id = itemId,
          index = grid_index,
          isOutSideCall = true,
          mousePx = 0,
          mousePy = 0
        }
        SetNewTips(param)
      end
    else
      selectBackpackGrid = -1
    end
  elseif string.find(btnName, "MobInteractBackpackOwnerPackGrid") then
    if not SwapGridItem(selectBackpackGrid, grid_index, btnName) then
      SetBackpackCheckGrid(nil, "MobInteractBackpackMobPackGrid")
      SetBackpackCheckGrid(btnName, "MobInteractBackpackOwnerPackGrid")
      SetShortcutCheckGrid(nil, "MobInteractBackpackShortcutGrid")
      local itemId = ClientBackpack:getGridItem(grid_index)
      selectBackpackGrid = grid_index
      if 0 < itemId then
        local param = {
          id = itemId,
          index = grid_index,
          isOutSideCall = true,
          mousePx = 0,
          mousePy = 0
        }
        SetNewTips(param)
      end
    else
      selectBackpackGrid = -1
    end
  elseif string.find(btnName, "HomeProducerTabInfo") then
    clientId = this:GetClientUserData(0)
    local itemDef = ItemDefCsv:get(clientId)
    SetOnclikItemBoxTexture(this:GetName())
    UpdateTipsFrame(itemDef.Name, 1, clientId, grid_index, btnName)
  end
end

function GridButtonTemplate2_OnMouseDown()
  LongPressGridIndex = this:GetClientID() - 1
  if string.find(this:GetName(), "CreateBoxItem") then
    LongPressGridIndex = this:GetClientID()
  end
  IsLongPressGrid = false
end

function GridButtonTemplate2_OnMouseUp()
  local tmp = this:GetClientID() - 1
  if string.find(this:GetName(), "CreateBoxItem") then
    tmp = this:GetClientID()
  end
  if 0 <= LongPressGridIndex and LongPressGridIndex == tmp then
    LongPressGridIndex = -1
  end
end

function GridButtonTemplate2_OnMouseDownUpdate()
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
    return
  end
  if 0 <= LongPressGridIndex and arg1 > 0.6 then
    local name = this:GetName()
    if string.find(name, "HomeProducerTabInfo") then
      return
    end
    if not CurWorld:isGodMode() then
      local grid_index = this:GetClientID() - 1
      if string.find(name, "RoleFrameBackpackGrid") then
        if CurWorld:getOWID() == NewbieWorldId then
          return
        end
        if CurMainPlayer.checkActionAttrState and not CurMainPlayer:checkActionAttrState(ENABLE_DISCARDITEM) then
          ShowGameTips(GetS(14009))
          return
        end
        local itemId = ClientBackpack:getGridItem(grid_index)
        if 0 < itemId then
          local tipsContent = GetS(652, ClientBackpack:getGridItemName(grid_index), ClientBackpack:getGridNum(grid_index))
          UpdateSimpleTipsFrame(tipsContent, 0)
        end
        CurMainPlayer:discardItem(grid_index, ClientBackpack:getGridNum(grid_index))
        LongPressGridIndex = -1
        IsLongPressGrid = true
      end
    end
  end
end

function GridButtonTemplate3_OnClick(butobj)
  if IsInHomeLandMap() then
    Homeland_StandReport_MainUIView("QuickBackpack", "click")
  end
  if 0 <= LongPressGridIndex then
    return
  end
  if IsLongPressGrid then
    return
  end
  if butobj then
    this = butobj
  end
  local btnName = this:GetName()
  local clientId = this:GetClientID()
  if clientId == 0 then
    return
  end
  local grid_index = clientId - 1
  if string.find(btnName, "RoleFrameShortcutGrid") then
    if 0 < selectCreateItemId and CurWorld:isGodMode() then
      local itemDef = ItemDefCsv:get(selectCreateItemId)
      if 0 < itemDef.UnlockFlag then
        local unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
        if not unlock then
          ShowItemUnLockTips(hasUnlockInfo)
          return
        end
      end
      CurMainPlayer:setItem(selectCreateItemId, grid_index)
      CurMainPlayer:setCurShortcut(clientId - ClientBackpack:getShortcutStartIndex() - 1)
      selectCreateItemId = -1
      HideCreateBoxItemBoxTexture()
    elseif bSelectPaintGrid then
      if ClientBackpack:getGridItem(grid_index) == 0 then
        CurMainPlayer:setItem(ITEM_PAINTTANK, grid_index, 1)
        SetBackpackCheckPaintGrid(false)
      else
        local bFindEmpty = false
        for i = 1, BACK_PACK_GRID_MAX do
          local toIndex = BACKPACK_START_INDEX + i - 1
          local itemId = ClientBackpack:getGridItem(toIndex)
          if itemId == 0 then
            bFindEmpty = true
            local toNum = ClientBackpack:getGridNum(grid_index)
            CurMainPlayer:moveItem(grid_index, toIndex, toNum)
            CurMainPlayer:setItem(ITEM_PAINTTANK, grid_index, 1)
            SetEquipCheckGrid(nil)
            SetShortcutCheckGrid(nil)
            SetBackpackCheckPaintGrid(false)
            break
          end
        end
        if not bFindEmpty then
          ShowGameTips(GetS(2119))
        end
      end
    elseif not SwapGridItem(selectBackpackGrid, grid_index, btnName) then
      SetEquipCheckGrid(nil)
      SetShortcutCheckGrid(this:GetName())
      local itemId = ClientBackpack:getGridItem(grid_index)
      selectBackpackGrid = grid_index
      if 0 < itemId then
        local itemDef = ItemDefCsv:get(itemId)
        if itemDef and itemDef.OriginEditType and itemDef.OriginEditType == 31 then
          local ScreenWidth = GetScreenWidth() or 0
          local ScreenHeight = GetScreenHeight() or 0
          local param = {
            id = itemId,
            index = grid_index,
            isOutSideCall = true,
            mousePx = ScreenWidth / 4 - 50,
            mousePy = ScreenHeight / 4 - 50
          }
          SetNewTips(param)
        else
          UpdateTipsFrame(itemDef.Name, 1, itemId, grid_index, btnName)
        end
      end
    end
  elseif string.find(btnName, "ToolShortcut") then
    if isStorageFrameShow() == true then
      local itemId = ClientBackpack:getGridItem(grid_index)
      local enchantNum = ClientBackpack:getGridEnchantNum(grid_index)
      if 0 < itemId then
        if 0 < enchantNum then
          local itemDef = ItemDefCsv:get(itemId)
          UpdateTipsFrame(itemDef.Name, 1, itemId, grid_index, btnName)
          SetToolShortcutTexture(btnName)
        else
          if getglobal("MItemTipsFrame"):IsShown() then
            getglobal("MItemTipsFrame"):Hide()
            SetToolShortcutTexture(nil)
          end
          CurMainPlayer:storeItem(grid_index, 1)
        end
      end
    elseif getglobal("BluePrintDrawingFrame"):IsShown() then
      local itemId = ClientBackpack:getGridItem(grid_index)
      local enchantNum = ClientBackpack:getGridEnchantNum(grid_index)
      if 0 < itemId then
        if 0 < enchantNum then
          local param = {
            id = itemId,
            index = grid_index,
            isOutSideCall = true,
            mousePx = 0,
            mousePy = 0
          }
          SetNewTips(param)
          SetToolShortcutTexture(btnName)
        else
          if getglobal("MItemTipsFrame"):IsShown() then
            getglobal("MItemTipsFrame"):Hide()
            SetToolShortcutTexture(nil)
          end
          BF_PutinGridMobile(grid_index, 1)
        end
      end
    elseif getglobal("AltarAwardsEdit"):IsShown() then
      local itemId = ClientBackpack:getGridItem(grid_index)
      local enchantNum = ClientBackpack:getGridEnchantNum(grid_index)
      if 0 < itemId then
        if 0 < enchantNum then
          local param = {
            id = itemId,
            index = grid_index,
            isOutSideCall = true,
            mousePx = 0,
            mousePy = 0
          }
          SetNewTips(param)
          SetToolShortcutTexture(btnName)
        else
          if getglobal("MItemTipsFrame"):IsShown() then
            getglobal("MItemTipsFrame"):Hide()
            SetToolShortcutTexture(nil)
          end
          GetInst("UIManager"):GetCtrl("AltarAwardsEdit"):PutinGridMobile(grid_index)
        end
      end
    else
      local guideControl = GetInst("ForceGuideStepControl")
      if guideControl and guideControl:IsGuiding() then
        local guideindex = guideControl:GetShortCutIndex()
        if guideindex == -1 or guideindex ~= clientId - ClientBackpack:getShortcutStartIndex() then
          return
        end
      end
      if CurMainPlayer then
        local attrib = CurMainPlayer:getLivingAttrib()
        if attrib and attrib:getBuffEffectBankInfo(2034) then
          return
        end
      end
      getglobal("MItemTipsFrame"):Hide()
      CurMainPlayer:setCurShortcut(clientId - ClientBackpack:getShortcutStartIndex() - 1)
      local itemId = ClientBackpack:getGridItem(grid_index)
      if 0 < itemId and CurWorld:getOWID() ~= NewbieWorldId then
        UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 1, ClientBackpack:getGridItem(grid_index), grid_index, btnName)
      end
      if CurWorld:getOWID() == NewbieWorldId and grid_index == 1000 then
        CheckNoviceGuideProcess()
      end
    end
  elseif string.find(btnName, "CreateBackpackFrameShortcutGrid") or string.find(btnName, "MapModelLibFrameShortcut") or string.find(btnName, "ResourceCenterShortcut") then
    if isStorageFrameShow() == true then
      local itemId = ClientBackpack:getGridItem(grid_index)
      local enchantNum = ClientBackpack:getGridEnchantNum(grid_index)
      if 0 < itemId then
        if 0 < enchantNum then
          local param = {
            id = itemId,
            index = grid_index,
            isOutSideCall = true,
            mousePx = 0,
            mousePy = 0
          }
          SetNewTips(param)
          SetToolShortcutTexture(btnName)
        else
          if getglobal("MItemTipsFrame"):IsShown() then
            getglobal("MItemTipsFrame"):Hide()
            SetToolShortcutTexture(nil)
          end
          CurMainPlayer:storeItem(grid_index, 1)
        end
      end
    elseif getglobal("AltarAwardsEdit"):IsShown() then
      local itemId = ClientBackpack:getGridItem(grid_index)
      local enchantNum = ClientBackpack:getGridEnchantNum(grid_index)
      if 0 < itemId then
        if 0 < enchantNum then
          local param = {
            id = itemId,
            index = grid_index,
            isOutSideCall = true,
            mousePx = 0,
            mousePy = 0
          }
          SetNewTips(param)
          SetToolShortcutTexture(btnName)
        else
          if getglobal("MItemTipsFrame"):IsShown() then
            getglobal("MItemTipsFrame"):Hide()
            SetToolShortcutTexture(nil)
          end
          GetInst("UIManager"):GetCtrl("AltarAwardsEdit"):PutinGridMobile(grid_index)
        end
      end
    elseif 0 < selectCreateItemId then
      local itemDef = ItemDefCsv:get(selectCreateItemId)
      if 0 < itemDef.UnlockFlag then
        local unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
        if not unlock then
          ShowItemUnLockTips(hasUnlockInfo)
          return
        end
      end
      local shortcutName = GetShortcutItem(selectCreateItemId, btnName)
      if shortcutName == nil then
        CurMainPlayer:setItem(selectCreateItemId, grid_index)
        CurMainPlayer:setCurShortcut(clientId - ClientBackpack:getShortcutStartIndex() - 1)
        SwapBlinkBtnName = btnName
      else
        SwapBlinkBtnName = shortcutName
      end
      shortcutBoxDisplayTime = 2
      selectCreateItemId = -1
      if string.find(btnName, "MapModelLibFrameShortcut") or string.find(btnName, "ResourceCenterShortcut") then
        if not ResourceCenterNewVersionSwitch then
          HideModelListBoxItemTexture()
        else
          GetInst("UIManager"):GetCtrl("ResourceCenter"):HideResourceListBoxItemTexture()
        end
        statisticsUIInGame(30018, EnterRoomType)
      else
        HideCreateBoxItemBoxTexture()
      end
    else
      if string.find(btnName, "MapModelLibFrameShortcut") or string.find(btnName, "ResourceCenterShortcut") then
        if not ResourceCenterNewVersionSwitch then
          SetModelLibShortcutCheckGrid(this:GetName())
        end
      else
        SetCreateShortcutCheckGrid(this:GetName())
      end
      local itemId = ClientBackpack:getGridItem(grid_index)
      if 0 < itemId then
        UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 1, ClientBackpack:getGridItem(grid_index), grid_index, btnName)
      end
    end
  elseif string.find(btnName, "MobInteractBackpackShortcutGrid") then
    if not SwapGridItem(selectBackpackGrid, grid_index, btnName) then
      SetShortcutCheckGrid(this:GetName(), "MobInteractBackpackShortcutGrid")
      local itemId = ClientBackpack:getGridItem(grid_index)
      selectBackpackGrid = grid_index
      if 0 < itemId then
        local param = {
          id = itemId,
          index = grid_index,
          isOutSideCall = true,
          mousePx = 0,
          mousePy = 0
        }
        SetNewTips(param)
      end
    else
      selectBackpackGrid = -1
    end
  elseif string.find(btnName, "HomelandBackpackShortcutGrid") then
    if 0 < selectCreateItemId then
      local itemDef = ItemDefCsv:get(selectCreateItemId)
      if itemDef then
        local unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
        if not unlock then
          ShowItemUnLockTips(hasUnlockInfo)
          return
        end
      end
      local hasNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(selectCreateItemId)
      local isUnlimit = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(selectCreateItemId, GetInst("HomeLandConfig").define.functionIdCfg.UnLimitUse)
      local isBlueprint = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(selectCreateItemId, GetInst("HomeLandConfig").define.functionIdCfg.Blueprint)
      if isUnlimit or isBlueprint then
        hasNum = 1
      end
      if hasNum <= 0 then
        return
      end
      local shortcutName = GetInst("UIManager"):GetCtrl("HomelandBackpack"):GetShortcutItemName(selectCreateItemId, btnName)
      if shortcutName == nil then
        CurMainPlayer:setItem(selectCreateItemId, grid_index, hasNum, selectItemSid)
        CurMainPlayer:setCurShortcut(clientId - ClientBackpack:getShortcutStartIndex() - 1)
        SwapBlinkBtnName = btnName
      else
        SwapBlinkBtnName = shortcutName
      end
      shortcutBoxDisplayTime = 2
    else
      local idx = clientId - 1000
      GetInst("UIManager"):GetCtrl("HomelandBackpack"):SetShortcutGridCheck(idx)
      local itemId = ClientBackpack:getGridItem(grid_index)
      if 0 < itemId then
        UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 1, ClientBackpack:getGridItem(grid_index), grid_index, btnName)
      end
    end
  end
end

function GridButtonTemplate3_OnMouseDown(index)
  if index then
    LongPressGridIndex = index
  else
    LongPressGridIndex = this:GetClientID() - 1
  end
  IsLongPressGrid = false
  if getglobal("BluePrintDrawingFrame"):IsShown() then
    BF_SetDrawingBtnClickSign(true)
  end
  IsMoveFinish = false
end

function GridButtonTemplate3_OnMouseMove()
end

function GridButtonTemplate3_OnMouseUp()
  if 0 <= LongPressGridIndex and LongPressGridIndex == this:GetClientID() - 1 then
    LongPressGridIndex = -1
  end
  if isStorageFrameShow() == true and IsLongPressGrid then
    getglobal("MoveProgressBarFrame"):Hide()
    longPressTime = 0
  elseif getglobal("BluePrintDrawingFrame"):IsShown() and IsLongPressGrid then
    getglobal("MoveProgressBarFrame"):Hide()
    longPressTime = 0
  end
end

function GridButtonTemplate2_OnMouseMove()
end

function GridButtonTemplate2_OnMouseIn()
end

function GridButtonTemplate2_OnMouseInUpdate()
end

function GridButtonTemplate2_OnMouseOut()
end

function GridButtonTemplate3_OnMouseIn()
end

function GridButtonTemplate3_OnMouseMove()
end

function GridButtonTemplate3_OnMouseDownUpdate()
  local btnName = this:GetName()
  local grid_index = this:GetClientID() - 1
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
    return
  end
  if isStorageFrameShow() == true and not IsMoveFinish and string.find(btnName, "ToolShortcut") then
    if grid_index < 0 then
      return
    end
    local MoveProgressBarFrame = getglobal("MoveProgressBarFrame")
    local MoveProgressBar = getglobal("MoveProgressBar")
    local MoveProgressBarFrameDesc = getglobal("MoveProgressBarFrameDesc")
    if arg1 > 0.2 and 0 < ClientBackpack:getGridItem(grid_index) then
      if string.find(btnName, "ToolShortcut") and not IsLongPressGrid then
        IsLongPressGrid = true
        SetMoveStorageItemIndex(grid_index)
        MoveProgressBarFrame:Show()
        MoveProgressBarFrame:SetPoint("bottom", btnName, "top", 0, 0)
        longPressTime = arg1
      end
      local itemNum = ClientBackpack:getGridNum(grid_index)
      if CurWorld:isGodMode() then
        itemNum = ClientBackpack:getGridMaxStack(grid_index)
      end
      if 1 < arg1 - longPressTime then
        MoveProgressBar:SetValue(1)
        MoveProgressBarFrameDesc:SetText(GetS(651, itemNum, ClientBackpack:getGridItemName(grid_index)))
        MoveProgressBarFrame:Hide()
        longPressTime = 0
        IsMoveFinish = true
      else
        MoveProgressBar:SetValue(arg1 - longPressTime)
        local num = math.floor(itemNum * (arg1 - longPressTime))
        MoveProgressBarFrameDesc:SetText(GetS(651, num, ClientBackpack:getGridItemName(grid_index)))
      end
    end
  elseif getglobal("BluePrintDrawingFrame"):IsShown() and not IsMoveFinish and string.find(btnName, "ToolShortcut") then
    if grid_index < 0 then
      return
    end
    local MoveProgressBarFrame = getglobal("MoveProgressBarFrame")
    local MoveProgressBar = getglobal("MoveProgressBar")
    local MoveProgressBarFrameDesc = getglobal("MoveProgressBarFrameDesc")
    if arg1 > 0.2 and 0 < ClientBackpack:getGridItem(grid_index) then
      if string.find(btnName, "ToolShortcut") and not IsLongPressGrid then
        IsLongPressGrid = true
        SetMoveStorageItemIndex(grid_index)
        MoveProgressBarFrame:Show()
        MoveProgressBarFrame:SetPoint("bottom", btnName, "top", 0, 0)
        longPressTime = arg1
      end
      local itemNum = ClientBackpack:getGridNum(grid_index)
      if CurWorld:isGodMode() then
        itemNum = ClientBackpack:getGridMaxStack(grid_index)
      end
      if 1 < arg1 - longPressTime then
        MoveProgressBar:SetValue(1)
        MoveProgressBarFrameDesc:SetText(GetS(651, itemNum, ClientBackpack:getGridItemName(grid_index)))
        MoveProgressBarFrame:Hide()
        longPressTime = 0
        IsMoveFinish = true
      else
        MoveProgressBar:SetValue(arg1 - longPressTime)
        local num = math.floor(itemNum * (arg1 - longPressTime))
        MoveProgressBarFrameDesc:SetText(GetS(651, num, ClientBackpack:getGridItemName(grid_index)))
      end
    end
  elseif 0 <= LongPressGridIndex and arg1 > 0.6 and (string.find(btnName, "ToolShortcut") or string.find(btnName, "ShortcutGrid")) then
    if CurWorld:getOWID() == NewbieWorldId then
      return
    end
    if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
      return
    end
    local guideControl = GetInst("ForceGuideStepControl")
    if guideControl and guideControl:IsGuiding() then
      return
    end
    if CurMainPlayer.checkActionAttrState and not CurMainPlayer:checkActionAttrState(ENABLE_DISCARDITEM) then
      ShowGameTips(GetS(14009))
      return
    end
    if 0 < ClientBackpack:getGridItem(grid_index) and (not CurWorld:isGodMode() or not getglobal("StorageBoxFrame"):IsShown() and not GetInst("MiniUIManager"):IsShown("storageBoxFrameAutoGen")) then
      local tipsContent = GetS(652, ClientBackpack:getGridItemName(grid_index), ClientBackpack:getGridNum(grid_index))
      UpdateSimpleTipsFrame(tipsContent, 0)
      CurMainPlayer:discardItem(grid_index, ClientBackpack:getGridNum(grid_index))
    end
    LongPressGridIndex = -1
    IsLongPressGrid = true
  end
end

function ArchiveType_OnClick()
  if string.find(this:GetName(), "ShareArchiveInfoFrame") then
    SetShareArchiveTypeState(this:GetClientID())
  elseif string.find(this:GetName(), "CreateRoomFrame") then
    CreateType = this:GetClientID()
    SetCreateTypeState()
  end
end

function SwitchBtn1_OnMouseDown()
  local switchName = this:GetName()
  local state = 0
  local bkg = getglobal(this:GetName() .. "Bkg")
  local point = getglobal(switchName .. "Point")
  if point:GetRealLeft() - bkg:GetRealLeft() > 35 then
    point:SetPoint("left", this:GetName(), "left", 4, -3)
    getglobal(switchName .. "NetworkWifi"):Hide()
    getglobal(switchName .. "NetworkHot"):Show()
    state = 0
  else
    point:SetPoint("right", this:GetName(), "right", -6, -3)
    getglobal(switchName .. "NetworkWifi"):Show()
    getglobal(switchName .. "NetworkHot"):Hide()
    state = 1
  end
  if string.find(switchName, "NetChangeBtn") then
    Log("SwitchBtn1_OnMouseDown: NetChangeBtn")
    RoomFrameTopNetChangeBtn_OnClick()
  end
end

function SwitchBtn1_SetState(switchName, bIsOpen)
  local bkg = getglobal(switchName .. "Bkg")
  local point = getglobal(switchName .. "Point")
  if bIsOpen then
    point:SetPoint("right", switchName, "right", -6, -3)
    getglobal(switchName .. "NetworkWifi"):Show()
    getglobal(switchName .. "NetworkHot"):Hide()
  else
    point:SetPoint("left", switchName, "left", 4, -3)
    getglobal(switchName .. "NetworkWifi"):Hide()
    getglobal(switchName .. "NetworkHot"):Show()
  end
end

function SwitchBtn2_OnMouseDown(...)
  local switchName = this:GetName()
  local state = false
  local bkg = getglobal(switchName .. "Bkg")
  local point = getglobal(switchName .. "Point")
  local name = getglobal(switchName .. "Name")
  if point:GetRealLeft() - bkg:GetRealLeft() > 35 then
    point:SetPoint("left", this:GetName(), "left", 4, -3)
    name:SetText(GetS(21742))
    state = true
  else
    point:SetPoint("right", this:GetName(), "right", -6, -3)
    name:SetText(GetS(21743))
    state = false
  end
end

function SwitchBtn2_SetState(switchName, bIsOpen)
  local bkg = getglobal(switchName .. "Bkg")
  local point = getglobal(switchName .. "Point")
  local name = getglobal(switchName .. "Name")
  if bIsOpen then
    point:SetPoint("right", switchName, "right", -6, -3)
    name:SetText(GetS(21511))
  else
    point:SetPoint("left", switchName, "left", 4, -3)
    name:SetText(GetS(21510))
  end
end

function ButtonWithTips_OnMouseUp(...)
  if GetClientInfo():isMobile() then
    getglobal("AttribTipsFrame"):Hide()
  end
end

function ButtonWithTips_MouseDownUpdate(...)
  if arg1 < 0.5 then
    return
  end
  local name = this:GetName()
  setAttribTips(name)
  getglobal("AttribTipsFrame"):Show()
end

function ButtonWithTips_OnMouseEnter(...)
  local name = this:GetName()
  setAttribTips(name)
  getglobal("AttribTipsFrame"):Show()
end

function ButtonWithTips_OnMouseLeave(...)
  getglobal("AttribTipsFrame"):Hide()
end

function BackPackPaint_OnMouseDown_PC(clientId, btnName)
  if ClientBackpack:getItemCountInNormalPack(ITEM_PAINTTANK) > 0 then
    ShowGameTipsWithoutFilter(GetS(30623), 3)
    return
  end
  if ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX) ~= 0 then
    return
  end
  CurMainPlayer:setItem(ITEM_PAINTTANK, MOUSE_PICKITEM_INDEX, 1)
  Paint_ReportEvent("MINI_TOOL_BAR_BAG", "GraffitiTool", "click")
  if getglobal("RoleFramePaintGridRedTag") then
    getglobal("RoleFramePaintGridRedTag"):Hide()
  end
  local uin = AccountManager:getUin()
  setkv("BackPackPaint_Onlick" .. uin, tostring(1))
end

function BackPackPaint_OnMouseDown_Mobile()
  if 0 <= LongPressGridIndex then
    return
  end
  if IsLongPressGrid then
    return
  end
  if 0 < ClientBackpack:getItemCountInNormalPack(ITEM_PAINTTANK) then
    ShowGameTipsWithoutFilter(GetS(30623), 3)
    return
  end
  local btnName = this:GetName()
  SetEquipCheckGrid(nil)
  SetBackpackCheckGrid(nil)
  SetShortcutCheckGrid(nil)
  SetBackpackCheckPaintGrid(true)
  SetMTipsInfo(-1, this:GetName(), false, ITEM_PAINTTANK)
  getglobal("MItemTipsFrame"):SetPoint("right", "RoleFrameBackpack", "left", 0, -10)
  selectBackpackGrid = -1
  Paint_ReportEvent("MINI_TOOL_BAR_BAG", "GraffitiTool", "click")
  if getglobal("RoleFramePaintGridRedTag") then
    getglobal("RoleFramePaintGridRedTag"):Hide()
  end
  local uin = AccountManager:getUin()
  setkv("BackPackPaint_Onlick" .. uin, tostring(1))
end

function Paint_ReportEvent(programID, componentID, event_code, ext)
  standReportEvent("1003", programID, componentID, event_code, ext)
end

local miFrame, miIconFrame

function SetItemMoveIcon(type, path)
  if not miFrame then
    miFrame = getglobal("MoveItemTemplate")
  end
  if not miIconFrame then
    miIconFrame = getglobal("MoveItemTemplateIcon")
  end
  if type == 1 then
    miIconFrame:SetTexture(path)
  elseif type == 2 then
    SetItemIcon(miIconFrame, path)
  end
end

function ShowItemMoveIcon()
  local curPX = GetCursorPosX()
  local curPY = GetCursorPosY()
  local ssx = UIFrameMgr:GetScreenScaleX()
  local ssy = UIFrameMgr:GetScreenScaleY()
  UIFrameMgr:SimulateInputMessaget(curPX, curPY, 0, 1)
  if not miFrame then
    miFrame = getglobal("MoveItemTemplate")
  end
  if not miIconFrame then
    miIconFrame = getglobal("MoveItemTemplateIcon")
  end
  miFrame:Show()
  miFrame:Highlight()
  miIconFrame:Show()
  miIconFrame:SetPoint("topleft", "UIClient", "topleft", curPX / ssx - 50, curPY / ssy - 50)
  UIFrameMgr:SimulateInputMessaget(curPX, curPY, 0, 0)
end

function HideItemMoveIcon()
  miIconFrame:Hide()
  miFrame:Hide()
end

function MoveItemMoveIcon(xpoint, ypoint)
  miIconFrame:SetPoint("topleft", "UIClient", "topleft", xpoint - 50, ypoint - 50)
end

function MoveItemTemplate_OnMouseMove()
  MoveItemMoveIcon(arg3 / UIFrameMgr:GetScreenScaleX(), arg4 / UIFrameMgr:GetScreenScaleY())
end

MoveItemTypeEnum = {CHARACTER_ACTION = 1, TOOL_SHORTCUT = 2}
local MoveItemType = 0
local MoveItemIndex = -1

function GetMoveItemType()
  return MoveItemType
end

function SetMoveItemType(tp)
  MoveItemType = tp
end

function GetMoveItemIndex()
  return MoveItemIndex
end

function SetMoveItemIndex(index)
  MoveItemIndex = index
end

function MoveItemTemplate_MouseUp()
  HideItemMoveIcon()
  if MoveItemType == 0 then
    MoveItemIndex = -1
    return
  end
  local frame = UIFrameMgr:FindUIObjectOnPoint(arg3, arg4)
  local frameName
  if frame then
    frameName = frame:GetName()
  end
  switch = {
    [MoveItemTypeEnum.CHARACTER_ACTION] = function()
      if frameName and string.find(frameName, "ExpressionShortcut") then
        ActionShortCutButtonTemplate_OnClick(tonumber(string.sub(frameName, 19, -1)))
      end
    end,
    [MoveItemTypeEnum.TOOL_SHORTCUT] = function()
      if frameName then
        if string.find(frameName, "ToolShortcut") or string.find(frameName, "ShortcutGrid") then
          local curindex = frame:GetClientID() - 1
          if curindex == MoveItemIndex then
            PutGridItem(MoveItemIndex)
          else
            PutGridItem(curindex)
            PutGridItem(MoveItemIndex)
          end
        elseif string.find(frameName, "PlayMainFrameBackpack") then
          local index = ClientBackpack:getEmptyBagIndex()
          PutGridItem(index)
        else
          GridButtonTemplate3LongPress()
        end
      else
        GridButtonTemplate3LongPress()
      end
    end
  }
  switch[MoveItemType]()
  MoveItemIndex = -1
  MoveItemType = 0
  if 0 < ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX) then
    GridButtonTemplate3LongPress()
  end
end
