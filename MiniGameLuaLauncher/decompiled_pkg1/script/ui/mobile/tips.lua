local isShowPhysicsPart = false
local t_alpha = {
  1,
  1,
  1
}
local t_offsetY = {
  0,
  0,
  0
}
local t_default_time = {
  0.4,
  0.4,
  0.4
}
local t_time = {
  0.4,
  0.4,
  0.4
}

function TipsFrame_OnLoad()
  this:setUpdateTime(0.05)
end

function TipsFrame_OnShow()
  getglobal("TipsFrameType1Font"):SetBlendAlpha(1)
  getglobal("TipsFrameType2Font"):SetBlendAlpha(1)
  getglobal("TipsFrameBkg"):SetBlendAlpha(1)
  getglobal("TipsFrameType1Search"):SetBlendAlpha(1)
end

local alpha = 1

function TipsFrame_OnUpdate()
  tipsDisplayTime = tipsDisplayTime - arg1
  if tipsDisplayTime <= 0 then
    alpha = alpha - 0.1
    if alpha < 0 then
      alpha = 0
    end
    if getglobal("TipsFrameType1"):IsShown() then
      getglobal("TipsFrameType1Font"):SetBlendAlpha(alpha)
      getglobal("TipsFrameType1Search"):SetBlendAlpha(alpha)
    elseif getglobal("TipsFrameType2"):IsShown() then
      getglobal("TipsFrameType2Font"):SetBlendAlpha(alpha)
    end
    getglobal("TipsFrameBkg"):SetBlendAlpha(alpha)
    if alpha == 0 then
      alpha = 1
      this:Hide()
    end
  end
end

function TipsFrameType1_OnClick()
  IsLongPressTips = false
  local index = ClientBackpack and ClientBackpack:getShortcutStartIndex() or SHORTCUT_START_INDEX
  if index <= tipsGridIndex and tipsGridIndex < index + 1000 then
    local i = tipsGridIndex - index + 1
    local btnName = "ToolShortcut" .. i
    if index == SHORTCUT_START_INDEX_EDIT then
      btnName = "OldUITipsHackItem"
    end
    getglobal("MItemTipsFrame"):SetClientString(btnName)
  end
  if tipsItemId > 0 then
    local ScreenWidth = GetScreenWidth() or 0
    local ScreenHeight = GetScreenHeight() or 0
    local param = {
      id = tipsItemId,
      index = tipsGridIndex,
      isOutSideCall = true,
      mousePx = ScreenWidth / 2,
      mousePy = ScreenHeight / 2 + 200
    }
    SetNewTips(param)
  end
end

function TipsFrameType2_OnClick()
  if ClientCurGame and ClientCurGame:isInGame() and GetClientInfo():isMobile() then
    local itemid = CurMainPlayer:getCurToolID()
    if (itemid == ITEM_COLORED_GUN or itemid == ITEM_COLORED_EGG or itemid == ITEM_COLORED_EGG_SMALL) and CurWorld ~= nil and CurWorld:isGameMakerRunMode() ~= true and tipsColor ~= nil then
      CurMainPlayer:setSelectedColor(tipsColor)
      SetGunMagazine(0, 0)
    end
  end
end

function TipsFrameBan_OnClick()
  local itemId = this:GetClientID()
  if tipsItemId ~= itemId then
    itemId = tipsItemId
  end
  local itemDef = ItemDefCsv:get(itemId)
  if 0 < itemId and IsRoomOwner() and itemDef ~= nil then
    BanItem(itemId)
  end
end

function BanItem(itemId)
  local itemDef = ItemDefCsv:get(itemId)
  if itemDef ~= nil then
    local state
    if CheckAllServerBan(itemId) then
      PermitsCallModuleScript("banItem", itemId, false)
      ShowGameTips(GetS(879, itemDef.Name), 3)
      state = false
    else
      if PermitsCallModuleScript("getIgnorePermit") then
        ShowGameTips(GetS(8044))
        return
      end
      PermitsCallModuleScript("banItem", itemId, true)
      ShowGameTips(GetS(878, itemDef.Name), 3)
      state = true
    end
    PermitsCallModuleScript("sendPermitMsg", 0)
    UpdateGrid2Ban(itemId, state)
    if GetInst("SceneEditorMsgHandler") and GetInst("SceneEditorMsgHandler").dispatcher and SceneEditorResourceDef and SceneEditorResourceDef.event then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.refresh_itemview_banstate, itemId)
    end
  end
end

function MouseTipsFrame_OnLoad()
  this:setUpdateTime(0.05)
  Log("MouseTipsFrame_OnLoad")
end

function MouseTipsFrame_OnShow()
  Log("MouseTipsFrame_OnShow")
end

function MouseTipsFrame_OnUpdate()
  Log("MouseTipsFrame_OnUpdate")
end

function UpdateGrid2Ban(itemId, state)
  if getglobal("CreateBackpackFrame"):IsShown() then
    local t_itemDef = GetItemDefTable2CreateType()
    local listview = getglobal("CreateBox")
    for i = 1, CREATE_BACKPACK_MAX do
      if i <= #t_itemDef and t_itemDef[i].ID == itemId then
        local cell = listview:cellAtIndex(i - 1)
        if cell then
          local ban = getglobal(cell:GetName() .. "Ban")
          local icon = getglobal(cell:GetName() .. "Icon")
          if state then
            ban:Show()
            icon:SetGray(true)
            break
          end
          if t_itemDef[i].UnlockFlag > 0 and not isItemUnlockByItemId(t_itemDef[i].ID) then
            icon:SetGray(true)
          else
            icon:SetGray(false)
          end
          ban:Hide()
          break
        end
      end
    end
    for i = 1, MAX_SHORTCUT do
      local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
      local gridItemId = ClientBackpack:getGridItem(grid_index)
      if gridItemId == itemId then
        local ban = getglobal("CreateBackpackFrameShortcutGrid" .. i .. "Ban")
        local icon = getglobal("CreateBackpackFrameShortcutGrid" .. i .. "Icon")
        if state then
          ban:Show()
          icon:SetGray(true)
          break
        end
        if t_itemDef[i].UnlockFlag > 0 and not isItemUnlockByItemId(t_itemDef[i].ID) then
          icon:SetGray(true)
        else
          icon:SetGray(false)
        end
        ban:Hide()
        break
      end
    end
  end
  if getglobal("RoleFrame"):IsShown() then
    for i = 1, BACK_PACK_GRID_MAX do
      local grid_index = i + BACKPACK_START_INDEX - 1
      local gridItemId = ClientBackpack:getGridItem(grid_index)
      if gridItemId == itemId then
        local ban = getglobal("RoleFrameBackpackGrid" .. i .. "Ban")
        local icon = getglobal("RoleFrameBackpackGrid" .. i .. "Icon")
        if state then
          ban:Show()
          icon:SetGray(true)
        else
          ban:Hide()
          icon:SetGray(false)
        end
      end
    end
    for i = 1, MAX_SHORTCUT do
      local grid_index = i + ClientBackpack:getShortcutStartIndex() - 1
      local gridItemId = ClientBackpack:getGridItem(grid_index)
      if gridItemId == itemId then
        local ban = getglobal("RoleFrameShortcutGrid" .. i .. "Ban")
        local icon = getglobal("RoleFrameShortcutGrid" .. i .. "Icon")
        if state then
          ban:Show()
          icon:SetGray(true)
        else
          ban:Hide()
          icon:SetGray(false)
        end
      end
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local gridItemId = ClientBackpack:getGridItem(grid_index)
    if gridItemId == itemId then
      local ban = getglobal("ToolShortcut" .. i .. "Ban")
      local icon = getglobal("ToolShortcut" .. i .. "Icon")
      if state then
        ban:Show()
        icon:SetGray(true)
      else
        ban:Hide()
        icon:SetGray(false)
      end
    end
  end
end

function ItemTipsFrame_OnClick()
  tipsItemId = nil
  tipsGridIndex = -1
  this:Hide()
end

function ItemTipsBigFrame_OnClick()
  tipsItemId = nil
  tipsGridIndex = -1
  this:Hide()
end

PressItemTop = 0
PressItemBottom = 0
PressItemLeft = 0
PressItemRight = 0
PressItemBtnName = nil
IsLongPressTips = false

function SetMTipsInfo(grid_index, btnName, isLong, itemId, craftData, fullclose)
  local btn = getglobal(btnName)
  local miniUIMgr = GetInst("MiniUIManager")
  if fullclose then
    getglobal("MItemTipsFrameFullSceenClose"):Show()
  end
  local miniUIMgr = GetInst("MiniUIManager")
  if miniUIMgr and (miniUIMgr:IsShown("MapCommentAutoGen") or miniUIMgr:IsShown("TeamupMainAutoGen")) then
    return
  end
  IsLongPressTips = isLong
  if 0 <= grid_index then
    tipsItemId = ClientBackpack:getGridItem(grid_index)
  else
    tipsItemId = itemId
  end
  if btn then
    PressItemTop = btn:GetTop()
    PressItemBottom = btn:GetBottom()
    PressItemLeft = btn:GetLeft()
    PressItemRight = btn:GetRight()
  end
  tipsGridIndex = grid_index
  tipsItemId = tonumber(tipsItemId)
  if tipsItemId and 0 < tipsItemId then
    getglobal("MItemTipsFrame"):SetClientString(btnName)
    if not getglobal("MItemTipsFrame"):IsShown() then
      getglobal("MItemTipsFrame"):SetClientID(0)
    end
    UpdateMItemTipsFrameInfo(craftData)
    if itemId == 12931 then
      getglobal("MItemTipsFrameDesc"):SetText("\229\143\175\229\156\168\232\138\130\230\151\165\229\149\134\229\186\151\229\133\145\230\141\162\229\144\132\231\167\141\229\165\150\229\138\177\229\147\166")
    end
  end
end

function HideMTipsInfo()
  if GetClientInfo():isPC() and CraftingTipsCloseWait then
    threadpool:work(function()
      threadpool:wait(2)
      getglobal("MItemTipsFrame"):Hide()
      CraftingTipsCloseWait = false
    end)
  else
    getglobal("MItemTipsFrame"):Hide()
  end
end

function GetCraftingInfo(craftingDef)
  t_info = {}
  for i = 1, 9 do
    local stuffSum = craftingDef.GridX * craftingDef.GridY
    if craftingDef.MaterialID[i - 1] ~= 0 and i <= stuffSum then
      local hasItem = false
      for j = 1, #t_info do
        if craftingDef.MaterialID[i - 1] == t_info[j].id then
          t_info[j].num = t_info[j].num + craftingDef.MaterialCount[i - 1]
          hasItem = true
          break
        end
      end
      if not hasItem then
        table.insert(t_info, {
          id = craftingDef.MaterialID[i - 1],
          num = craftingDef.MaterialCount[i - 1]
        })
      end
    end
  end
  return t_info
end

function SetTipsFramePos(frame, frameH)
  local realwidth = frame:GetRealWidth()
  local realheight = frameH * UIFrameMgr:GetScreenScale()
  local screenWidth = GetScreenWidth()
  local screenHeight = GetScreenHeight()
  local btnName = getglobal("MItemTipsFrame"):GetClientString()
  if btnName == "" then
    return
  end
  if realheight <= GetScreenHeight() - PressItemBottom then
    local offsetX = PressItemLeft + (PressItemRight - PressItemLeft - realwidth) / 2
    if offsetX < 0 then
      frame:SetPoint("topleft", btnName, "bottomleft", 0, 0)
    elseif offsetX > screenWidth - realwidth then
      frame:SetPoint("topright", btnName, "bottomright", 0, 0)
    else
      frame:SetPoint("top", btnName, "bottom", 0, 0)
    end
  elseif realheight <= PressItemTop then
    local offsetX = PressItemLeft + (PressItemRight - PressItemLeft - realwidth) / 2
    if offsetX < 0 then
      frame:SetPoint("bottomleft", btnName, "topleft", 0, 0)
    elseif offsetX > screenWidth - realwidth then
      frame:SetPoint("bottomright", btnName, "topright", 0, 0)
    else
      frame:SetPoint("bottom", btnName, "top", 0, 0)
    end
  elseif realwidth <= PressItemLeft then
    if screenHeight <= PressItemBottom + realheight then
      frame:SetPoint("right", btnName, "left", 0, -(PressItemBottom + realheight / 2 - screenHeight))
    else
      frame:SetPoint("right", btnName, "left", 0, 0)
    end
  elseif screenHeight <= PressItemBottom + realheight then
    frame:SetPoint("left", btnName, "right", 0, -(PressItemBottom + realheight / 2 - screenHeight))
  else
    frame:SetPoint("left", btnName, "right", 0, 0)
  end
end

function SetTipsFramePosForBtnFrame(frame)
  local btnName = getglobal("MItemTipsFrame"):GetClientString()
  if string.find(btnName, "EnchantTopBoxItem") then
    frame:SetPoint("topleft", "$parent", "topleft", 725, 127)
  elseif string.find(btnName, "EnchantBottomBox") then
    frame:SetPoint("bottomleft", "$parent", "topleft", 725, 570)
  elseif string.find(btnName, "EnchantRandomBox") then
    frame:SetPoint("topleft", "$parent", "topleft", 725, 127)
  elseif string.find(btnName, "RoleFrameBackpackGrid") then
    frame:SetPoint("right", "RoleFrameBackpack", "left", 0, -10)
  elseif string.find(btnName, "RoleFrameShortcutGrid") then
    frame:SetPoint("right", "RoleFrameBackpack", "left", 0, -10)
  elseif string.find(btnName, "ToolShortcut") then
    if getglobal("StorageBoxFrame"):IsShown() then
      frame:SetPoint("topleft", "$parent", "topleft", 760, 115)
    else
      frame:SetPoint("center", "$parent", "center", 0, 0)
    end
  elseif string.find(btnName, "CreateBackpackFrameShortcutGrid") then
    frame:SetPoint("center", "$parent", "center", 0, 0)
  elseif string.find(btnName, "HomelandBackpackShortcutGrid") then
    frame:SetPoint("center", "$parent", "center", 0, 0)
  elseif string.find(btnName, "StorageLeftBox") then
    frame:SetPoint("topleft", "$parent", "topleft", 760, 115)
  elseif string.find(btnName, "StorageRightBox") then
    frame:SetPoint("topright", "$parent", "topleft", 650, 115)
  elseif string.find(btnName, "Equip") then
    frame:SetPoint("topleft", "$parent", "topleft", 785, 80)
  elseif string.find(btnName, "MiniProduct") then
    frame:SetPoint("bottom", "$parent", "bottom", 0, -50)
  elseif string.find(btnName, "NormalProduct") then
    frame:SetPoint("bottom", "$parent", "bottom", 0, -50)
  elseif string.find(btnName, "Pokedex") then
    frame:SetPoint("bottom", "PokedexFrame", "bottom", 0, -20)
  elseif string.find(btnName, "RewardItemBtn") then
    frame:SetPoint("center", "$parent", "center", 0, 0)
  elseif string.find(btnName, "AchievementDecsText") then
    frame:SetPoint("bottom", btnName, "top", 0, 0)
  elseif string.find(btnName, "TaskTrackFrameRewardBtn") then
    frame:SetPoint("right", btnName, "left", 0, 0)
  elseif string.find(btnName, "GoldenFruitPrizeFrame") then
    frame:SetPoint("top", btnName, "bottom", 0, 0)
  elseif string.find(btnName, "OpenFruitFrame") then
    frame:SetPoint("top", btnName, "bottom", 0, 0)
  elseif string.find(btnName, "OldUITipsHackItem") then
    local inttype = getglobal("MItemTipsFrame"):GetClientUserData(0)
    if inttype == 1 then
      if getglobal("StorageBoxFrame"):IsShown() then
        frame:SetPoint("topleft", "$parent", "topleft", 760, 115)
      else
        frame:SetPoint("center", "$parent", "center", 0, 0)
      end
    end
  end
end

function IsShowPlaceBtn(btnName)
  if btnName ~= nil and btnName ~= "" then
    local placeBtnName = getglobal("MItemTipsFramePlaceBtnName")
    if string.find(btnName, "Enchant") and not GetClientInfo():isPC() then
      placeBtnName:SetText(GetS(640))
      return true
    elseif string.find(btnName, "RoleFrameEquipGrid") and not GetClientInfo():isPC() then
      placeBtnName:SetText(GetS(643))
      return true
    elseif string.find(btnName, "RoleFrameBackpackGrid") then
      if tipsGridIndex >= 0 and IsEquip(tipsGridIndex) and not GetClientInfo():isPC() then
        placeBtnName:SetText(GetS(814))
        return true
      end
    elseif string.find(btnName, "RoleFrameShortcutGrid") then
      if tipsGridIndex >= 0 and IsEquip(tipsGridIndex) and not GetClientInfo():isPC() then
        placeBtnName:SetText(GetS(814))
        return true
      end
    elseif string.find(btnName, "Storage") and not GetClientInfo():isPC() then
      if string.find(btnName, "StorageLeft") then
        placeBtnName:SetText(GetS(641))
      elseif string.find(btnName, "StorageRight") then
        placeBtnName:SetText(GetS(642))
      end
      return true
    elseif string.find(btnName, "ToolShortcut") then
      if getglobal("StorageBoxFrame"):IsShown() and not GetClientInfo():isPC() then
        placeBtnName:SetText(GetS(641))
        return true
      else
      end
    elseif string.find(btnName, "Ride") then
      if string.find(btnName, "RideBox") then
        placeBtnName:SetText(GetS(3013))
      elseif string.find(btnName, "CurEquip") then
        placeBtnName:SetText(GetS(643))
      end
      return true
    elseif string.find(btnName, "Equip") and not GetClientInfo():isPC() then
      if string.find(btnName, "EquipBox") then
        placeBtnName:SetText(GetS(3013))
      elseif string.find(btnName, "EquipGrid") then
        placeBtnName:SetText(GetS(643))
      end
      return true
    elseif string.find(btnName, "PackFrameItem") then
    end
  end
  return false
end

function IsShowTipsBkgFrame(btnName)
  if btnName ~= nil and btnName ~= "" then
    if string.find(btnName, "Enchant") then
      return false
    elseif string.find(btnName, "PackFrame") then
      return false
    elseif string.find(btnName, "RoleFrame") then
      return false
    elseif string.find(btnName, "ToolShortcut") then
      return false
    elseif string.find(btnName, "Storage") then
      return false
    elseif string.find(btnName, "Equip") then
      return false
    elseif string.find(btnName, "Ride") then
      return false
    elseif string.find(btnName, "MiniProduct") then
      return false
    elseif string.find(btnName, "NormalProduct") then
      return false
    elseif string.find(btnName, "Pokedex") then
      return false
    end
  end
  return true
end

function GetRuneDisplayName(grid_index, backpack_)
  local ret = {}
  if not grid_index or grid_index < 0 then
    return ret
  end
  local backpack = backpack_ or ClientBackpack
  if not backpack then
    return ret
  end
  local itemId = backpack:getGridItem(grid_index)
  if isRuneStoneAuthed(itemId) then
    local details = backpack:getGridUserdataStr(grid_index)
    local attrs = JSON:decode(details)
    if attrs then
      local itemDesc = GetRuneItemDisplayName(attrs.runeid, attrs.val0, attrs.val1)
      if itemDesc then
        print("runestone:", grid_index, itemDesc)
        table.insert(ret, itemDesc)
      end
    end
  else
    local runeNum = backpack:getRuneNum(grid_index)
    if 0 < runeNum then
      for i = 0, runeNum - 1 do
        local gridRuneItemData = backpack:getRuneItem(grid_index, i)
        if gridRuneItemData then
          local itemDesc = GetRuneItemDisplayName(gridRuneItemData:getRuneId(), gridRuneItemData:getRuneVal0(), gridRuneItemData:getRuneVal1())
          if itemDesc then
            print("rune:", grid_index, itemDesc)
            table.insert(ret, itemDesc)
          end
        end
      end
    end
  end
  return ret
end

local function _UpdateToolAndFoodAndEnchantAttr(itemid, tipsGridIndex)
  local attrTable = {}
  local attrNum = #attrTable
  local toolDef = DefMgr:getToolDef(itemid)
  if toolDef ~= nil then
    local atkpoint = 0
    if 0 <= toolDef.AttackType and toolDef.AttackType <= 1 then
      atkpoint = toolDef.Attacks[toolDef.AttackType]
    end
    if 0 < atkpoint then
      table.insert(attrTable, {
        attr = GetS(4412) .. "+" .. atkpoint,
        attrType = "tool"
      })
    end
    if 0 < toolDef.Attacks[9] then
      table.insert(attrTable, {
        attr = GetS(34181) .. "+" .. toolDef.Attacks[9],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Attacks[6] then
      table.insert(attrTable, {
        attr = GetS(34238) .. "+" .. toolDef.Attacks[6],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Attacks[4] then
      table.insert(attrTable, {
        attr = GetS(34236) .. "+" .. toolDef.Attacks[4],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Attacks[5] then
      table.insert(attrTable, {
        attr = GetS(34237) .. "+" .. toolDef.Attacks[5],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Attacks[8] then
      table.insert(attrTable, {
        attr = GetS(34282) .. "+" .. toolDef.Attacks[8],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[3] then
      table.insert(attrTable, {
        attr = GetS(80304) .. "+" .. toolDef.Armors[3],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[0] then
      table.insert(attrTable, {
        attr = GetS(34239) .. "+" .. toolDef.Armors[0],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[1] then
      table.insert(attrTable, {
        attr = GetS(34240) .. "+" .. toolDef.Armors[1],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[2] then
      table.insert(attrTable, {
        attr = GetS(34241) .. "+" .. toolDef.Armors[2],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[9] then
      table.insert(attrTable, {
        attr = GetS(80305) .. "+" .. toolDef.Armors[9],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[6] then
      table.insert(attrTable, {
        attr = GetS(33051) .. "+" .. toolDef.Armors[6],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[4] then
      table.insert(attrTable, {
        attr = GetS(33049) .. "+" .. toolDef.Armors[4],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[5] then
      table.insert(attrTable, {
        attr = GetS(33050) .. "+" .. toolDef.Armors[5],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[8] then
      table.insert(attrTable, {
        attr = GetS(33060) .. "+" .. toolDef.Armors[8],
        attrType = "tool"
      })
    end
    if 0 < toolDef.RepelRes then
      table.insert(attrTable, {
        attr = GetS(34283) .. "+" .. toolDef.RepelRes / 100 + "%",
        attrType = "tool"
      })
    end
    if 0 < toolDef.MoveSpeed then
      table.insert(attrTable, {
        attr = GetS(80306) .. "+" .. toolDef.MoveSpeed,
        attrType = "tool"
      })
    end
    if 0 > toolDef.TemperatureDefense then
      table.insert(attrTable, {
        attr = GetS(80328) .. "+" .. math.abs(toolDef.TemperatureDefense),
        attrType = "tool"
      })
    end
    if 0 < toolDef.TemperatureDefense then
      table.insert(attrTable, {
        attr = GetS(80327) .. "+" .. math.abs(toolDef.TemperatureDefense),
        attrType = "tool"
      })
    end
    if 0 < toolDef.SwimSpeed then
      table.insert(attrTable, {
        attr = GetS(80310) .. "+" .. toolDef.SwimSpeed,
        attrType = "tool"
      })
    end
  end
  local foodDef = DefMgr:getFoodDef(itemid)
  if foodDef ~= nil then
    if 0 < foodDef.HealAmount then
      table.insert(attrTable, {
        attr = GetS(80312) .. "+" .. foodDef.HealAmount,
        attrType = "food"
      })
    end
    if 0 < foodDef.HealStamina then
      table.insert(attrTable, {
        attr = GetS(80313) .. "+" .. foodDef.HealStamina,
        attrType = "food"
      })
    end
    if 0 < foodDef.GetShield then
      table.insert(attrTable, {
        attr = GetS(80314) .. "+" .. foodDef.GetShield,
        attrType = "food"
      })
    end
    if 0 < foodDef.GetInsistence then
      table.insert(attrTable, {
        attr = GetS(80315) .. "+" .. foodDef.GetInsistence,
        attrType = "food"
      })
    end
    if 0 < foodDef.GetOxygen then
      table.insert(attrTable, {
        attr = GetS(80316) .. "+" .. foodDef.GetOxygen,
        attrType = "food"
      })
    end
  end
  local runeDesces = GetRuneDisplayName(tipsGridIndex)
  local runeNum = #runeDesces
  print("grid runenum:", runeNum, tipsGridIndex)
  if runeNum == 0 then
    if ClientCurGame and ClientCurGame:isInGame() and not CurWorld:isGodMode() and tipsGridIndex ~= -1 then
      runeNum = ClientBackpack:getGridEnchantNum(tipsGridIndex)
    end
    for i = 0, runeNum - 1 do
      local id = ClientBackpack:getGridEnchantId(tipsGridIndex, i)
      local enchantDef = DefMgr:getEnchantDef(id)
      if enchantDef then
        table.insert(runeDesces, enchantDef.Name .. enchantDef.EnchantLevel)
      end
    end
  end
  runeNum = #runeDesces
  if 0 < runeNum then
    for i = 1, runeNum do
      table.insert(attrTable, {
        attr = runeDesces[i],
        attrType = "enchant"
      })
    end
  end
  attrNum = #attrTable
  for i = 1, 31 do
    local attrFrame = getglobal("MItemTipsFrameScrollPlaneAttr" .. i)
    if i <= attrNum then
      attrFrame:Show()
      print("show index:", i, " content:", attrTable[i].attr)
      attrFrame:SetText(attrTable[i].attr)
      if attrTable[i].attrType == "tool" then
        attrFrame:SetTextColor(255, 228, 70)
      elseif attrTable[i].attrType == "food" then
        attrFrame:SetTextColor(141, 223, 67)
      else
        attrFrame:SetTextColor(0, 176, 240)
      end
    else
      attrFrame:Hide()
      attrFrame:SetText("")
    end
  end
  return attrNum
end

local function _replaceItemIdToItemName(desc)
  if desc == nil or desc == "" then
    return ""
  else
    local _, count = desc:gsub("%@item%_", "")
    print(count)
    local resultDesc = desc
    if 0 < count then
      for i = 1, count do
        local _, resultCount = resultDesc:gsub("%@item%_", "")
        if 0 < resultCount then
          local itemIdString = resultDesc:match("%@item%_.-%#")
          if itemIdString ~= nil and itemIdString ~= "" and string.len(itemIdString) > 7 then
            local itemId = itemIdString:sub(7, string.len(itemIdString) - 1)
            local itemDef = ItemDefCsv:get(itemId)
            local repleaseName = itemDef and itemDef.Name or ""
            repleaseName = "%#c0aba1d" .. repleaseName .. "%#n"
            local repleaseDesc = string.gsub(resultDesc, itemIdString, repleaseName)
            resultDesc = repleaseDesc
          end
        end
      end
    end
    return resultDesc
  end
end

function getEggItemName(itemId, gridIdx)
  local itemDef = ItemDefCsv:get(itemId)
  local itemName = itemDef and itemDef.Name or ""
  if g_VillageEggs[itemId] and 0 <= gridIdx then
    local jsonStr = ClientBackpack:getGridUserdataStr(gridIdx)
    local itemData = JSON:decode(jsonStr)
    if itemData and itemData.Base_Name then
      local baseName = itemData.Base_Name
      itemName = string.gsub(itemName, "-.+", "-" .. baseName)
    end
  end
  return itemName
end

function UpdateMItemTipsFrameInfo(replaceCraftData)
  local MItemTipsFrame = getglobal("MItemTipsFrame")
  if tipsItemId == nil or tipsItemId == 0 then
    MItemTipsFrame:Hide()
    return
  end
  local itemDef = ItemDefCsv:get(tipsItemId)
  if itemDef == nil then
    MItemTipsFrame:Hide()
    return
  end
  local actorMapDef
  if itemDef.UseScript == "MobEgg_OnUse" then
    local monsterId = g_EggToMonster[tipsItemId]
    if monsterId == nil then
      monsterId = tipsItemId - 10000
    end
    actorMapDef = ModMgr:tryGetMonsterDef(monsterId)
  end
  local needFilter = false
  if itemDef.gamemod then
    needFilter = true
  elseif string.find(itemDef.Icon, "custom") then
    needFilter = true
  else
    local blockDef = BlockDefCsv:get(tipsItemId)
    if blockDef and blockDef.Type == "custombasic" then
      needFilter = true
    end
  end
  if not MItemTipsFrame:IsShown() then
    MItemTipsFrame:Show()
  end
  local itemName = actorMapDef == nil and itemDef.Name or actorMapDef.Name
  local itemDesc = actorMapDef == nil and itemDef.Desc or actorMapDef.Desc
  local richTextQuality = getglobal("MItemTipsFrameQuality")
  richTextQuality:Hide()
  local gird_userdatastr = ""
  if g_VillageEggs[tipsItemId] then
    itemName = getEggItemName(tipsItemId, tipsGridIndex)
  end
  if itemDef.Type == ITEM_TYPE_VEHICLE and 0 <= tipsGridIndex then
    local def = ItemDefCsv:get(10112)
    local userdata_str = ClientBackpack:getGridUserdataStr(tipsGridIndex) or ""
    gird_userdatastr = userdata_str
    local data = JSON:decode(userdata_str)
    if data and data.itemname and data.itemname ~= "" then
      itemName = data.itemname
    else
      itemName = def.Name
    end
    if data and data.itemdesc and data.itemdesc ~= "" then
      itemDesc = data.itemdesc
    else
      itemDesc = def.Desc
    end
    local transItemName, transItemDesc = TranslateMgr:getWorkShopTranslate(data.id, itemName, itemDesc)
    if transItemName then
      itemName = transItemName
    end
    if transItemDesc then
      itemDesc = transItemDesc
    end
    needFilter = true
  end
  if tipsItemId == ITEM_LETTERS and 0 <= tipsGridIndex then
    local userdata_str = ClientBackpack:getGridUserdataStr(tipsGridIndex)
    if string.len(userdata_str) ~= 0 then
      local uin, author, title, context = LettersParse(userdata_str)
      local transTitle, transContent = TranslateMgr:getLetterTranslate(title, context)
      if transTitle then
        title = transTitle
      end
      if transContent then
        context = transContent
      end
      if Utf8StringLen(title) > 6 then
        itemName = Utf8StringSub(title, 6) .. "..."
      else
        itemName = title
      end
      if Utf8StringLen(context) > 40 then
        itemDesc = Utf8StringSub(context, 40) .. "..."
      else
        itemDesc = context
      end
      tipsItemId = ITEM_LETTERS_USED
      itemDef = ItemDefCsv:get(tipsItemId)
    end
    needFilter = true
  end
  if tipsItemId == ITEM_MUSIC_PU and 0 <= tipsGridIndex then
    local userdata_str = ClientBackpack:getGridUserdataStr(tipsGridIndex)
    if string.len(userdata_str) ~= 0 then
      local tabs = JSON:decode(userdata_str)
      itemName = tabs.name
      itemDesc = tabs.des
      if Utf8StringLen(itemName) > 6 then
        itemName = Utf8StringSub(itemName, 6) .. "..."
      end
      if Utf8StringLen(itemDesc) > 40 then
        itemDesc = Utf8StringSub(itemDesc, 40) .. "..."
      end
      itemDef = ItemDefCsv:get(tipsItemId)
    end
    needFilter = true
  end
  if tipsItemId == ITEM_BOOK and 0 <= tipsGridIndex then
    local userdata_str = ClientBackpack:getGridUserdataStr(tipsGridIndex)
    if string.len(userdata_str) ~= 0 then
      local bookTab = JSON:decode(userdata_str)
      print("UpdateMItemTipsFrameInfo", bookTab)
      local lang = get_game_lang()
      if bookTab and bookTab.multiLangName and bookTab.multiLangName ~= "" then
        bookTab.multiLangName = JSON:decode(bookTab.multiLangName)
        if bookTab.multiLangName.originalID and lang ~= bookTab.multiLangName.originalID and bookTab.multiLangName.textList[tostring(lang)] then
          bookTab.title = bookTab.multiLangName.textList[tostring(lang)]
        end
      end
      if bookTab and bookTab.multiLangDetails and bookTab.multiLangDetails ~= "" then
        bookTab.multiLangDetails = JSON:decode(bookTab.multiLangDetails)
        if bookTab.multiLangDetails.originalID and lang ~= bookTab.multiLangDetails.originalID and bookTab.multiLangDetails.textList[tostring(lang)] then
          bookTab.context = bookTab.multiLangDetails.textList[tostring(lang)]
        end
      end
      local transTitle = TranslateMgr:getBookTitleTranslate(bookTab.title)
      local transContent = TranslateMgr:getBookContentTranslate(bookTab.context)
      if transTitle then
        bookTab.title = transTitle
      end
      if transContent then
        bookTab.context = transContent
      end
      if 6 < Utf8StringLen(bookTab.title) then
        itemName = Utf8StringSub(bookTab.title, 6) .. "..."
      else
        itemName = bookTab.title
      end
      if 40 < Utf8StringLen(bookTab.context) then
        itemDesc = Utf8StringSub(bookTab.context, 40) .. "..."
      else
        itemDesc = bookTab.context
      end
      itemDef = ItemDefCsv:get(tipsItemId)
    end
    needFilter = true
  end
  if tipsItemId == ITEM_INSTRUCTION and 0 <= tipsGridIndex then
    local userdata_str = ClientBackpack:getGridUserdataStr(tipsGridIndex)
    if string.len(userdata_str) ~= 0 then
      local InstructionTitle, InstructionValue, InstructionTable, InstructionSwitchTable = InstructionParse(userdata_str)
      local transTitle = TranslateMgr:getInstructionChipTranslate(InstructionTitle)
      if transTitle then
        InstructionTitle = transTitle
      end
      if Utf8StringLen(InstructionTitle) > 6 then
        itemName = Utf8StringSub(InstructionTitle, 6) .. "..."
      elseif Utf8StringLen(InstructionTitle) ~= 0 then
        itemName = InstructionTitle
      end
    end
    needFilter = true
  end
  if tipsItemId == ITEM_BLUEPRINT and 0 <= tipsGridIndex then
    Log("UpdateMItemTipsFrameInfo: BluePrint:")
    local userdata_str = ClientBackpack:getGridUserdataStr(tipsGridIndex)
    Log("tipsGridIndex = " .. tipsGridIndex)
    Log("userdata_str = " .. userdata_str)
    if string.len(userdata_str) ~= 0 then
      local uin, author, title, context, filename, dimX, dimY, dimZ = BlueprintStringParse(userdata_str)
      Log("uin = " .. uin)
      Log("author = " .. author)
      Log("title = " .. title)
      Log("context = " .. context)
      Log("filename = " .. filename)
      Log("dimX = " .. dimX)
      Log("dimY = " .. dimY)
      Log("dimZ = " .. dimZ)
      if dimX then
        dimX = tonumber(dimX)
        if dimX < 0 then
          dimX = 0 - dimX
        end
      end
      if dimY then
        dimY = tonumber(dimY)
        if dimY < 0 then
          dimY = 0 - dimY
        end
      end
      if dimZ then
        dimZ = tonumber(dimZ)
        if dimZ < 0 then
          dimZ = 0 - dimZ
        end
      end
      local transTitle = TranslateMgr:getBluePrintTranslate(title)
      if transTitle then
        title = transTitle
      end
      if Utf8StringLen(title) > 6 then
        itemName = Utf8StringSub(title, 6) .. "..."
      else
        itemName = title
      end
      local desc = GetS(352) .. "\239\188\154" .. author .. "\n" .. GetS(9188) .. "\239\188\154" .. "x = " .. dimX .. ", y = " .. dimY .. ", z = " .. dimZ
      itemDesc = desc
    end
    needFilter = true
  end
  if IsDyeableBlockLua(tipsItemId) and 0 <= tipsGridIndex then
    local userdata_str = ClientBackpack:getGridUserdataStr(tipsGridIndex) or ""
    gird_userdatastr = userdata_str
  end
  local isShowBtn = not GetClientInfo():isPC() or 0 < MItemTipsFrame:GetClientID()
  local btnName = MItemTipsFrame:GetClientString()
  if not IsLongPressTips and IsShowTipsBkgFrame(btnName) then
    getglobal("TipsBkgFrame"):Show()
  end
  local frameH = 118
  local itemHeardH = 118
  local frameW = 797
  local attrH = 26
  local space_5 = 5
  local space_10 = 10
  local space_15 = 15
  local space_18 = 18
  local scrollPlaneH = 0
  local iconGridH = 40
  if needFilter then
    DefMgr:filterStringDirect(itemName)
  end
  getglobal("MItemTipsFrameName"):SetText(itemName)
  local itemEditTypeName = GetItemEditTypeName(itemDef.OriginEditType)
  getglobal("MItemTipsFrameItemType"):SetText(itemEditTypeName)
  local itemTypeBgW = getglobal("MItemTipsFrameItemType"):GetTextExtentWidth(itemEditTypeName)
  if itemEditTypeName == nil or text == "" then
    getglobal("MItemTipsFrameItemTypeBg"):Hide()
    getglobal("MItemTipsFrameItemType"):Hide()
  else
    getglobal("MItemTipsFrameItemTypeBg"):SetWidth(itemTypeBgW + 14)
    getglobal("MItemTipsFrameItemType"):SetWidth(itemTypeBgW)
    getglobal("MItemTipsFrameItemTypeBg"):Show()
    getglobal("MItemTipsFrameItemType"):Show()
  end
  local MItemTipsFrameScrollPlaneDesc = getglobal("MItemTipsFrameScrollPlaneDesc")
  local descLines = 1
  local textH = 20
  local lineOffsetY = 0
  local itemGetWay = itemDef.GetWay
  if needFilter then
    DefMgr:filterStringDirect(itemDesc)
  end
  str = "hello world"
  if string.find(str, "%w+") then
    print("found a word in the string")
  end
  local repleaseDesc = ReplaceItemIdToItemName(itemDesc)
  MItemTipsFrameScrollPlaneDesc:SetText(repleaseDesc, 224, 220, 202)
  local repleaseGetWayDesc = ReplaceItemIdToItemName(itemGetWay)
  local MItemTipsFrameScrollPlaneGetWayDesc = getglobal("MItemTipsFrameScrollPlaneGetWayDesc")
  MItemTipsFrameScrollPlaneGetWayDesc:SetText(repleaseGetWayDesc, 224, 220, 202)
  if IsInHomeLandMap and IsInHomeLandMap() then
    itemDesc = Homeland_GetExpeditionDesc(itemDef)
    local qualityDesc = Homeland_GetQualityDesc(itemDef)
    if qualityDesc then
      richTextQuality:Show()
      richTextQuality:SetText(qualityDesc)
    end
    local ReplaceString
    local homeDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemDef.ID)
    if homeDef then
      ReplaceString = homeDef.ReplaceString
    end
    if type(ReplaceString) == "string" and 0 < string.len(ReplaceString) then
      local strId = tonumber(ReplaceString)
      if strId then
        local text = GetS(strId)
        if text then
          MItemTipsFrameScrollPlaneDesc:SetText(text)
        end
      end
    end
  end
  MItemTipsFrameScrollPlaneDesc:resizeRichHeight(1)
  descLines = MItemTipsFrameScrollPlaneDesc:GetTextLines()
  local getWayDescLines = 1
  getWayDescLines = MItemTipsFrameScrollPlaneGetWayDesc:GetTextLines()
  local getWayDescH = textH * getWayDescLines
  MItemTipsFrameScrollPlaneDesc:SetHeight(textH * descLines)
  MItemTipsFrameScrollPlaneGetWayDesc:SetHeight(getWayDescH)
  MItemTipsFrameScrollPlaneDesc:SetPoint("topleft", "MItemTipsFrameScrollPlane", "topleft", space_10, space_15)
  scrollPlaneH = space_10 + descLines * textH + space_15
  frameH = frameH + descLines * textH
  if frameH < 185 then
    frameH = 185
  end
  lineOffsetY = frameH + 2
  if lineOffsetY < 140 then
    lineOffsetY = 140
  end
  SetItemIcon(getglobal("MItemTipsFrameIcon"), tipsItemId, gird_userdatastr)
  SetItemSkinIcon(tipsItemId)
  local packType = getglobal("MItemTipsFramePackType")
  local packDesc = getglobal("MItemTipsFramePackDesc")
  local packTitle = getglobal("MItemTipsFramePackTitle")
  local packNeed = getglobal("MItemTipsFramePackNeed1")
  local isPack = false
  if itemDef.Type == ITEM_TYPE_PACK then
    local packDef = DefMgr:getPackGiftDefByItemID(itemDef.ID)
    getglobal("MItemTipsFrameTypeDesc"):Show()
    packType:Show()
    packDesc:Show()
    packTitle:Show()
    packNeed:Show()
    if packDef then
      lineOffsetY = lineOffsetY + 14
      packType:SetPoint("topleft", "MItemTipsFrame", "topleft", 30, lineOffsetY)
      if packDef.iPackType == 0 then
        packType:SetText(GetS(21806, GetS(21757)))
        packDesc:SetText(GetS(21808, packDef:getPackItemListSize()))
      elseif packDef.iPackType == 1 then
        packType:SetText(GetS(21806, GetS(21760)))
        local pNum = packDef:getPackItemListSize()
        packDesc:SetText(GetS(21807, pNum, packDef.iMaxOpenNum))
      end
      lineOffsetY = lineOffsetY + 25
      packDesc:SetPoint("topleft", "MItemTipsFrame", "topleft", 30, lineOffsetY)
      lineOffsetY = lineOffsetY + 25
      if packDef.iNeedCostItem == 0 then
        packTitle:Hide()
        packNeed:Hide()
      else
        packTitle:SetPoint("topleft", "MItemTipsFrame", "topleft", 30, lineOffsetY)
        packTitle:SetText(GetS(21809))
        packTitle:Show()
        lineOffsetY = lineOffsetY + 25
        packNeed:SetPoint("topleft", "MItemTipsFrame", "topleft", 30, lineOffsetY)
        local packIcon = getglobal("MItemTipsFramePackNeed1Icon")
        local itemid = math.floor(packDef.iCostItemInfo / 1000)
        local def = ItemDefCsv:get(itemid)
        itemid = def and def.ID or 101
        local pItem = ItemDefCsv:get(itemid)
        getglobal("MItemTipsFramePackNeed1Name"):SetText(pItem.Name .. " x " .. packDef.iCostItemInfo % 1000)
        SetItemIcon(packIcon, pItem.ID)
      end
      isPack = true
      itemDef.TypeDesc = GetS(21754)
      lineOffsetY = lineOffsetY + 39
      frameH = frameH + 142
    end
  else
    packType:Hide()
    packDesc:Hide()
    packTitle:Hide()
    packNeed:Hide()
  end
  local t_craftingInfo = {}
  local craftingDef = replaceCraftData or DefMgr:findCrafting(tipsItemId)
  if ClientBackpack and 0 < tipsGridIndex then
    local crafID = ClientBackpack:getGridSortId(tipsGridIndex)
    craftingDef = DefMgr:getCraftingDef(crafID, false, false) or craftingDef
  end
  local MItemTipsFrameScrollPlaneGetWayTitle = getglobal("MItemTipsFrameScrollPlaneGetWayTitle")
  local MItemTipsFrameScrollPlaneAttrTitle = getglobal("MItemTipsFrameScrollPlaneAttrTitle")
  local MItemTipsFrameScrollPlaneFurnaceTitle = getglobal("MItemTipsFrameScrollPlaneFurnaceTitle")
  if itemGetWay == "" then
    MItemTipsFrameScrollPlaneGetWayTitle:SetText("")
    MItemTipsFrameScrollPlaneGetWayDesc:SetText("")
    MItemTipsFrameScrollPlaneGetWayTitle:Hide()
    MItemTipsFrameScrollPlaneGetWayDesc:Hide()
  else
    MItemTipsFrameScrollPlaneGetWayTitle:SetText("#cFF8600" .. GetS(80322))
    MItemTipsFrameScrollPlaneGetWayTitle:SetPoint("topleft", "MItemTipsFrameScrollPlane", "topleft", space_10, scrollPlaneH)
    scrollPlaneH = scrollPlaneH + textH + space_5
    lineOffsetY = lineOffsetY + 26
    MItemTipsFrameScrollPlaneGetWayDesc:SetPoint("topleft", "MItemTipsFrameScrollPlane", "topleft", space_10, scrollPlaneH)
    scrollPlaneH = scrollPlaneH + getWayDescH + space_15
    lineOffsetY = lineOffsetY + getWayDescH + 10
    MItemTipsFrameScrollPlaneGetWayTitle:Show()
    MItemTipsFrameScrollPlaneGetWayDesc:Show()
  end
  local num = _UpdateToolAndFoodAndEnchantAttr(tipsItemId, tipsGridIndex)
  if 0 < num then
    MItemTipsFrameScrollPlaneAttrTitle:SetText("#cFF8600" .. GetS(80323))
    MItemTipsFrameScrollPlaneAttrTitle:Show()
    MItemTipsFrameScrollPlaneAttrTitle:SetPoint("topleft", "MItemTipsFrameScrollPlane", "topleft", space_10, scrollPlaneH)
    scrollPlaneH = scrollPlaneH + textH + num * attrH + space_10
    lineOffsetY = lineOffsetY + 26 + num * attrH + 5
  else
    MItemTipsFrameScrollPlaneAttrTitle:SetText("")
    MItemTipsFrameScrollPlaneAttrTitle:Hide()
  end
  local FurnaceBtn = getglobal("MItemTipsFrameScrollPlaneFurnaceMaterial")
  local FurnaceIcon = getglobal("MItemTipsFrameScrollPlaneFurnaceMaterialIcon")
  local FurnaceName = getglobal("MItemTipsFrameScrollPlaneFurnaceMaterialName")
  local furnaceDef = DefMgr:getFurnaceDefByResult(tipsItemId)
  if furnaceDef ~= nil and furnaceDef.Type == 0 then
    MItemTipsFrameScrollPlaneFurnaceTitle:SetText("#cFF8600" .. GetS(80324))
    MItemTipsFrameScrollPlaneFurnaceTitle:Show()
    MItemTipsFrameScrollPlaneFurnaceTitle:SetPoint("topleft", "MItemTipsFrameScrollPlane", "topleft", space_10, scrollPlaneH)
    scrollPlaneH = scrollPlaneH + textH + iconGridH + space_18
    lineOffsetY = lineOffsetY + 26 + 40 + 10
    FurnaceBtn:Show()
    local itemid = furnaceDef.MaterialID
    local num = furnaceDef.ResultNum
    local text = GetS(644) .. "\195\151" .. num
    if ItemDefCsv:get(itemid) ~= nil then
      text = ItemDefCsv:get(itemid).Name .. "\195\151" .. num
    end
    SetItemIcon(FurnaceIcon, itemid)
    FurnaceName:SetText(text)
  else
    MItemTipsFrameScrollPlaneFurnaceTitle:SetText("")
    MItemTipsFrameScrollPlaneFurnaceTitle:Hide()
    FurnaceBtn:Hide()
  end
  frameH = lineOffsetY
  local MItemTipsFrameScrollPlaneGetTitle = getglobal("MItemTipsFrameScrollPlaneGetTitle")
  if craftingDef ~= nil then
    t_craftingInfo = GetCraftingInfo(craftingDef)
  end
  if 0 < #t_craftingInfo and (not IsInHomeLandMap or not IsInHomeLandMap()) then
    local GetDescLines = 1
    MItemTipsFrameScrollPlaneGetTitle:SetPoint("topleft", "MItemTipsFrameScrollPlane", "topleft", space_10, scrollPlaneH)
    scrollPlaneH = scrollPlaneH + textH + space_10
    if itemDef.CopyID == 0 or craftingDef and craftingDef.CraftingItemID ~= DefMgr:getCraftEmptyHandID() then
      if itemDef.CopyID == 0 then
      else
      end
    elseif not (itemDef.CopyID ~= 0 and craftingDef) or craftingDef.CraftingItemID == DefMgr:getCraftEmptyHandID() then
    end
    for i = 1, 9 do
      local needBtn = getglobal("MItemTipsFrameScrollPlaneCraftingNeed" .. i)
      local icon = getglobal("MItemTipsFrameScrollPlaneCraftingNeed" .. i .. "Icon")
      local name = getglobal("MItemTipsFrameScrollPlaneCraftingNeed" .. i .. "Name")
      if i <= #t_craftingInfo then
        needBtn:Show()
        local itemid = t_craftingInfo[i].id
        local num = t_craftingInfo[i].num
        local text = GetS(644) .. "\195\151" .. num
        if ItemDefCsv:get(itemid) ~= nil then
          text = ItemDefCsv:get(itemid).Name .. "\195\151" .. num
        end
        SetItemIcon(icon, itemid)
        name:SetText(text)
      else
        needBtn:Hide()
      end
    end
    scrollPlaneH = scrollPlaneH + math.ceil(#t_craftingInfo / 2) * iconGridH + space_10
    frameH = frameH + textH * GetDescLines + 14 + math.ceil(#t_craftingInfo / 2) * 40
    lineOffsetY = frameH
    MItemTipsFrameScrollPlaneGetTitle:Show()
  else
    for i = 1, 9 do
      local needBtn = getglobal("MItemTipsFrameScrollPlaneCraftingNeed" .. i)
      needBtn:Hide()
    end
    MItemTipsFrameScrollPlaneGetTitle:Hide()
  end
  if isShowBtn then
    getglobal("MItemTipsFrameCloseBtn"):Show()
  else
    getglobal("MItemTipsFrameCloseBtn"):Hide()
  end
  local typeDesc = getglobal("MItemTipsFrameTypeDesc")
  typeDesc:SetText(itemDef.TypeDesc)
  local typeX = 1
  local iconBoxBg = getglobal("MItemTipsFrameBoxTexture2")
  if iconBoxBg and iconBoxBg:IsShown() then
    typeX = 45
  end
  if itemDef.gamemod and not tolua.cast(itemDef.gamemod, "GameMod"):getIsCCModType(CCModType_National) then
    local modname = itemDef.gamemod:getName()
    getglobal("MItemTipsFrameModName"):SetText(GetS(4058) .. "-" .. modname)
    getglobal("MItemTipsFrameModName"):Show()
    getglobal("MItemTipsFrameName"):SetPoint("topleft", "MItemTipsFrame", "topleft", 106, 18)
    getglobal("MItemTipsFrameItemTypeBg"):SetPoint("topleft", "MItemTipsFrameName", "bottomleft", typeX, 5)
    typeDesc:SetPoint("topleft", "MItemTipsFrameName", "bottomleft", 0, 10)
  else
    getglobal("MItemTipsFrameModName"):Hide()
    getglobal("MItemTipsFrameName"):SetPoint("topleft", "MItemTipsFrame", "topleft", 106, 25)
    getglobal("MItemTipsFrameItemTypeBg"):SetPoint("topleft", "MItemTipsFrameName", "bottomleft", typeX, 15)
    typeDesc:SetPoint("topleft", "MItemTipsFrameName", "bottomleft", 0, 19)
  end
  local canShowBan = false
  local MItemTipsFrameBanBtn = getglobal("MItemTipsFrameBanBtn")
  if GetClientInfo():isPC() and IsRoomOwner() and (not btnName or not string.find(btnName, "Pokedex")) and (not btnName or not string.find(btnName, "PetNestAttributesPlane")) then
    canShowBan = true
    if isShowBtn then
      MItemTipsFrameBanBtn:Show()
      if CheckAllServerBan(tipsItemId) then
        getglobal("MItemTipsFrameBanBtnName"):SetText(GetS(3547))
      else
        getglobal("MItemTipsFrameBanBtnName"):SetText(GetS(3546))
      end
    else
      MItemTipsFrameBanBtn:Hide()
    end
  else
    MItemTipsFrameBanBtn:Hide()
  end
  local MItemTipsFrameUnlockDesc = getglobal("MItemTipsFrameUnlockDesc")
  local MItemTipsFrameUnLockBtn = getglobal("MItemTipsFrameUnLockBtn")
  local MItemTipsFrameScrollPlaneUnlockTitle = getglobal("MItemTipsFrameScrollPlaneUnlockTitle")
  local MItemTipsFrameScrollPlaneUnlockNeed1 = getglobal("MItemTipsFrameScrollPlaneUnlockNeed1")
  MItemTipsFrameUnLockBtn:Hide()
  MItemTipsFrameScrollPlaneUnlockTitle:Hide()
  MItemTipsFrameUnlockDesc:Hide()
  for i = 1, Max_Recycle_Get do
    local need = getglobal("MItemTipsFrameScrollPlaneUnlockNeed" .. i)
    need:Hide()
  end
  local itemUnlockWay = itemDef.UnlockWay
  local canRecycle = false
  local isLock = false
  local canUnLock = false
  local recycleDef = DefMgr:getRecycleDef(itemDef.InvolvedID)
  if recycleDef ~= nil and 0 < AccountManager:getAccountData():getAccountItemNum(recycleDef.ID) then
    canRecycle = true
  end
  if 0 < itemDef.UnlockFlag then
    if isItemUnlockByItemId(itemDef.ID) then
      isLock = false
      canUnLock = false
    else
      isLock = true
      if itemDef.UnlockType == 3 or itemDef.UnlockType == 5 then
        local hasNum = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
        local needNum = itemDef.ChipNum
        if hasNum >= needNum or itemDef.UnlockType == 5 then
          canUnLock = true
        else
          canUnLock = false
        end
      elseif itemDef.UnlockType == 4 then
        canUnLock = true
      end
    end
  end
  if btnName and (string.find(btnName, "HomeProducerTabInfo") or string.find(btnName, "HomelandBackpack") or string.find(btnName, "PetNestAttributesPlane")) then
    canRecycle = false
    canUnLock = false
    isLock = false
    itemUnlockWay = ""
  end
  local MItemTipsFramePlaceBtn = getglobal("MItemTipsFramePlaceBtn")
  if btnName ~= nil and btnName ~= "" then
    if string.find(btnName, "Pokedex") then
      isShowBtn = true
    end
    if isShowBtn and IsShowPlaceBtn(btnName) then
      if not isLock and not canRecycle then
        frameH = frameH + 61
      end
      MItemTipsFramePlaceBtn:Show()
    else
      MItemTipsFramePlaceBtn:Hide()
    end
  else
    MItemTipsFramePlaceBtn:Hide()
  end
  local hasMoreInfo = false
  if itemDef.UnlockFlag == 0 then
    if canShowBan then
      hasMoreInfo = true
      if isShowBtn then
        hasMoreInfo = true
        frameH = frameH + 67
      end
    end
    MItemTipsFrameBanBtn:SetPoint("bottom", "MItemTipsFrame", "bottom", 0, -10)
  elseif isLock or canRecycle then
    hasMoreInfo = true
    MItemTipsFrameScrollPlaneUnlockTitle:Show()
    getglobal("MItemTipsFrameModName"):Show()
    getglobal("MItemTipsFrameItemTypeBg"):SetPoint("topleft", "MItemTipsFrameName", "bottomleft", 1, 5)
    MItemTipsFrameScrollPlaneUnlockNeed1:Show()
    frameH = frameH + 47 + 23
    if not isLock and recycleDef.GetID[1] > 0 then
      frameH = frameH + 45
    end
    if isShowBtn and not gIsSingleGame then
      MItemTipsFrameUnLockBtn:Show()
      if canShowBan then
        MItemTipsFrameUnLockBtn:SetPoint("bottom", "MItemTipsFrameBkg", "bottom", -143, -4)
        MItemTipsFrameBanBtn:SetPoint("bottom", "MItemTipsFrameBkg", "bottom", 143, -4)
      else
        MItemTipsFrameUnLockBtn:SetPoint("bottom", "MItemTipsFrameBkg", "bottom", 0, -4)
      end
      frameH = frameH + 67
      if isEducationalVersion then
        MItemTipsFrameUnLockBtn:Hide()
      end
    end
    local icon = getglobal("MItemTipsFrameScrollPlaneUnlockNeed1Icon")
    local name = getglobal("MItemTipsFrameScrollPlaneUnlockNeed1Name")
    local chip = getglobal("MItemTipsFrameScrollPlaneUnlockNeed1Chip")
    getglobal("MItemTipsFrameUnLockBtnNormal"):SetGray(false)
    getglobal("MItemTipsFrameUnLockBtnPushedBG"):SetGray(false)
    if isLock then
      MItemTipsFrameUnLockBtn:SetClientUserData(0, tipsItemId)
      MItemTipsFrameScrollPlaneUnlockTitle:SetText("#cFF8600" .. GetS(667))
      getglobal("MItemTipsFrameModName"):SetText("#cFF8600" .. GetS(667) .. "#cD0D4E0" .. " " .. itemUnlockWay)
      if not (GetClientInfo():isPC() and MItemTipsFrame:GetClientID() == 0 and hasMoreInfo) or not MItemTipsFrameUnLockBtn:IsShown() then
      else
      end
      MItemTipsFrameScrollPlaneUnlockTitle:SetPoint("topleft", "MItemTipsFrameScrollPlane", "topleft", space_10, scrollPlaneH)
      scrollPlaneH = scrollPlaneH + textH + space_10
      MItemTipsFrameUnlockDesc:SetText(itemUnlockWay, 208, 212, 224)
      getglobal("MItemTipsFrameScrollPlaneUnlockNeed1Name"):SetSize(370, 17)
      local lines = MItemTipsFrameUnlockDesc:GetTextLines()
      if lines == 0 then
        lines = 1
      end
      MItemTipsFrameUnlockDesc:SetSize(330, textH * lines)
      SetItemIcon(icon, itemDef.InvolvedID)
      local unlockItemDef = ItemDefCsv:get(itemDef.InvolvedID)
      if unlockItemDef ~= nil then
        name:SetText(unlockItemDef.Name .. "\195\151" .. itemDef.ChipNum)
      end
      getglobal("MItemTipsFrameUnLockBtnName"):SetText(GetS(3033))
      if not canUnLock then
        getglobal("MItemTipsFrameUnLockBtnNormal"):SetGray(true)
        getglobal("MItemTipsFrameUnLockBtnPushedBG"):SetGray(true)
      end
      MItemTipsFrameScrollPlaneUnlockNeed1:Show()
      scrollPlaneH = scrollPlaneH + iconGridH
      chip:Show()
    elseif canRecycle then
      MItemTipsFrameUnLockBtn:SetClientUserData(0, itemDef.InvolvedID)
      MItemTipsFrameScrollPlaneUnlockTitle:SetText("#cFF8600" .. GetS(668))
      getglobal("MItemTipsFrameModName"):SetText("#cFF8600" .. GetS(668))
      if MItemTipsFrameUnLockBtn:IsShown() then
      else
      end
      MItemTipsFrameScrollPlaneUnlockTitle:SetPoint("topleft", "MItemTipsFrameScrollPlane", "topleft", space_10, scrollPlaneH)
      scrollPlaneH = scrollPlaneH + textH + space_10
      getglobal("MItemTipsFrameScrollPlaneUnlockNeed1Name"):SetSize(370, 17)
      MItemTipsFrameUnlockDesc:Hide()
      scrollPlaneH = scrollPlaneH + iconGridH
      frameH = frameH - 10
      lineOffsetY = lineOffsetY + 16 + 94 + 14
      for i = 1, Max_Recycle_Get do
        if i > 1 then
          icon = getglobal("MItemTipsFrameScrollPlaneUnlockNeed" .. i .. "Icon")
          name = getglobal("MItemTipsFrameScrollPlaneUnlockNeed" .. i .. "Name")
          chip = getglobal("MItemTipsFrameScrollPlaneUnlockNeed" .. i .. "Chip")
        end
        if recycleDef.GetID[i - 1] > 0 then
          getglobal("MItemTipsFrameScrollPlaneUnlockNeed" .. i):Show()
          SetItemIcon(icon, recycleDef.GetID[i - 1])
          local getRecycleItemDef = ItemDefCsv:get(recycleDef.GetID[i - 1])
          if getRecycleItemDef then
            local price = recycleDef.GetNum[i - 1]
            local total = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
            local num = total * recycleDef.GetNum[i - 1]
            local text = getRecycleItemDef.Name .. "\195\151" .. num
            if i == 1 then
              local total = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
              text = text .. "   (" .. GetS(728) .. "\195\151" .. total .. ")"
            end
            name:SetText(text)
          end
        else
          getglobal("MItemTipsFrameScrollPlaneUnlockNeed" .. i):Hide()
        end
      end
      getglobal("MItemTipsFrameUnLockBtnName"):SetText(GetS(669))
      chip:Hide()
    end
  else
    getglobal("MItemTipsFrameScrollPlaneUnlockNeed1Name"):SetSize(370, 17)
    if canShowBan then
      hasMoreInfo = true
      if isShowBtn then
        hasMoreInfo = true
        MItemTipsFrameBanBtn:SetPoint("bottom", "MItemTipsFrame", "bottom", 0, -10)
        frameH = frameH + 67
      end
    end
    if string.len(itemUnlockWay) > 0 then
      MItemTipsFrameScrollPlaneUnlockTitle:SetText("#cFF8600" .. GetS(667))
      getglobal("MItemTipsFrameModName"):SetText("#cFF8600" .. GetS(667) .. "#cD0D4E0" .. " " .. itemUnlockWay)
      if not GetClientInfo():isPC() or MItemTipsFrame:GetClientID() ~= 0 or hasMoreInfo then
      else
      end
      MItemTipsFrameScrollPlaneUnlockTitle:SetPoint("topleft", "MItemTipsFrameScrollPlane", "topleft", space_10, scrollPlaneH)
      scrollPlaneH = scrollPlaneH + textH + space_10
      local lines = MItemTipsFrameUnlockDesc:GetTextLines()
      if lines == 0 then
        lines = 1
      end
      MItemTipsFrameUnlockDesc:SetSize(330, textH * lines)
      frameH = frameH + textH * lines
      MItemTipsFrameScrollPlaneUnlockTitle:Show()
      getglobal("MItemTipsFrameModName"):Show()
      getglobal("MItemTipsFrameItemTypeBg"):SetPoint("topleft", "MItemTipsFrameName", "bottomleft", 1, 5)
    else
      MItemTipsFrameScrollPlaneUnlockTitle:Hide()
      MItemTipsFrameUnlockDesc:Hide()
    end
  end
  if isPack and MItemTipsFrame:GetClientID() > 0 then
    if #t_craftingInfo > 0 then
      frameH = frameH - 25
    end
    MItemTipsFrameUnLockBtn:Show()
    getglobal("MItemTipsFrameUnLockBtnName"):SetText(GetS(4756))
    if canShowBan then
      MItemTipsFrameUnLockBtn:SetPoint("bottom", "MItemTipsFrameBkg", "bottom", -143, -4)
      MItemTipsFrameBanBtn:SetPoint("bottom", "MItemTipsFrameBkg", "bottom", 143, -4)
    else
      MItemTipsFrameUnLockBtn:SetPoint("bottom", "MItemTipsFrameBkg", "bottom", 0, -4)
    end
    frameH = frameH + 67
    if isEducationalVersion then
      MItemTipsFrameUnLockBtn:Hide()
    end
  end
  if btnName and string.find(btnName, "Pokedex") then
    hasMoreInfo = false
  elseif IsInHomeLandMap and IsInHomeLandMap() then
    hasMoreInfo = false
  elseif itemDef.Type == ITEM_TYPE_PACK then
    hasMoreInfo = true
  end
  local tipsScrollMaxH = GetScreenHeight() * 3 / 4 - 118
  local bodyBkgH = scrollPlaneH
  if scrollPlaneH > tipsScrollMaxH then
    hasMoreInfo = true
    bodyBkgH = tipsScrollMaxH
    getglobal("MItemTipsFrameScrollDown"):Show()
    getglobal("MItemTipsFrameScroll"):setSlidingY(true)
  else
    getglobal("MItemTipsFrameScroll"):setSlidingY(false)
    getglobal("MItemTipsFrameScrollDown"):Hide()
  end
  local tipsFrameH = itemHeardH + bodyBkgH
  if GetClientInfo():isPC() and MItemTipsFrame:GetClientID() == 0 and hasMoreInfo then
    getglobal("MItemTipsFrameAltTitle"):Show()
    getglobal("MItemTipsFrameAltTitle"):SetPoint("topleft", "MItemTipsFrame", "topleft", 30, itemHeardH + bodyBkgH)
    tipsFrameH = tipsFrameH + 40
    frameH = frameH + 40
  else
    getglobal("MItemTipsFrameAltTitle"):Hide()
    tipsFrameH = tipsFrameH + space_10
  end
  MItemTipsFrame:SetHeight(tipsFrameH)
  if IsLongPressTips then
    SetTipsFramePos(MItemTipsFrame, tipsFrameH)
  elseif btnName ~= nil and btnName ~= "" then
    SetTipsFramePosForBtnFrame(MItemTipsFrame)
  else
    MItemTipsFrame:SetPoint("center", "$parent", "center", 0, 0)
  end
  local bodyBkg = getglobal("MItemTipsFrameBodyBkg")
  local bodyScroll = getglobal("MItemTipsFrameScroll")
  local bodyScrollPlane = getglobal("MItemTipsFrameScrollPlane")
  bodyBkg:SetHeight(bodyBkgH)
  bodyScroll:SetHeight(bodyBkgH)
  bodyScrollPlane:SetHeight(scrollPlaneH)
  if MItemTipsFrameUnLockBtn:IsShown() or MItemTipsFramePlaceBtn:IsShown() or MItemTipsFrameBanBtn:IsShown() then
    MItemTipsFrame:SetHeight(tipsFrameH + 45)
  end
  if isShowPhysicsPart and MItemTipsFrame:IsShown() then
    if setPhysicsPartTipsInfo() == true then
      setPhysicsPartTipsPos(MItemTipsFrame, getglobal("PhysicsPartTipsFrame"))
    else
      getglobal("PhysicsPartTipsFrame"):Hide()
    end
  else
    getglobal("PhysicsPartTipsFrame"):Hide()
  end
end

local itemEditTypeTable = {
  [11] = GetS(100016),
  [12] = GetS(100009),
  [13] = GetS(292),
  [14] = GetS(100014),
  [15] = GetS(80317),
  [16] = GetS(111911),
  [17] = GetS(6377),
  [18] = GetS(2141),
  [21] = GetS(3964),
  [22] = GetS(3965),
  [23] = GetS(300254),
  [24] = GetS(80318),
  [31] = GetS(3013),
  [32] = GetS(6377),
  [33] = GetS(80319),
  [34] = GetS(15358),
  [35] = GetS(80320),
  [36] = GetS(295),
  [41] = GetS(6377),
  [42] = GetS(80321),
  [43] = GetS(300339)
}

function GetItemEditTypeName(itemEditType)
  return itemEditTypeTable[itemEditType]
end

function MItemTipsFrame_OnShow()
  print("MItemTipsFrame_OnShow")
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("MItemTipsFrame", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        getglobal("MItemTipsFrame"):Hide()
      end
    }, true, true)
  end
end

function MItemTipsFrameCloseBtn_OnClick()
  getglobal("MItemTipsFrame"):Hide()
end

function MItemTipsFrameScroll_OnMouseWheel()
  getglobal("MItemTipsFrameScrollDown"):Hide()
end

function MItemTipsFrameUnLockBtn_OnClick()
  if IsStandAloneMode() then
    return
  end
  local itemId = tipsItemId
  local itemDef = ItemDefCsv:get(itemId)
  if itemDef == nil then
    return
  end
  local btnName = getglobal(this:GetName() .. "Name"):GetText()
  if string.find(btnName, GetS(3033)) then
    local hasNum = 0
    local needNum = itemDef.ChipNum
    if itemDef.UnlockType == 3 or itemDef.UnlockType == 5 then
      hasNum = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
    elseif itemDef.UnlockType == 4 then
      hasNum = AccountManager:getAccountData():getMiniBean()
    end
    print(itemDef.UnlockType)
    local canUnlock = false
    if needNum <= hasNum then
      canUnlock = true
    elseif itemDef.UnlockType == 4 then
      local state = CheckMiniBean(needNum)
      if state == 1 then
        canUnlock = true
      elseif 1 < state then
        return
      end
    end
    if itemDef.UnlockType == 3 and not canUnlock then
      ShowGameTips(GetS(4893), 3)
      return
    end
    if canUnlock then
      local function sucUnlockItemCallback()
        GameEventQue:postSimpleEvent(GameEventType.RefreshCraftView)
        
        getglobal("MItemTipsFrame"):Hide()
        if getglobal("CreateBackpackFrame"):IsShown() then
          UpdateCreateItem2UnLock(itemId)
        elseif getglobal("CraftingTableFrame"):IsShown() then
          CraftingFrame_UpdateAllGrid()
        elseif getglobal("Craft"):IsShown() then
          GetInst("UIManager"):GetCtrl("Craft"):RefreshCraftGrid()
        end
        local t_GetItems = {
          {
            id = itemDef.ID
          }
        }
        SetGameRewardFrameInfo(GetS(4892), t_GetItems, GetS(4891))
        getglobal("MItemTipsFrame"):Hide()
        GetMusicManager():PlaySound2D("sounds/ui/info/book_unlock.ogg", 1)
        local tips = "\233\129\147\229\133\183"
        if itemDef.UnlockType == 4 then
          tips = "\232\191\183\228\189\160\232\177\134"
        end
        StatisticsTools:gameEvent("ItemUnlockEvent", "\229\155\190\233\137\180\232\167\163\233\148\129", itemDef.Name, "\232\167\163\233\148\129\230\182\136\232\128\151", tips)
        if GetInst("ResourceLibDataManager") and GetInst("ResourceLibDataManager").UpdateNeedUnlockVar then
          GetInst("ResourceLibDataManager"):UpdateNeedUnlockVar(itemDef.ID)
        end
      end
      
      if IsEnableHomeLand and IsEnableHomeLand() then
        local id = itemId
        local isMiniBean = false
        local itemplace = 1
        local costItemList = {}
        table.insert(costItemList, {
          sid = 0,
          itemId = itemDef.InvolvedID,
          num = needNum
        })
        resetLogIdAndSceneId()
        GetInst("HomeLandService"):ReqBuildingBagUnlock(id, isMiniBean, itemplace, costItemList, sucUnlockItemCallback)
      elseif AccountManager:getAccountData():notifyServerUnlockItem(itemDef.InvolvedID, itemDef.ID) == 0 then
        sucUnlockItemCallback()
      end
    elseif itemDef.UnlockType == 4 then
      ShowGameTips(GetS(385), 3)
      getglobal("BeanConvertFrame"):Show()
    elseif itemDef.UnlockType == 5 then
      local lackNum = 0
      local needItemDef = ItemDefCsv:get(itemDef.InvolvedID)
      local miniPointPrice = MiniPointUnlockPokedex(itemId)
      if miniPointPrice then
        lackNum = (needNum - hasNum) * miniPointPrice
        local lackItemNum = needNum - hasNum
        local text = GetS(70831, needItemDef.Name, lackItemNum)
        StoreMsgBox(19, text, GetS(609), itemDef.InvolvedID, lackNum, needNum, itemDef.ReplaceID, function(btn)
          if btn == "left" then
            standReportEvent("614", "NOT_ENOUGH_PROPS", "Minipoint_Unlock_Button", "click")
            local miniPoint = AccountManager:getAccountData():getADPoint()
            if miniPoint >= lackNum then
              local function sucUnlockItemCallback()
                getglobal("MItemTipsFrame"):Hide()
                
                if getglobal("CreateBackpackFrame"):IsShown() then
                  UpdateCreateItem2UnLock(itemId)
                elseif getglobal("CraftingTableFrame"):IsShown() then
                  CraftingFrame_UpdateAllGrid()
                elseif getglobal("Craft"):IsShown() then
                  GetInst("UIManager"):GetCtrl("Craft"):RefreshCraftGrid()
                end
                local t_GetItems = {
                  {
                    id = itemDef.ID
                  }
                }
                SetGameRewardFrameInfo(GetS(4892), t_GetItems, GetS(4891))
                getglobal("MItemTipsFrame"):Hide()
                GetMusicManager():PlaySound2D("sounds/ui/info/book_unlock.ogg", 1)
                if GetInst("ResourceLibDataManager") and GetInst("ResourceLibDataManager").UpdateNeedUnlockVar then
                  GetInst("ResourceLibDataManager"):UpdateNeedUnlockVar(itemDef.ID)
                end
              end
              
              local isMiniDian = 1
              local itemplace = 1
              local costItemList = {}
              if 0 < hasNum then
                table.insert(costItemList, {
                  sid = 0,
                  itemId = itemDef.InvolvedID,
                  num = hasNum
                })
              end
              table.insert(costItemList, {
                sid = 0,
                itemId = 10009,
                num = lackNum
              })
              resetLogIdAndSceneId()
              GetInst("HomeLandService"):ReqPokedexUnlock(itemId, isMiniDian, itemplace, costItemList, sucUnlockItemCallback)
            else
              StoreMsgBox(13, GetS(30113), GetS(30123), -6, 0, lackNum, nil, function(btn)
                if btn == "right" then
                  standReportEvent("614", "NOT_ENOUGH_MINIPOINT", "Ad_Button", "click")
                  if not GetInst("UIManager"):GetCtrl("ShopAdvert") then
                    GetInst("UIManager"):Open("ShopAdvert")
                    GetInst("UIManager"):Hide("ShopAdvert")
                  end
                  GetInst("UIManager"):GetCtrl("ShopAdvert"):PlayAdBtnClicked(nil, nil, nil, 50)
                end
              end)
              local curWatchADType, id = t_ad_data.getWatchADIDAndType(26)
              statisticsGameEventNew(1300, id or "", 50, "", "", "", GetCurrentCSRoomId())
              standReportEvent("614", "NOT_ENOUGH_MINIPOINT", "-", "view")
              standReportEvent("614", "NOT_ENOUGH_MINIPOINT", "Ad_Button", "view")
            end
          elseif btn == "right" then
            MiniBeanReplaceUnlockItem()
            standReportEvent("614", "NOT_ENOUGH_PROPS", "Minibean_Unlock_Button", "click")
          end
        end)
        getglobal("PokedexSeriesBox"):setDealMsg(false)
        standReportEvent("614", "NOT_ENOUGH_PROPS", "Minibean_Unlock_Button", "view")
        standReportEvent("614", "NOT_ENOUGH_PROPS", "Minipoint_Unlock_Button", "view")
      else
        lackNum = (needNum - hasNum) * itemDef.ChipPrice
        local replaceDef = ItemDefCsv:get(itemDef.ReplaceID)
        if replaceDef ~= nil then
          local lackItemNum = needNum - hasNum
          local text = GetS(670, needItemDef.Name, lackItemNum, replaceDef.Name)
          StoreMsgBox(7, text, GetS(609), itemDef.InvolvedID, lackNum, needNum, itemDef.ReplaceID)
          getglobal("StoreMsgboxFrame"):SetClientString("\233\129\147\229\133\183\228\184\141\232\182\179\232\167\163\233\148\129\230\150\185\229\157\151")
          local str = itemDef.ID
          getglobal("PokedexSeriesBox"):setDealMsg(false)
          standReportEvent("614", "NOT_ENOUGH_PROPS", "Minibean_Unlock_Button", "view")
        end
      end
      standReportEvent("614", "NOT_ENOUGH_PROPS", "-", "view")
    end
    getglobal("MItemTipsFrame"):Hide()
  elseif string.find(btnName, GetS(669)) then
    local recycleDef = DefMgr:getRecycleDef(itemDef.InvolvedID)
    if recycleDef == nil then
      return
    end
    local hasNum = AccountManager:getAccountData():getAccountItemNum(recycleDef.ID)
    if AccountManager:getAccountData():notifyServerOpItemReclaim(recycleDef.ID, hasNum) == 0 then
      do
        local hasExp = false
        for i = 1, Max_Recycle_Get do
          local GetItemDef = ItemDefCsv:get(recycleDef.GetID[i - 1])
          if GetItemDef ~= nil then
            local num = recycleDef.GetNum[i - 1] * hasNum
            ShowGameTips(GetS(3800, GetItemDef.Name, num), 3)
            if recycleDef.GetID[i - 1] == 10001 then
              hasExp = true
            end
          end
        end
        getglobal("MItemTipsFrame"):Hide()
        if hasExp and getglobal("HomeChestFrame"):IsShown() then
          if getglobal("HomeChestFrameFriendRoleInfo"):IsShown() then
            press_btn("HomeChestFrameBackBtn")
          end
          HomeChestMgr:requestChestTreeReq(AccountManager:getUin())
        else
        end
      end
    end
  elseif string.find(btnName, GetS(4756)) then
    ShowGiftPackFrame(0, itemDef.ID)
    getglobal("MItemTipsFrame"):Hide()
  end
end

function MiniPointUnlockPokedex(itemid)
  if manor_config.unlock_item and manor_config.unlock_item.id and check_apiid_ver_conditions(manor_config.unlock_item) then
    for key, value in pairs(manor_config.unlock_item.id) do
      if key == itemid then
        return value.num
      end
    end
  end
  return nil
end

function MiniBeanReplaceUnlockItem()
  local itemId = tipsItemId
  local itemDef = ItemDefCsv:get(itemId)
  if itemDef == nil then
    return
  end
  local needNum = itemDef.ChipNum
  local hasNum = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
  local lackNum = (needNum - hasNum) * itemDef.ChipPrice
  local hasReplace = AccountManager:getAccountData():getAccountItemNum(itemDef.ReplaceID)
  if itemDef.ReplaceID == 10000 then
    hasReplace = AccountManager:getAccountData():getMiniBean()
  end
  local canUnlock = false
  if lackNum <= hasReplace then
    canUnlock = true
  elseif itemDef.ReplaceID == 10000 then
    local state = CheckMiniBean(lackNum)
    if state == 1 then
      canUnlock = true
    elseif 1 < state then
      return
    end
  end
  if canUnlock then
    local function sucUnlockItemCallback()
      GameEventQue:postSimpleEvent(GameEventType.RefreshCraftView)
      
      if getglobal("CreateBackpackFrame"):IsShown() then
        UpdateCreateItem2UnLock(itemId)
      elseif getglobal("CraftingTableFrame"):IsShown() then
        CraftingFrame_UpdateAllGrid()
      elseif getglobal("Craft"):IsShown() then
        GetInst("UIManager"):GetCtrl("Craft"):RefreshCraftGrid()
      end
      local t_GetItems = {
        {
          id = itemDef.ID
        }
      }
      SetGameRewardFrameInfo(GetS(4892), t_GetItems, GetS(4891))
      if getglobal("MItemTipsFrame"):IsShown() then
        getglobal("MItemTipsFrame"):Hide()
      end
      GetMusicManager():PlaySound2D("sounds/ui/info/book_unlock.ogg", 1)
      StatisticsTools:gameEvent("ItemUnlockEvent", "\229\155\190\233\137\180\232\167\163\233\148\129", itemDef.Name, "\232\167\163\233\148\129\230\182\136\232\128\151", "\233\129\147\229\133\183\229\138\160\232\191\183\228\189\160\232\177\134")
      if GetInst("ResourceLibDataManager") and GetInst("ResourceLibDataManager").UpdateNeedUnlockVar then
        GetInst("ResourceLibDataManager"):UpdateNeedUnlockVar(itemDef.ID)
      end
      if GetInst("MiniUIManager") and GetInst("SceneEditorMsgHandler") and GetInst("MiniUIManager"):IsShown("ResourceSidebar") then
        OnChangeResourceData()
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.update_sidebar_item)
      end
      if GetInst("MiniUIManager") and GetInst("SceneEditorMsgHandler") and GetInst("MiniUIManager"):IsShown("ResourceBagMain") then
        OnChangeResourceData()
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.update_resource_bag_item)
      end
    end
    
    if IsEnableHomeLand and IsEnableHomeLand() then
      local id = itemId
      local isMiniBean = true
      local itemplace = 1
      local costItemList = {}
      if 0 < hasNum then
        table.insert(costItemList, {
          sid = 0,
          itemId = itemDef.InvolvedID,
          num = hasNum
        })
      end
      table.insert(costItemList, {
        sid = 0,
        itemId = itemDef.ReplaceID,
        num = lackNum
      })
      resetLogIdAndSceneId()
      GetInst("HomeLandService"):ReqBuildingBagUnlock(id, isMiniBean, itemplace, costItemList, sucUnlockItemCallback)
    else
      if AccountManager:getAccountData():notifyServerUnlockItem(itemDef.InvolvedID, itemDef.ID) == 0 then
        sucUnlockItemCallback()
      else
      end
    end
  else
    local replaceDef = ItemDefCsv:get(itemDef.ReplaceID)
    local text = GetS(703)
    if replaceDef ~= nil then
      text = string.gsub(GetS(702), "@ItemName", replaceDef.Name)
    end
    ShowGameTips(text, 3)
    if itemDef.ReplaceID == 10000 then
      getglobal("BeanConvertFrame"):Show()
    end
  end
end

function MItemTipsFrameBanBtn_OnClick()
  local itemId = tipsItemId
  BanItem(itemId)
  getglobal("MItemTipsFrame"):Hide()
end

function MItemTipsFramePlaceBtn_OnClick()
  if tipsGridIndex == -1 then
    return
  end
  local btnName = getglobal("MItemTipsFrame"):GetClientString()
  local placeResult = false
  if string.find(btnName, "Enchant") then
    EnchantItemPlace(btnName, tipsGridIndex)
  elseif string.find(btnName, "StorageLeftBox") then
    StorageLeftBoxPlace(tipsGridIndex)
  elseif string.find(btnName, "StorageRightBox") then
    StorageRightBoxPlace(tipsGridIndex)
  elseif string.find(btnName, "RoleFrameBackpackGrid") or string.find(btnName, "RoleFrameShortcutGrid") then
    WearEquip2Grid(tipsGridIndex)
  elseif string.find(btnName, "RoleFrameEquipGrid") then
    DeEquip2Grid(tipsGridIndex)
  elseif string.find(btnName, "ToolShortcut") then
    if getglobal("StorageBoxFrame"):IsShown() then
      ToolShortcutPlace(tipsGridIndex)
    else
    end
  elseif string.find(btnName, "EquipBoxItem") then
    EquipBoxItemPlace(tipsGridIndex)
  elseif string.find(btnName, "RoleFrameEquip") then
    RoleFrameEquipPlace(tipsGridIndex)
  elseif string.find(btnName, "EquipRideBoxItem") then
    EquipRideBoxItemPlace(tipsGridIndex)
  elseif string.find(btnName, "RideFrameCurEquip") then
    RideFrameEquipPlace(tipsGridIndex)
  elseif string.find(btnName, "PackFrameItem") then
  elseif string.find(btnName, "OldUITipsHackItem") then
    local inttype = getglobal("MItemTipsFrame"):GetClientUserData(0)
    if inttype == 1 and getglobal("StorageBoxFrame"):IsShown() then
      ToolShortcutPlace(tipsGridIndex)
    end
  end
  getglobal("MItemTipsFrame"):Hide()
  getglobal("TipsBkgFrame"):Hide()
end

function MItemTipsFrame_OnClick()
  local btnName = getglobal("MItemTipsFrame"):GetClientString()
  if btnName ~= nil then
    if string.find(btnName, "Enchant") then
      HideEnchantAllBoxTexture()
    elseif string.find(btnName, "Storage") then
      SetStorageBoxTexture(nil)
    elseif string.find(btnName, "ToolShortcut") and getglobal("StorageBoxFrame"):IsShown() then
      SetToolShortcutTexture(nil)
    elseif string.find(btnName, "Equip") then
      SetRoleFrameBoxTexture(nil)
    elseif string.find(btnName, "OldUITipsHackItem") then
      local inttype = getglobal("MItemTipsFrame"):GetClientUserData(0)
      if inttype == 1 and getglobal("StorageBoxFrame"):IsShown() then
        SetToolShortcutTexture(nil)
      end
    end
  end
  getglobal("MItemTipsFrame"):Hide()
end

function MItemTipsFrame_OnHide()
  tipsGridIndex = -1
  getglobal("MItemTipsFrame"):SetClientUserData(0, 0)
  getglobal("MItemTipsFrame"):SetClientString("")
  getglobal("MItemTipsFrame"):SetClientID(0)
  if getglobal("TipsBkgFrame"):IsShown() then
    getglobal("TipsBkgFrame"):Hide()
  end
  if ClientCurGame and ClientCurGame:isInGame() and CurWorld and CurWorld:getOWID() == NewbieWorldId then
    local taskId = AccountManager:getCurNoviceGuideTask()
    if taskId == 23 then
      AccountManager:setNoviceGuideState("wearEP3", false)
      AccountManager:setCurNoviceGuideTask(22)
      ShowCurNoviceGuideTask()
    end
  end
  if not this:IsRehide() then
    getglobal("PhysicsPartTipsFrame"):Hide()
  end
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PopUIViewHistory("MItemTipsFrame")
  end
  local fullsceenClose = getglobal("MItemTipsFrameFullSceenClose")
  if fullsceenClose and fullsceenClose:IsShown() then
    fullsceenClose:Hide()
  end
end

function TipsBkgFrame_OnClick()
  if getglobal("MItemTipsFrame"):IsShown() then
    getglobal("MItemTipsFrame"):Hide()
  end
end

local AchievementFinishDefTime = 5
local AchievementFinishTipsShowTime = AchievementFinishDefTime
local TipsAchiType = 0

function UpdateAchievementFinishTips(achiId)
  if IsShowTaskSystem() then
    return
  end
  local achievementDef = AchievementMgr:getAchievementDef(achiId)
  if achievementDef ~= nil then
    local num = achievementDef.GoalNum
    local arryNum = AchievementMgr:getAchievementArryNum(CurMainPlayer:getObjId(), achiId)
    if AchievementMgr:getAchievementState(CurMainPlayer:getObjId(), achiId) == ACTIVATE_UNCOMPLETE and num <= arryNum then
      local AchievementFinishTipsFrame = getglobal("AchievementFinishTipsFrame")
      AchievementFinishTipsFrame:SetPoint("bottom", "$parent", "top", 0, 0)
      AchievementFinishTipsShowTime = AchievementFinishDefTime
      if achievementDef.Type == 1 then
        TipsAchiType = 1
      else
        TipsAchiType = 0
      end
      GetMusicManager():PlaySound2D("sounds/ui/info/achievement_reach.ogg", 1)
      AchievementFinishTipsFrame:Show()
      getglobal("AchievementFinishTipsFrame"):SetClientID(achiId)
      local icon = getglobal("AchievementFinishTipsFrameIcon")
      SetItemIcon(icon, achievementDef.IconID)
      getglobal("AchievementFinishTipsFrameName"):SetText(achievementDef.Name)
      if achievementDef.RewardDistributionType == 1 then
        getglobal("AchievementFinishTipsFrameRewardTips"):SetText(GetS(90008))
      else
        getglobal("AchievementFinishTipsFrameRewardTips"):SetText(GetS(90007))
      end
    end
  end
end

function AchievementFinishTipsFrame_OnLoad()
  this:setUpdateTime(0.05)
end

function AchievementFinishTipsFrame_OnShow()
  curOffset = 0
end

function AchievementFinishTipsFrame_OnHide()
  getglobal("AchievementFinishTipsFrame"):SetPoint("bottom", "$parent", "top", 0, 0)
end

function AchievementFinishTipsFrame_OnClick()
  local AchievementFrame = getglobal("AchievementFrame")
  if not AchievementFrame:IsShown() then
    AchievementFrameType = TipsAchiType
    AchievementFrame:Show()
    local id = getglobal("AchievementFinishTipsFrame"):GetClientID()
    ShowAchievementById(id)
  end
end

local changeOffset = 20
local curOffset = 0

function AchievementFinishTipsFrame_OnUpdate()
  AchievementFinishTipsShowTime = AchievementFinishTipsShowTime - arg1
  local AchievementFinishTipsFrame = getglobal("AchievementFinishTipsFrame")
  if not CurWorld then
    AchievementFinishTipsFrame:Hide()
    return
  end
  if AchievementFinishTipsShowTime < 0 then
    if CurWorld:getOWID() == NewbieWorldId and AccountManager:getCurNoviceGuideTask() == 9 then
      return
    end
    curOffset = curOffset - changeOffset
    if curOffset < 0 then
      AchievementFinishTipsFrame:Hide()
    end
  else
    curOffset = curOffset + changeOffset
    if 150 < curOffset then
      curOffset = 150
    end
  end
  AchievementFinishTipsFrame:SetPoint("bottom", "$parent", "top", 0, curOffset)
end

t_gametip = {}

function ShowGameTips(text, type, itemId, num, bNoLimit, withoutFilter, showtime)
  if text == nil or text == "" then
    return
  end
  if AccountGameModeClass:IsVisitorMode() and text == GetS(456) then
    text = GetS(22011)
  end
  if isEducationalVersion and IsTipTextForbiddenByEdu(text) then
    return
  end
  if not withoutFilter and CheckFilterString(text) then
    text = ReplaceFilterString(text)
  end
  if type == nil then
    type = 3
  end
  if not getglobal("GameTipsFrame"):IsShown() then
    getglobal("GameTipsFrame"):Show()
  end
  if not bNoLimit and 3 <= #t_gametip then
    table.remove(t_gametip, 1)
  end
  table.insert(t_gametip, {
    Text = text,
    Type = type,
    ItemId = itemId,
    Num = 0,
    Time = showtime
  })
end

function ShowGameTipsWithoutFilter(text, type, itemId, num, bNoLimit, showtime)
  ShowGameTips(text, type, itemId, num, bNoLimit, true, showtime)
end

function ShowGameTipsStrID(strid)
  ShowGameTips(GetS(strid))
end

function ShowItemUnLockTips(hasUnlockInfo)
  local stringId = 390
  if not hasUnlockInfo then
    stringId = 3252
  end
  ShowGameTips(GetS(stringId), 3)
end

function GameTipsFrame_OnLoad()
  this:setUpdateTime(0.05)
  for i = 1, 3 do
    local tips = getglobal("GameTipsFrameTips" .. i)
    tips:SetPoint("top", "GameTipsFrame", "top", 0, 0)
  end
end

function GameTipsFrame_OnShow()
end

function GameTipsFrame_OnHide()
  t_gametip = {}
end

function GameTipsFrame_OnUpdate()
  if t_gametip[1] ~= nil then
    local tips = GetNullTipsFrame()
    if tips ~= nil then
      tips:Show()
      local text = getglobal(tips:GetName() .. "Text")
      local bkg = getglobal(tips:GetName() .. "Bkg")
      local tick = getglobal(tips:GetName() .. "Tick")
      local cross = getglobal(tips:GetName() .. "Cross")
      local star = getglobal(tips:GetName() .. "Star")
      local icon = getglobal(tips:GetName() .. "Icon")
      local tipsText = t_gametip[1].Text
      if t_gametip[1].Num > 0 then
        tipsText = t_gametip[1].Text .. "\195\151" .. t_gametip[1].Num
      end
      local scale = UIFrameMgr:GetScreenScale()
      bkg:SetSize(text:GetTextExtentWidth(tipsText) / scale + 80, 49)
      if t_gametip[1].Type == 3 or t_gametip[1].Type == nil then
        text:SetPoint("center", bkg:GetName(), "center", 0, 1)
      else
        text:SetPoint("left", bkg:GetName(), "left", 50, 1)
      end
      text:SetSize(text:GetTextExtentWidth(tipsText) / scale + 30, 35)
      text:SetText(tipsText)
      local offsetX = (text:GetWidth() - text:GetTextExtentWidth(tipsText) / scale) / 2 - 10
      if t_gametip[1].Type == 1 then
        tick:SetPoint("right", text:GetName(), "left", offsetX, -3)
        tick:Show()
        cross:Hide()
        star:Hide()
        icon:Hide()
      elseif t_gametip[1].Type == 2 then
        cross:SetPoint("right", text:GetName(), "left", offsetX, -3)
        tick:Hide()
        star:Hide()
        cross:Show()
        icon:Hide()
      elseif t_gametip[1].Type == 3 then
        tick:Hide()
        cross:Hide()
        star:Hide()
        icon:Hide()
      elseif t_gametip[1].Type == 4 then
        star:SetPoint("right", text:GetName(), "left", offsetX, -3)
        star:Show()
        tick:Hide()
        cross:Hide()
        icon:Hide()
      elseif t_gametip[1].Type == 5 then
        icon:SetPoint("right", text:GetName(), "left", offsetX, -3)
        if t_gametip[1].ItemId ~= nil then
          SetItemIcon(icon, t_gametip[1].ItemId)
        end
        icon:Show()
        tick:Hide()
        cross:Hide()
        star:Hide()
      end
      local index = tips:GetClientID()
      if tonumber(t_gametip[1].Time) then
        t_time[index] = tonumber(t_gametip[1].Time)
      else
        t_time[index] = t_default_time[index]
      end
      table.remove(t_gametip, 1)
    end
  elseif not IsHasShowTipsFrame() then
    getglobal("GameTipsFrame"):Hide()
  end
end

function IsHasShowTipsFrame()
  for i = 1, 3 do
    local tips = getglobal("GameTipsFrameTips" .. i)
    if tips:IsShown() then
      return true
    end
  end
  return false
end

function GetNullTipsFrame()
  for i = 1, 3 do
    local tips = getglobal("GameTipsFrameTips" .. i)
    if not tips:IsShown() then
      if not IsHasShowTipsFrame() then
        return tips
      else
        local fontIndex = i - 1
        if fontIndex == 0 then
          fontIndex = 3
        end
        local frontTips = getglobal("GameTipsFrameTips" .. fontIndex)
        local intervalY = tips:GetRealTop() - frontTips:GetRealTop()
        if 45 < intervalY then
          return tips
        end
      end
    end
  end
  return nil
end

function GameTipsTemplate_OnLoad()
  this:setUpdateTime(0.04)
end

local t_alpha = {
  1,
  1,
  1
}
local t_offsetY = {
  0,
  0,
  0
}
local t_time = {
  0.4,
  0.4,
  0.4
}

function GameTipsTemplate_OnUpdate()
  local index = this:GetClientID()
  t_time[index] = t_time[index] - arg1
  if t_time[index] < 0 then
    t_alpha[index] = t_alpha[index] - 0.04
    t_offsetY[index] = t_offsetY[index] - 6
    this:SetPoint("top", "GameTipsFrame", "top", 0, t_offsetY[index])
    local bkg = getglobal(this:GetName() .. "Bkg")
    local text = getglobal(this:GetName() .. "Text")
    local tick = getglobal(this:GetName() .. "Tick")
    local cross = getglobal(this:GetName() .. "Cross")
    if t_alpha[index] < 0 then
      t_alpha[index] = 1
      t_offsetY[index] = 0
      bkg:SetBlendAlpha(1)
      text:SetBlendAlpha(1)
      tick:SetBlendAlpha(1)
      cross:SetBlendAlpha(1)
      this:SetPoint("top", "GameTipsFrame", "top", 0, 0)
      t_time[index] = 0.4
      this:Hide()
    else
      bkg:SetBlendAlpha(t_alpha[index])
      text:SetBlendAlpha(t_alpha[index])
      if tick:IsShown() then
        tick:SetBlendAlpha(t_alpha[index])
      end
      if cross:IsShown() then
        cross:SetBlendAlpha(t_alpha[index])
      end
    end
  end
end

function ClearGameTips()
  for i = 1, 3 do
    local tips = getglobal("GameTipsFrameTips" .. i)
    tips:SetPoint("top", "GameTipsFrame", "top", 0, 0)
    if tips:IsShown() then
      local bkg = getglobal(tips:GetName() .. "Bkg")
      local text = getglobal(tips:GetName() .. "Text")
      local tick = getglobal(tips:GetName() .. "Tick")
      local cross = getglobal(tips:GetName() .. "Cross")
      bkg:SetBlendAlpha(1)
      text:SetBlendAlpha(1)
      tick:SetBlendAlpha(1)
      cross:SetBlendAlpha(1)
      t_alpha = {
        1,
        1,
        1
      }
      t_offsetY = {
        0,
        0,
        0
      }
      t_time = {
        0.4,
        0.4,
        0.4
      }
      tips:Hide()
    end
  end
  t_gametip = {}
end

local GamePopUpsFrame_StandReportEventTable = {
  MINI_POPUP_FRIENDSINVITE_1 = {
    Accept = "GamePopUpsFrameOkBtn",
    Reject = "GamePopUpsFrameCancelBtn",
    NoShow = "GamePopUpsFrameHookBtn"
  }
}

function GamePopUpsFrame_StandReportViewEvent()
  local event = "view"
  local cid
  GamePopUpsFrame_StandReportSingleEvent("MINI_POPUP_FRIENDSINVITE_1", "-", event)
  for cID, oTable in pairs(GamePopUpsFrame_StandReportEventTable) do
    for oID, frameName in pairs(oTable) do
      if IsUIFrameShown(frameName) then
        if frameName == "GamePopUpsFrameOkBtn" then
          cid = "0"
          local msgInfo = g_PopUpsData.msg[g_PopUpsData.curIndex]
          if msgInfo and msgInfo.type == "InviteJoinRoom" then
            local data = msgInfo.data
            local worldID = data.WorldID or 0
            cid = tostring(worldID)
          end
        end
        if cid then
          GamePopUpsFrame_StandReportSingleEvent(cID, oID, event, {cid = cid})
        else
          GamePopUpsFrame_StandReportSingleEvent(cID, oID, event)
        end
      end
    end
  end
end

function GamePopUpsFrame_StandReportSingleEvent(cID, oID, event, eventTb)
  local sID = "28"
  standReportEvent(sID, cID, oID, event, eventTb)
end

_G.g_PopUpsData = {
  curOffsetY = 0,
  showTime = 12,
  curIndex = 0,
  msg = {},
  notNotify_startTime = 0
}

function CheckIngorExtendMsg(extend_data)
  return false
end

function checkGroupRentInviteFormat(t_extend)
  if t_extend then
    local proto = {
      src_user_version = 2,
      tipMsg = "",
      Standby1 = 0
    }
    if t_extend.src_user_version ~= proto.src_user_version then
      return false
    end
    for k, v in pairs(proto) do
      if type(v) ~= type(t_extend[k]) then
        return false
      end
    end
    for k, v in pairs(t_extend) do
      if type(v) ~= type(proto[k]) then
        return false
      end
    end
    return true
  end
  return false
end

function ParseExtendMsg(msgData)
  if GetIWorldConfig():getGameData("popups") == 0 then
    return
  end
  print("g_PopUpsData.notNotify_startTime:", g_PopUpsData.notNotify_startTime)
  if 0 < g_PopUpsData.notNotify_startTime and os.time() - g_PopUpsData.notNotify_startTime < 300 then
    print("\232\174\190\231\189\174\228\186\1345\229\136\134\233\146\159\229\134\133\228\184\141\229\134\141\230\143\144\233\134\146:")
    print(os.time() - g_PopUpsData.notNotify_startTime)
    return
  end
  print("kekeke ParseExtendMsg", msgData)
  local url_decode_jsonStr = ns_http.func.url_decode(msgData.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local t_extend = JSON:decode(base64_decode_jsonStr)
  local isGroupRentInvite = checkGroupRentInviteFormat(t_extend)
  if t_extend and (t_extend.Type == "InviteJoinRoom" or t_extend.Type == "InviteJoinRoomA" or isGroupRentInvite) then
    if t_extend.Type == "InviteJoinRoom" then
      standReportEvent("31", "FRIEND_CHAT_CONTENT", "room_invite_receive", "active", {
        cid = tonumber(t_extend.WorldID or 0),
        standby2 = 1,
        standby3 = t_extend.RoomUin
      })
    elseif t_extend.Type == "GroupRentInvite" then
      standReportEvent("31", "FRIEND_CHAT_CONTENT", "room_invite_receive", "active", {
        cid = tonumber(t_extend.WorldID or 0),
        standby2 = 2
      })
    end
    if ClientCurGame and ClientCurGame:isInGame() and CurWorld:isGameMakerMode() then
      return
    end
    if GetInst("MiniUIManager"):IsShown("TeamupMain") then
      return
    end
    local inviterNmae = DefMgr:filterString(t_extend.InviterName)
    t_extend.InviterName = inviterNmae
    if #g_PopUpsData.msg < 3 then
      t_extend.uin = msgData.uin
      print("kekeke t_extend", t_extend)
      if isGroupRentInvite then
        table.insert(g_PopUpsData.msg, {
          type = "GroupRentInvite",
          data = t_extend,
          send_time = msgData.time
        })
      else
        table.insert(g_PopUpsData.msg, {
          type = "InviteJoinRoom",
          data = t_extend,
          send_time = msgData.time
        })
      end
      if not ClientCurGame:isInGame() and not getglobal("GamePopUpsFrame"):IsShown() then
        g_PopUpsData.curIndex = 1
        UpdateGamePopUpsFrame()
      end
      local kv = getkv("in_game_invite_notice") or 0
      if IsSameDay(kv, os.time()) then
        return
      end
      if ClientCurGame and ClientCurGame:isInGame() then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/common_comp",
          "miniui/miniworld/common",
          "iniui/miniworld/userInfoInteract"
        })
        GetInst("MiniUIManager"):OpenUI("main_invite", "miniui/miniworld/userInfoInteract", "main_inviteAutoGen", {disableOperateUI = true})
      end
    end
  end
end

function CliearGamePopUps()
  g_PopUpsData.msg = {}
  g_PopUpsData.curIndex = 0
  g_PopUpsData.showTime = 12
  g_PopUpsData.curOffsetY = 0
  if getglobal("GamePopUpsFrame"):IsShown() then
    getglobal("GamePopUpsFrame"):Hide()
  end
end

function UpdateGamePopUpsFrame()
  if GetClientInfo():getGameData("popups") == 0 then
    return
  end
  g_PopUpsData.curOffsetY = 0
  g_PopUpsData.showTime = 12
  getglobal("GamePopUpsFrame"):SetPoint("bottom", "$parent", "top", 0, 0)
  local msgInfo = g_PopUpsData.msg[g_PopUpsData.curIndex]
  print(" UpdateGamePopUpsFrame ", msgInfo)
  if msgInfo then
    if msgInfo.type == "InviteJoinRoom" then
      getglobal("GamePopUpsFrameIcon"):Show()
      getglobal("GamePopUpsFrameNum"):Show()
      getglobal("GamePopUpsFrameNum2"):Show()
      getglobal("GamePopUpsFrameContent"):Show()
      getglobal("GamePopUpsFrameCancelBtn"):Show()
      getglobal("GamePopUpsFrameOkBtn"):Show()
      getglobal("GamePopUpsFrameHookBtn"):Show()
      getglobal("GamePopUpsFrameTipMsg"):Hide()
      getglobal("GamePopUpsFrameCheckBtn"):Hide()
      local data = msgInfo.data
      local headName = "GamePopUpsFrameHead"
      local fridData = GetFriendDataByUin(data.uin, true)
      if fridData then
        HeadCtrl:SetPlayerHeadByUin(headName, fridData.uin, fridData.headmodel, fridData.headskin)
        if fridData.headurl and fridData.headurl ~= "" then
          HeadCtrl:DownloadCustomHeader(fridData.headurl, getglobal(headName))
        else
          HeadCtrl:SetPlayerHeadByUin(headName, fridData.uin, fridData.headmodel, fridData.headskin, fridData.HasAvatar)
        end
        HeadFrameCtrl:SetPlayerheadFrameName("GamePopUpsFrameHeadFrame", fridData.headframe)
        if fridData.headframe and 0 < fridData.headframe then
          changeHeadFrameTxtPic(fridData.headframe, "GamePopUpsFrameHeadBkg")
        else
          changeHeadFrameTxtPic(1, "GamePopUpsFrameHeadBkg")
        end
        getglobal("GamePopUpsFrameTitle"):SetText(fridData.name)
        getglobal("GamePopUpsFrameContent"):SetText(GetS(1323, data.RoomName))
        getglobal("GamePopUpsFrameNum2"):SetText("/" .. data.PlayerMaxNum)
        if fridData.ingame_exdata and fridData.ingame_exdata.canJoin == false then
          getglobal("GamePopUpsFrameOkBtn"):SetGray(true)
        else
          getglobal("GamePopUpsFrameOkBtn"):SetGray(false)
        end
        local maxNum = data.PlayerMaxNum
        local curNum = data.PlayerNum or 0
        if curNum == 0 then
          local roomLocked = GetRoomLocked(fridData.ingame_exdata and fridData.ingame_exdata.roomID or -1)
          if roomLocked and 0 < #roomLocked then
            local uinlist = utils.split(roomLocked.uinlist, ",")
            curNum = #uinlist
          end
          if curNum == 0 then
            curNum = 1
          end
        end
        local PlayerCurNum = getglobal("GamePopUpsFrameNum")
        if maxNum == curNum then
          PlayerCurNum:SetTextColor(255, 0, 0)
          PlayerCurNum:SetText(curNum)
        else
          local roomLocked = GetRoomLocked(fridData.ingame_exdata and fridData.ingame_exdata.roomID or -1)
          if roomLocked and roomLocked.uinlist ~= nil then
            local uinlist = utils.split(roomLocked.uinlist, ",")
            curNum = #uinlist
          end
          if curNum == maxNum then
            PlayerCurNum:SetTextColor(255, 0, 0)
          else
            PlayerCurNum:SetTextColor(1, 194, 16)
          end
          PlayerCurNum:SetText(curNum)
        end
      else
        HeadCtrl:SetPlayerHead(headName, 2, 2)
        getglobal("GamePopUpsFrameTitle"):SetText(data.InviterName)
        getglobal("GamePopUpsFrameContent"):SetText(GetS(1323, data.RoomName))
        getglobal("GamePopUpsFrameNum"):SetTextColor(1, 194, 16)
        getglobal("GamePopUpsFrameNum"):SetText(data.PlayerNum)
      end
    elseif msgInfo.type == "GroupRentInvite" then
      getglobal("GamePopUpsFrameIcon"):Hide()
      getglobal("GamePopUpsFrameNum"):Hide()
      getglobal("GamePopUpsFrameNum2"):Hide()
      getglobal("GamePopUpsFrameContent"):Hide()
      getglobal("GamePopUpsFrameCancelBtn"):Hide()
      getglobal("GamePopUpsFrameOkBtn"):Hide()
      getglobal("GamePopUpsFrameHookBtn"):Hide()
      getglobal("GamePopUpsFrameTipMsg"):Show()
      getglobal("GamePopUpsFrameCheckBtn"):Show()
      local data = msgInfo.data
      local headName = "GamePopUpsFrameHead"
      local fridData = GetFriendDataByUin(data.uin, true)
      if fridData then
        HeadCtrl:SetPlayerHeadByUin(headName, fridData.uin, fridData.headmodel, fridData.headskin)
        if fridData.headurl and fridData.headurl ~= "" then
          HeadCtrl:SetPlayerHead(headName, 1, fridData.headurl)
        else
          HeadCtrl:SetPlayerHeadByUin(headName, fridData.uin, fridData.headmodel, fridData.headskin, fridData.HasAvatar)
        end
        HeadFrameCtrl:SetPlayerheadFrameName("GamePopUpsFrameHeadFrame", fridData.headframe)
        if fridData.headframe and 0 < fridData.headframe then
          changeHeadFrameTxtPic(fridData.headframe, "GamePopUpsFrameHeadBkg")
        else
          changeHeadFrameTxtPic(1, "GamePopUpsFrameHeadBkg")
        end
        getglobal("GamePopUpsFrameTitle"):SetText(fridData.name)
        getglobal("GamePopUpsFrameTipMsg"):SetText(tostring(msgInfo.data.tipMsg or ""))
      else
        getglobal("GamePopUpsFrameHead"):SetTexture("items/hand.png")
        changeHeadFrameTxtPic(1, "GamePopUpsFrameHeadBkg")
        getglobal("GamePopUpsFrameTitle"):SetText("")
        getglobal("GamePopUpsFrameTipMsg"):SetText("")
      end
    end
  end
  if not getglobal("GamePopUpsFrame"):IsShown() then
    getglobal("GamePopUpsFrameHookBtnTick"):Hide()
    getglobal("GamePopUpsFrame"):Show()
  end
end

function GamePopUpsFrame_OnLoad()
  this:setUpdateTime(0.05)
end

function GamePopUpsFrame_OnShow()
  standReportEvent(28, "MINI_POPUP_FRIENDSINVITE_1", "popup", "view", {
    cid = g_PopUpsData.msg[g_PopUpsData.curIndex].data.WorldID or 0,
    standby3 = g_PopUpsData.msg[g_PopUpsData.curIndex].data.uin
  })
end

function GamePopUpsFrame_OnUpdate()
  local maxOffsetY = 200
  if maxOffsetY > g_PopUpsData.curOffsetY then
    g_PopUpsData.curOffsetY = g_PopUpsData.curOffsetY + 20
    g_PopUpsData.curOffsetY = maxOffsetY < g_PopUpsData.curOffsetY and maxOffsetY or g_PopUpsData.curOffsetY
    getglobal("GamePopUpsFrame"):SetPoint("bottom", "$parent", "top", 0, g_PopUpsData.curOffsetY)
  end
  g_PopUpsData.showTime = g_PopUpsData.showTime - arg1
  if 0 > g_PopUpsData.showTime then
    NextPopUps()
  end
end

function GamePopUpsFrameCancelBtn_OnClick()
  local isHomeLandInviteJoinRoom = false
  local msgInfo = g_PopUpsData.msg[g_PopUpsData.curIndex]
  if msgInfo then
    if msgInfo.type == "InviteJoinRoom" then
      local data = msgInfo.data
      local showType = friendservice.MSG_SHOW_TYPE and friendservice.MSG_SHOW_TYPE.except_self or 1
      ReqSendChatMessage(AccountManager:getUin(), data.uin, "$stringdef_" .. 1325, showType, true)
    end
    local data = msgInfo.data
    if data then
      local uin = data.RoomUin
      local homeWorldId = gFunc_GetHomeGardenWorldIDByUin(uin)
      local worldID = data.WorldID or 1
      isHomeLandInviteJoinRoom = homeWorldId == worldID
    end
  end
  GamePopUpsFrame_NotNotifySet()
  NextPopUps(isHomeLandInviteJoinRoom)
  GamePopUpsFrame_StandReportSingleEvent("MINI_POPUP_FRIENDSINVITE_1", "Reject", "click")
end

function GamePopUpsFrameCheckBtn_OnClick()
  GotoDownloadNewVersionGame()
  NextPopUps()
end

function GamePopUpsFrameOkBtn_OnClick()
  local msgInfo = g_PopUpsData.msg[g_PopUpsData.curIndex]
  local cid = "0"
  local standby1 = "0"
  if msgInfo then
    GetInst("ReportPathMgr"):SetInviteUin(msgInfo.data.uin)
    if msgInfo.type == "InviteJoinRoom" then
      local data = msgInfo.data
      local worldID = data.WorldID or 0
      local standby1_ = data.Standby1 or 0
      cid = tostring(worldID)
      standby1 = tostring(standby1_)
    end
    local fridData = GetFriendDataByUin(msgInfo.data.uin, true)
    if fridData and fridData.ingame_exdata and not fridData.ingame_exdata.canJoin then
      if tonumber(fridData.ingame_exdata.curPlayer) == tonumber(fridData.ingame_exdata.maxPlayerNum) then
        ShowGameTips(GetS(55134))
      else
        ShowGameTips(GetS(55136))
      end
      return
    end
    if msgInfo.data and msgInfo.data.RoomName then
      RoomInteractiveData.curInRoomName = msgInfo.data.RoomName
    end
  end
  GamePopUpsFrame_StandReportSingleEvent("MINI_POPUP_FRIENDSINVITE_1", "Accept", "click", {
    cid = cid,
    standby3 = msgInfo.data.uin,
    standby4 = GetCloudServerZone()
  })
  InsertStandReportGameJoinParamArg({
    sceneid = "28",
    cardid = "MINI_POPUP_FRIENDSINVITE_1",
    compid = "Accept",
    cid = cid,
    standby1 = standby1,
    standby4 = GetCloudServerZone()
  })
  local checker_uin = AccountManager:getUin()
  if IsUserOuterChecker(checker_uin) and not DeveloperAdCheckerUser(checker_uin) then
    ShowGameTips(GetS(100300), 3)
    tryReport_JoinByInvite_fail({errorCode = 100300})
    standReportEvent(28, "MINI_POPUP_FRIENDSINVITE_1", "room_invite_error", "active", {
      standby3 = "Check: " .. GetS(100300)
    })
    return
  end
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    tryReport_JoinByInvite_fail({errorCode = 26045})
    standReportEvent(28, "MINI_POPUP_FRIENDSINVITE_1", "room_invite_error", "active", {
      standby3 = "teamupSer: " .. GetS(26045)
    })
    return
  end
  local isEnterGame = false
  local msgInfo = g_PopUpsData.msg[g_PopUpsData.curIndex]
  if msgInfo and msgInfo.type == "InviteJoinRoom" then
    local data = msgInfo.data
    local uin = data.RoomUin
    local roomVer = data.RoomVer
    local pw = data.Password
    local room_id = data.RoomId or -1
    local worldID = data.WorldID or 1
    local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
    local roomVer = math.floor(roomVer / 256)
    if data.RoomType == "Onekey_Rent_Room" then
      room_id = -2
    end
    if myVer ~= roomVer then
      if myVer < roomVer then
        ShowUploadVersionMsg()
      end
      tryReport_JoinByInvite_fail({errorCode = 572})
      standReportEvent(28, "MINI_POPUP_FRIENDSINVITE_1", "room_invite_error", "active", {
        standby3 = "roomVer: " .. GetS(572)
      })
      return
    end
    local homeWorldId = gFunc_GetHomeGardenWorldIDByUin(uin)
    if ClientCurGame and ClientCurGame:isInGame() and homeWorldId ~= worldID then
      ShowGameTips(GetS(1204), 3)
      tryReport_JoinByInvite_fail({errorCode = 1204})
      standReportEvent(28, "MINI_POPUP_FRIENDSINVITE_1", "room_invite_error", "active", {
        standby3 = "homeWorldId: " .. GetS(1204)
      })
      return
    end
    if room_id and 0 < room_id then
      AllRoomManager.CSExtraRoom = {
        authorUin = tonumber(uin),
        password = pw,
        csroomid = tonumber(room_id),
        clientVer = roomVer
      }
    end
    local rtb = {
      sceneid = "28",
      cardid = "MINI_POPUP_FRIENDSINVITE_1",
      compid = "Accept",
      cid = cid
    }
    if setReportParamsCache then
      setReportParamsCache("28", "MINI_POPUP_FRIENDSINVITE_1", "Accept", g_stat_game_src.friend_invite_to_join)
    end
    if RentPermitCtrl:EnterInviteRoom(uin, room_id, pw, roomVer, rtb) then
    else
      if data.GuestInCollaborationMode then
        local curSvrTime = AccountManager:getSvrTime()
        if curSvrTime - msgInfo.send_time > 60 then
          ShowGameTips("\232\175\165\233\130\128\232\175\183\230\182\136\230\129\175\229\183\178\232\191\135\230\156\159", 3)
          tryReport_JoinByInvite_fail({
            errorCode = "invitePastDue"
          })
          return
        end
        local addTime = GetAddFriendTime(uin)
        if not IsMyFriend(uin) or not addTime then
          MessageBox(4, GetS(25822))
          return
        end
        local day = 7
        if ns_version and ns_version.mapRoomInviteFriend and ns_version.mapRoomInviteFriend.day then
          day = ns_version.mapRoomInviteFriend.day
        end
        print("GamePopUpsFrameOkBtn_OnClick curSvrTime=", curSvrTime, ", addTime=", addTime)
        local timeDay = math.floor((curSvrTime - addTime) / 86400)
        if timeDay < 1 then
          timeDay = 1
        end
        if day > timeDay then
          local msg = GetS(25827, day, timeDay)
          MessageBox(4, msg)
          return
        end
      end
      if homeWorldId == worldID then
        EnterFriendHomeMap(uin, pw)
      else
        ShowLoadLoopFrame3(true, "file:tips -- func:GamePopUpsFrameOkBtn_OnClick")
        ShowGameTips(GetS(1205), 3)
        t_autojump_service.play_together.worldId = worldID
        t_autojump_service.play_together.GuestInCollaborationModeArr[worldID] = data.GuestInCollaborationMode
        t_autojump_service.play_together.anchorUin = uin
        t_autojump_service.play_together.password = pw
        t_autojump_service.play_together.type = "inviteroom"
        t_autojump_service.play_together.LoginRoomServer()
      end
    end
    friendservice.myfriendsUnreadUinSet[data.uin] = nil
    UpdateRedTags()
    isEnterGame = true
    RoomInteractiveData.curRoomPW = pw
  end
  GamePopUpsFrame_NotNotifySet()
  NextPopUps(isEnterGame)
end

function GamePopUpsFrameHookBtn_OnClick()
  local tick = getglobal("GamePopUpsFrameHookBtnTick")
  if tick:IsShown() then
    tick:Hide()
  else
    tick:Show()
  end
  GamePopUpsFrame_StandReportSingleEvent("MINI_POPUP_FRIENDSINVITE_1", "NoShow", "click")
end

function GamePopUpsFrame_NotNotifySet()
  print("GamePopUpsFrame_NotNotifySet:")
  local tick = getglobal("GamePopUpsFrameHookBtnTick")
  if tick:IsShown() then
    g_PopUpsData.notNotify_startTime = os.time()
  else
    g_PopUpsData.notNotify_startTime = 0
  end
  getglobal("GamePopUpsFrameHookBtnTick"):Hide()
end

function NextPopUps(isEnterGame)
  getglobal("GamePopUpsFrame"):Hide()
  if g_PopUpsData.curIndex == #g_PopUpsData.msg then
    g_PopUpsData.curIndex = 0
    g_PopUpsData.msg = {}
  elseif isEnterGame then
    g_PopUpsData.curIndex = g_PopUpsData.curIndex + 1
  elseif not ClientCurGame:isInGame() then
    g_PopUpsData.curIndex = g_PopUpsData.curIndex + 1
    UpdateGamePopUpsFrame()
  end
end

_G.g_CommonInviteData = {
  showTime = 12,
  msg = {},
  roomInivite_notNotify_startTime = 0,
  homelandInvite_notNotify_startTime = 0,
  teamInvite_notNotify_startTime = 0,
  applyFriend_notNotify_startTime = 0
}

function CommonInvite_ParseExtendMsg(msgData)
  if GetIWorldConfig():getGameData("popups") == 0 then
    return
  end
  local url_decode_jsonStr = ns_http.func.url_decode(msgData.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local t_extend = JSON:decode(base64_decode_jsonStr)
  if t_extend.Type == "InviteJoinRoom" or t_extend.Type == "InviteJoinRoomA" then
    if 0 < g_CommonInviteData.roomInivite_notNotify_startTime and getServerTime() - g_CommonInviteData.roomInivite_notNotify_startTime < 300 then
      return
    end
  elseif t_extend.Type == "InviteJoinHomeland" and 0 < g_CommonInviteData.homelandInvite_notNotify_startTime and 300 > getServerTime() - g_CommonInviteData.homelandInvite_notNotify_startTime then
    return
  end
  if t_extend and (t_extend.Type == "InviteJoinRoom" or t_extend.Type == "InviteJoinRoomA" or t_extend.Type == "InviteJoinHomeland") then
    if ClientCurGame and ClientCurGame:isInGame() and CurWorld:isGameMakerMode() then
      return
    end
    if GetInst("MiniUIManager"):IsShown("TeamupMain") then
      return
    end
    t_extend.InviterName = DefMgr:filterString(t_extend.InviterName)
    t_extend.uin = msgData.uin
    if t_extend.Type == "InviteJoinRoom" or t_extend.Type == "InviteJoinRoomA" then
      table.insert(g_CommonInviteData.msg, {
        type = "InviteJoinRoom",
        data = t_extend
      })
    elseif t_extend.Type == "InviteJoinHomeland" then
      table.insert(g_CommonInviteData.msg, {
        type = "InviteJoinHomeland",
        data = t_extend
      })
    end
    if not GetInst("MiniUIManager"):IsShown("common_invite") then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_miniwork",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/common"
      })
      GetInst("MiniUIManager"):OpenUI("common_invite", "miniui/miniworld/common_invite", "common_inviteAutoGen")
    end
  end
end

function CommonInviteFrame_RoomInvite(msg)
  if IsUserOuterChecker(AccountManager:getUin()) and not DeveloperAdCheckerUser(AccountManager:getUin()) then
    ShowGameTips(GetS(100300), 3)
    return
  end
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  local data = msg.data
  local uin = data.RoomUin
  local roomVer = data.RoomVer
  local pw = data.Password
  local room_id = data.RoomId or -1
  local worldID = data.WorldID or 1
  local myVer = math.floor(GetClientInfo():clientVersion() / 256)
  local roomVer = math.floor(roomVer / 256)
  local playerNum = data.PlayerNum or 0
  local playerMaxNum = data.PlayerMaxNum or 0
  local bolSettlement = data.bolSettlement or 0
  local bolJoinWhenPlaying = data.bolJoinWhenPlaying or 1
  if data.RoomType == "Onekey_Rent_Room" then
    room_id = -2
  end
  local diffResult = FriendMgr:DiffTwoVersionFunc(myVer, roomVer)
  if diffResult ~= 0 then
    ShowGameTips(GetS(diffResult), 3)
    return
  end
  if bolJoinWhenPlaying == 0 then
    ShowGameTips(GetS(111355), 3)
    return
  end
  if bolSettlement == 1 then
    ShowGameTips(GetS(111354), 3)
    return
  end
  if 0 < playerMaxNum and playerNum == playerMaxNum then
    ShowGameTips(GetS(111353), 3)
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(1204), 3)
    return
  end
  local traceId = "friend#accept"
  InsertStandReportGameJoinParamArg({
    sceneid = 2801,
    cardid = "INVITE_POP_UP",
    compid = "Accept",
    cid = worldID,
    trace_id = traceId
  })
  ReportTraceidMgr:setTraceid("")
  GetInst("ReportGameDataManager"):NewGameJoinParam(2801, "INVITE_POP_UP", "Accept", traceId)
  GetInst("ReportGameDataManager"):SetCId(worldID)
  GetInst("ReportGameDataManager"):ReSetStandEnterRoomSceneID()
  if room_id and 0 < room_id then
    AllRoomManager.CSExtraRoom = {
      authorUin = tonumber(uin),
      password = pw,
      csroomid = tonumber(room_id),
      clientVer = roomVer
    }
  end
  if RentPermitCtrl:EnterInviteRoom(uin, room_id, pw, roomVer, {}) then
  else
    if data.GuestInCollaborationMode then
      local curSvrTime = AccountManager:getSvrTime()
      local addTime = GetAddFriendTime(uin)
      if not IsMyFriend(uin) or not addTime then
        MessageBox(4, GetS(25822))
        return
      end
      local day = 7
      if ns_version and ns_version.mapRoomInviteFriend and ns_version.mapRoomInviteFriend.day then
        day = ns_version.mapRoomInviteFriend.day
      end
      local timeDay = math.floor((curSvrTime - addTime) / 86400)
      if timeDay < 1 then
        timeDay = 1
      end
      if day > timeDay then
        local msg = GetS(25827, day, timeDay)
        MessageBox(4, msg)
        return
      end
    end
    ShowLoadLoopFrame3(true, "file:tips -- func:CommonInviteFrame_RoomInvite")
    ShowGameTips(GetS(1205), 3)
    t_autojump_service.play_together.worldId = worldID
    t_autojump_service.play_together.GuestInCollaborationModeArr[worldID] = data.GuestInCollaborationMode
    t_autojump_service.play_together.anchorUin = uin
    t_autojump_service.play_together.password = pw
    t_autojump_service.play_together.type = "inviteroom"
    t_autojump_service.play_together.LoginRoomServer()
  end
  friendservice.myfriendsUnreadUinSet[data.uin] = nil
  UpdateRedTags()
  RoomInteractiveData.curRoomPW = pw
  if getglobal("Shop"):IsShown() then
    GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
  end
end

function setAttribTips(frameName)
  local t_title = {
    TransferFrameMainInfoTipsTitleName = GetS(21528),
    TransferFrameMainInfoVisualSwitchTitleName = GetS(21529),
    TransferRuleSetFrameBoxSwitch1NameName = GetS(21530),
    TransferRuleSetFrameBoxSwitch2NameName = GetS(21531),
    TransferRuleSetFrameBoxSwitch4NameName = GetS(21532),
    PhysxSingleEditorSwitch1NameTitle = GetS(11505),
    PhysxSingleEditorOption1NameTitle = GetS(11507),
    PhysxSingleEditorSlider1NameTitle = GetS(11509),
    PhysxSingleEditorSlider2NameTitle = GetS(11511),
    PhysxSingleEditorSlider3NameTitle = GetS(11513),
    PhysxSingleEditorSwitch2NameTitle = GetS(11515),
    PhysxMaterialOptionSelectNameTitle = GetS(11519),
    PhysxMatSlider1NameTitle = GetS(11526),
    PhysxMatSlider2NameTitle = GetS(11528),
    PhysxMatSlider3NameTitle = GetS(11530),
    PackSingleEditorSlider1NameTitle = GetS(21804),
    PackSingleEditorSwitch1NameTitle = GetS(21805),
    PetExploreContentSkillTip = GetS(41634)
  }
  local tipsFrame = "AttribTipsFrame"
  local Bkg = getglobal(tipsFrame .. "Bkg")
  local Content = getglobal(tipsFrame .. "Content")
  local t_Arrow = {w = 28, h = 43}
  local t_Bkg = {w = 270, h = 100}
  if frameName == "PhysxSingleEditorSwitch1NameTitle" then
    getglobal(tipsFrame):SetPoint("bottom", frameName, "top", 0, 0)
  else
    getglobal(tipsFrame):SetPoint("left", frameName, "right", 0, 0)
  end
  Content:SetHeight(t_Bkg.h - 20)
  Bkg:SetWidth(t_Bkg.w)
  Bkg:SetHeight(t_Bkg.h)
  Content:SetText(t_title[frameName], 255, 255, 255)
  local lineNum = Content:GetViewLines()
  local height = Content:GetTotalHeight()
  local width = Content:getLineRealWidth(1)
  for i = 0, lineNum - 1 do
    local temp = Content:getLineRealWidth(i)
    if width < temp then
      width = temp
    end
  end
  local ratio = height / t_Bkg.h <= 1 and height / t_Bkg.h or 1
  Content:SetHeight(height)
  Bkg:SetWidth(width + 14)
  Bkg:SetHeight(height + 20)
end

function PhysicsPartTipsFrame_OnLoad(...)
  this:setUpdateTime(0.5)
  PhysicsPartTipsFrame_AddGameEvent()
end

function PhysicsPartTipsFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PhysicsInoutNotify, function(context)
    NewEventBridgeOldEvent(GameEventType.PhysicsInoutNotify, context)
    arg1 = GameEventType.PhysicsInoutNotify
    PhysicsPartTipsFrame_OnEvent()
  end)
end

function PhysicsPartTipsFrame_OnEvent(...)
  if arg1 == "GE_PHYSICS_INOUT_NOTIFY" then
    local ge = GameEventQue:getCurEvent()
    if ge.body.gameevent.result == 1 then
      isShowPhysicsPart = true
    elseif ge.body.gameevent.result == 0 then
      isShowPhysicsPart = false
    end
  end
end

local UpdatePhysicsPartTips_flag = true

function setPhysicsPartTipsInfo()
  local PartsTipsFrame = getglobal("PhysicsPartTipsFrame")
  local typeIcon = getglobal("PhysicsPartTipsFrameTypeIcon")
  local partDef = DefMgr:getPhysicsPartsDef(tipsItemId)
  if not partDef then
    return
  end
  local BlockNum = partDef.BlockNum
  local majorType = partDef.PartsType
  local pPartsTypeDef = DefMgr:getPhysicsPartsTypeDef(majorType, 0)
  local PartsTypeDef = DefMgr:getPhysicsPartsTypeDefWithPartsId(tipsItemId)
  if not PartsTypeDef or not pPartsTypeDef then
    return false
  end
  local name = GetS(pPartsTypeDef.iStringId)
  local uv = pPartsTypeDef.sPicUrl
  if PartsTypeDef.iSubType ~= 0 then
    name = name .. "\194\183" .. GetS(PartsTypeDef.iStringId)
    uv = PartsTypeDef.sPicUrl and PartsTypeDef.sPicUrl or uv
  end
  local hp = tostring(partDef.Life)
  local power = tostring(partDef.UsePower)
  local mass = 0
  local PhysicsActorDef = PhysicsActorCsv:get(tipsItemId)
  if PhysicsActorDef then
    mass = tostring(PhysicsActorDef.Mass * BlockNum * _G.vehicle_config.mass_display_ratio)
  end
  if uv ~= "" then
    local uvList = split(uv, "/")
    typeIcon:SetTextureHuiresXml("ui/mobile/texture2/" .. uvList[1] .. ".xml")
    typeIcon:SetTexUV(uvList[2])
    getglobal("PhysicsPartTipsFrameTypeIconBkg"):Show()
    typeIcon:Show()
  else
    typeIcon:Hide()
    getglobal("PhysicsPartTipsFrameTypeIconBkg"):Hide()
  end
  getglobal("PhysicsPartTipsFrameTypeDesc"):SetText(name)
  getglobal("PhysicsPartTipsFrameHp"):SetText(hp)
  getglobal("PhysicsPartTipsFramePower"):SetText(power)
  getglobal("PhysicsPartTipsFrameMass"):SetText(mass .. GetS(12016))
  if not PartsTipsFrame:IsShown() then
    PartsTipsFrame:Show()
  end
  return true
end

function PhysicsPartTipsFrame_OnUpdate(...)
  if UpdatePhysicsPartTips_flag then
    setPhysicsPartTipsPos(getglobal("MItemTipsFrame"), getglobal("PhysicsPartTipsFrame"))
    UpdatePhysicsPartTips_flag = false
  end
end

function setPhysicsPartTipsPos(baseFrame, tipsFrame)
  local baseTop = baseFrame:GetTop()
  local baseBottom = baseFrame:GetBottom()
  local baseLeft = baseFrame:GetLeft()
  local baseRight = baseFrame:GetRight()
  local height = tipsFrame:GetRealHeight()
  local width = tipsFrame:GetRealWidth()
  local screenWidth = GetScreenWidth()
  local screenHeight = GetScreenHeight()
  local horizontal = true
  local vertical = true
  if width <= screenWidth - baseRight then
    horizontal = true
  else
    horizontal = false
  end
  if height <= screenHeight - baseTop then
    vertical = true
  else
    vertical = false
  end
  if horizontal then
    if vertical then
      tipsFrame:SetPoint("topleft", baseFrame:GetName(), "topright", -2, 0)
    else
      tipsFrame:SetPoint("bottomleft", baseFrame:GetName(), "bottomright", -2, 0)
    end
  elseif vertical then
    tipsFrame:SetPoint("topright", baseFrame:GetName(), "topleft", 2, 0)
  else
    tipsFrame:SetPoint("bottomright", baseFrame:GetName(), "bottomleft", 2, 0)
  end
end

function PhysicsPartTipsFrame_OnHide(...)
  if not this:IsRehide() then
    UpdatePhysicsPartTips_flag = true
  end
end

function ParamTipsFrame_OnLoad()
  this:setUpdateTime(0.05)
end

function ParamTipsFrame_OnShow()
  getglobal("ParamTipsFrame"):SetBlendAlpha(1)
  getglobal("ParamTipsFrameBkg"):SetBlendAlpha(1)
  getglobal("ParamTipsFrameTitle"):SetBlendAlpha(1)
end

local alpha = 1

function ParamTipsFrame_OnUpdate()
  displayTime = displayTime - arg1
  if displayTime <= 0 then
    alpha = alpha - 0.1
    if alpha < 0 then
      alpha = 0
    end
    getglobal("ParamTipsFrameTitle"):SetBlendAlpha(alpha)
    getglobal("ParamTipsFrameBkg"):SetBlendAlpha(alpha)
    getglobal("ParamTipsFrame"):SetBlendAlpha(alpha)
    if alpha == 0 then
      alpha = 1
      displayTime = 2
      this:Hide()
    end
  end
end

function PopParamTips(content, fontsize, time)
  displayTime = time or 2
  getglobal("ParamTipsFrame"):Show()
  getglobal("ParamTipsFrameTitle"):SetText(content)
  local width = string.len(content) * 7 + 100
  local screenWidth = GetScreenWidth()
  if width > screenWidth then
    getglobal("ParamTipsFrame"):SetWidth(screenWidth)
    getglobal("ParamTipsFrameTitle"):SetFontSize(fontsize or 24)
    getglobal("ParamTipsFrameTitle"):SetWidth(screenWidth)
  else
    getglobal("ParamTipsFrame"):SetWidth(width)
    getglobal("ParamTipsFrameTitle"):SetFontSize(fontsize or 26)
    getglobal("ParamTipsFrameTitle"):SetWidth(width)
  end
end

local t_gameHUD = {updateTime = 0.3, alpha = 1}

function ShowGameHUD(text)
  if text == nil then
    return
  end
  text = DefMgr:filterString(text)
  t_gameHUD.alpha = 1
  local textObj = getglobal("GameHUDFrameText")
  local gameHUDFrame = getglobal("GameHUDFrame")
  textObj:SetText(text)
  if not gameHUDFrame:IsShown() then
    gameHUDFrame:Show()
  else
    gameHUDFrame:Hide()
    gameHUDFrame:Show()
  end
end

function GameHUDFrame_OnLoad()
  this:setUpdateTime(t_gameHUD.updateTime)
end

function GameHUDFrame_OnShow()
  local text = getglobal(this:GetName() .. "Text")
  local bkg = getglobal("GameHUDFrameBkg")
  text:SetBlendAlpha(1)
  bkg:SetBlendAlpha(1)
end

function GameHUDFrame_OnUpdate()
  local alpha = t_gameHUD.alpha
  alpha = alpha - 0.1
  if alpha < 0 then
    alpha = 0
  end
  if 0 <= alpha then
    local text = getglobal("GameHUDFrameText")
    local bkg = getglobal("GameHUDFrameBkg")
    text:SetBlendAlpha(alpha)
    bkg:SetBlendAlpha(alpha)
    if alpha <= 0.3 then
      alpha = 1
      this:Hide()
    end
    t_gameHUD.alpha = alpha
  end
end

function OpenItemInfoFrameNoUse(itemId, num)
  local itemDef = ItemDefCsv:get(itemId)
  getglobal("NotFuncItemTipsNum"):SetText(num)
  SetItemIcon(getglobal("NotFuncItemTipsIcon"), itemId)
  getglobal("NotFuncItemTipsName"):SetText(itemDef.Name)
  getglobal("NotFuncItemTipsDesc"):SetText(itemDef.Desc)
  getglobal("NotFuncItemTips"):Show()
end

function CloseItemInfoFrameNoUse()
  getglobal("NotFuncItemTips"):Hide()
end

function ShowUploadVersionMsg(tipsStringId)
  tipsStringId = tipsStringId or 50650
  local apiId = GetClientInfo():getApiId()
  local url = GetUrlByApiid(apiId)
  if url and url ~= "" then
    MessageBox(5, GetS(tipsStringId))
    getglobal("MessageBoxFrame"):SetClientString("\229\174\162\230\136\183\231\171\175\229\141\135\231\186\167")
  else
    ShowGameTips(GetS(572), 3)
  end
end

local entrance = 1

function SetCreateRoomEntrace(crEntrance)
  entrance = crEntrance
end

function GetCreateRoomEntrace()
  return entrance
end

function ShowUploadMapMsg()
  MessageBox(5, GetS(55050))
  getglobal("MessageBoxFrame"):SetClientString("\228\184\138\228\188\160\229\156\176\229\155\190\229\136\155\229\187\186\229\164\154\228\186\186\230\136\191\233\151\180")
  getglobal("MessageBoxFrameLeftBtnName"):SetText(GetS(55051))
  local worldInfo = AccountManager:findWorldDesc(GetCurUploadMapID())
  local standby1 = ""
  if worldInfo.realowneruin == AccountManager:getUin() then
    standby1 = "1"
  else
    standby1 = "2"
  end
  standby1 = standby1 .. "1"
  local gameLabel = GetLabel2Owtype(worldInfo.worldtype)
  if gameLabel == 2 then
    standby1 = standby1 .. "1"
  elseif gameLabel == 3 then
    standby1 = standby1 .. "2"
  else
    standby1 = standby1 .. "3"
  end
  local sID, cID = GetReportInfo()
  standReportEvent(sID, cID, "Upload_open", "view", {
    cid = GetCurUploadMapID(),
    standby1 = standby1
  })
end

function ShowLoginTips(content, callback_up, callback_down)
  print("\230\137\147\229\188\128\231\153\187\229\189\149\229\188\130\229\184\184\230\143\144\231\164\186 content=", content, gDebugTraceback())
  ShowCustomLoginTips(content, nil, nil, nil, callback_up, callback_down, true, false)
end

function ShowCustomLoginTips(content, title, btnStrUp, btnStrDown, callback_up, callback_down, bSingleBtn, isCustom)
  if content == GetS(50241) and LoginService:IsLoginStatus() then
    print("[ShowCustomLoginTips]\231\153\187\229\189\149\231\138\182\230\128\129\228\184\141\229\188\185\229\135\186\232\191\135\230\156\159\230\143\144\231\164\186")
    return
  end
  isCustom = isCustom or false
  local param = {
    title = title or GetS(16138),
    content = content,
    str_up = btnStrUp,
    str_down = btnStrDown,
    callback_up = callback_up,
    callback_down = callback_down,
    bSingleBtn = bSingleBtn,
    isCustom = isCustom
  }
  GetInst("MiniUIManager"):OpenUI("main_hint", "miniui/miniworld/AccountMgr_new", "MiniUILoginTipsAutoGen", param)
end
