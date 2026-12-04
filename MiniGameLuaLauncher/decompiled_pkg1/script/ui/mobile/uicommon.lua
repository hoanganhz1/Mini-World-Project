VK_LBUTTON = 1
VK_RBUTTON = 2
NewbieWorldId = 9999999
NewbieWorldId2 = 9999901
MiniCoin_Star_Ratio = 1
MiniCoin_Bean_Ratio = 6
Max_Recycle_Get = 2
InitModelViewAngle = 0
updateLetters = 0
emptyframe = nil

function IsShowRuneOrEnchantGridEffect(gridindex, itemid)
  if ClientBackpack:getRuneNum(gridindex) > 0 then
    return true
  end
  return 0 < ClientBackpack:getGridEnchantNum(gridindex) or 0 < ItemDefCsv:get(itemid).IconEffect
end

function IsEnableYouMeVoice()
  local yume_voice_option = check_apiid_ver_conditions(ns_version.yume_voice_option)
  return yume_voice_option
end

function IsEnableYouMeVoiceForSecurity()
  local is_developer = false
  if g_DeveloperInfo == nil then
    is_developer = AccountManager and AccountManager:my_developerflag()
  else
    is_developer = true
  end
  is_developer = true
  return is_developer
end

function GetUIFrame(name, ignoreDynamicLoadFile)
  if not name then
    print("\230\142\167\228\187\182\229\144\141\228\184\186\231\169\186")
    return nil
  elseif not HasUIFrame(name) then
    if EnableDynamicLoadFile and not ignoreDynamicLoadFile then
      local path = GetInst("UIManager"):GetPath(name)
      if path then
        GameUI:ParseUIInXml(path)
        return GetUIFrame(name)
      else
        print("\229\143\150\228\184\141\229\136\176\230\142\167\228\187\182: " .. name)
        return nil
      end
    else
      return nil
    end
  elseif UIFrameMgr and UIFrameMgr:SetLayoutFrameToGlobal(name) then
    return ToGlobal_TmpVar
  else
    Log("Warning: frame '" .. tostring(name) .. "' not exist")
    if emptyframe == nil and UIFrameMgr and UIFrameMgr:SetLayoutFrameToGlobal("EmptyFrame") then
      emptyframe = ToGlobal_TmpVar
    end
    return emptyframe
  end
end

function HasUIFrame(name)
  if not UIFrameMgr then
    return false
  end
  return UIFrameMgr:FindLayoutFrame(name) ~= nil
end

local getglobal = GetUIFrame
_G.getglobal = getglobal

function IsUIFrameShown(name)
  if not HasUIFrame(name) then
    return false
  else
    local frame = _G.getglobal(name)
    if frame and frame:IsShown() then
      return true
    else
      return false
    end
  end
end

function SetNullGrid(gridName)
  local icon = getglobal(gridName .. "Icon")
  local count = getglobal(gridName .. "Count")
  local check = getglobal(gridName .. "Check")
  local durbkg = getglobal(gridName .. "DurBkg")
  local dur = getglobal(gridName .. "Duration")
  local enChantTexture1 = getglobal(icon:GetName() .. "FumoEffect1")
  local enChantTexture2 = getglobal(icon:GetName() .. "FumoEffect2")
  icon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
  count:SetText("")
  durbkg:Hide()
  dur:Hide()
  enChantTexture1:Hide()
  enChantTexture2:Hide()
  if not string.find(gridName, "EquipGrid") then
    local ban = getglobal(gridName .. "Ban")
    if ban:IsShown() then
      ban:Hide()
    end
  end
  if check:IsShown() then
    check:Hide()
  end
end

function UpdateGridContent(iconbtn, numtext, durbkg, dur, grid_index, maxDuration)
  local enChantTexture1, enChantTexture2
  if HasUIFrame(iconbtn:GetName() .. "FumoEffect1") then
    enChantTexture1 = getglobal(iconbtn:GetName() .. "FumoEffect1")
  end
  if HasUIFrame(iconbtn:GetName() .. "FumoEffect2") then
    enChantTexture2 = getglobal(iconbtn:GetName() .. "FumoEffect2")
  end
  local itemid = ClientBackpack:getGridItem(grid_index)
  if itemid == 0 then
    iconbtn:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
    numtext:SetText("")
    durbkg:Hide()
    dur:Hide()
    if enChantTexture1 then
      enChantTexture1:Hide()
    end
    if enChantTexture2 then
      enChantTexture2:Hide()
    end
    return
  end
  if itemid == ITEM_LETTERS and 0 <= grid_index and 0 < string.len(ClientBackpack:getGridUserdataStr(grid_index)) then
    itemid = ITEM_LETTERS_USED
  end
  SetItemIcon(iconbtn, itemid, ClientBackpack:getGridUserdataStr(grid_index))
  if IsShowRuneOrEnchantGridEffect(grid_index, itemid) then
    iconbtn:setMask("particles/texture/item_light.png")
    iconbtn:SetMaskColor(ClientBackpack:getGridEnchantColor(grid_index))
    if enChantTexture1 then
      enChantTexture1:Show()
    end
    iconbtn:SetOverlay(true)
  else
    if enChantTexture1 then
      enChantTexture1:Hide()
    end
    iconbtn:SetOverlay(false)
  end
  local count = ClientBackpack:getGridNum(grid_index)
  if 1 < count then
    numtext:SetText(count)
  else
    numtext:SetText("")
  end
  local fullWidth
  if string.find(iconbtn:GetParent(), "MousePickItem") ~= nil then
    fullWidth = 50
    if GetClientInfo():isMobile() then
      fullWidth = 73
    end
  else
    fullWidth = getglobal(iconbtn:GetParent()):GetWidth() * 0.9
  end
  local maxdurVal = 0
  if IsInHomeLandMap and IsInHomeLandMap() then
    if maxDuration then
      maxdurVal = maxDuration
    end
  else
    maxdurVal = ClientBackpack:getGridMaxDuration(grid_index)
  end
  if 0 < maxdurVal then
    local durVal = ClientBackpack:getGridDuration(grid_index)
    if durVal < 0 then
      durVal = 0
    end
    durVal = durVal / maxdurVal
    if 1 < durVal then
      durVal = 1
    end
    durbkg:SetWidth(fullWidth)
    durbkg:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
    durbkg:SetTexUV("img_progress_bar_du_dark.png")
    if grid_index == ENCHANT_START_INDEX + 1 then
      dur:SetWidth(0.71 * fullWidth * durVal)
    elseif grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 1000 then
      dur:SetWidth(fullWidth * durVal)
    else
      dur:SetWidth(fullWidth * durVal)
    end
    if 0.8 < durVal then
      dur:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      dur:SetTexUV("img_progress_bar_du_green.png")
    elseif 0.6 < durVal then
      dur:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      dur:SetTexUV("img_progress_bar_du_darkgreen.png")
    elseif 0.4 < durVal then
      dur:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      dur:SetTexUV("img_progress_bar_du_brown.png")
    elseif 0.2 < durVal then
      dur:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      dur:SetTexUV("img_progress_bar_du_orange.png")
    else
      dur:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      dur:SetTexUV("img_progress_bar_du_red.png")
    end
    if durVal == 1 then
      durbkg:Hide()
      dur:Hide()
    else
      durbkg:Show()
      dur:Show()
    end
  else
    durbkg:Hide()
    dur:Hide()
  end
end

function UpdateItemIconCount(iconbtn, numtext, durbar, grid_index)
  local itemid = ClientBackpack:getGridItem(grid_index)
  local enChantTexture1 = getglobal(iconbtn:GetName() .. "FumoEffect1")
  local enChantTexture2 = getglobal(iconbtn:GetName() .. "FumoEffect2")
  if itemid == 0 then
    iconbtn:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
    numtext:SetText("")
    durbar:Hide()
    enChantTexture1:Hide()
    enChantTexture2:Hide()
    return
  end
  SetItemIcon(iconbtn, itemid, ClientBackpack:getGridUserdataStr(grid_index))
  if IsShowRuneOrEnchantGridEffect(grid_index, itemid) then
    iconbtn:setMask("particles/texture/item_light.png")
    iconbtn:SetMaskColor(ClientBackpack:getGridEnchantColor(grid_index))
    enChantTexture1:Show()
    iconbtn:SetOverlay(true)
  else
    enChantTexture1:Hide()
    iconbtn:SetOverlay(false)
  end
  count = ClientBackpack:getGridNum(grid_index)
  if count > 1 then
    numtext:SetText(count)
  else
    numtext:SetText("")
  end
  maxdur = ClientBackpack:getGridMaxDuration(grid_index)
  if 0 < maxdur then
    dur = ClientBackpack:getGridDuration(grid_index)
    if 0 > dur then
      dur = 0
    end
    dur = dur / maxdur
    durbar:SetTexUV(712, 164, dur * 59, 8)
    if grid_index == ENCHANT_START_INDEX + 1 then
      durbar:SetWidth(50 * dur)
    elseif grid_index == HORSE_EQUIP_INDEX or grid_index == HORSE_EQUIP_INDEX + 1 then
      durbar:SetWidth(112 * dur)
    else
      durbar:SetWidth(72 * dur)
    end
    if dur > 0.8 then
      durbar:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      durbar:SetTexUV("img_progress_bar_du_green.png")
    elseif dur > 0.6 then
      durbar:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      durbar:SetTexUV("img_progress_bar_du_darkgreen.png")
    elseif dur > 0.4 then
      durbar:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      durbar:SetTexUV("img_progress_bar_du_brown.png")
    elseif dur > 0.2 then
      durbar:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      durbar:SetTexUV("img_progress_bar_du_orange.png")
    else
      durbar:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      durbar:SetTexUV("img_progress_bar_du_red.png")
    end
    if dur == 1 then
      durbar:Hide()
    else
      durbar:Show()
    end
  else
    durbar:Hide()
  end
end

function UpdateCratingItemIconCountWithHomelandUnlock(iconbtn, numtext, durbar, grid_index, lack, name, desc, replaceID, unlock)
  UpdateCratingItemIconCount(iconbtn, numtext, durbar, grid_index, lack, name, desc, replaceID)
  unlock:Hide()
  local itemid = replaceID or ClientBackpack:getGridItem(grid_index)
  local itemDef = ItemDefCsv:get(itemid)
  if itemDef ~= nil and itemDef.UnlockFlag > 0 and not isItemUnlockByItemId(itemDef.ID) then
    iconbtn:SetGray(true)
    lack:Hide()
    unlock:Show()
    local proBkg = getglobal(unlock:GetName() .. "ProBkg")
    local pro = getglobal(unlock:GetName() .. "Pro")
    local lock = getglobal(unlock:GetName() .. "Lock")
    local count = getglobal(unlock:GetName() .. "Count")
    local hasNum = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
    if 0 < hasNum then
      local needNum = itemDef.ChipNum
      local radio = hasNum / needNum
      if hasNum > needNum then
        radio = 1
      end
      pro:ChangeTexUVWidth(75 * radio)
      pro:SetSize(75 * radio, 18)
      lock:Hide()
      proBkg:Show()
      pro:Show()
      local text = hasNum .. "/" .. needNum
      count:SetText(text)
    else
      proBkg:Hide()
      pro:Hide()
      lock:Show()
      count:SetText("")
    end
  end
end

function UpdateCratingItemIconCount(iconbtn, numtext, durbar, grid_index, lack, name, desc, replaceID)
  local itemid = ClientBackpack:getGridItem(grid_index)
  if replaceID and ClientBackpack:getItemCountInNormalPack(replaceID) > 0 then
    itemid = replaceID
  end
  local itemDef = ItemDefCsv:get(itemid)
  if itemid == 0 or itemDef == nil then
    iconbtn:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
    lack:Hide()
    durbar:Hide()
    if grid_index >= PRODUCT_LIST_TWO_INDEX or grid_index == 2006 or grid_index == 4009 then
      if grid_index == 2006 or grid_index == 4009 then
        desc:SetText("", 101, 116, 118)
        name:SetText("")
      end
      numtext:SetText("")
    else
      desc:SetText("")
      name:SetText("")
      numtext:SetText("")
    end
    return
  end
  SetItemIcon(iconbtn, itemid)
  local count = ClientBackpack:getGridNum(grid_index)
  local isGroup = false
  if grid_index >= MINICRAFT_START_INDEX and grid_index < MINICRAFT_START_INDEX + 6 and 0 < productSortId then
    local def = DefMgr:getCraftingDef(productSortId)
    if def and def.IsGroup then
      isGroup = true
    end
  else
    if grid_index >= CRAFT_START_INDEX and grid_index < CRAFT_START_INDEX + 6 and 0 < normalProductSortId then
      local def = DefMgr:getCraftingDef(normalProductSortId)
      if def and def.IsGroup then
        isGroup = true
      end
    else
    end
  end
  Log("UpdateCratingItemIconCount" .. grid_index .. "  group:" .. tostring(isGroup))
  local hasNum = GetItemNum2Id(itemid, isGroup)
  local enough = ClientBackpack:getGridEnough(grid_index)
  Log("UpdateCratingItemIconCount enough:" .. enough .. "  grid_index:" .. grid_index)
  local isStuff = true
  if grid_index >= PRODUCT_LIST_TWO_INDEX or grid_index == 2006 or grid_index == 4009 then
    isStuff = false
  end
  if isStuff then
    name:SetText(itemDef.Name)
    if enough == 1 then
      numtext:SetText("#c01C210" .. hasNum .. "#n/" .. count, 253, 253, 222)
      local descText = ReplaceItemIdToItemName(itemDef.GetWay)
      desc:SetText(descText)
      desc:SetTextColor(101, 116, 118)
    elseif enough == 0 then
      numtext:SetText("#c01C210" .. hasNum .. "#n/" .. count, 253, 253, 222)
      desc:SetText(GetS(3974))
      desc:SetTextColor(101, 116, 118)
    else
      numtext:SetText("#cf02011" .. hasNum .. "#n/" .. count, 253, 253, 222)
      local descText = ReplaceItemIdToItemName(itemDef.GetWay)
      desc:SetText(descText)
    end
  elseif enough == 0 then
    iconbtn:SetGray(true)
    lack:Show()
    numtext:SetText("")
  else
    iconbtn:SetGray(false)
    lack:Hide()
    numtext:SetText(count)
  end
  if grid_index == 2006 or grid_index == 4009 then
    name:SetText(itemDef.Name)
    local descText = ReplaceItemIdToItemName(itemDef.Desc)
    desc:SetText(descText, 101, 116, 118)
  end
  durbar:Hide()
end

function UpdateVirtualItemIcon(iconbtn, numtext, durbar, grid_index, num, durbkg, btn, bForceHideEffect)
  local itemid = ClientBackpack:getGridItem(grid_index)
  local enChantTexture1 = getglobal(iconbtn:GetName() .. "FumoEffect1")
  local enChantTexture2 = getglobal(iconbtn:GetName() .. "FumoEffect2")
  if itemid == 0 then
    if btn ~= nil then
      btn:SetClientID(0)
    end
    iconbtn:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
    numtext:SetText("")
    durbar:Hide()
    durbkg:Hide()
    enChantTexture1:Hide()
    enChantTexture2:Hide()
    return
  end
  if btn ~= nil then
    btn:SetClientID(itemid)
  end
  SetItemIcon(iconbtn, itemid)
  if bForceHideEffect ~= true and IsShowRuneOrEnchantGridEffect(grid_index, itemid) then
    iconbtn:setMask("particles/texture/item_light.png")
    iconbtn:SetMaskColor(ClientBackpack:getGridEnchantColor(grid_index))
    enChantTexture1:Show()
    iconbtn:SetOverlay(true)
  else
    enChantTexture1:Hide()
    iconbtn:SetOverlay(false)
  end
  if 1 < num then
    numtext:SetText(num)
  else
    numtext:SetText("")
  end
  maxdur = ClientBackpack:getGridMaxDuration(grid_index)
  if 0 < maxdur then
    durVal = ClientBackpack:getGridDuration(grid_index)
    if 0 > durVal then
      durVal = 0
    end
    durVal = durVal / maxdur
    local fullWidth = 73
    local grid_width = iconbtn:GetRealRight() - iconbtn:GetRealLeft() - 4
    durbar:SetWidth(fullWidth * durVal)
    if durVal > 0.8 then
      durbar:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      durbar:SetTexUV("img_progress_bar_du_green.png")
    elseif durVal > 0.6 then
      durbar:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      durbar:SetTexUV("img_progress_bar_du_darkgreen.png")
    elseif durVal > 0.4 then
      durbar:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      durbar:SetTexUV("img_progress_bar_du_brown.png")
    elseif durVal > 0.2 then
      durbar:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      durbar:SetTexUV("img_progress_bar_du_orange.png")
    else
      durbar:SetTextureHuiresXml("ui/mobile/texture0/operate.xml")
      durbar:SetTexUV("img_progress_bar_du_red.png")
    end
    if durVal == 1 then
      durbar:Hide()
      durbkg:Hide()
    else
      durbar:Show()
      durbkg:Show()
    end
  else
    durbar:Hide()
    durbkg:Hide()
  end
end

function BackPackAddItem(grid_index, num, priorityType)
  CurMainPlayer:lootItem(grid_index, num)
end

function OtherAddItem(from_grid, to_grid, placeNum)
  local itemId = ClientBackpack:getGridItem(to_grid)
  if 0 < itemId then
    local num = ClientBackpack:getGridNum(to_grid)
    BackPackAddItem(to_grid, num, 1)
  end
  ClientBackpack:placeItem(from_grid, to_grid, placeNum)
end

function CanUseNet()
  if GetClientInfo():isSharingOWorld() then
    ShowGameTips(GetS(8), 3)
    return false
  end
  return true
end

function GameStop()
  if ClientCurGame and ClientCurGame:isInGame() and IsRoomOwner() then
    LeaveRoomType = 3
    AccountManager:sendToClientKickInfo(3)
    SendMsgWaitTime = 0.5
  end
end

function GameDestroy()
  local uin = AccountManager:getUin()
  if GetClientInfo():GetAppId() == 15 and 1 < uin then
    local nickName = AccountManager:getNickName()
    local coinNum = AccountManager:getAccountData():getMiniCoin()
    SdkManager:setSdkRoleInfo(nickName, "exitServer", uin, coinNum)
  end
end

function GamePause()
  if ClientCurGame and ClientCurGame:isInGame() then
    if GetInst("QQMusicPlayerManager") then
      GetInst("QQMusicPlayerManager"):OnPause()
    end
    if GetInst("QQMusicTriggerManager") then
      GetInst("QQMusicTriggerManager"):OnPause()
    end
    if GetInst("MiniClubPlayerManager") then
      GetInst("MiniClubPlayerManager"):OnPause()
    end
  end
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):IsShown("NewbieMapType") then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("NewbieMapType")
    if ctrl then
      ctrl:OnPause()
    end
  end
  if GetInst("MiniUICommonShareMgr") then
    GetInst("MiniUICommonShareMgr"):shareActive()
  end
end

function GameResume()
  Log("GameResume:" .. tostring(ns_data.needRefreshMarketActivityUI))
  IsGamePause = false
  if AccountManager:isLogin() and ns_data.needRefreshMarketActivityUI then
    ns_data.needRefreshMarketActivityUI = false
    ActivityMainCtrl:RequestWelfareRewardData()
  end
  GameEventQue:postGameResume()
  if GetInst("QQMusicPlayerManager") and ClientCurGame and ClientCurGame:isInGame() then
    GetInst("QQMusicPlayerManager"):OnResume()
  end
  if GetInst("QQMusicTriggerManager") and ClientCurGame and ClientCurGame:isInGame() then
    GetInst("QQMusicTriggerManager"):OnResume()
  end
  if GetInst("MiniClubPlayerManager") and ClientCurGame and ClientCurGame:isInGame() then
    GetInst("MiniClubPlayerManager"):OnResume()
  end
  if GetInst("ActivityAddFriendsManager") then
    GetInst("ActivityAddFriendsManager"):OnResume()
  end
  if GetInst("MapShareInterface") then
    GetInst("MapShareInterface"):OnResume()
  end
  if g_community_enter_stamp and g_community_enter_stamp ~= 0 then
    local stayTime = os.time() - g_community_enter_stamp
    g_community_enter_stamp = 0
    standReportEvent("58", "MINI_COMMUNITY_CONTAINER", "Exit", "click", {
      standby1 = tostring(stayTime)
    })
  end
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("Time_limited_gift") then
    GetInst("MiniUIManager"):GetCtrl("Time_limited_gift"):CheckPermission()
  end
  if ClientCurGame and ClientCurGame:isInGame() and IsRoomClient() then
    SandboxLuaMsg.sendToHost(SANDBOX_LUAMSG_NAME.GLOBAL.MULTII_GAME_MEMBER_ON_RESUME_TOHOST, {})
  end
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):IsShown("NewbieMapType") then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("NewbieMapType")
    if ctrl then
      ctrl:OnResume()
    end
  end
  if GetInst("MiniUICommonShareMgr") then
    GetInst("MiniUICommonShareMgr"):shareFinish()
  end
  if multiGameManager and multiGameManager.AutoAdapterLobbyUI then
    multiGameManager:AutoAdapterLobbyUI()
  end
end

function IsNewbieWorld(worldId)
  if worldId == NewbieWorldId or worldId == NewbieWorldId2 then
    return true
  else
    if IsGuideMap and IsGuideMap(worldId) then
      return true
    end
    return false
  end
end

function AutoAddCurShortCutItem(itemId)
  if ShortCut_SelectedIndex < 0 then
    return
  end
  local CurId = ClientBackpack:getGridItem(ShortCut_SelectedIndex + ClientBackpack:getShortcutStartIndex())
  if CurId ~= 0 then
    return
  end
  for i = 1, 8 do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local packItemId = ClientBackpack:getGridItem(grid_index)
    if itemId == packItemId then
      CurMainPlayer:swapItem(grid_index, ShortCut_SelectedIndex + ClientBackpack:getShortcutStartIndex())
      return
    end
  end
  for i = 1, BACK_PACK_GRID_MAX do
    if i <= 30 then
      local grid_index = BACKPACK_START_INDEX + i - 1
      local packItemId = ClientBackpack:getGridItem(grid_index)
      if itemId == packItemId then
        CurMainPlayer:swapItem(grid_index, ShortCut_SelectedIndex + ClientBackpack:getShortcutStartIndex())
        return
      end
    end
  end
end

function GetItemTips(itemId, num, name)
  if num <= 0 then
    return
  end
  print("GetItemTips", itemId, num, name)
  if name == nil or name == "" then
    local itemDef = ItemDefCsv:get(itemId)
    if itemDef ~= nil then
      local text = GetS(650, itemDef.Name, num)
      UpdateTipsFrame(text, 0)
    end
  else
    local text = GetS(650, name, num)
    UpdateTipsFrame(text, 0)
  end
end

function IsWeaponSkinIcon(itemDef)
  if itemDef and itemDef.Icon and itemDef.Icon ~= "" and string.sub(itemDef.Icon, 1, 3) == "gun" then
    return true
  end
  return false
end

function SetItemSkinIcon(itemId)
  local weaponCellBg = {
    "img_icon_custom",
    "img_icon_custom_zs",
    "img_icon_custom_hs",
    "img_icon_custom_cs"
  }
  local icon = getglobal("MItemTipsFrameIcon2")
  local iconBoxBg = getglobal("MItemTipsFrameBoxTexture2")
  local iconBkg = getglobal("MItemTipsFrameBkgTexture2")
  local uin = AccountManager:getUin()
  local skinId = 0
  if icon then
    icon:Show()
  end
  if iconBkg then
    iconBkg:Show()
  end
  if iconBoxBg then
    iconBoxBg:Show()
  end
  if WeaponSkin_HelperModule then
    skinId = WeaponSkin_HelperModule:GetSkinID(AccountManager:getUin(), itemId)
    if 0 < skinId then
      local weaponDef = WeaponSkin_HelperModule:GetSkinDataById(skinId)
      if weaponDef and GetInst("ShopService") and GetInst("ShopService"):CheckSkinWeaponRes(skinId, icon) == 0 then
        local path = string.format("ui/gunicons/%d.png", weaponDef.Photo)
        if icon then
          icon:SetTexture(path)
        end
        if iconBoxBg then
          iconBoxBg:SetTextureHuiresXml("ui/mobile/texture0/shop.xml")
          if weaponCellBg[weaponDef.Level] then
            iconBoxBg:SetTexUV(weaponCellBg[weaponDef.Level])
          else
            iconBoxBg:SetTexUV(weaponCellBg[1])
          end
        end
        getglobal("MItemTipsFrameItemTypeBg"):SetPoint("topleft", "MItemTipsFrameName", "bottomleft", 40, 15)
        return
      end
    else
      if icon then
        icon:Hide()
      end
      if iconBkg then
        iconBkg:Hide()
      end
      if iconBoxBg then
        iconBoxBg:Hide()
      end
    end
  end
end

_G.OldUIItemIconCache = {}
_G.t_OldUIWaitSetItemIconInfo = {}
_G.t_OldUIWaitSetItemIconInfoCache = {}
_G.OldUIWaitSetItemIconThreadIsRuning = false

function SetItemIconInThread(icon, itemId)
  icon:SetTexture("items/unknown.png", true)
  if t_OldUIWaitSetItemIconInfoCache[icon] then
    for key, value in pairs(t_OldUIWaitSetItemIconInfo) do
      if value.icon == icon and value.itemId ~= itemId then
        table.remove(t_OldUIWaitSetItemIconInfo, key)
      end
    end
  end
  table.insert(t_OldUIWaitSetItemIconInfo, {icon = icon, itemId = itemId})
  t_OldUIWaitSetItemIconInfoCache[icon] = true
  if not OldUIWaitSetItemIconThreadIsRuning then
    threadpool:work(function()
      OldUIWaitSetItemIconThreadIsRuning = true
      local waitNum = #t_OldUIWaitSetItemIconInfo
      local genNum = 0
      while 0 < waitNum do
        local waitIcon = t_OldUIWaitSetItemIconInfo[1].icon
        if waitIcon:IsShown() then
          local u = 0
          local v = 0
          local width = 0
          local height = 0
          local r = 255
          local g = 255
          local b = 255
          local h
          h = GetItemIconMgr():getItemIcon(t_OldUIWaitSetItemIconInfo[1].itemId, u, v, width, height, r, g, b)
          if h then
            waitIcon:SetTextureHuires(h)
            waitIcon:SetTexUV(u, v, width, height)
            waitIcon:SetColor(r, g, b)
            OldUIItemIconCache[t_OldUIWaitSetItemIconInfo[1].itemId] = true
          end
          t_OldUIWaitSetItemIconInfoCache[waitIcon] = nil
          table.remove(t_OldUIWaitSetItemIconInfo, 1)
          genNum = genNum + 1
          if 10 <= genNum or waitNum == 1 then
            genNum = 0
            threadpool:wait(0.1)
          end
        else
          t_OldUIWaitSetItemIconInfoCache[waitIcon] = nil
          table.remove(t_OldUIWaitSetItemIconInfo, 1)
        end
        waitNum = #t_OldUIWaitSetItemIconInfo
      end
      OldUIWaitSetItemIconThreadIsRuning = false
    end)
  end
end

function SetItemIcon(icon, itemId, userdatastr, defaultitem, inThread)
  if itemId and type(itemId) ~= "number" then
    itemId = tonumber(itemId)
  end
  local itemDef
  local usedefault = false
  
  local function getitemdef(Id)
    if not Id or Id <= 0 then
      return nil
    end
    local def = ModEditorMgr:getBlockItemDefById(Id)
    if def == nil then
      def = ModEditorMgr:getItemDefById(Id)
    end
    if def == nil then
      def = ItemDefCsv:get(Id)
    end
    return def
  end
  
  itemDef = getitemdef(itemId)
  if itemDef == nil then
    itemDef = getitemdef(defaultitem)
    if itemDef == nil then
      if IsInHomeLandMap and IsInHomeLandMap() then
        icon:SetTexture("items/unknown.png", true)
      end
      return
    end
    usedefault = true
  end
  if itemDef then
    if itemDef.Icon == "customblock" or itemDef.Icon == "fullycustomblock" or itemDef.Icon == "importcustomblock" then
      local blockDef = ModEditorMgr:getBlockDefById(itemId)
      if blockDef == nil then
        blockDef = BlockDefCsv:get(itemId)
      end
      if blockDef then
        if itemDef.Icon == "fullycustomblock" then
          SetModelIcon(icon, blockDef.Texture2, FULLY_BLOCK_MODEL)
        elseif itemDef.Icon == "importcustomblock" then
          SetModelIcon(icon, blockDef.Texture2, IMPORT_BLOCK_MODEL)
        else
          SetModelIcon(icon, blockDef.Texture2)
        end
        return
      end
    elseif itemDef.Icon == "customitem" then
      SetModelIcon(icon, itemDef.Model, WEAPON_MODEL)
      return
    elseif itemDef.Icon == "fullycustomitem" then
      SetModelIcon(icon, itemDef.Model, FULLY_ITEM_MODEL)
      return
    elseif itemDef.Icon == "fullycustompacking" then
      SetModelIcon(icon, itemDef.Model, FULLY_PACKING_CUSTOM_MODEL)
      return
    elseif itemDef.Icon == "customegg" then
      SetModelIcon(icon, itemDef.Model, ACTOR_MODEL)
      return
    elseif itemDef.Icon == "fullycustomegg" then
      SetModelIcon(icon, itemDef.Model, FULLY_ACTOR_MODEL)
      return
    elseif itemDef.Icon == "doubleweapon" then
      SetDoubleWeaponIcon(icon, itemId)
      return
    elseif itemDef.Icon == "vehicleitem" then
      local modelname = itemDef.Model
      if userdatastr and userdatastr ~= "" then
        local posF = string.find(userdatastr, "\"filename\"")
        if posF ~= nil then
          local pos1 = string.find(userdatastr, ":", posF)
          local pos2 = string.find(userdatastr, ",", posF)
          pos1 = string.find(userdatastr, "\"", pos1)
          pos2 = string.find(userdatastr, "\"", pos1 + 1)
          local filename = string.sub(userdatastr, pos1 + 1, pos2 - 1)
          if modelname == "" and filename ~= nil and filename ~= "" then
            modelname = filename
          end
        end
      end
      SetVehicleModelIcon(icon, itemDef.ID, modelname, userdatastr, VEHICLE_MODEL)
      return
    elseif itemDef.Icon == "importcustommodel" then
      SetModelIcon(icon, itemDef.Model, IMPORT_ACTOR_MODEL)
      return
    end
  end
  if IsWeaponSkinIcon(itemDef) then
    local iconID = tonumber(string.sub(itemDef.Icon, 4)) or 0
    icon:SetTexture("ui/gunicons/" .. iconID .. ".png", true)
    return
  end
  if itemDef.ShowType == 17 then
    if itemDef.Icon ~= "" then
      icon:SetTexture(string.format("ui/acticons/%s.png", itemDef.Icon), true)
    end
    return
  end
  if itemDef and itemDef.Icon and itemDef.Icon ~= "" and string.find(itemDef.Icon, "%*") then
    itemId = tonumber(string.sub(itemDef.Icon, 2, -1)) or 0
  end
  if itemDef and itemDef.Icon and itemDef.Icon ~= "" and string.sub(itemDef.Icon, 1, 2) == "hf" then
    itemId = tonumber(string.sub(itemDef.Icon, 3)) or 0
    local texture_path = HeadFrameCtrl:getTexPath(itemId)
    icon:SetTexture(texture_path, true)
    return
  end
  if itemDef and itemDef.Icon and itemDef.Icon ~= "" and string.sub(itemDef.Icon, 1, 5) == "icona" and itemDef.InvolvedID then
    local avatarDef = ModMgr:tryGetMonsterDef(itemDef.InvolvedID)
    AvatarSetIconByID(avatarDef, icon)
    return
  end
  local actorMapDef
  if itemDef.UseScript == "MobEgg_OnUse" then
    local monsterId = g_EggToMonster[itemId]
    if monsterId == nil then
      monsterId = itemId - 10000
    end
    actorMapDef = ModMgr:tryGetMonsterDef(monsterId)
  end
  if actorMapDef then
    SetActorIcon(icon, itemId - 10000)
  else
    local itemId = usedefault and defaultitem or itemId
    repeat
      do break end -- pseudo-goto
      if not OldUIItemIconCache[itemId] then
        SetItemIconInThread(icon, itemId)
    until true
    else
      local u = 0
      local v = 0
      local width = 0
      local height = 0
      local r = 255
      local g = 255
      local b = 255
      local h
      if userdatastr and userdatastr ~= "" and IsDyeableBlockLua(itemId) then
        local defaultid = GetDefaultBlockId(itemId)
        if defaultid == -1 then
          defaultid = itemId
        end
        h = GetItemIconMgr():getItemIcon(usedefault and defaultitem or defaultid, u, v, width, height, r, g, b)
        local tempr = r
        local tempg = g
        local tempb = b
        local color = GetColorFromBlockInfo(itemId, userdatastr)
        if color ~= -1 or color ~= 0 then
          tempb = color % 256
          tempg = color / 256 % 256
          tempr = color / 65536 % 256
        end
        if h then
          icon:SetTextureHuires(h)
          icon:SetTexUV(u, v, width, height)
          icon:SetColor(tempr, tempg, tempb)
        end
      else
        h = GetItemIconMgr():getItemIcon(usedefault and defaultitem or itemId, u, v, width, height, r, g, b)
        if h then
          icon:SetTextureHuires(h)
          icon:SetTexUV(u, v, width, height)
          icon:SetColor(r, g, b)
        end
      end
    end
  end
end

function SetActorIcon(icon, monsterId)
  local def = ModEditorMgr:getMonsterDefById(monsterId) or MonsterCsv:get(monsterId)
  if def then
    local _iconId = tonumber(def.Icon) or -1
    if _iconId ~= -1 then
      local _isRideIcon = false
      if DefMgr:getHorseDef(_iconId) then
        _isRideIcon = true
      end
      if _isRideIcon and gFunc_isFileExist("ui/rideicons/" .. def.Icon .. ".png") then
        icon:SetTexture("ui/rideicons/" .. def.Icon .. ".png", true)
      else
        icon:SetTexture("ui/roleicons/" .. def.Icon .. ".png", true)
      end
    end
    if type(def.Icon) == "string" and string.sub(def.Icon, 1, 1) == "a" then
      local pluginId = string.sub(def.Icon, 2, string.len(def.Icon))
      local avatarPlugins = AvatarGetPlugins()
      local args = FrameStack.cur()
      if args.isMapMod then
        AvatarSetIconByID(def, icon)
      else
        AvatarSetIconByIDEx(pluginId, icon)
      end
    end
  end
end

function g_SetItemTexture(item_, id_)
  local itemDef = ItemDefCsv:get(id_)
  local texture_path
  if itemDef and itemDef.Icon then
    local first_ = string.sub(itemDef.Icon, 1, 1)
    if first_ == "@" then
      texture_path = "ui/rideicons/" .. string.sub(itemDef.Icon, 2) .. ".png"
    elseif first_ == "#" then
      texture_path = "ui/roleicons/" .. string.sub(itemDef.Icon, 2) .. ".png"
    elseif first_ == "h" then
      if string.sub(itemDef.Icon, 1, 2) == "hf" then
        texture_path = HeadFrameCtrl:getTexPath(tonumber(string.sub(itemDef.Icon, 3)))
      end
    elseif first_ == "$" or first_ == "[" or first_ == "<" then
      Log("call SetItemIcon =" .. id_)
      SetItemIcon(item_, id_)
    elseif IsWeaponSkinIcon(itemDef) then
      local iconID = tonumber(string.sub(itemDef.Icon, 4)) or 0
      texture_path = "ui/gunicons/" .. iconID .. ".png"
    elseif not itemDef.Icon or #itemDef.Icon == 0 then
      SetItemIcon(item_, id_)
    else
      texture_path = "items/" .. itemDef.Icon .. ".png"
    end
    if texture_path then
      if tolua.type(item_) == "miniui.GLoader" then
        item_:setIcon(texture_path)
      else
        item_:SetTexUV(0, 0, 0, 0)
        item_:SetTexture(texture_path)
      end
    end
  end
end

function Getitemdef(Id)
  if not Id or Id <= 0 then
    return nil
  end
  local def = ModEditorMgr:getBlockItemDefById(Id)
  if def == nil then
    def = ModEditorMgr:getItemDefById(Id)
  end
  if def == nil then
    def = ItemDefCsv:get(Id)
  end
  return def
end

function GetItemNum2Id(itemId, group)
  local num = 0
  if itemId == 14001 then
    num = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  else
    for i = 1, BACK_PACK_GRID_MAX do
      local grid_index = i + BACKPACK_START_INDEX - 1
      local id = ClientBackpack:getGridItem(grid_index)
      if 0 < id and id == itemId then
        num = num + ClientBackpack:getGridNum(grid_index)
      elseif group then
        local def = ItemDefCsv:get(id)
        if def and 0 < def.ItemGroup and def.ItemGroup == itemId then
          num = num + ClientBackpack:getGridNum(grid_index)
        end
      end
    end
    for i = 1, MAX_SHORTCUT do
      local grid_index = i + ClientBackpack:getShortcutStartIndex() - 1
      local id = ClientBackpack:getGridItem(grid_index)
      if 0 < id and id == itemId then
        num = num + ClientBackpack:getGridNum(grid_index)
      elseif group then
        local def = ItemDefCsv:get(id)
        if def and 0 < def.ItemGroup and def.ItemGroup == itemId then
          num = num + ClientBackpack:getGridNum(grid_index)
        end
      end
    end
  end
  return num
end

local function ConnectLostWatchAdGetAward(position_id)
  Log("local ConnectLostWatchAdGetAward position_id = " .. position_id)
  if IsAdUseNewLogic(position_id) then
    GetInst("AdService"):IsAdCanShow(position_id, function(result, ad_info)
      local adTips = getglobal("RSConnectLostFrameADTips")
      if 6 == position_id then
        adTips:SetText(GetS(4929))
      elseif 8 == position_id then
        adTips:SetText(GetS(4898))
      end
      if 0 == ad_data_new.lostConnectPosId then
        ad_data_new.lostConnectPosId = position_id
      end
      adTips:Show()
      getglobal("RSConnectLostFrameWatchADBtn"):Show()
      getglobal("RSConnectLostFrameConfirmBtn"):SetPoint("bottom", "RSConnectLostFrameChenDi", "bottom", -125, -26)
      StatisticsADNew("show", position_id, ad_info)
      if AccountManager.ad_show then
        AccountManager:ad_show(position_id)
      end
      GetInst("AdService"):Ad_Show(position_id)
    end)
  elseif t_ad_data.canShow(position_id) then
    local adTips = getglobal("RSConnectLostFrameADTips")
    if 6 == position_id then
      adTips:SetText(GetS(4929))
    elseif 8 == position_id then
      adTips:SetText(GetS(4898))
    end
    if 0 == t_ad_data.lostConnectPosId then
      t_ad_data.lostConnectPosId = position_id
    end
    adTips:Show()
    getglobal("RSConnectLostFrameWatchADBtn"):Show()
    getglobal("RSConnectLostFrameConfirmBtn"):SetPoint("bottom", "RSConnectLostFrameChenDi", "bottom", -125, -26)
    StatisticsAD("show", position_id)
    if AccountManager.ad_show then
      AccountManager:ad_show(position_id)
    end
  end
end

function QuickUpRentDebugRoomConnectLost(cause)
  if RentPermitCtrl:IsQuickUpRentDebugRoom() then
    GetInst("MessageBoxInterface"):SlgBtnBox(string.format("%s(%s)", GetS(1000156), tostring(cause)), nil, function()
      if ClientCurGame and ClientCurGame:isInGame() then
        HideAllFrame(nil, false)
        for i = 1, #t_BackMainMenuNeedHideFrame do
          local frame = getglobal(t_BackMainMenuNeedHideFrame[i])
          if frame and frame:IsShown() then
            frame:Hide()
          end
        end
        GetClientGameManagerPtr():gotoGame("MainMenuStage")
      end
    end)
    return true
  end
  return false
end

function RSConnectLost(cause, kickertype)
  gSetHideExitUIFlag(0)
  LogGameEvent("RSConnectLost cause=", cause, ",kickertype=", kickertype)
  local tb = {}
  if type(standReportGameJoinParam_universe) == "table" then
    tb = table.clone(standReportGameJoinParam_universe)
  end
  if CloudRoomEntranceCtrl.isDoCloudServerProcess then
    standReportEvent(tb.sceneid or "", tb.cardid or "", tb.compid or "", "cloud_join_failed", {standby1 = cause})
  else
    standReportEvent(tb.sceneid or "", tb.cardid or "", tb.compid or "", "game_join_failed", {standby1 = cause})
  end
  standReportGameJoinParam_universe = nil
  CloudRoomEntranceCtrl.isDoCloudServerProcess = false
  if GetInst("MiniUIGuideMgr"):GetEnterFromV3Maptype() then
    GetInst("MiniUIGuideMgr"):SetEnterFromV3Maptype(false)
  end
  if GetInst("MiniUIGuideMgr"):GetEnterFromV2Maptype() then
    GetInst("MiniUIGuideMgr"):SetEnterFromV2Maptype(false)
  end
  if GetInst("MiniUIGuideMgr"):GetEnterFromMapPopup() then
    GetInst("MiniUIGuideMgr"):SetEnterFromMapPopup(false)
  end
  Is_EnGame = false
  if ReportGame_Interrupt then
    print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>RSConnectLost close room cause:" .. cause)
    ReportGame_Interrupt({cause = cause}, "RSConnectLost")
  end
  if cause == 3 then
    ShowGameTips(GetS(4985), 3)
    CheckViewShow()
    return
  end
  getglobal("RSConnectLostFrameADTips"):Hide()
  getglobal("RSConnectLostFrameWatchADBtn"):Hide()
  getglobal("RSConnectLostFrameConfirmBtn"):SetPoint("bottom", "RSConnectLostFrameChenDi", "bottom", 0, -26)
  if getglobal("RSConnectLostFrame"):IsShown() or getglobal("NRSConnectLost"):IsShown() then
    DebugMergePrint("\230\181\139\232\175\149\229\141\149\230\156\186\230\168\161\229\188\143 RSConnectLostFrame or NRSConnectLost IsShown")
    CheckViewShow()
    return
  end
  if IsCustomGameEnd or GetRecordPkgManager():isRecordPlaying() then
    DebugMergePrint("\230\181\139\232\175\149\229\141\149\230\156\186\230\168\161\229\188\143 RSConnectLost IsCustomGameEnd")
    CheckViewShow()
    return
  end
  local showNew = false
  _G.isSocialHallReconnect = false
  if not (ClientCurGame and ClientCurGame:isInGame() and IsInHomeLandMap) or not IsInHomeLandMap() then
    if GetInst("NRSConnectLostInterface"):CheckCondition(cause, RoomInteractiveData) then
      local hostUin = ""
      local reportTb = {}
      if ClientCurGame and ClientCurGame:isInGame() then
        if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
          local roomId = GetGameInfo():GetCurrentRentRoomId()
          local room_uin = GetGameInfo():GetCurrentRentRoomUin()
          hostUin = "" .. room_uin .. "_" .. roomId
          reportTb.standby1 = "11"
        else
          hostUin = "" .. ClientCurGame:getHostUin()
          local roomDesc = AccountManager:getCurHostRoom()
          if roomDesc then
            reportTb.standby1 = 0
            if "number" == type(roomDesc.connect_mode) then
              reportTb.standby1 = roomDesc.connect_mode + 1
            end
            reportTb.standby1 = reportTb.standby1 * 10
            if roomDesc.maxplayers and roomDesc.maxplayers > 6 then
              reportTb.standby1 = reportTb.standby1 + 4
            elseif roomDesc.extraData then
              local t_extra = JSON:decode(roomDesc.extraData)
              if t_extra and t_extra.platform then
                if t_extra.platform == 1 then
                  reportTb.standby1 = reportTb.standby1 + 3
                else
                  reportTb.standby1 = reportTb.standby1 + 2
                end
              end
            end
          end
        end
        reportTb.cid = RoomInteractiveData.curMapwid
        reportTb.standby2 = hostUin
        reportTb.standby3 = cause
      end
      local param = {
        cause = cause,
        kickertype = kickertype,
        mapwid = RoomInteractiveData.curMapwid,
        curHostUin = hostUin,
        showtype = 0,
        reportTb = reportTb
      }
      showNew = true
      if ClientCurGame and ClientCurGame:isInGame() then
        DebugMergePrint("\230\181\139\232\175\149\229\141\149\230\156\186\230\168\161\229\188\143 isInGame", t_BackMainMenuNeedHideFrame)
        HideAllFrame(nil, false)
        for i = 1, #t_BackMainMenuNeedHideFrame do
          local frame = getglobal(t_BackMainMenuNeedHideFrame[i])
          if frame and frame:IsShown() then
            frame:Hide()
          end
        end
        EnterMainMenuInfo.LoginRoomServer = true
        GetClientGameManagerPtr():gotoGame("MainMenuStage")
      else
        DebugMergePrint("\230\181\139\232\175\149\229\141\149\230\156\186\230\168\161\229\188\143 isNotInGame")
        if IsUIFrameShown("LoadingFrame") and cause == 6 then
          showNew = false
        end
        LobbyFrameRoomBtn_OnClick()
      end
      if GetIsGrayedUI and GetIsGrayedUI() == true then
        if ShowMiniContent then
          ShowMiniContent()
        end
        if SetIsMiniContentEnter then
          SetIsMiniContentEnter(false)
        else
        end
      end
      SetIsRsConnect(true)
      if IsUIFrameShown("LoadingFrame") then
        gb_HideLoadingFrame()
      end
      if EnterMainMenuInfo.SocialHall then
        ShowMiniLobby()
      else
        OpenRoomFrame(nil, true)
      end
    elseif GetIsMiniWorksGotoCenter() then
      JumpToMiniWorks()
    elseif not CloudRoomEntranceCtrl.isCloudArchive then
      if RoomInteractiveData:IsSocialHallRoom() then
        ShowMiniLobby()
        PlayMainFrameUIHide()
        getglobal("GongNengFrame"):Hide()
        getglobal("PlayMainFrame"):Hide()
        _G.isSocialHallReconnect = true
      else
        OpenRoomFrame(nil, true)
      end
    end
  end
  CheckViewShow()
  SetExitReason(cause)
  local text = ""
  local msgId = 0
  DebugMergePrint("\230\181\139\232\175\149\229\141\149\230\156\186\230\168\161\229\188\143 cause=", cause)
  DebugMergePrint("\230\181\139\232\175\149\229\141\149\230\156\186\230\168\161\229\188\143 showNew=", showNew)
  if not showNew then
    if cause == 0 then
      if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
        text = GetS("134")
        msgId = 134
      elseif kickertype == 99 then
        text = GetS("9679")
        msgId = 9679
      else
        text = GetS("9686", GetS(WorldAuthorityConfig.PlayerString[kickertype]))
        msgId = 9686
      end
      ConnectLostWatchAdGetAward(8)
    elseif cause == 1 then
      text = GetS("135")
      msgId = 135
      t_ad_data.onlineRoomFailNum = t_ad_data.onlineRoomFailNum + 1
      ConnectLostWatchAdGetAward(6)
    elseif cause == 2 then
      text = GetS("136")
      msgId = 136
    elseif cause == 4 then
      text = GetS("566")
      msgId = 566
    elseif cause == 5 then
      text = GetS("1507")
      msgId = 1507
    elseif cause == 6 then
      text = GetS("8033")
      msgId = 8033
    elseif cause == 99 then
      text = GetS("137")
      msgId = 137
    elseif CloudRoomEntranceCtrl.isCloudArchive == true then
      if cause == 2000 then
        text = GetS("55187") .. "(" .. tostring(cause) .. ")"
        msgId = 55187
      else
        text = GetS("16165") .. "(" .. tostring(cause) .. ")"
        msgId = 16165
      end
    else
      text = GetS("135") .. "(" .. tostring(cause) .. ")"
      msgId = 135
    end
    if ClientCurGame and ClientCurGame:isInGame() and IsInHomeLandMap and IsInHomeLandMap() then
      getglobal("RSConnectLostFrameConfirmBtnName"):SetText(GetS("41172"))
    end
    if CloudRoomEntranceCtrl.isCloudArchive == true then
      getglobal("RSConnectLostFrameConfirmBtnName"):SetText(GetS("969"))
    end
    _G.isSocialHallReconnect = false
    if EnterMainMenuInfo.SocialHall then
      _G.isSocialHallReconnect = true
      if GetInst("MainV2Config"):isUseMainV2() then
        MainMenuStage_Enter()
      end
      getglobal("RSConnectLostFrameDesc"):SetText(GetS(55691, cause), 61, 69, 70)
      getglobal("RSConnectLostFrameConfirmBtnName"):SetText(GetS(381), 61, 69, 70)
      getglobal("RSConnectLostFrame"):SetClientUserData(0, cause)
      getglobal("RSConnectLostFrame"):Show()
    else
      getglobal("RSConnectLostFrameDesc"):SetText(text, 61, 69, 70)
      getglobal("RSConnectLostFrame"):SetClientUserData(0, cause)
      getglobal("RSConnectLostFrame"):Show()
    end
    DebugMergePrint("\230\181\139\232\175\149\229\141\149\230\156\186\230\168\161\229\188\143 msgId=", msgId)
    DebugMergePrint("\230\181\139\232\175\149\229\141\149\230\156\186\230\168\161\229\188\143 text=", text)
  else
    local text = GetS("37") .. "(" .. tostring(cause) .. ")"
    ShowGameTips(text)
    threadpool:work(function()
      threadpool:wait(0.1)
      GetMusicManager():PlayMusic("sounds/music/theme1.ogg")
    end)
  end
  if GetInst("MiniUIGuideMgr") then
    GetInst("MiniUIGuideMgr"):SkipCurGuideStep()
  end
  if GetInst("UploadMapMgr") then
    GetInst("UploadMapMgr"):StopUpdateMapTimer()
  end
  if GetInst("NewMapCommonControl") then
    GetInst("NewMapCommonControl"):StopAddupPlayTime()
  end
  SpamPreventionPresenter:requestClearSpamHistoryMessages()
  ClosePreStartGameFrame()
end

function CheckViewShow()
  MiniLog("CheckViewShow")
  for frameName, v in pairs(BaseFrameInfo) do
    if IsUIFrameShown(frameName) then
      return
    end
    if GetInst("MiniUIManager"):IsShown(frameName) then
      return
    end
  end
  if BaseFrameInfo[LastOpenLobbyBaseUI] and BaseFrameInfo[LastOpenLobbyBaseUI].showFunc then
    BaseFrameInfo[LastOpenLobbyBaseUI].showFunc()
  else
    ShowMiniLobby()
  end
end

function HideLobbyBaseView()
  for frameName, v in pairs(BaseFrameInfo) do
    if v.isLobby and IsUIFrameShown(frameName) then
      getglobal(frameName):Hide()
    end
  end
end

function getCloudRoomStandby2()
  local standby2 = 0
  if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    standby2 = 1
  end
  if RentPermitCtrl and RentPermitCtrl.GetRentRoomID then
    local roomid = RentPermitCtrl:GetRentRoomID()
    if roomid and string.len(roomid) < 36 and standby2 == 1 then
      standby2 = 2
    end
  end
  return standby2
end

function CheckExitLoadingAndGame()
  if ClientCurGame and ClientCurGame:isInGame() then
    RSConnectLost(1)
  elseif getglobal("LoadingFrame"):IsShown() then
    RSConnectLost(1)
  end
end

function MpGameLoadErrReport(errCode, errMsg)
  local rptInfo = {
    standby1 = errCode,
    standby2 = 0,
    standby3 = errMsg or "",
    standby4 = GetCloudServerZone()
  }
  SetExitReason(errCode)
  if RoomInteractiveData and RoomInteractiveData.curMapwid then
    rptInfo.cid = RoomInteractiveData.curMapwid
  end
  rptInfo.standby2 = getCloudRoomStandby2()
  if RentPermitCtrl and RentPermitCtrl.GetRentRoomID then
    local roomid = RentPermitCtrl:GetRentRoomID()
    if roomid then
      rptInfo.standby3 = rptInfo.standby3 .. " | " .. roomid
    end
  end
  standReportEvent("9921", "-", "IN_GAME", "load_room_error", rptInfo)
  ImmediateReportData()
end

function MpGameIgnoreDownloadReport(fileType, fileSize)
  local rptInfo = {
    standby1 = fileType,
    standby2 = 0,
    standby3 = fileSize
  }
  if RoomInteractiveData and RoomInteractiveData.curMapwid then
    rptInfo.cid = RoomInteractiveData.curMapwid
  end
  rptInfo.standby2 = getCloudRoomStandby2()
  standReportEvent("9921", "-", "IN_GAME", "load_ignor_download", rptInfo)
end

function RoomCheatReport(errcode)
  local rptInfo = {
    standby1 = errcode,
    standby2 = 0,
    standby4 = GetCloudServerZone()
  }
  if RoomInteractiveData and RoomInteractiveData.curMapwid then
    rptInfo.cid = RoomInteractiveData.curMapwid
  end
  rptInfo.standby2 = getCloudRoomStandby2()
  standReportEvent("9921", "-", "IN_GAME", "room_cheat_report", rptInfo)
end

function IsUseModDownloadCache()
  if ns_data and ns_data.use_mod_download_cache then
    return ns_data.use_mod_download_cache
  end
  return 0
end

function RandomUseSpecialItem(itemid)
  local t_Chest = {}
  for i = 1, 100 do
    local chestDef = DefMgr:getChestDef(itemid * 100 + i)
    if chestDef ~= nil then
      table.insert(t_Chest, chestDef)
    end
  end
  if #t_Chest <= 0 then
    return -1, 0
  else
    local chestDef
    local t_Prob = {}
    local total = 0
    for i = 1, #t_Chest do
      total = total + t_Chest[i].GroupOdds
      table.insert(t_Prob, total)
    end
    if total == 0 then
      total = 1
    end
    local randomNum = math.random(0, total - 1)
    for i = 1, #t_Prob do
      if randomNum < t_Prob[i] then
        chestDef = t_Chest[i]
        break
      end
    end
    if chestDef ~= nil then
      local t_Prob = {}
      local total = 0
      for i = 1, 10 do
        if chestDef.ItemID[i - 1] ~= 0 then
          total = total + chestDef.ItemOdds[i - 1]
          table.insert(t_Prob, {Total = total, Index = i})
        end
      end
      if total == 0 then
        total = 1
      end
      local randomNum = math.random(0, total - 1)
      local itemId = -1
      local itemNum = 0
      for i = 1, #t_Prob do
        if randomNum < t_Prob[i].Total then
          itemId = chestDef.ItemID[t_Prob[i].Index - 1]
          itemNum = chestDef.ItemNum[t_Prob[i].Index - 1]
          break
        end
      end
      return itemId, itemNum
    else
      return -1, 0
    end
  end
end

function AccountItemUse(grid_index, itemId, player)
  if 0 < itemId then
    local itemNum = 1
    if itemId == 12949 then
      local randomNum = math.random(0, 99)
      if 50 < randomNum then
        itemId = RandomGetUnlockRoleItem()
        if itemId < 0 then
          itemId, itemNum = RandomUseSpecialItem(itemId)
        end
      else
        itemId, itemNum = RandomUseSpecialItem(itemId)
      end
    elseif itemId == 12857 then
      itemId, itemNum = RandomUseSpecialItem(itemId)
    end
    if player ~= nil then
      player:useSpecialItem(grid_index, itemId, itemNum)
    else
      ShowGameTips("player is nil", 3)
    end
  end
end

local G_NoFilterEditBoxNames = {}

function ReplaceFilterString(content, editboxName)
  repeat
    if not content then
      return content
    end
    local disableCheckNumBoxName = {
      "FriendFrameTabsSearchEdit",
      "SearchFriendFrameSearchEdit",
      "CloudServerPlayerTabsSearchEdit",
      "ActivityFrameActivationCodeEdit",
      "LoginScreenFrameInputUserNameEdit",
      "Activity4399FrameEdit",
      "NickModifyFrameContentNameEdit",
      "FeedbackContextEdit",
      "PetNickModifyFrameContentNameEdit",
      "WorkSpaceInviteIDEdit"
    }
    if IsIgnoreReplace(content, {CheckMiniUrl = true}) then
      return content
    end
    
    local function isEnable(editboxName)
      for i = 1, #disableCheckNumBoxName do
        local aName = disableCheckNumBoxName[i]
        if aName == editboxName then
          return false
        end
      end
      return true
    end
    
    local function isPureNumber(content)
      local lenInByte = #tostring(content)
      local i = 1
      local numberCount = 0
      while lenInByte >= i do
        local curByte = string.byte(content, i)
        if 48 <= curByte and curByte <= 57 or curByte == 45 or curByte == 95 then
          numberCount = numberCount + 1
        end
        i = i + 1
      end
      if numberCount == lenInByte then
        return true
      else
        return false
      end
    end
    
    if not content then
      return ""
    end
    if editboxName == "GameSignEditFrameEdit" then
      GameSignEditFrameEdit_SetBeforeFilterStr(content)
    end
    if editboxName and editboxName ~= "" then
      if isEnable(editboxName) then
        if editboxName == "MiniWorksFrameSearchInputEdit" or editboxName == "ResourceShopSearchBarEdit" or editboxName == "MaterialLibSearchSearchBarEdit" then
          return content
        elseif G_NoFilterEditBoxNames[editboxName] then
          return content
        else
          return DefMgr:filterString(content)
        end
      else
        if editboxName == "ActivityFrameActivationCodeEdit" or editboxName ~= "Activity4399FrameEdit" then
        end
        do return content end
        do break end -- pseudo-goto
        if isPureNumber(content) then
          return content
        else
          return DefMgr:filterString(content)
        end
      end
    else
      return DefMgr:filterString(content)
    end
  until true
end

function RegNotFilterEditBox(name)
  if type(name) == "string" then
    G_NoFilterEditBoxNames[name] = true
  end
end

function CheckFilterString(content, isShowTips)
  local ret = false
  if DefMgr:checkFilterString(content) or FilterMgr and FilterMgr.GetFilterScore(content) then
    ret = true
    if isShowTips then
      ShowGameTips(GetS(121), 3)
    end
  end
  return ret
end

function SafeEditBoxClick(content, editboxName)
  if BackpackInputDisabled(editboxName, content) then
    return false
  end
  if PluginInputDisabled(editboxName, content) then
    return false
  end
  if DeveloperToolsInputDisabled(editboxName, content) then
    return false
  end
  if ResourceCenterInputDisabled(editboxName, content) then
    return false
  end
  if AdvancedCreationPlayInputDisabled(editboxName, content) then
    return false
  end
  return true
end

function IsRoomOwner()
  if ClientCurGame and ClientCurGame:isInGame() then
    local gameType = AccountManager:getMultiPlayer()
    if gameType == 1 or gameType == 3 then
      return true
    else
      return false
    end
  else
    return false
  end
end

function IsRoomClient()
  if ClientCurGame and ClientCurGame:isInGame() then
    local gameType = AccountManager:getMultiPlayer()
    if gameType == 2 then
      return true
    else
      return false
    end
  else
    return false
  end
end

function IsCloudServerRoomOwner()
  if CurMainPlayer then
    return CurMainPlayer:isCloudRoomServerOwner()
  end
  return false
end

lobbyIsAvtModel = false
lobbyIsSkinModel = false

function CheckLobbyAvtMode()
  local skinModel = AccountManager:getRoleSkinModel()
  lobbyIsSkinModel = false
  lobbyIsAvtModel = false
  local seatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
  local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatInfo)
  if seatInfo and skin_id == 0 then
    lobbyIsAvtModel = true
    lobbyIsSkinModel = false
    if seatInfo and seatInfo.scale then
      return
    end
  end
  if 0 < skinModel then
    lobbyIsSkinModel = true
  else
  end
  return
end

function GetPlayer2Model()
  local skinModel = AccountManager:getRoleSkinModel()
  local model = AccountManager:getRoleModel()
  local myBool = true
  if getglobal("HomeChestFrame"):IsShown() then
    myBool = false
  else
    myBool = true
  end
  CheckLobbyAvtMode()
  local player
  local seatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
  if seatInfo then
    player = SeatInfoSetCustomBody(97, seatInfo)
    if seatInfo and seatInfo.scale then
      if player then
        player:setScale(seatInfo.scale)
      end
      return player
    end
  end
  if 0 < skinModel then
    player = UIActorBodyManager:getSkinBody(skinModel, myBool)
  else
    player = UIActorBodyManager:getRoleBody(model - 1, myBool)
  end
  return player
end

function GetPlayer2ModelByNum(model, skinModel)
  local myBool = true
  if getglobal("HomeChestFrame"):IsShown() then
    myBool = false
  else
    myBool = true
  end
  local player
  if 0 < skinModel then
    player = UIActorBodyManager:getSkinBody(skinModel, myBool)
  end
  if not player then
    if 0 < skinModel then
      ShowGameTips(GetS(267), 3)
    end
    player = UIActorBodyManager:getRoleBody(model - 1, myBool)
  end
  return player
end

function GetOtherPlayer2Uin(uin, type)
  local skinModel = 0
  local model = 1
  if type == 1 then
    local buddyDetail = BuddyManager:getBuddyDetailByUin(uin)
    if buddyDetail ~= nil then
      skinModel = buddyDetail.skinid
      model = buddyDetail.model
    end
  elseif type == 2 then
    local buddyInfo = BuddyManager:getWatchBuddyInfo()
    if buddyInfo ~= nil then
      skinModel = buddyInfo:getSkinMode()
      model = buddyInfo:getModel()
    end
  elseif type == 3 then
    local fansInfo = AccountManager:getFansInfo(0, uin)
    if fansInfo ~= nil then
      skinModel = fansInfo.skin
      model = fansInfo.model
    end
  end
  local player
  if 0 < skinModel then
    player = UIActorBodyManager:getSkinBody(skinModel)
  end
  if not player then
    if 0 < skinModel then
      ShowGameTips(GetS(267), 3)
    end
    player = UIActorBodyManager:getRoleBody(model - 1)
  end
  return player
end

function GetHeadIconIndex(model, skinid)
  local headIndex = model or AccountManager:getRoleModel()
  local skinModel = skinid or AccountManager:getRoleSkinModel()
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      headIndex = skinDef.Head
    end
  end
  return headIndex
end

function NoBindAccountPayMsgBox()
  MessageBox(9, GetS(3135))
  getglobal("MessageBoxFrame"):SetClientString("\230\178\161\231\187\145\229\174\154\229\184\144\229\143\183\229\133\133\229\128\188")
end

function IsSameDay(t1, t2)
  if not t1 or not t2 then
    return false
  end
  local day1 = math.floor(t1 / 86400)
  local day2 = math.floor(t2 / 86400)
  if day1 == day2 then
    return true
  else
    return false
  end
end

function GetMyUin()
  local uin = AccountManager:getUin()
  if uin == 1 then
    uin = 123456789
  end
  uin = getShortUin(uin)
  return uin
end

function hasUpdate2ShareVersion(owid, version)
  local num = AccountManager:getMyWorldList():getNumWorld()
  for i = 1, num do
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
    if worldInfo.fromowid == owid and version > worldInfo.shareVersion then
      return true
    end
  end
  return false
end

function GameSnapshot(isInit)
  local gameType = AccountManager:getMultiPlayer()
  if ClientCurGame and ClientCurGame:isInGame() and gameType ~= 2 then
    if isInit then
      if not Snapshot:loadMyWorldThumb(CurWorld:getOWID()) then
        Snapshot:requestSnapshot(512, 288, false)
        return "no_thumb"
      end
    else
      Snapshot:requestSnapshot(512, 288, false)
    end
  end
  return nil
end

function StatisticsWorldCreationEvent(worldType)
  if worldType == 0 then
    StatisticsTools:gameEvent("SurvivalWorld")
    StatisticsTools:gameEvent("EnterSurviveWNum")
  elseif worldType == 1 then
    StatisticsTools:gameEvent("CreateWorld")
    StatisticsTools:gameEvent("EnterCreateWNum")
  elseif worldType == 2 then
    StatisticsTools:gameEvent("ExtremityWorld")
    StatisticsTools:gameEvent("EnterExtremityWNum")
  elseif worldType == 4 then
    StatisticsTools:gameEvent("GameMakerWorld")
    StatisticsTools:gameEvent("EnterGameMakerWNum")
  end
  if GetIWorldConfig():getStatistics("createworlds") == 1 then
    StatisticsTools:gameEvent("CreateFirstWorld", "worldType", tostring(worldType))
  end
end

function IsMiniBeanEnough(needNum)
  local hasBean = AccountManager:getAccountData():getMiniBean()
  if needNum <= hasBean then
    return true
  else
    ShowGameTips(GetS(385), 3)
    getglobal("BeanConvertFrame"):Show()
  end
end

function SetGameModelIcon(icon, type)
  if type == 0 then
    icon:SetTexUV(822, 84, 76, 76)
  elseif type == 1 then
    icon:SetTexUV(901, 84, 76, 76)
  elseif type == 2 then
    icon:SetTexUV(750, 1, 72, 73)
  elseif type == 3 then
    icon:SetTexUV(901, 84, 76, 76)
  elseif type == 4 then
    icon:SetTexUV(8, 155, 75, 75)
  elseif type == 5 then
    icon:SetTexUV(8, 155, 75, 75)
  end
end

function SetVideoModeIcon(icon, Name, type)
  if type == 9 and GetRecordPkgManager():canRecordVideo() then
    icon:SetTexUV("icon_video_white.png")
    Name:SetText(GetS(7590))
  else
    icon:SetTexUV("icon_backupandrestore_white.png")
    Name:SetText(GetS(4000))
  end
end

function GetLabel2Owtype(type)
  if type == 0 then
    return 2
  elseif type == 1 then
    return 3
  elseif type == 2 then
    return 2
  elseif type == 3 then
    return 2
  elseif type == 4 then
    return 3
  elseif type == 5 then
    return 8
  elseif type == 6 then
    return 2
  elseif type == 9 then
    return 9
  end
  return 2
end

function GetMapLabel(mapinfo)
  local labels = mapinfo.gameLabel
  if labels == 0 then
    labels = GetLabel2Owtype(mapinfo.worldtype)
  end
  if mapinfo.owneruin == mapinfo.realowneruin and mapinfo.open == 0 then
    labels = GetLabel2Owtype(mapinfo.worldtype)
  end
  return RoomGetCreateLabelIndexByGameLabel(labels)
end

function GetOptionalLabels2Owtype(type)
  local labels = {}
  if type == 5 then
    labels = {
      4,
      5,
      6,
      7,
      8
    }
  else
    table.insert(labels, GetLabel2Owtype(type))
  end
  return labels
end

function GetFuncState(funcname)
  local funcSwitchDef = DefMgr:getFuncSwitchDef(GetClientInfo():GetAppId())
  if funcSwitchDef ~= nil then
    if string.find(funcname, "Share") then
      return funcSwitchDef.Share == 1
    elseif string.find(funcname, "AccSwitch") then
      if IsEnableNewLogin and IsEnableNewLogin() then
        return GetInst("AccountSysConfig"):GetNewAccountSwtichStatus()
      else
        return funcSwitchDef.AccSwitch == 1
      end
    elseif string.find(funcname, "AccEncode") then
      return funcSwitchDef.AccEncode == 1
    elseif string.find(funcname, "SmsPay") then
      return funcSwitchDef.SmsPay == 1
    elseif string.find(funcname, "SdkPay") then
      return funcSwitchDef.SdkPay == 1
    elseif string.find(funcname, "HomeChest") then
      return funcSwitchDef.HomeChest == 1
    elseif string.find(funcname, "FeedBack") then
      return funcSwitchDef.FeedBack == 1
    elseif string.find(funcname, "Reservation") then
      return funcSwitchDef.Reservation == 1
    elseif string.find(funcname, "MobileBinding") then
      return funcSwitchDef.MobileBinding == 1
    elseif string.find(funcname, "EmailBinding") then
      return funcSwitchDef.EmailBinding == 1
    elseif string.find(funcname, "SecurityBinding") then
      return funcSwitchDef.SecurityBinding == 1
    elseif string.find(funcname, "QQWalletPay") then
      return funcSwitchDef.QQWalletPay == 1
    end
  end
  return true
end

function ShowQQVipBtn()
  local apiid_ = GetClientInfo():GetAppId()
  return apiid_ == 47 or apiid_ == 101 or apiid_ == 116 or apiid_ == 109 or apiid_ == 117 or apiid_ == 118 or apiid_ == 119
end

function isQQGame()
  local apiid_ = GetClientInfo():GetAppId()
  return apiid_ == 47 or apiid_ == 101 or apiid_ == 116 or apiid_ == 117 or apiid_ == 118 or apiid_ == 119
end

function isQQGamePc()
  local apiid_ = GetClientInfo():GetAppId()
  return apiid_ == 101 or apiid_ == 116 or apiid_ == 117 or apiid_ == 118 or apiid_ == 119
end

function isMaApiid1()
  local apiid_ = GetClientInfo():GetAppId()
  return apiid_ == 50 or 62 <= apiid_ and apiid_ <= 97 or apiid_ == 112 or apiid_ == 110 or apiid_ == 1 or apiid_ == 45 or apiid_ == 999
end

function UpdateVipIcons(vipInfo, uiVipIcon1, uiVipIcon2)
  if vipInfo == nil then
    vipInfo = {
      vipType = 0,
      vipLevel = 0,
      vipExp = 0
    }
  end
  local totalIcons = 0
  local viptype = vipInfo.vipType
  if uiVipIcon1.Hide then
    uiVipIcon1:Hide()
  end
  if uiVipIcon2.Hide then
    uiVipIcon2:Hide()
  end
  if uiVipIcon1.setVisible then
    uiVipIcon1:setVisible(false)
  end
  if uiVipIcon2.setVisible then
    uiVipIcon2:setVisible(false)
  end
  local icon1 = ""
  local icon2 = ""
  if isQQGame() then
    if isBlueVip(vipInfo) and vipInfo.vipLevel >= 1 and vipInfo.vipLevel <= 8 then
      if viptype == VIP_QQ_BLUE or viptype == VIP_QQ_BLUE_YEARLY then
        icon1 = "vip_qq_blue_" .. tostring(vipInfo.vipLevel)
      elseif viptype == VIP_QQ_BLUEDELUXE or viptype == VIP_QQ_BLUEDELUXE_YEARLY then
        icon1 = "vip_qq_blue2_" .. tostring(vipInfo.vipLevel)
      end
      totalIcons = totalIcons + 1
      if viptype == VIP_QQ_BLUE_YEARLY or viptype == VIP_QQ_BLUEDELUXE_YEARLY then
        icon2 = "vip_qq_blue_year"
        totalIcons = totalIcons + 1
      end
    end
  elseif GetClientInfo():GetAppId() == 109 and isYellowVip(vipInfo) and vipInfo.vipLevel >= 1 and vipInfo.vipLevel <= 8 then
    if viptype == VIP_QQ_YELLOW or viptype == VIP_QQ_YELLOW_YEARLY then
      icon1 = "vip_qq_yellow_" .. tostring(vipInfo.vipLevel)
    elseif viptype == VIP_QQ_YELLOWDELUXE or viptype == VIP_QQ_YELLOWDELUXE_YEARLY then
      icon1 = "vip_qq_yellow2_" .. tostring(vipInfo.vipLevel)
    end
    totalIcons = totalIcons + 1
    if viptype == VIP_QQ_YELLOW_YEARLY or viptype == VIP_QQ_YELLOWDELUXE_YEARLY then
      icon2 = "vip_qq_yellow_year"
      totalIcons = totalIcons + 1
    end
  end
  if icon1 ~= "" or icon2 ~= "" then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/C_QQVIP_icon"
    })
  end
  if icon1 ~= "" then
    if uiVipIcon1.SetTexUV then
      uiVipIcon1:SetTexUV(icon1)
    end
    if uiVipIcon1.setURL then
      uiVipIcon1:setURL("ui://C_QQVIP_icon/icon/" .. icon1)
    end
    if uiVipIcon1.Show then
      uiVipIcon1:Show()
    end
    if uiVipIcon1.setVisible then
      uiVipIcon1:setVisible(true)
    end
  end
  if icon2 ~= "" then
    if uiVipIcon2.SetTexUV then
      uiVipIcon1:SetTexUV(icon2)
    end
    if uiVipIcon2.setURL then
      uiVipIcon1:setURL("ui://C_QQVIP_icon/icon/" .. icon2)
    end
    if uiVipIcon2.Show then
      uiVipIcon2:Show()
    end
    if uiVipIcon2.setVisible then
      uiVipIcon2:setVisible(true)
    end
  end
  local offset = 0
  if 0 < totalIcons then
    offset = totalIcons * 24 + 2
  end
  return {iconNum = totalIcons, nextUiOffsetX = offset}
end

function UpdateAccountVipIcons(uiVipIcon1, uiVipIcon2)
  local vipinfo = AccountManager:getAccountData():getVipInfo()
  return UpdateVipIcons(vipinfo, uiVipIcon1, uiVipIcon2)
end

function GetRoomPlayerUin2Name(name)
  if ClientCurGame.getNumPlayerBriefInfo then
    local num = ClientCurGame:getNumPlayerBriefInfo()
    for i = 1, 5 do
      if i <= num then
        local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
        if briefInfo.nickname == name then
          return briefInfo.uin
        end
      end
    end
  end
  return 0
end

function debugBreak()
  GetClientInfo():debugBreak()
end

function debugPrintStack()
  Log(debug.traceback())
end

function GetS(id, ...)
  if id == nil then
    return "id is nil"
  end
  if type(id) == "string" and string.sub(id, 1, 10) == "@ErrorCode" then
    local s_id = string.gsub(id, "@ErrorCode", "")
    if s_id then
      Log("GetS:" .. s_id)
      local ida = tonumber(s_id) or 666666
      local text
      if string.find(t_ErrorCodeToString[ida], "@ErrorCode") then
        if tonumber(s_id) == 4050 then
          text = StringDefCsv:get(3401)
        else
          text = StringDefCsv:get(282) .. "(" .. ida .. ")"
        end
      else
        text = StringDefCsv:get(t_ErrorCodeToString[ida]) .. "," .. tostring(id)
      end
      if text == nil then
        print("GetS error id == ", tostring(id))
        return ""
      end
      return text
    else
      Log("GetS s_id is nil")
    end
  end
  if not tonumber(id) then
    print(" ========= \229\165\135\230\128\170\231\154\132string id ==========", id, gDebugTraceback())
  end
  local s = StringDefCsv:get(tonumber(id))
  s = HandleString(s, ...)
  if s == nil then
    print("GetS error id == ", tostring(id))
    return ""
  end
  return s
end

function HandleString(str, ...)
  local n = select("#", ...)
  for i = 1, n do
    local tmpStr = select(i, ...)
    local _, count = string.gsub(tmpStr, "%%", "")
    if 0 < count then
      local j, k = string.find(str, "@" .. i)
      local startStr = string.sub(str, 1, j - 1)
      local endStr = string.sub(str, k + 1)
      str = startStr .. select(i, ...) .. endStr
    else
      str = string.gsub(str, "@" .. i, (select(i, ...)))
    end
  end
  return str
end

function DoLayout_ListV(layout_ui_names, spacing)
  local prev_ui
  local first_ui = getglobal(layout_ui_names[1])
  for i = 1, #layout_ui_names do
    local obj = getglobal(layout_ui_names[i])
    if obj and obj:IsShownSelf() then
      if prev_ui then
        obj:SetPoint("top", prev_ui:GetName(), "bottom", 0, spacing)
        obj:CalAbsRect()
      elseif obj ~= first_ui then
        obj:SetPoint("top", first_ui:GetName(), "top", 0, 0)
      end
      prev_ui = obj
    end
  end
end

function DoLayout_ListV_InContainer(container_name, entry_names, padding_top, spacing)
  local first_ui
  local y = padding_top
  for i = 1, #entry_names do
    local obj = getglobal(entry_names[i])
    if obj and obj:IsShownSelf() then
      if first_ui == nil then
        first_ui = obj
        obj:SetPoint("top", container_name, "top", 0, y)
      else
        obj:SetPoint("top", container_name, "top", 0, y)
      end
      obj:CalAbsRect()
      y = y + obj:GetHeight() + spacing
    end
  end
end

function DoLayout_ListH(layout_ui_names, spacing)
  local prev_ui
  local first_ui = getglobal(layout_ui_names[1])
  for i = 1, #layout_ui_names do
    local obj = getglobal(layout_ui_names[i])
    if obj and obj:IsShownSelf() then
      if prev_ui then
        obj:SetPoint("left", prev_ui:GetName(), "right", spacing, 0)
        obj:CalAbsRect()
      elseif obj ~= first_ui then
        obj:SetPoint("left", first_ui:GetName(), "left", 0, 0)
      end
      prev_ui = obj
    end
  end
end

function CountShownObjs(layout_ui_names)
  local c = 0
  for i = 1, #layout_ui_names do
    local obj = getglobal(layout_ui_names[i])
    if obj and obj:IsShownSelf() then
      c = c + 1
    end
  end
  return c
end

function GetBounding(layout_ui_names)
  local xmin = 99999
  local ymin = 99999
  local xmax = -99999
  local ymax = -99999
  for i = 1, #layout_ui_names do
    local obj = getglobal(layout_ui_names[i])
    if obj and obj:IsShown() then
      obj:CalAbsRect()
      local r = obj:GetAbsRect()
      if xmin > r.m_nLeft then
        xmin = r.m_nLeft
      end
      if xmax < r.m_nRight then
        xmax = r.m_nRight
      end
      if ymin > r.m_nTop then
        ymin = r.m_nTop
      end
      if ymax < r.m_nBottom then
        ymax = r.m_nBottom
      end
    end
  end
  return {
    m_nLeft = xmin,
    m_nTop = ymin,
    m_nRight = xmax,
    m_nBottom = ymax
  }
end

function GetBoundingHeight(layout_ui_names)
  local r = GetBounding(layout_ui_names)
  if r.m_nBottom - r.m_nTop >= 0 then
    return r.m_nBottom - r.m_nTop
  else
    return 0
  end
end

function tobit(p)
  return 2 ^ (p - 1)
end

function hasbit(x, p)
  return p <= x % (p + p)
end

function setbit(x, p)
  return hasbit(x, p) and x or x + p
end

function clearbit(x, p)
  return hasbit(x, p) and x - p or x
end

function IsBuddy(uin)
  if uin == 1000 then
    return true
  end
  return BuddyManager:isBuddy(uin)
end

function SetCurEditBox(editboxName)
  if GetClientInfo():isPC() then
    local edit = getglobal(editboxName)
    if edit ~= nil then
      UIFrameMgr:setCurEditBox(edit)
    end
  end
end

function escape(w)
  return gFunc_urlEscape(w)
end

function unescape(w)
  if w then
    s = string.gsub(w, "+", " ")
    s, n = string.gsub(s, "%%(%x%x)", function(c)
      return string.char(tonumber(c, 16))
    end)
    return s
  end
  return ""
end

function bool_to_number(b)
  if b == true then
    return 1
  else
    return 0
  end
end

function number_to_bool(n)
  if n ~= 0 then
    return true
  else
    return false
  end
end

function iif(condition, true_value, false_value)
  if condition then
    return true_value
  else
    return false_value
  end
end

function string.startswith(String, Start)
  return string.sub(String, 1, string.len(Start)) == Start
end

function string.endswith(String, End)
  return End == "" or string.sub(String, -string.len(End)) == End
end

function string.split(input, delimiter)
  input = tostring(input)
  delimiter = tostring(delimiter)
  if delimiter == "" then
    return false
  end
  local ret = {}
  local pos = 0
  for st, sp in function()
    return string.find(input, delimiter, pos, true)
  end, nil, nil do
    table.insert(ret, string.sub(input, pos, st - 1))
    pos = sp + 1
  end
  table.insert(ret, string.sub(input, pos))
  return ret
end

function clamp(value, min, max)
  if min ~= nil and value < min then
    return min
  elseif max ~= nil and max < value then
    return max
  else
    return value
  end
end

function table.num_pairs(t)
  local count = 0
  for k, v in pairs(t) do
    count = count + 1
  end
  return count
end

function GVoiceApplyMsgKeySuc()
  if ClientCurGame and ClientCurGame:isInGame() and AccountManager:getMultiPlayer() > 0 then
    SetGVoiceBtnState()
  end
end

function IsAndroidBlockark()
  return Android:IsBlockArt()
end

function IsIosPlatform()
  local apiId = GetClientInfo():GetAppId()
  return apiId == 345 or apiId == 346 or apiId == 45
end

function IsInIosSpecialReview()
  if Ogre__GetSpecialReviewMode then
    return Ogre__GetSpecialReviewMode() > 0
  end
  return false
end

function ShowTipsLoginFailByApiId(apiId)
  local index = 5000 + apiId
  local str = GetS(5000, GetS(index))
  if str and str ~= "" then
    ShowGameTipsWithoutFilter(str)
  else
    ShowGameTipsWithoutFilter("\230\173\164\232\191\183\228\189\160\229\143\183\230\137\128\229\177\158\229\185\179\229\143\176\228\184\186" .. apiId)
  end
end

function CheckVersionMatch(version, versionMatchStr)
  local cond, condverion = string.match(versionMatchStr, "([<=>]+)(.+)")
  if cond and condverion and version then
    condverion = GetClientInfo():clientVersionFromStr(condverion)
    version = GetClientInfo():clientVersionFromStr(version)
    if cond == "<" then
      return condverion > version
    elseif cond == "<=" then
      return condverion >= version
    elseif cond == ">" then
      return condverion < version
    elseif cond == ">=" then
      return condverion <= version
    elseif cond == "=" or cond == "==" then
      return version == condverion
    end
  end
  return false
end

function IsBetaEnv()
  local env = GetIWorldConfig():getGameData("game_env")
  if env == 2 or env == 12 or env == 399 then
    return true
  else
    return false
  end
end

function IsDecimal(x)
  if type(x) == "number" and x > math.floor(x) then
    return true
  end
  return false
end

function IsOverseasVer()
  local apiId = GetClientInfo():GetAppId()
  return 300 <= apiId and apiId ~= 999
end

function WatchADNetworkTips(callback, callback_data)
  if GetClientInfo():getNetworkState() == 2 then
    SetLongMsgboxFrame({
      title = GetS(4934),
      content = GetS(4935),
      leftname = GetS(4838),
      rightname = GetS(4059)
    }, callback, callback_data)
    return false
  end
  return true
end

local t_cpsApiId = {
  [33] = true,
  [50] = true,
  [62] = true,
  [63] = true,
  [64] = true,
  [65] = true,
  [66] = true,
  [67] = true,
  [68] = true,
  [69] = true,
  [70] = true,
  [71] = true,
  [72] = true,
  [73] = true,
  [74] = true,
  [75] = true,
  [76] = true,
  [77] = true,
  [78] = true,
  [79] = true,
  [80] = true,
  [81] = true,
  [82] = true,
  [83] = true,
  [84] = true,
  [88] = true,
  [90] = true,
  [91] = true,
  [92] = true,
  [93] = true,
  [94] = true,
  [95] = true,
  [96] = true,
  [97] = true
}
local t_cpsApiId_abroadenv = {
  [360] = true,
  [361] = true,
  [362] = true
}

function IsMiniCps(apiId)
  return not t_cpsApiId[apiId] and isAbroadEvn() and t_cpsApiId_abroadenv[apiId]
end

function IsShouQChannel(apiId)
  return GetChannelConfig():getVersionParamInt("ShouQSDKEnabled", 0) == 1
end

function SecondTransforDesc(sec)
  local text = ""
  local hour = math.floor(sec / 3600)
  if 0 < hour then
    text = hour .. GetS(4088)
  end
  local remain = sec - hour * 3600
  local min = math.floor(remain / 60)
  if 0 < min then
    text = text .. min .. GetS(4975)
  end
  local s = remain - min * 60
  if 0 < s then
    text = text .. s .. GetS(4975)
  end
  return text
end

function ResetScreenSize(screenWidth, screenHeight)
  local ARMotionCaptureCtrl = GetInst("UIManager"):GetCtrl("ARMotionCapture")
  if ARMotionCaptureCtrl then
    ARMotionCaptureCtrl:onResetScreenSize()
  end
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):ResetScreenSize(screenWidth, screenHeight)
  end
end

function InterceptWithWidth(text, textView)
  local stringLength = textView:GetTextExtentWidth(text)
  local width = textView:GetWidth()
  local needAppend = false
  while stringLength > width do
    needAppend = true
    text = string.sub(text, 1, #text - 1)
    stringLength = textView:GetTextExtentWidth(text .. "...")
  end
  if needAppend then
    text = text + "..."
  end
  textView:SetText(text)
end

function UploadEventThirdShare(code, share_uin, id)
  local function callback(ret)
    print("UploadEventThirdShare callback ret=", ret)
  end
  
  if not (code and share_uin) or not id then
    return print("UploadEventThirdShare param nil")
  end
  PlayerArchiveInitSever()
  local deviceID = GetClientInfo():getDeviceID() or ""
  local url = PlayerArchive_Root .. "miniw/mission/?act=share_click&share_uin=" .. share_uin .. "&code=" .. code .. "&id=" .. id .. "&device_id=" .. deviceID .. "&" .. http_getS1()
  print("UploadEventThirdShare url = ", url)
end

function ExternalRecommendSetReportPublicParamByDeepLink(t_scheme)
  local af_status, af_channel, af_ad, ad_type, ad_content, ac_id, cid, kol_id, campaign1, media_source, adset, af_adset = "", "", "", "", "", "", "", "", "", "", "", ""
  if t_scheme then
    af_status = t_scheme.af_status or ""
    af_channel = t_scheme.af_channel or ""
    af_ad = t_scheme.af_ad or ""
    ad_type = t_scheme.ad_type or ""
    ad_content = t_scheme.ad_content or ""
    ac_id = t_scheme.ac_id or ""
    cid = t_scheme.cid or ""
    kol_id = t_scheme.kol_id or ""
    campaign1 = t_scheme.campaign1 or ""
    media_source = t_scheme.media_source or ""
    adset = t_scheme.adset or ""
    af_adset = t_scheme.af_adset or ""
  end
  local strData = af_status .. "#" .. af_channel .. "#" .. af_ad .. "#" .. ad_type .. "#" .. ad_content .. "#" .. ac_id .. "#" .. cid .. "#" .. kol_id .. "#" .. campaign1 .. "#" .. media_source .. "#" .. adset .. "#" .. af_adset
  if ReportMgr and ReportMgr.setReferrer then
    print("SetReport    deeplink Reffer:", strData)
    if not GameEnum.eModuleSwitch.eNewDeepLinkJump then
    end
  end
end

local gameNewIntentDispatcher = {}

function gameNewIntentDispatcher:deeplink(t_scheme)
  if t_scheme and type(t_scheme) == "table" then
    t_autojump_service.deeplink = t_scheme
    local origin = t_scheme.origin
    if not origin then
      local cidStr = t_scheme.campaign
      local cid = t_scheme.cid
      local mapName = ""
      local campaign1 = ""
      if cidStr and type(cidStr) == "string" then
        local splitStr = split(cidStr, ",")
        if splitStr and type(splitStr) == "table" then
          if splitStr[1] then
            campaign1 = splitStr[1]
          end
          if splitStr[2] then
            cid = tonumber(splitStr[2])
          end
          if splitStr[3] then
            mapName = splitStr[3]
          end
        end
      end
      t_autojump_service.deeplink.campaign1 = campaign1
      t_autojump_service.deeplink.mapName = mapName
      t_autojump_service.deeplink.cid = cid
      t_autojump_service.deeplink.isReportMsg = false
      t_autojump_service.deeplink.standby1 = nil
    end
  end
  if t_scheme and type(t_scheme) == "table" and t_scheme.deep_link_value then
    OnSocialShareBack(t_scheme)
    return
  end
  if t_scheme.origin then
    if t_scheme.origin == "active" then
      local share_uin = t_scheme.share_uin
      local code = t_scheme.code
      local id = t_scheme.active_id
      UploadEventThirdShare(code, share_uin, id)
    end
  elseif t_autojump_service.deeplink.type == "deeplink" and t_autojump_service.deeplink.cid and AccountManager:isLogin() and CheckNeedShowDeepLinkMap then
    CheckNeedShowDeepLinkMap()
  end
  if t_autojump_service and t_autojump_service.deeplink and t_autojump_service.deeplink.af_status == "Non-organic" then
    ExternalRecommendSetReportPublicParamByDeepLink(t_autojump_service.deeplink)
  end
end

function gameNewIntentDispatcher:externalrecommend(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 externalrecommend()    1")
  ExternalRecommendEnterGameReport(t_scheme, function(bValid)
    if bValid then
      externalrecommend_func(t_scheme)
    end
  end)
end

function gameNewIntentDispatcher:mobpush_open_maproom_desc(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_open_maproom_desc  t_scheme.zb_wid=", t_scheme.zb_wid)
  if AccountManager:isLogin() and t_scheme.type == "mobpush_open_maproom_desc" then
    t_scheme.standby1 = 3
    ShowMiniWorksMapDetailByMapID(t_scheme.zb_wid or 0, t_scheme)
    Mobpush_ClearSchemeJson()
  end
end

function gameNewIntentDispatcher:mobpush_open_novice_content(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_open_novice_content ")
  if AccountManager:isLogin() and t_scheme.type == "mobpush_open_novice_content" then
    t_scheme.standby1 = 3
    Global_OpenNoviceTask(t_scheme.standby1)
    Mobpush_ClearSchemeJson()
  end
end

function gameNewIntentDispatcher:mobpush_open_bonus_content(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 mobpush_open_bonus_content  ")
  if AccountManager:isLogin() and t_scheme.type == "mobpush_open_bonus_content" then
    t_scheme.standby1 = 3
    ActivityMainCtrl.appendReportInfo = t_scheme
    if ActivityMainCtrl.def and ActivityMainCtrl.def.type then
      JumpToActivityFrame(ActivityMainCtrl.def.type.welfare)
    else
      JumpToActivityFrame()
    end
    Mobpush_ClearSchemeJson()
  end
end

function gameNewIntentDispatcher:push_open_novice_content(t_scheme)
  print("\229\164\150\233\131\168\232\176\131\232\181\183 push_open_novice_content  ")
  if AccountManager:isLogin() and t_scheme.type == "push_open_novice_content" then
    GetInst("UserTaskDataManager"):OnPushOpenNoviceContent()
  end
end

function GameNewIntent(schemejson)
  if GameEnum.eModuleSwitch.eNewDeepLinkJump then
    local jsonstr = GetClientInfo():getSchemeJson()
    local link = JSON:decode(jsonstr)
    GetInst("jumpMgr"):reportReferrer(link)
    GetInst("jumpMgr"):parseDeepLink(link)
    GetInst("jumpMgr"):tryExecuteAllDeepLink()
    return
  end
  local t_scheme = JSON:decode(schemejson)
  if not t_scheme then
    return
  end
  if isShouQPlatform() and not isShouQAuthorize() and not isIOSShouQ() then
    ShowGameTips(GetS(35209), 3)
    return
  end
  if getglobal("LoginScreenFrame"):IsShown() or getglobal("SelectRoleFrame"):IsShown() then
    local t_scheme = JSON:decode(schemejson)
    if t_scheme and t_scheme.type and t_scheme.type == "externalrecommend" then
      SetKuaishouIntentState(1, t_scheme)
      return
    end
  end
  if not t_scheme.deep_link_value and getglobal("LoginScreenFrameProgress"):IsShown() then
    return
  end
  threadpool:work(function()
    local count = 30
    while true do
      if g_login_sign then
        local t_scheme = JSON:decode(schemejson)
        if not (t_scheme and t_autojump_service) or not t_scheme.type then
          return
        end
        t_autojump_service.scheme_json = schemejson
        threadpool:work(gameNewIntentDispatcher[t_scheme.type], gameNewIntentDispatcher, t_scheme)
        break
      elseif count <= 0 then
        HideLoadingIndicator()
        print("kekeke GameNewIntent count == 5")
        break
      else
        if getglobal("LoginScreenFrame"):IsShown() then
          g_uiroot:get("LoginScreenFrame"):OnClick()
        end
        print("kekeke GameNewIntent == false")
      end
      count = count - 1
      threadpool:wait(1)
    end
  end)
end

function Execute_uicommonExt_gameNewIntentDispatcher(key, param)
  if gameNewIntentDispatcher[key] then
    gameNewIntentDispatcher[key](gameNewIntentDispatcher, param)
    print("Execute_uicommonExt_gameNewIntentDispatcher ok. key[", key, "]")
  else
    print("error !!! there was no key[", key, "] with uicommonExt_gameNewIntentDispatcher")
  end
end

function Mobpush_ClearSchemeJson()
  if not PlatformUtility:isMobile() then
    return
  end
  t_autojump_service.mobpushData = nil
  local apiid = GetClientInfo():getApiId()
  if Android:IsAndroidChannel(apiid) then
    g_ASLog("LinkData trying to Mobpush_ClearSchemeJson")
    InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("ClearSchemeJson"):setSignature("(Ljava/lang/String;)V"):addString("mobpush"):build():invokeStatic()
    InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("ClearSchemeJson"):setSignature("(Ljava/lang/String;)V"):addString("common"):build():invokeStatic()
  else
    SdkManager:SetSchemeJsonStr("")
  end
end

local function GetDeepLinkValueParamTable(deep_link_value, key)
  local rst = {}
  local splitIdx = string.find(deep_link_value, "?")
  if splitIdx then
    splitIdx = splitIdx + 1
    deep_link_value = string.sub(deep_link_value, splitIdx, #deep_link_value)
  end
  local templist = string.split(deep_link_value or "", "&")
  if not templist then
    return rst
  end
  for _, str in ipairs(templist) do
    local kvs = string.split(str, "=")
    if kvs and #kvs == 2 then
      local k = kvs[1]
      local v = kvs[2]
      rst[k] = v
    end
  end
  return rst
end

function OnSocialShareBack(t_scheme)
  if not t_scheme and type(t_scheme) ~= "table" then
    return
  end
  local params = GetDeepLinkValueParamTable(t_scheme.deep_link_value)
  local mapid = params.map_id
  local scene = params.campaign
  if not scene then
    return
  end
  if not tonumber(mapid) or scene == ShareScene.MapInvite or scene == ShareScene.Homeland then
    return
  end
  local campaign1 = params.campaign1 or ""
  local mapName = ""
  local mapid = params.map_id
  t_autojump_service.deeplink.campaign1 = campaign1
  t_autojump_service.deeplink.mapName = mapName
  t_autojump_service.deeplink.cid = mapid
  t_autojump_service.deeplink.isReportMsg = false
  t_autojump_service.deeplink.standby1 = nil
  t_autojump_service.deeplink.deep_link_value = t_scheme.deep_link_value
  if t_autojump_service.deeplink.cid and AccountManager:isLogin() then
    threadpool:work(function()
      local count = 100
      while 0 < count do
        count = count - 1
        local nickname = AccountManager:getNickName()
        if nickname ~= "" and not GetInst("MiniUIManager"):IsShown("CreateRoleWithSkinMain") and not getglobal("SelectRoleFrame"):IsShown() then
          ShowDeepLinkMapFrameByShare()
          SetReportPublicParamBySocialShareDeepLink(params)
          return
        end
        threadpool:wait(1)
      end
    end)
  end
end

function SetReportPublicParamBySocialShareDeepLink(deep_link_value_table)
  local strData = JSON:encode(deep_link_value_table)
  if ReportMgr and ReportMgr.setReferrer then
    print("SetReport    deeplink Reffer:", strData)
    if not GameEnum.eModuleSwitch.eNewDeepLinkJump then
    end
  end
end

local function ABTestGetFinishCallfn()
  print("LoginManager:ABTestGetFinishCallfn")
end

function EnterCreateRoleView(beforeFinishFn)
  MiniLog("EnterCreateRoleView  aaaaaaaa")
  pcall(gFunc_LogTimeStamp, "EnterCreateRoleView Start")
  if beforeFinishFn then
    beforeFinishFn()
  end
  if isAbroadEvn() then
    if CheckIsWorkHomeCreateRoleEnable() then
      TechRecordUtils.RecordResp("36", ETechRecordType.CreateRole_Enter, ETechRecordCode.OK)
      local param = {}
      local view = "main_newcreaterole_v2"
      local classlua = "CreateRoleWithSkinMain"
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/newcreaterole_v2",
        "miniui/miniworld/newcreaterole_popup"
      })
      GetInst("MiniUIManager"):OpenUI(view, "miniui/miniworld/newcreaterole_v2", classlua, param)
      MiniLog("EnterCreateRoleView OpenUI newcreaterole")
    else
      getglobal("SelectRoleFrame"):Show()
      MiniLog("EnterCreateRoleView OpenUI SelectRoleFrame")
    end
  else
    getglobal("SelectRoleFrame"):Show()
  end
  pcall(gFunc_LogTimeStamp, "EnterCreateRoleView End")
end

function CheckIsWorkHomeCreateRoleEnable()
  local EnableMinimunVersion = IModuleConf:getString("", "CreateRoleWithSkin.EnableMinimunVersion")
  if string.len(EnableMinimunVersion) > 0 then
    local version_base_ = GetClientInfo():clientVersionFromStr(EnableMinimunVersion)
    if version_base_ then
      local version_now_ = GetClientInfo():GetClientVersion()
      if version_base_ > version_now_ then
        return false
      end
    end
  end
  local EnableAllChannel = IModuleConf:getBool(false, "CreateRoleWithSkin.EnableAllChannel")
  if EnableAllChannel then
    return true
  else
    local EnableApiid = IModuleConf:getString("", "CreateRoleWithSkin.EnableApiid")
    print("IModuleConf:getString  Notice.noticeType", EnableApiid)
    local apiid = GetClientInfo():getApiId()
    local enableChannel = string.split(EnableApiid, "|")
    for _, value in ipairs(enableChannel) do
      if apiid == tonumber(value) then
        return true
      end
    end
  end
  return false
end

function EnableMergeSDK()
  local function log(text, ...)
    if GetClientInfo():isPC() then
      print("MNW\232\129\154\229\144\136 EnableMergeSDK " .. text, ...)
    elseif GetClientInfo():isAndroid() then
      g_ASLog("MNW\232\129\154\229\144\136 EnableMergeSDK " .. text, ...)
    elseif GetClientInfo():isApple() then
      print("MNW\232\129\154\229\144\136 EnableMergeSDK " .. text, ...)
    end
  end
  
  local EnableMinimunVersion = IModuleConf:getString("", "U1MergeSDK.EnableMinimunVersion")
  if string.len(EnableMinimunVersion) > 0 then
    local EnableVersion = GetClientInfo():clientVersionFromStr(EnableMinimunVersion)
    log("\229\188\128\229\144\175\231\137\136\230\156\172\229\143\183\230\157\161\228\187\182=", EnableVersion)
    if EnableVersion then
      local curVersion = GetClientInfo():GetClientVersion()
      if EnableVersion > curVersion then
        log("\228\184\141\231\172\166\229\144\136\230\156\128\228\189\142\231\137\136\230\156\172 curVersion=", curVersion)
        return false
      end
    end
  end
  local EnableAllChannel = IModuleConf:getBool(false, "U1MergeSDK.EnableAllChannel")
  local isChannelValid = EnableAllChannel
  if not EnableAllChannel or false == EnableAllChannel then
    local EnableApiid = IModuleConf:getString("", "U1MergeSDK.EnableApiid")
    log("\229\188\128\229\144\175\230\184\160\233\129\147\230\157\161\228\187\182=", EnableApiid)
    local apiid = GetClientInfo():getApiId()
    local enableChannelList = string.split(EnableApiid, "|")
    for _, value in ipairs(enableChannelList) do
      if apiid == tonumber(value) then
        isChannelValid = true
        break
      end
    end
  end
  if not isChannelValid then
    log("\228\184\141\231\172\166\229\144\136\230\184\160\233\129\147 apiid=", GetClientInfo():getApiId())
    return false
  end
  local EnableAllLanguage = IModuleConf:getBool(false, "U1MergeSDK.EnableAllLanguage")
  if EnableAllLanguage then
    return true
  else
    local EnableLanguage = IModuleConf:getString("", "U1MergeSDK.EnableLanguage")
    log("\229\188\128\229\144\175\232\175\173\232\168\128\230\157\161\228\187\182=", EnableLanguage)
    local enableLanguageList = string.split(EnableLanguage, "|")
    for _, value in ipairs(enableLanguageList) do
      if get_game_lang() == tonumber(value) then
        return true
      end
    end
  end
  log("\228\184\141\231\172\166\229\144\136\232\175\173\232\168\128 apiid=", get_game_lang())
  return false
end

function EnableUploadMapV2()
  local function log(text, ...)
    if GetClientInfo():isPC() then
      print("MNW[mapupload] EnableUploadMapV2 " .. text, ...)
    elseif GetClientInfo():isAndroid() then
      g_ASLog("MNW[mapupload] EnableUploadMapV2 " .. text, ...)
    elseif GetClientInfo():isApple() then
      print("MNW[mapupload] EnableUploadMapV2 " .. text, ...)
    end
  end
  
  local EnableMinimunVersion = IModuleConf:getString("", "UploadMapV2.EnableMinimunVersion")
  if string.len(EnableMinimunVersion) > 0 then
    local EnableVersion = GetClientInfo():clientVersionFromStr(EnableMinimunVersion)
    log("\229\188\128\229\144\175\231\137\136\230\156\172\229\143\183\230\157\161\228\187\182=", EnableVersion)
    if EnableVersion then
      local curVersion = GetClientInfo():clientVersion()
      if EnableVersion > curVersion then
        log("\228\184\141\231\172\166\229\144\136\230\156\128\228\189\142\231\137\136\230\156\172 curVersion=", curVersion)
        return false
      end
    end
  end
  local EnableAllChannel = IModuleConf:getBool(false, "UploadMapV2.EnableAllChannel")
  local isChannelValid = EnableAllChannel
  if not EnableAllChannel or false == EnableAllChannel then
    local EnableApiid = IModuleConf:getString("", "UploadMapV2.EnableApiid")
    log("\229\188\128\229\144\175\230\184\160\233\129\147\230\157\161\228\187\182=", EnableApiid)
    local apiid = GetClientInfo():getApiId()
    local enableChannelList = string.split(EnableApiid, "|")
    for _, value in ipairs(enableChannelList) do
      if apiid == tonumber(value) then
        isChannelValid = true
        break
      end
    end
  end
  if not isChannelValid then
    log("\228\184\141\231\172\166\229\144\136\230\184\160\233\129\147 apiid=", GetClientInfo():getApiId())
    return false
  end
  local EnableAllLanguage = IModuleConf:getBool(false, "UploadMapV2.EnableAllLanguage")
  if EnableAllLanguage then
    return true
  else
    local EnableLanguage = IModuleConf:getString("", "UploadMapV2.EnableLanguage")
    log("\229\188\128\229\144\175\232\175\173\232\168\128\230\157\161\228\187\182=", EnableLanguage)
    local enableLanguageList = string.split(EnableLanguage, "|")
    for _, value in ipairs(enableLanguageList) do
      if get_game_lang() == tonumber(value) then
        return true
      end
    end
  end
  log("\228\184\141\231\172\166\229\144\136\232\175\173\232\168\128 apiid=", get_game_lang())
  return false
end

function EnterGameLobby(gIsSingleGame)
  if gIsSingleGame then
    if ShowLobby then
      ShowLobby()
    else
      getglobal("LobbyFrame"):Show()
    end
  elseif ShowMiniLobby then
    ShowMiniLobby()
  else
    getglobal("MiniLobbyFrame"):Show()
  end
end

function CheckIsOverseaCloudArchiveEnable()
  local techConfigIsOpen = true
  local EnableMinimunVersion = IModuleConf:getString("", "CloudArchive.EnableMinimunVersion")
  if string.len(EnableMinimunVersion) > 0 then
    local version_base_ = GetClientInfo():clientVersionFromStr(EnableMinimunVersion)
    if version_base_ then
      local version_now_ = GetClientInfo():clientVersion()
      if version_base_ > version_now_ then
        techConfigIsOpen = false
      end
    end
  end
  if techConfigIsOpen then
    techConfigIsOpen = false
    local EnableAllChannel = IModuleConf:getBool(false, "CloudArchive.EnableAllChannel")
    if EnableAllChannel then
      techConfigIsOpen = true
    else
      local EnableApiid = IModuleConf:getString("", "CloudArchive.EnableApiid")
      local apiid = GetClientInfo():getApiId()
      local enableChannel = string.split(EnableApiid, "|")
      for _, value in ipairs(enableChannel) do
        if apiid == tonumber(value) then
          techConfigIsOpen = true
        end
      end
    end
  else
    DebugCloudArchiveLog("CheckIsOverseaCloudArchiveEnable clientVersion false")
  end
  if not techConfigIsOpen then
    DebugCloudArchiveLog("CheckIsOverseaCloudArchiveEnable EnableApiid false")
  end
  local remoteCfgOpen = GetInst("CloudArchiveService"):CheckIsRemoteConfigEnable()
  if not remoteCfgOpen then
    DebugCloudArchiveLog("CheckIsOverseaCloudArchiveEnable remoteCfgOpen false")
  end
  if techConfigIsOpen and remoteCfgOpen then
    return true
  else
    return false
  end
end

function NativeAdOnClick(platformid, positionId)
  print("testAD", "NativeAdOnClick platformid,positionId = ", platformid, positionId)
  local cid = "0"
  if ClientCurGame and ClientCurGame:isInGame() then
    cid = getReportGameCid()
  end
  AD_StandReportEventShow(cid, positionId, true)
end

function CheckPlayerInfo2EnterWorld(uin, model, geniusLv, skinId)
  Log("kekeke CheckPlayerInfo2EnterWorld")
  if IsLanRoom then
    return
  end
  if threadpool ~= nil then
    threadpool:work(function()
      if AccountManager.baseinfo_check then
        local t = {
          RoleInfo = {
            SkinID = skinId,
            Model = model,
            GenuisLv = geniusLv
          }
        }
        print("kekeke CheckPlayerInfo2EnterWorld", uin, t)
        if not AccountManager:baseinfo_check(uin, t) then
          AccountManager:requestRoomKickPlayer(uin)
        end
      end
    end)
  end
end

function CheckPlayerRideInfo2Summon(uin, horseId, isshapeshift)
  Log("kekeke CheckPlayerRideInfo2Summon")
  if IsLanRoom then
    if ClientCurGame and ClientCurGame:isInGame() then
      ClientCurGame:summonAccountHorse(uin, horseId, isshapeshift)
    end
    return
  end
  if GetClientInfo():isPureServer() and ClientCurGame:isInGame() then
    ClientCurGame:summonAccountHorse(uin, horseId, isshapeshift)
    return
  end
  if horseId == 4568 or horseId == 4570 then
    if ClientCurGame and ClientCurGame:isInGame() then
      ClientCurGame:summonAccountHorse(uin, horseId, isshapeshift)
    end
    return
  end
  threadpool:work(function()
    if AccountManager.baseinfo_check then
      local t
      if isshapeshift then
        t = {
          Riders = {
            {RiderID = horseId}
          }
        }
      else
        local storehorseDef = DefMgr:getStoreHorseByID(horseId)
        if not storehorseDef then
          AccountManager:requestRoomKickPlayer(uin)
          return
        end
        t = {
          Riders_lv = {
            {
              RiderID = storehorseDef.BaseHorseID,
              RiderLevel = storehorseDef.Level
            }
          }
        }
      end
      print("kekeke CheckPlayerRideInfo2Summon", uin, t)
      if t and not AccountManager:baseinfo_check(uin, t) then
        AccountManager:requestRoomKickPlayer(uin)
      elseif ClientCurGame and ClientCurGame:isInGame() then
        ClientCurGame:summonAccountHorse(uin, horseId, isshapeshift)
      end
    end
  end)
end

function CheckAccountHorseExpireTime(sObjId, horseId, uin)
  if not WorldMgr then
    return
  end
  threadpool:work(function()
    if AccountManager.baseinfo_check then
      local storehorseDef = DefMgr:getStoreHorseByID(horseId)
      if not storehorseDef then
        return
      end
      local t = {
        Riders_lv = {
          {
            RiderID = storehorseDef.BaseHorseID,
            RiderLevel = storehorseDef.Level
          }
        }
      }
      local objId = tonumber(sObjId)
      print("kekeke CheckAccountHorseExpireTime objId", objId)
      if not objId then
        return
      end
      print("kekeke CheckAccountHorseExpireTime", uin, t)
      if not AccountManager:baseinfo_check(uin, t) then
        local ActorMgr = CurWorld and CurWorld:getActorMgr()
        if ActorMgr and WorldMgr then
          local actorhorse = ActorMgr:findActorHorsebByWID(objId)
          local player = WorldMgr:getPlayerByUin(uin)
          local monsterDef = MonsterCsv:get(horseId)
          if actorhorse then
            local tips = GetS(71031)
            if player and monsterDef then
              tips = GetS(71031, player:getNickname(), monsterDef.Name)
            end
            actorhorse:onCheckAccountHorseExpireTime(tips)
          end
        end
      else
        print("CheckAccountHorseExpireTime ok")
      end
    end
  end)
end

function ClientStarConvertSuccess()
end

function SetTextureMainlandOrOverseas(szTextureName, szMainlandPath, szOverseasPath)
  if not szTextureName or #szTextureName <= 0 then
    return
  end
  local uiTexture = getglobal(szTextureName)
  if not uiTexture then
    return
  end
  local apiId = GetClientInfo():GetAppId()
  if apiId == 999 then
    local env = GetIWorldConfig():getGameData("game_env")
    if env == 10 or env == 12 then
      uiTexture:SetTexture(szOverseasPath)
    else
      uiTexture:SetTexture(szMainlandPath)
    end
  elseif 300 <= apiId then
    uiTexture:SetTexture(szOverseasPath)
  else
    uiTexture:SetTexture(szMainlandPath)
  end
end

isIOSShouQLogin = false

function setIsShouQLogin(isShouQ)
  if 45 == GetClientInfo():GetAppId() then
    if isShouQ == false and isIOSShouQLogin == true then
      isIOSShouQLogin = isShouQ
      if getglobal("MiniLobbyFrame"):IsShown() then
        MiniLobbyFrame_OnShow()
      end
    end
    isIOSShouQLogin = isShouQ
  end
end

function setShouQNickName(nickName)
  local ShouQNickName = "" .. nickName
  setkv("ShouQNickName", ShouQNickName, nil, 102)
end

function getShouQNickName()
  local nickName = getkv("ShouQNickName", nil, 102)
  return nickName
end

function isIOSShouQ()
  if GetClientInfo():GetAppId() == 45 then
    return true
  end
  return false
end

local isIOSShouQVersion

function iOSShouQCtrVer()
  isIOSShouQVersion = false
  if isIOSShouQ() and ns_version.ios_qq_ver and ns_version.ios_qq_ver.version_min then
    local clientVersion = GetClientInfo():GetClientVersion()
    local ver_min = GetClientInfo():clientVersionFromStr(ns_version.ios_qq_ver.version_min)
    if clientVersion >= ver_min then
      isIOSShouQVersion = true
    end
    if ns_version.ios_qq_ver and ns_version.ios_qq_ver.version_max then
      local ver_max = GetClientInfo():clientVersionFromStr(ns_version.ios_qq_ver.version_max)
      if clientVersion <= ver_max then
        isIOSShouQVersion = true
      else
        isIOSShouQVersion = false
      end
    end
  end
  return isIOSShouQVersion
end

function iOSShouQConfig(num, androidSQ)
  if androidSQ and isAndroidShouQ() then
    return true
  end
  if not iOSShouQCtrVer() then
    return false
  end
  if isIOSShouQLogin == false then
    return false
  end
  if isIOSShouQ() and ns_version and ns_version.ios_qq_login then
    local config = ns_version.ios_qq_login
    if num == 1 then
      if config.PullQQFriendData and config.PullQQFriendData == 1 then
        return true
      end
    elseif num == 2 then
      if config.QQFriendList and config.QQFriendList == 1 then
        return true
      end
    elseif num == 3 then
      if config.mainQQFriend and config.mainQQFriend == 1 then
        return true
      end
    elseif num == 4 then
      if config.roomInviteQQFriends and config.roomInviteQQFriends == 1 then
        return true
      end
    elseif num == 5 then
      if config.homeQQFriend and config.homeQQFriend == 1 then
        return true
      end
    elseif num == 6 then
      if config.QQSharePic and config.QQSharePic == 1 then
        return true
      end
    elseif num == 7 then
      if config.QQWaterSharingEntrance and config.QQWaterSharingEntrance == 1 then
        return true
      end
    elseif num == 8 then
      if config.mainQQMembershipIcon and config.mainQQMembershipIcon == 1 then
        return true
      end
    elseif num == 9 and config.QQMembershipIcon and config.QQMembershipIcon == 1 then
      return true
    end
  end
  return false
end

function iOSBindingQQIcon(num)
  if not iOSShouQCtrVer() then
    return false
  end
  if isIOSShouQ() and ns_version and ns_version.ios_qq_bind then
    local config = ns_version.ios_qq_bind
    if config.onshow and config.onshow == 1 and num == 1 then
      return true
    end
    if config.red_marks and config.red_marks == 1 and num == 2 then
      return true
    end
  end
  return false
end

local shouqChannelId

function getShouQChannelId()
  if GetClientInfo():isAndroid() and shouqChannelId == nil then
    shouqChannelId = InvocationBuilder():setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("GetShouqChannelId"):setSignature("()Ljava/lang/String;"):build():invokeStatic():getString()
  end
  return shouqChannelId
end

function isAndroidShouQ()
  if GetClientInfo():GetAppId() == 56 then
    return true
  end
  return false
end

function isShouQPlatform()
  local apiId = GetClientInfo():GetAppId()
  local isShouQ = false
  if apiId == 56 then
    isShouQ = true
  elseif isIOSShouQLogin and apiId == 45 then
    isShouQ = true
  end
  return isShouQ
end

function isDouyinCloudPlatform()
  local apiId = GetClientInfo():GetAppId()
  local isDouyinCloud = false
  if apiId == 60 then
    isDouyinCloud = true
  end
  return isDouyinCloud
end

function isShouQAuthorize()
  local result = false
  if GetClientInfo():isAndroid() and isShouQPlatform() then
    result = InvocationBuilder():setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("ShouQTencentAuth"):setSignature("()Z"):build():invokeStatic():getBoolean()
  end
  return result
end

function isShouQTencentVip(uin, ret_callback)
  local selfUin = AccountManager:getUin()
  if not uin or selfUin ~= tonumber(uin) then
    return false
  end
  local result = ReqShouQvip({
    callback = function(ret)
      ret_callback(uin)
    end
  })
  if type(result) == "number" and (LuaInterface:band(result, 1) ~= 0 or LuaInterface:band(result, LuaInterface:lshift(1, 1)) ~= 0) then
    return true
  end
  return false
end

function BindOpenId(openId)
  Log("kekeke BindOpenId")
  threadpool:work(function()
    if openId == "" then
      WaitQQLoginResult = 1
      return
    else
      WaitQQLoginResult = 2
    end
    OpenId = openId
    local needUpdate = true
    if AccountManager.other_baseinfo then
      local ret, baseInfo = AccountManager:other_baseinfo(AccountManager:getUin())
      print("kekeke BindOpenId baseInfo", baseInfo)
      if ret == ErrorCode.OK and baseInfo.extra.openid and baseInfo.extra.openid == openId then
        needUpdate = false
      end
    end
    if AccountManager.update_openid and needUpdate then
      AccountManager:update_openid(openId)
    end
    if getglobal("FriendFrame"):IsShown() then
      UpdateQQAuthorizeBtnState()
    end
  end)
end

function UserInfoResult(userinfo)
  WaitQQUserInfo = false
  if userinfo and userinfo ~= "" then
    local info = JSON:decode(userinfo)
    vip.QQUserInfo = info.data
    print("kekeke QQUserInfo", vip.QQUserInfo)
    local curIsVip = vip.isQQVip
    if vip.QQUserInfo.is_svip > 0 then
      vip.isQQVip = true
    else
      vip.isQQVip = false
    end
    if curIsVip ~= vip.isQQVip then
      RemindOpenVipRedTag()
    end
    if vip.isQQVip then
      WWW_ma_qq_member_action(OpenId, "is_qq_member_vip", 1, OnQQVipRewardState)
    end
  end
end

function OnQQVipRewardState(data)
  WaitQQVipRewardState = false
  local hasReward = false
  for k, v in pairs(data) do
    if ns_ma.reward_list[k] then
      ns_ma.reward_list[k].stat = v.stat
    else
      ns_ma.reward_list[k] = v
    end
    if v.stat == 1 then
      hasReward = true
    end
  end
  if getglobal("VipQQFrame"):IsShown() then
    UpdateVipRewards()
  else
    ShowMiniLobbyQQVipBtnRedTag()
  end
end

function GetOwnOpenId()
  local openId = ""
  if AccountManager.other_baseinfo then
    local ret, baseInfo = AccountManager:other_baseinfo(AccountManager:getUin())
    if ret == ErrorCode.OK and baseInfo.extra.openid then
      openId = baseInfo.extra.openid
    end
  end
  return openId
end

function GetGameMapDesc()
  if not CurWorld then
    return ""
  end
  if CurWorld:isFreeMode() then
    return "free"
  elseif CurWorld:isSurviveMode() then
    return "survive"
  elseif CurWorld:isCreativeMode() or CurWorld:isCreateRunMode() then
    return "creative"
  elseif CurWorld:isExtremityMode() then
    return "extremity"
  elseif CurWorld:isGameMakerMode() then
    return "maker"
  elseif CurWorld:isGameMakerRunMode() then
    return "makerRun"
  end
end

function RandFetchTable(num, t)
  local size = tonumber(#t)
  if num > size then
    return nil
  end
  local t_extract = {}
  for i = 1, num do
    local rand = math.random(i, size)
    local tmp = t[rand] or rand
    t[rand] = t[i] or i
    t[i] = tmp
    table.insert(t_extract, tmp)
  end
  return t_extract
end

function StringSplit(str, delimiter)
  if str == nil or str == "" or delimiter == nil then
    return nil
  end
  local result = {}
  for match in (str .. delimiter):gmatch("(.-)" .. delimiter) do
    table.insert(result, match)
  end
  return result
end

FontStringAdaptiveSwitch = 1

function GetFontStringAdaptiveSwitch()
  return FontStringAdaptiveSwitch
end

local gCltVerStr = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) .. getPatchVerStr()

function UpdateUI_WaterMark(font)
  if not font then
    return
  end
  local time = AccountManager:getSvrTime()
  local timeText = "N/A"
  local gOSCountry = get_game_country_os()
  local gAcountCountry = get_game_country(true)
  local gIPCountry = get_country_ip()
  local gLogicCountry = get_game_country()
  if 0 < time then
    timeText = "[" .. os.date("%m", time) .. "/" .. os.date("%d", time) .. "]" .. os.date("%H", time) .. ":" .. os.date("%M", time) .. ""
  end
  local isOversea = get_game_env() >= 10
  local text = GetMyUin() .. "   " .. timeText .. " " .. get_game_env() .. "  [" .. GetClientInfo():getApiId() .. "]" .. (string.len(gAcountCountry) ~= 0 and "[" .. gAcountCountry .. "]" or "") .. "[" .. (string.len(gLogicCountry) ~= 0 and gLogicCountry or "") .. (string.len(gOSCountry) ~= 0 and "." .. gOSCountry or "") .. (not string.len(gIPCountry) == 0 and "." .. gIPCountry or "") .. "]" .. gCltVerStr .. "#n"
  if isOversea then
    text = GetMyUin() .. "   " .. timeText .. " " .. get_game_env() .. "  [Global]" .. "[" .. GetClientInfo():getApiId() .. "]" .. (string.len(gAcountCountry) ~= 0 and "[" .. gAcountCountry .. "]" or "") .. "[" .. (string.len(gLogicCountry) ~= 0 and gLogicCountry or "") .. (string.len(gOSCountry) ~= 0 and "." .. gOSCountry or "") .. (string.len(gIPCountry) ~= 0 and "." .. gIPCountry or "") .. "]" .. gCltVerStr .. ""
  end
  if GetInst("MainV2Config"):isUseMainV2() and type(font) ~= "string" and tolua.cast(font, "miniui.GTextField") then
    font:setText(text)
    return
  end
  if type(font) == "string" then
    getglobal(font):SetText(text)
  else
    local time = AccountManager:getSvrTime()
    local timeText = "N/A"
    if 0 < time then
      timeText = "[" .. os.date("%m", time) .. "/" .. os.date("%d", time) .. "]" .. os.date("%H", time) .. ":" .. os.date("%M", time)
    end
    local isOversea = get_game_env() >= 10
    local text = GetMyUin() .. "    " .. timeText .. " " .. get_game_env() .. "  [" .. GetClientInfo():getApiId() .. "]" .. gCltVerStr
    if isOversea then
      text = GetMyUin() .. "    " .. timeText .. " " .. get_game_env() .. "  [" .. "Global" .. "]" .. "[" .. GetClientInfo():getApiId() .. "]" .. gCltVerStr
    end
    font:setText(text)
  end
end

function ShowLoadLoopFrame(isShow, fromTag)
end

function HideLoadLoopFrameByTag(fromTag)
  if fromTag and type(fromTag) == "string" then
    if getglobal("LoadLoopFrame"):GetClientString() == fromTag then
      getglobal("LoadLoopFrame"):Hide()
    elseif not LuaInterface or LuaInterface:isdebug() then
    end
  elseif LuaInterface and LuaInterface:isdebug() then
    ShowGameTips("HideLoadLoopFrameByTag fromTag\229\143\130\230\149\176\231\188\186\229\176\145\230\136\150\231\177\187\229\158\139\228\184\141\229\175\185")
  end
end

local L_LoadLoopFrame2_AutoTime_Seq

function ShowLoadLoopFrame2(isShow, fromTag, timeout, loopDesc, bkgName)
  if GetInst("MiniUIManager"):IsShown("SocialHallRewardAutoGen") then
    return
  end
  loopDesc = loopDesc or ""
  if bkgName and bkgName ~= "" then
    getglobal(bkgName):Show()
    getglobal("LoadLoopFrame2Tex"):SetAnchorOffset(0, -28)
    if bkgName == "LoadLoopFrame2Bkg" then
      getglobal("LoadLoopFrame2Desc"):SetTextColor(0, 0, 0)
    else
      getglobal("LoadLoopFrame2Desc"):SetTextColor(117, 53, 153)
    end
  end
  getglobal("LoadLoopFrame2Desc"):SetText(loopDesc)
  local loopFrameObj = getglobal("LoadLoopFrame2")
  if not loopFrameObj then
    if LuaInterface and LuaInterface:isdebug() then
      ShowGameTips("ShowLoadLoopFrame2 getglobal \232\191\148\229\155\158nil")
    end
    return
  end
  if L_LoadLoopFrame2_AutoTime_Seq then
    threadpool:kick(L_LoadLoopFrame2_AutoTime_Seq)
    L_LoadLoopFrame2_AutoTime_Seq = nil
  end
  if isShow then
    if fromTag and type(fromTag) == "string" then
      loopFrameObj:Show()
      if LuaInterface and LuaInterface:isdebug() then
        getglobal("LoadLoopFrame2Tag"):SetText(fromTag)
      end
      timeout = timeout or 30
      if "number" == type(timeout) and 0 < timeout then
        L_LoadLoopFrame2_AutoTime_Seq = threadpool:delay(timeout, function()
          HideLoadLoopFrame2()
        end)
      end
    elseif LuaInterface and LuaInterface:isdebug() then
      ShowGameTips("ShowLoadLoopFrame2 fromTag\229\143\130\230\149\176\231\188\186\229\176\145\230\136\150\231\177\187\229\158\139\228\184\141\229\175\185")
    end
  else
    loopFrameObj:Hide()
  end
end

function IsShowLoadLoopFrame2()
  local loopFrameObj = getglobal("LoadLoopFrame2")
  return loopFrameObj and loopFrameObj:IsShown()
end

function HideLoadLoopFrame2(fromTag)
  if L_LoadLoopFrame2_AutoTime_Seq then
    threadpool:kick(L_LoadLoopFrame2_AutoTime_Seq)
    L_LoadLoopFrame2_AutoTime_Seq = nil
  end
  if getglobal("LoadLoopFrame2") and getglobal("LoadLoopFrame2"):IsShown() then
    getglobal("LoadLoopFrame2"):Hide()
  end
  if fromTag and "string" == type(fromTag) and LuaInterface and LuaInterface:isdebug() then
    ShowGameTips("HideLoadLoopFrame2 fromTag=" .. fromTag)
  end
end

local L_LoadLoopFrame3_AutoTime_Seq

function ShowLoadLoopFrame3(isShow, fromTag)
  if isShow then
    if fromTag and type(fromTag) == "string" then
      getglobal("LoadLoopFrame3"):Show()
      if LuaInterface and LuaInterface:isdebug() then
        getglobal("LoadLoopFrame3Tag"):SetText(fromTag)
      end
    elseif LuaInterface and LuaInterface:isdebug() then
      ShowGameTips("ShowLoadLoopFrame3 fromTag\229\143\130\230\149\176\231\188\186\229\176\145\230\136\150\231\177\187\229\158\139\228\184\141\229\175\185")
    end
    if L_LoadLoopFrame3_AutoTime_Seq then
      threadpool:kick(L_LoadLoopFrame3_AutoTime_Seq)
      L_LoadLoopFrame3_AutoTime_Seq = nil
    end
    L_LoadLoopFrame3_AutoTime_Seq = threadpool:delay(30, function()
      HideLoadLoopFrame3()
    end)
  else
    HideLoadLoopFrame3()
  end
end

function HideLoadLoopFrame3(fromTag)
  if L_LoadLoopFrame3_AutoTime_Seq then
    threadpool:kick(L_LoadLoopFrame3_AutoTime_Seq)
    L_LoadLoopFrame3_AutoTime_Seq = nil
  end
  if getglobal("LoadLoopFrame3") and getglobal("LoadLoopFrame3"):IsShown() then
    getglobal("LoadLoopFrame3"):Hide()
  end
  if fromTag and "string" == type(fromTag) and LuaInterface and LuaInterface:isdebug() then
    ShowGameTips("HideLoadLoopFrame3 fromTag=" .. fromTag)
  end
end

_G.UIEvent = {}
local UIEvent = _G.UIEvent

function UIEvent.postOnClick()
  GameEventQue:postOnClick(this:GetName())
  if this:GetName() == "RoomUIFrameSetOptionSpamPreventionSelectMinutes" then
    SelectMinutes_OnClick()
  end
end

function UIEvent.postOnCheck()
  local szUIName = this:GetName()
  local checked = 0
  local bkg = getglobal(szUIName .. "Bkg")
  local point = getglobal(szUIName .. "Point")
  local name = getglobal(szUIName .. "Name")
  if point:GetRealLeft() - bkg:GetRealLeft() > 20 then
    checked = false
    point:SetPoint("left", szUIName, "left", 0, 0)
    this:SetText(GetS(21743))
  else
    checked = true
    point:SetPoint("right", szUIName, "right", 0, 0)
    this:SetText(GetS(21742))
  end
  GameEventQue:postOnCheck(szUIName, checked)
end

function UIEvent.postOnFocusLost()
  GameEventQue:postOnFocusLost(this:GetName())
end

function UIEvent.postOnEnterPressed()
  GameEventQue:postOnEnterPressed(this:GetName())
end

function UIEvent.postOnMouseEnter(...)
  GameEventQue:postOnMouseEnter(this:GetName())
end

function UIEvent.postOnMouseLeave(...)
  GameEventQue:postOnMouseLeave(this:GetName())
end

function UIEvent.postOnMouseDownUpdate()
  if arg1 < 0.5 then
    return
  end
  GameEventQue:postOnMouseDownUpdate(this:GetName())
end

function UIEvent.postOnMouseUp()
  if GetClientInfo():isMobile() then
    GameEventQue:postOnMouseUp(this:GetName())
  end
end

function UIEvent.postOnMouseDown()
  GameEventQue:postOnMouseDown(this:GetName())
end

function getServerTime()
  if GetClientInfo().getSvrTime and GetClientInfo():getSvrTime() ~= 0 then
    return GetClientInfo():getSvrTime()
  else
    return AccountManager:getSvrTime()
  end
end

function CppOpenUI(name, param)
  local ok, t_param = pcall(JSON.decode, JSON, param)
  if name == "MiniUIRiddlesMain" then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ingame"
    })
    GetInst("MiniUIManager"):OpenUI("main_lanternriddle", "miniui/miniworld/ingame", "MiniUIRiddlesMain", t_param)
  elseif name == "spittingShelter" then
    getglobal("spittingShelter"):Show()
  elseif name and name ~= "" then
    GetInst("UIManager"):Open(name, t_param)
  end
end

function PlayerCloseUI(player, name, param)
  local ok, t_param = pcall(JSON.decode, JSON, param)
  if name == "MiniUIRiddlesMain" and g_F3897TempFlag[t_param.objId] then
    g_F3897TempFlag[t_param.objId].objId = 0
  end
end

function IsIgnoreReplace(str, ignoreTable)
  if not str then
    return false
  end
  ignoreTable = ignoreTable or {}
  if ignoreTable.CheckMiniAccountNick then
    local subStr = string.match(str, "[0-9]+") or ""
    return subStr == tostring(GetMyUin())
  end
  if ignoreTable.CheckMiniUrl == true then
    local url1 = ClientUrl:GetUrlString("HttpMini1Check1", "")
    local url2 = ClientUrl:GetUrlString("HttpMini1Check2", "")
    local url3 = ClientUrl:GetUrlString("HttpMini1Check3", "")
    local url4 = ClientUrl:GetUrlString("HttpMini1Check4", "")
    if url1 == "" then
      url1 = nil
    end
    if url2 == "" then
      url2 = nil
    end
    if url3 == "" then
      url3 = nil
    end
    if url4 == "" then
      url4 = nil
    end
    local miniList = {
      url1,
      url2,
      url3,
      url4
    }
    for key, value in pairs(miniList) do
      if string.match(str, value) then
        return true
      end
    end
    return false
  end
  return false
end

CommonNewPlayerGuide = {IsClick = false, CallBack = nil}

function CommonNewPlayerGuide_ResetUI(isShow, isShowArrow, isShowSkipBtn)
  if isShow then
    getglobal("CommonNewPlayerGuide"):Show()
    if isShowArrow then
      getglobal("CommonNewPlayerGuideTipBkg"):Show()
      getglobal("CommonNewPlayerGuideTipArrow"):Show()
      getglobal("CommonNewPlayerGuideTipInfo"):Show()
    end
    if isShowSkipBtn then
      getglobal("CommonNewPlayerGuideGuideSkip"):Show()
    end
  else
    getglobal("CommonNewPlayerGuide"):Hide()
    getglobal("CommonNewPlayerGuideTipBkg"):Hide()
    getglobal("CommonNewPlayerGuideTipArrow"):Hide()
    getglobal("CommonNewPlayerGuideTipInfo"):Hide()
    getglobal("CommonNewPlayerGuideGuideSkip"):Hide()
  end
end

function CommonNewPlayerGuide_ResetData(isClick, callBack)
  CommonNewPlayerGuide.IsClick = isClick or false
  CommonNewPlayerGuide.CallBack = callBack
end

function CommonNewPlayerGuide_ExitBtnClick()
  if CommonNewPlayerGuide.IsClick then
    CommonNewPlayerGuide.CallBack()
    CommonNewPlayerGuide_ResetUI()
    CommonNewPlayerGuide_ResetData()
  end
end

function CommonArrToString(arr)
  local strIDs = ""
  for index = 1, #arr do
    local id = arr[index]
    strIDs = strIDs .. string.format("%d", id)
    if arr[index + 1] then
      strIDs = strIDs .. ","
    end
  end
  return strIDs
end

function GetFutureTime(_futureDays, _hour)
  local curTimestamp = getServerTime()
  local dayTimestamp = 86400
  local newTime = curTimestamp + dayTimestamp * _futureDays
  local newDate = os.date("*t", newTime)
  return os.time({
    year = newDate.year,
    month = newDate.month,
    day = newDate.day,
    hour = _hour,
    minute = newDate.minute,
    second = newDate.second
  })
end

function ReceiveItemLogic(propDef, nJump, reportId, reportKey)
  if propDef and propDef.ItemId then
    if propDef.IsWareHouse == 2 then
      local list = {
        {
          id = propDef.ItemId,
          num = propDef.ItemNum
        }
      }
      SetGameRewardFrameInfo(GetS(3160), list, GetS(70592), function()
        standReportEvent(reportId, reportKey, "Sure", "click")
      end, {
        GetS(4756),
        function()
          standReportEvent(reportId, reportKey, "Details", "click")
          local shoptabDta = GetInst("ShopDataManager"):getTabData()
          ShopJumpTabView(shoptabDta.customSkinLib, nJump)
        end
      })
      standReportEvent(reportId, reportKey, "-", "view", {
        standby1 = propDef.ItemId,
        standby2 = propDef.ItemNum
      })
      standReportEvent(reportId, reportKey, "Sure", "view")
      standReportEvent(reportId, reportKey, "Details", "view")
    elseif propDef.IsWareHouse == 1 then
      if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
        DefMgr:getItemDef(propDef.ItemId).ID
      }) then
        StashIsFullTips()
        return
      else
        local list = {
          {
            id = propDef.ItemId,
            num = propDef.ItemNum
          }
        }
        SetGameRewardFrameInfo(GetS(3160), list, GetS(3401), function()
          standReportEvent(reportId, reportKey, "Sure", "click")
        end, {
          GetS(3056),
          function()
            standReportEvent(reportId, reportKey, "ToStoreHouse", "click")
            local shoptabDta = GetInst("ShopDataManager"):getTabData()
            ShopJumpTabView(shoptabDta.warehouse, nJump)
          end
        })
        standReportEvent(reportId, reportKey, "-", "view", {
          standby1 = propDef.ItemId,
          standby2 = propDef.ItemNum
        })
        standReportEvent(reportId, reportKey, "Sure", "view")
        standReportEvent(reportId, reportKey, "ToStoreHouse", "view")
      end
    elseif propDef.IsWareHouse == 0 then
      local list = {
        {
          id = propDef.ItemId,
          num = propDef.ItemNum
        }
      }
      SetGameRewardFrameInfo(GetS(3160), list, "", function()
        standReportEvent(reportId, reportKey, "Sure", "click")
      end)
      standReportEvent(reportId, reportKey, "-", "view", {
        standby1 = propDef.ItemId,
        standby2 = propDef.ItemNum
      })
      standReportEvent(reportId, reportKey, "Sure", "view")
      if ClientCurGame and ClientCurGame.getMainPlayer and ClientCurGame:getMainPlayer() then
        ClientCurGame:getMainPlayer():gainItems(propDef.ItemId, propDef.ItemNum)
      end
    end
  end
end

function DeliverCalendarEvent(type, code)
  if type == 4 then
    GetInst("MiniUIManager"):GetCtrl("main_birthday_party_countdown"):SubscribeCallBack(code)
  elseif type == 5 and GetInst("MiniUIManager"):GetCtrl("activity_douluo_subscribe") then
    GetInst("MiniUIManager"):GetCtrl("activity_douluo_subscribe"):SubscribeCallBack(code)
  end
end

function PlayStoreSound2DCloseBGMusic(path)
  if path and path ~= "" then
    local isStopBgMusic = GetIWorldConfig():getGameDataPath("GameData.Settinig", "soundopen")
    GetMusicManager():PlayStoreSound2D(path, isStopBgMusic == 1)
  end
end

function DeliverAdEvent(platformId, positionId, code)
  print("DeliverAdEvent", code)
  if code == 1001 then
    GetInst("AdService"):Ad_Finish(positionId, function(ad_info)
      StatisticsADNew("finish", positionId, ad_info)
      AdReport({
        platformId = platformId,
        positionId = positionId,
        ad_info = ad_info
      })
    end)
  end
end

function SetPlayerWeaponSkinIcon(uin, msg, gui, isFui)
  if not CurWorld then
    return
  end
  local player = CurWorld:getActorMgr():findPlayerByUin(uin)
  if player then
    local itemid = player:getCurToolID()
    local skinid = WeaponSkin_HelperModule:GetSkinID(uin, itemid)
    if msg.skinid then
      skinid = msg.skinid
    end
    local config = ns_shop_all_skinid_weaponskin_config[skinid] and ns_shop_all_skinid_weaponskin_config[skinid][1] or {}
    msg.skinid = skinid
    if config and config.EffectBtn ~= 0 then
      local weaponloader = gui
      for key, value in pairs(ns_shop_forever_weaponskin_config) do
        if value.SkinID == skinid then
          if GetInst("ShopService"):CheckSkinWeaponRes(skinid) == 0 then
            if isFui then
              gui:setURL(string.format("ui/gunicons/%d.png", value.Photo))
              gui:setVisible(true)
              break
            end
            gui:SetTexture(string.format("ui/gunicons/%d.png", value.Photo))
            break
          end
          if isFui then
            gui:setURL("ui/gunicons/weapon_default.png")
            break
          end
          gui:SetTexture("ui/gunicons/weapon_default.png")
          break
        end
      end
    end
  end
end

function AdReport(tbl)
  local platformId = tbl.platformId
  local positionId = tbl.positionId
  local ad_info = tbl.ad_info
  
  local function callback(ret)
    if not ret or ret.ret == 0 then
    end
  end
  
  local url = g_http_root .. "miniw/business_advert?"
  local ip = ""
  local accountDelay = 0
  if AccountManager.get_outer_ip_and_delay then
    ip, accountDelay = AccountManager:get_outer_ip_and_delay()
  end
  local device_system = ""
  local devinfo = type(AdGetDeviceInfo) == "function" and AdGetDeviceInfo() or nil
  if devinfo and devinfo.SystemVersion and devinfo.Platform then
    device_system = string.format("%s%s", devinfo.SystemVersion, devinfo.Platform)
  end
  local content = JSON:encode({
    AD_Position = positionId,
    AD_Platform_ID = platformId,
    Uin = AccountManager:getUin() or 0,
    ts = ad_info.finish.ts,
    Version = GetClientInfo():clientVersionFromStr(GetClientInfo():GetClientVersionStr()) or "nil",
    ApiID = GetClientInfo():getApiId() or 999,
    Country = type(gFunc_getCountry) == "function" and gFunc_getCountry() or nil,
    BuyerIP = ip,
    DeviceID = GetClientInfo():getDeviceID() or "",
    DeviceSystem = device_system,
    AD_Type = ad_info.type,
    OS_Type = GetClientInfo():getPlatformStr() or "",
    log_id = get_log_id() or "nil",
    scene_id = get_scene_id() or "nil",
    game_session_id = get_game_session_id() or "nil",
    session_id = get_session_id() or "nil"
  })
  local base64_encode_content = ns_http.func.base64_encode(content)
  print("base64_encode_content", base64_encode_content)
  local params = {
    act = "ad_data_report",
    content = base64_encode_content,
    is_base64 = 1
  }
  print("params", params)
  local paramsStr, md5 = http_getParamMD5(params)
  url = url .. paramsStr .. "&md5=" .. md5
  print("AdReport positionId = ", positionId, " url = ", url)
  ns_http.func.rpc(url, callback, nil, nil, true, true, true)
end

function ShowNativeAd(platformId, positionId, width, height, marginLeft, topMargin)
  if GetClientInfo():isPC() then
    return
  end
  
  local function callback(result, ad_info)
    if result then
      threadpool:work(function()
        GetInst("AdService"):Ad_StartPlay(positionId, function()
          if GetClientInfo():isAndroid() then
            InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("showNativeAd"):setSignature("(IIIIII)V"):addInt(platformId):addInt(positionId):addInt(width):addInt(height):addInt(marginLeft):addInt(topMargin):build():invokeStatic()
          elseif GetClientInfo():isApple() then
            luaoc.callStaticMethod("AdvertisementsManager", "showNativeAd", {
              platformId = ad_info.platform_id,
              positionId = positionId,
              width = width,
              height = height,
              marginLeft = marginLeft,
              topMargin = topMargin
            })
          end
          if positionId == 17 then
            local cid = getReportGameCid()
            AD_StandReportEventShow(cid, positionId)
          elseif positionId == 19 then
            AD_StandReportEventShow("0", 19)
          end
        end)
      end)
    end
  end
  
  local ad_info = ad_data_new.GetAdInfoByPosId(positionId)
  if ad_info then
    local result = ad_data_new.canShow(positionId, ad_info, nil, true) or false
    callback(result, ad_info)
  else
    GetInst("AdService"):IsAdCanShow(positionId, callback, nil, true)
  end
end

function RemoveNativeAd(platformId, positionId)
  if GetClientInfo():isPC() then
    return
  end
  threadpool:work(function()
    if GetClientInfo():isAndroid() then
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("removeNativeAd"):setSignature("(II)V"):addInt(platformId):addInt(positionId):build():invokeStatic()
    elseif GetClientInfo():isApple() then
      luaoc.callStaticMethod("AdvertisementsManager", "removeNativeAd", {
        platformId = tostring(platformId),
        positionId = tostring(positionId)
      })
    end
  end)
end

local tabCode = "\t"
local deep = 1

function ReadTable(tableData, deep)
  local function StrAddTab(str, deep)
    for i = 1, deep do
      str = str .. tabCode
    end
    return str
  end
  
  local function StrTabKey(key)
    if type(key) == "string" then
      return key
    else
      return "[" .. key .. "]"
    end
  end
  
  local str = "{\n"
  for key, val in pairs(tableData) do
    if type(val) == "boolean" then
      str = StrAddTab(str, deep)
      if val then
        str = str .. StrTabKey(key) .. " = " .. "true" .. ",\n"
      else
        str = str .. StrTabKey(key) .. " = " .. "false" .. ",\n"
      end
    elseif type(val) == "table" then
      str = StrAddTab(str, deep)
      deep = deep + 1
      str = str .. StrTabKey(key) .. " = " .. ReadTable(val, deep)
      deep = deep - 1
      str = StrAddTab(str, deep)
      str = str .. "},\n"
    elseif type(val) == "userdata" then
      str = StrAddTab(str, deep)
      str = str .. StrTabKey(key) .. " = 'userdata',\n"
    else
      str = StrAddTab(str, deep)
      if type(val) == "string" then
        str = str .. StrTabKey(key) .. " = [[" .. val .. "]],\n"
      else
        str = str .. StrTabKey(key) .. " = " .. val .. ",\n"
      end
    end
  end
  return str
end

function GetTable2Str(data)
  deep = 1
  local str = "local val = \n"
  str = str .. ReadTable(data, deep)
  str = str .. "}\n"
  return str
end

function WriteDataToDisk(filename, data)
  local str = "local tab = \n"
  if type(data) == "table" then
    str = str .. ReadTable(data, deep)
    str = str .. "}\n"
  elseif type(data) == "string" then
    str = str .. data
  end
  local file = io.open(filename, "w+")
  file:write(str)
  file:close()
end

function DelDumplicateLine(srcFile, destFile)
  srcFile = srcFile or "G:/miniw/client/miniGame/Assetruntime/Script/ui/mobile/LuaPreLoadMgr.lua"
  destFile = destFile or "G:/miniw/client/miniGame/Assetruntime/Script/ui/mobile/LuaPreLoadMgr2.lua"
  
  local function trim1(s)
    return s:match("^()%s*$") and "" or s:match("^%s*(.*%S)")
  end
  
  local ok, err = xpcall(function()
    local str = ""
    local strSet = {}
    for line in io.lines(srcFile) do
      MiniLog("debug test ", line, type(line))
      local rawStr = trim1(line)
      if not strSet[rawStr] or line == "" or rawStr == "end" or line == "--[[" or line == "]]" or string.find(line, "{") or string.find(line, "}") or rawStr == "" or rawStr == "--]]" or rawStr == "--[[moveto stepload.lua" then
        str = str .. line .. "\n"
        strSet[rawStr] = rawStr
      end
    end
    local file = io.open(destFile, "w+")
    file:write(str)
    file:close()
  end, debug.traceback)
end

local callfuncSeq = {}

function PrintFuncCostTime(callback, tag)
  tag = tag or debug.traceback()
  if callback then
    callfuncSeq[callback] = socket.gettime()
    callback()
    local costTime = socket.gettime() - callfuncSeq[callback]
    if 0.1 < costTime then
      MiniLog("qiwi test cost time:", costTime, tag)
    end
  end
  callfuncSeq[callback] = nil
end

local costTime = {}

function PrintCodeCostTime(tag, extraTag)
  if costTime[tag] then
    local costTime = socket.gettime() - costTime[tag]
    if 0.1 < costTime then
    end
  end
  costTime[tag] = socket.gettime()
end

function gb_HideLoadingFrame()
  getglobal("LoadingFrame"):Hide()
end

function gb_ShowARFactoryView()
  if not if_open_ar_factory() then
    ShowGameTips(GetS(100264))
    return
  end
  local arFactory = {
    breakRuleTips1 = 10579,
    breakRuleTips2 = 10580,
    inGameTips = 20226,
    fullSeatTips = 20235,
    statisticsId = 50000
  }
  if ns_data.IsGameFunctionProhibited("u", arFactory.breakRuleTips1, arFactory.breakRuleTips2) then
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(arFactory.inGameTips))
    return
  end
  statisticsGameEvent(arFactory.statisticsId, "%lls", "SkinARCameraBtn")
  statisticsGameEvent(arFactory.statisticsId, "%lls", "StartARCameraBtn")
  GetInst("UIManager"):Open("ShopARFactory", {entryType = 1})
  statisticsGameEventNew(50010, 2)
  standReportEvent("22", "SHOP_AVATAR_FRAME", "MiniStarWorkShop", "click")
end

function SetSkinQualityBg(skinDef, ui)
  local quality = 1
  if skinDef then
    quality = ItemUseSkinDefTools:getSkinQuality(skinDef.ID)
  end
  ui:SetTexture("ui/mobile/texture2/bigtex/img_block0" .. quality .. ".png")
end

function SetAvatarQualityBg(modelid, ui)
  local quality = 1
  quality = ItemUseSkinDefTools:getAvatarQuality(modelid)
  ui:SetTexUV("img_prop0" .. quality)
end

function SetItemQualityBg(itemid, ui)
  local quality = 1
  quality = ItemUseSkinDefTools:getItemQuality(itemid)
  ui:SetTexUV("img_small_prop0" .. quality)
end

function SetAvatarListQualityBg(modelIDList, ui)
  local quality = 1
  for index, value in pairs(modelIDList) do
    quality = math.max(quality, ItemUseSkinDefTools:getAvatarQuality(value.ModelID))
  end
  ui:SetTexture("ui/mobile/texture2/bigtex/img_block0" .. quality .. ".png")
end

function SetSeatInfoQualityBg(seatInfo, ui)
  local quality = 1
  if seatInfo then
    for key, value in pairs(seatInfo) do
      if value.cfg then
        quality = math.max(quality, ItemUseSkinDefTools:getAvatarQuality(value.cfg.ModelID))
      end
    end
  end
  ui:SetTexture("ui/mobile/texture2/bigtex/img_block0" .. quality .. ".png")
end

function GetValidEffectPath(effectName)
  local fullPath = "particles/" .. effectName .. ".ent"
  if not gFunc_isFileExist(fullPath) then
    fullPath = "particles/" .. effectName .. ".prefab"
  end
  return fullPath
end

function OpenCommonHelp(title, desc, frameStrata, frameLevel)
  local param = {}
  param.title = title
  param.desc = desc
  param.frameStrata = frameStrata
  param.frameLevel = frameLevel
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):OpenUI("commonHelpMain", "miniui/miniworld/commonHelpMain", "commonHelpMainAutoGen", param)
end

function CloseCommonHelp()
  GetInst("MiniUIManager"):CloseUI("commonHelpMainAutoGen", true)
end

function OpenVehicleActioner()
  local param = {}
  param.disableOperateUI = false
  HideAllFrame(nil, true)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_miniwork"
  })
  GetInst("MiniUIManager"):OpenUI("vehicleActionerMain", "miniui/miniworld/vehicleActioner", "vehicleActionerMainAutoGen", param)
end

function OpenExtremityTipsFrame()
  HideAllFrame(nil, false)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_ingame"
  })
  GetInst("MiniUIManager"):OpenUI("extremityTips", "miniui/miniworld/extremityTips", "extremityTipsAutoGen")
end

function CloseExtremityTipsFrame()
  GetInst("MiniUIManager"):CloseUI("extremityTipsAutoGen", true)
end

function CheckMapVersionIsValid(mapInfo)
  if mapInfo.client_ver > 0 and GetChannelConfig():getVersionParamInt("DownMapCheckCltVer", 1) == 1 and math.floor(mapInfo.client_ver / 256) > math.floor(GetClientInfo():GetClientVersion() / 256) then
    ShowGameTips(GetS(4028))
    return false
  end
  return true
end
