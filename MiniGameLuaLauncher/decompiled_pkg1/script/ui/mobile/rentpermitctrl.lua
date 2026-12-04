RentPermitCtrl = {
  subRoomPanelShow = false,
  rentRoomInfo = {},
  t_btnConfig = {
    {
      bit = 1,
      name = 9608,
      mapPermitId = ENABLE_DESTROYBLOCK
    },
    {
      bit = 2,
      name = 9609,
      mapPermitId = ENABLE_PLACEBLOCK
    },
    {
      bit = 4,
      name = 9610,
      mapPermitId = ENABLE_PICKUP
    },
    {
      bit = 3,
      name = 9612,
      mapPermitId = ENABLE_USEITEM
    },
    {
      bit = 5,
      name = 9611,
      mapPermitId = ENABLE_ATTACK
    },
    {
      bit = 13,
      name = 9674,
      mapPermitId = ENABLE_ATTACK
    }
  },
  noticeOnlyAShow = false,
  RentSubPermitsItemTitle = {
    {open = 9662, close = 9663},
    {open = 9664, close = 9665},
    {open = 9666, close = 9667},
    {open = 9668, close = 9669},
    {open = 9670, close = 9671},
    {open = 9672, close = 9673}
  },
  noticeInfo = {}
}

function RentPermitCtrl:SetPlayerPermitUI(uin, pos, value)
  local btn_num = 5
  local ui_name = "RoomUIFrameFuncOptionCSAuthorityBtn"
  for i = 1, btn_num do
    local permit_btn = getglobal(ui_name .. i)
    local tick_pic = getglobal(permit_btn:GetName() .. "Tick")
    local uin_orginal = permit_btn:GetParentFrame():GetClientUserData(0)
    local pos_orginal = permit_btn:GetClientUserData(0)
    if uin == uin_orginal and pos == pos_orginal then
      if value == true then
        tick_pic:Show()
      else
        tick_pic:Hide()
      end
    end
  end
  if pos == CS_PERMIT_OPERATE_CLEAR then
    if PermitsCallModuleScript("getCSPlayerPermits", uin, CS_PERMIT_OPERATE_CLEAR) == 0 then
      getglobal("RoomUIFrameFuncOptionPermitSwitchBtnNormal"):SetTextureTemplate("TemplateBkg24")
      getglobal("RoomUIFrameFuncOptionPermitSwitchBtnPushedBG"):SetTextureTemplate("TemplateBkg24")
    else
      getglobal("RoomUIFrameFuncOptionPermitSwitchBtnNormal"):SetTextureTemplate("TemplateBkg23")
      getglobal("RoomUIFrameFuncOptionPermitSwitchBtnPushedBG"):SetTextureTemplate("TemplateBkg23")
    end
  end
end

function RentPermitCtrl:IsRentRoom()
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    return false
  else
    return true
  end
end

function RentPermitCtrl:IsQuickUpRentRoom()
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    return false
  else
    local room_info = RentPermitCtrl.rentRoomInfo
    if room_info and room_info.isOneKeyRentRoom then
      return true
    else
      return false
    end
  end
end

function RentPermitCtrl:IsQuickUpRentDebugRoom()
  if self:IsQuickUpRentRoom() then
    local room_info = RentPermitCtrl.rentRoomInfo
    if room_info and room_info.isOneKeyRentRoom then
      return room_info.isRentDebug
    end
  end
  return false
end

function RentPermitCtrl:IsPersonalQuickUpRentRoom(checkTeam, checkUin)
  if self:IsQuickUpRentRoom() then
    local room_info = RentPermitCtrl.rentRoomInfo
    if room_info and room_info.personal and room_info.personal == 1 then
      local condition = true
      if checkTeam then
        condition = condition and 0 < (tonumber(room_info.teamid) or 0)
      end
      if checkUin then
        condition = condition and room_info.hostUin == checkUin
      end
      return condition
    end
  end
  return false
end

function RentPermitCtrl:IsSelfPersonalQuickUpRentRoom(checkTeam)
  return self:IsPersonalQuickUpRentRoom(checkTeam, AccountManager:getUin())
end

function RentPermitCtrl:IsActivityRentRoom()
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    return false
  else
    local room_info = RentPermitCtrl.rentRoomInfo
    if room_info and "string" == type(room_info.act_key) then
      return "" ~= room_info.act_key
    end
  end
  return false
end

function RentPermitCtrl:IsSocialRentRoom()
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    return false
  else
    local room_info = RentPermitCtrl.rentRoomInfo
    if room_info and room_info.fromowid and GetInst("SocialHallDataMgr") then
      return GetInst("SocialHallDataMgr"):IsSocialMap(room_info.fromowid)
    end
  end
  return false
end

function RentPermitCtrl:RoomPermissionShow()
  local ui_name = "RoomUIFrameSetOption"
  local roomPermits_toggle = getglobal("RoomPermissionRentToggle")
  local slider_plane = getglobal(ui_name .. "Plane")
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    slider_plane:SetHeight(884)
    getglobal("RoomUIFrameSetOptionNotice"):Hide()
  else
    RentPermitCtrl:ShowRentNotice()
  end
  roomPermits_toggle:Show()
  self.subRoomPanelShow = false
  self:SubPermitPanelState(self.subRoomPanelShow)
  self:RoomSubPermitShow()
  RentPermitCtrl:RoomOtherPermitShow()
  RentPermitCtrl:MusicSettingShow()
end

function RentPermitCtrl:MusicSettingShow()
end

function RentPermitCtrl:SubPermitPanelState(state)
  local ui_name = "RoomUIFrameSetOption"
  local roomPermits_toggle = getglobal("RoomPermissionRentToggle")
  local close_pic = getglobal(roomPermits_toggle:GetName() .. "Close")
  local open_pic = getglobal(roomPermits_toggle:GetName() .. "Open")
  local subPermits_panel = getglobal(ui_name .. "RentSubPermits")
  local disableItem_panel = getglobal(ui_name .. "DisableItem")
  local voiceItem_panel = getglobal(ui_name .. "RoomVoice")
  local slider_plane = getglobal(ui_name .. "Plane")
  local createMode = false
  if ClientCurGame and ClientCurGame:isInGame() and CurWorld and CurWorld:isGodMode() then
    createMode = true
  end
  if state == true then
    slider_plane:SetHeight(1200)
    subPermits_panel:SetPoint("top", ui_name .. "RoomPermits", "bottom", 0, 0)
    if CurWorld and CurWorld:ignoreSave() and not createMode then
      voiceItem_panel:SetPoint("top", subPermits_panel:GetName(), "bottom", 0, 10)
    else
      disableItem_panel:SetPoint("top", subPermits_panel:GetName(), "bottom", 0, 0)
    end
    open_pic:Hide()
    close_pic:Show()
    subPermits_panel:Show()
    if CheckIsNeeModify() then
      disableItem_panel:SetPoint("top", subPermits_panel:GetName(), "bottom", 0, 10)
      getglobal("RoomUIFrameSetOptionRandSpawn"):SetPoint("top", disableItem_panel:GetName(), "bottom", 0, 10)
    end
  else
    slider_plane:SetHeight(914)
    if CurWorld and CurWorld:ignoreSave() and not createMode then
      voiceItem_panel:SetPoint("top", ui_name .. "RoomPermits", "bottom", 0, 10)
    else
      disableItem_panel:SetPoint("top", ui_name .. "RoomPermits", "bottom", 0, 0)
    end
    open_pic:Show()
    close_pic:Hide()
    subPermits_panel:Hide()
    if CheckIsNeeModify() then
      slider_plane:SetHeight(998)
      disableItem_panel:SetPoint("top", ui_name .. "RoomPermits", "bottom", 0, 10)
      getglobal("RoomUIFrameSetOptionRandSpawn"):SetPoint("top", disableItem_panel:GetName(), "bottom", 0, 10)
    end
  end
end

local function getWolrdPermit(bit)
  if CurWorld and CurWorld.isGameMakerRunMode and CurWorld:isGameMakerRunMode() then
    if WorldMgr and WorldMgr.getBaseSettingManager then
      local manager = WorldMgr:getBaseSettingManager()
      if manager and manager:getPlayerPermit(bit) then
        return true
      end
    end
    return false
  end
  return true
end

function RentPermitCtrl:RoomSubPermitShow()
  local ui_name = "RoomUIFrameSetOptionRentSubPermitsItem"
  SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionRoomPermitsTitle", 9660)
  for i = 1, #self.t_btnConfig do
    local permit_switch = getglobal(ui_name .. i .. "Switch")
    local permit_name = getglobal(ui_name .. i .. "TitleName")
    permit_switch:SetClientUserData(0, self.t_btnConfig[i].bit)
    permit_switch:SetClientID(i)
    permit_name:SetText(GetS(self.t_btnConfig[i].name), 61, 69, 70)
    local permit_value = RentPermitsMgr:GetPermitValue(0, self.t_btnConfig[i].bit)
    local permit_can_operate = RentPermitsMgr:GetPermitCanShow(AccountManager:getUin(), self.t_btnConfig[i].bit)
    if getWolrdPermit(self.t_btnConfig[i].mapPermitId) then
      permit_switch:Enable()
      SetSwitchBtnState(permit_switch:GetName(), permit_value)
    else
      SetSwitchBtnState(permit_switch:GetName(), 0)
      permit_switch:Disable()
    end
    permit_value = permit_value == 0 and true or false
    local permit_title = getglobal(ui_name .. i .. "Title")
    if permit_value or not getWolrdPermit(self.t_btnConfig[i].mapPermitId) then
      SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth(permit_title:GetName(), RentPermitCtrl.RentSubPermitsItemTitle[i].close, true)
    else
      SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth(permit_title:GetName(), RentPermitCtrl.RentSubPermitsItemTitle[i].open, true)
    end
    if permit_can_operate then
      permit_switch:Show()
    else
      permit_switch:Hide()
    end
  end
end

function RentPermitCtrl:RoomOtherPermitShow(clickedBtn)
  self:RoomPermitCommonCallback("RoomDisableItemSwitch", WorldAuthorityConfig.AuthorityType.UseDangerousGoods)
  local permit_value = RentPermitsMgr:GetPermitValue(0, WorldAuthorityConfig.AuthorityType.UseDangerousGoods)
  permit_value = permit_value == 0 and true or false
  if permit_value then
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionDisableItemTitle", 873)
  else
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionDisableItemTitle", 874)
  end
  UpdateRoomChatBubbleTitle()
  if UpdateNewFrameObjs then
    UpdateNewFrameObjs()
  end
  local permit_can_operate = RentPermitsMgr:GetPermitCanShow(AccountManager:getUin(), WorldAuthorityConfig.AuthorityType.BlackList)
  if permit_can_operate then
    getglobal("RoomBlacklistView"):Show()
  else
    getglobal("RoomBlacklistView"):Hide()
  end
  SpamPreventionPresenter:requestSpamPreventionSettings()
  self:RoomPermitCommonCallback("AllMuteSwitch", WorldAuthorityConfig.AuthorityType.Banned)
  self:RoomPermitCommonCallback("RoomUIFrameSetOptionChatBubbleSwitch", WorldAuthorityConfig.AuthorityType.ChatBubble)
  if clickedBtn then
    return
  end
  local randSpawnFrame = getglobal("RoomUIFrameSetOptionRandSpawn")
  local roomVoiceFrame = getglobal("RoomUIFrameSetOptionRoomVoice")
  local disableItmeFrame = getglobal("RoomUIFrameSetOptionDisableItem")
  if YouMeVoiceMgr and YouMeVoiceMgr:isInit() and GetChannelConfig():YouMeVocieEnable() then
    roomVoiceFrame:Show()
  else
    roomVoiceFrame:Hide()
  end
  if CurWorld:ignoreSave() then
    randSpawnFrame:Hide()
    disableItmeFrame:Hide()
  else
    randSpawnFrame:Show()
    disableItmeFrame:Show()
  end
  if ClientCurGame and ClientCurGame:isInGame() and CurWorld:isGodMode() then
    print("kekeke randSpawnFrame Hide")
    randSpawnFrame:Hide()
    disableItmeFrame:Show()
  elseif not CurWorld:ignoreSave() then
    print("kekeke randSpawnFrame Show")
    randSpawnFrame:Show()
  end
  if CheckIsNeeModify() then
    local showState = disableItmeFrame:IsShown()
    if not showState then
      disableItmeFrame:Show()
      if not showState then
        getglobal("RoomDisableItemSwitch"):Hide()
      end
    end
    local showState1 = randSpawnFrame:IsShown()
    if not showState1 then
      randSpawnFrame:Show()
      if not showState1 then
        getglobal("RandSpawnModeSwitch"):Hide()
      end
      if not PermitsCallModuleScript("getRandSpawnMode") then
        SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionRandSpawnTitle", 6125)
      else
        SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionRandSpawnTitle", 6124)
      end
    end
  end
  UpdateRoomSetVoiceInfo()
end

function RentPermitCtrl:RoomPermitsToggleClicked()
  if RentPermitCtrl.subRoomPanelShow then
    RentPermitCtrl.subRoomPanelShow = false
  else
    RentPermitCtrl.subRoomPanelShow = true
  end
  RentPermitCtrl:SubPermitPanelState(RentPermitCtrl.subRoomPanelShow)
  RoomUIFrameSetLayout()
end

function RentPermitCtrl:SubPermitBtnClicked()
  local permit_pos = this:GetClientUserData(0)
  local id = this:GetClientID()
  if permit_pos == nil or permit_pos < 0 then
    return
  end
  local permit_value = RentPermitsMgr:GetPermitValue(0, permit_pos)
  permit_value = permit_value == 0 and true or false
  
  local function callback(uin, pos, value)
    local ui_name = "RoomUIFrameSetOptionRentSubPermitsItem" .. id
    RentPermitCtrl:RoomPermitCommonCallback(ui_name .. "Switch", pos)
    local title = "(" .. GetS(9613) .. ")" .. GetS(RentPermitCtrl.t_btnConfig[id].name)
    if value then
      ClientCurGame:sendChat(title .. ": " .. GetS(21742), 1)
    else
      ClientCurGame:sendChat(title .. ": " .. GetS(21743), 1)
    end
  end
  
  RentPermitsMgr:SetPermitValue(0, permit_pos, permit_value, callback)
  RentPermitsMgr:SetPermitValue(AccountManager:getUin(), permit_pos, permit_value, callback)
end

function RentPermitCtrl:RoomPermitCommonCallback(ui_switch, pos)
  local permit_switch = getglobal(ui_switch)
  local permit_value = RentPermitsMgr:GetPermitValue(0, pos)
  if pos == 14 then
    permit_value = RentPermitsMgr:GetPermitValue(AccountManager:getUin(), pos)
  end
  local permit_can_operate = RentPermitsMgr:GetPermitCanShow(AccountManager:getUin(), pos)
  if permit_can_operate then
    permit_switch:Show()
    SetSwitchBtnState(permit_switch:GetName(), permit_value)
  else
    permit_switch:Hide()
  end
end

function RentPermitCtrl:SetDisableItemSwitchState(state)
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    return false
  end
  local permit_pos = WorldAuthorityConfig.AuthorityType.UseDangerousGoods
  local permit_value = RentPermitsMgr:GetPermitValue(0, permit_pos)
  permit_value = permit_value == 0 and true or false
  RentPermitsMgr:SetPermitValue(0, permit_pos, permit_value, function(uin, pos, value)
    RentPermitCtrl:RoomPermitCommonCallback("RoomDisableItemSwitch", pos)
    if not value then
      SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionDisableItemTitle", 873)
    else
      SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionDisableItemTitle", 874)
    end
    ShortCutFrame_UpdateAllGrids()
  end)
  return true
end

function RentPermitCtrl:SetAllMute(state)
  local permit_pos = CS_PERMIT_MUTE
  local permit_value = RentPermitsMgr:GetPermitValue(0, permit_pos)
  permit_value = permit_value == 0 and true or false
  
  local function callback(uin, pos, value)
    RentPermitCtrl:RoomPermitCommonCallback("AllMuteSwitch", pos)
    local szSystemMsg
    if value then
      szSystemMsg = GetS(30021)
    else
      szSystemMsg = GetS(30022)
    end
    ClientCurGame:sendChat(szSystemMsg, 1)
  end
  
  RentPermitsMgr:SetPermitValue(0, permit_pos, permit_value, callback)
end

function RentPermitCtrl:SetChatBubbleSwitchState(state, isFirstCome)
  local permit_pos = CS_PERMIT_ChatBubble
  local permit_value = state == 1 and true or false
  
  local function callback(uin, pos, value)
  end
  
  RentPermitsMgr:SetPermitValue(0, permit_pos, permit_value, callback, true)
  RentPermitsMgr:SetPermitValue(AccountManager:getUin(), permit_pos, permit_value, callback, false)
end

function RentPermitCtrl:AddPlayerToBlacklist()
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    return false
  end
  
  local function callback(ret, data)
    print("data=", data)
    self:RespAddPlayerToBlacklist(ret, data)
  end
  
  local briefInfo = RoomInteractiveData.curOptionFuncBriefInfo
  print("briefInfo", briefInfo)
  if briefInfo.uin == nil then
    return
  end
  local permit_type = RentPermitsMgr:GetPermitType(briefInfo.uin)
  local permit_type_self = RentPermitsMgr:GetPermitType(AccountManager:getUin())
  if permit_type == WorldAuthorityConfig.PlayerType.Normal and permit_type_self < WorldAuthorityConfig.PlayerType.Normal then
  else
    print("\230\178\161\230\156\137\230\157\131\233\153\144\229\142\187\230\147\141\228\189\156")
    MessageBox(5, GetS(9627), function(btn, uin)
      if btn == "left" and briefInfo then
        local roomId = GetGameInfo():GetCurrentRentRoomId()
        local room_uin = GetGameInfo():GetCurrentRentRoomUin()
        CloudServerNetMgr:ServerAddBlackPlayer(roomId, briefInfo.uin, false, callback, briefInfo.uin, room_uin)
      end
    end, briefInfo.uin)
    return true
  end
  MessageBox(5, GetS(9323), function(btn, uin)
    if btn == "left" and briefInfo then
      local roomId = GetGameInfo():GetCurrentRentRoomId()
      local room_uin = GetGameInfo():GetCurrentRentRoomUin()
      CloudServerNetMgr:ServerAddBlackPlayer(roomId, briefInfo.uin, false, callback, briefInfo.uin, room_uin)
    end
  end, briefInfo.uin)
  return true
end

function RentPermitCtrl:RespAddPlayerToBlacklist(ret, data)
  if ret and ret.ret == 0 then
    if data == nil then
      return
    end
    local permit_type_self = RentPermitsMgr:GetPermitType(AccountManager:getUin())
    RentPermitCtrl:KickPlayer(data, 2, "", "", permit_type_self)
  else
  end
end

function RentPermitCtrl:KickPlayer(uin, type, kickname, kickername, kickertype)
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    return false
  end
  if uin == nil then
    return false
  end
  local kick_type = type == nil and 1 or type
  if kickname ~= nil and kickname ~= "" and kickertype > CS_AUTHORITY_NULL and kickername ~= nil then
    local text = GetS(500, kickname)
    ShowGameTips(text, 3)
    text = GetS(9676, GetS(WorldAuthorityConfig.PlayerString[kickertype]), kickername, kickname)
    ClientCurGame:sendChat(text, 1)
  end
  kickertype = kickertype == nil and CS_AUTHORITY_ROOM_OWNER or kickertype
  if kick_type == 1 then
    local permit_type = RentPermitsMgr:GetPermitType(uin)
    local permit_type_self = RentPermitsMgr:GetPermitType(AccountManager:getUin())
    if permit_type == WorldAuthorityConfig.PlayerType.Normal and permit_type_self < WorldAuthorityConfig.PlayerType.Normal or permit_type_self == WorldAuthorityConfig.PlayerType.Owner then
      WorldMgr:LeaveRentRoom(uin, kickertype)
    end
  elseif kick_type == 2 then
    WorldMgr:LeaveRentRoom(uin, kickertype)
  end
  return true
end

function RentPermitCtrl:MutePlayer(uin)
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    if IsRoomOwner() then
      local bMute = PermitsCallModuleScript("getPlayerPermits", uin, CS_PERMIT_MUTE) == 1 and true or false
      local szToast = bMute and GetS(30030) or GetS(30029)
      local content = bMute and GetS(9689) or GetS(9688)
      ClientCurGame:sendChat(content, 1, uin)
      ShowGameTips(szToast)
      PermitsCallModuleScript("setPlayerMute", uin)
    end
    return false
  end
  local permit_type = RentPermitsMgr:GetPermitType(uin)
  local permit_type_self = RentPermitsMgr:GetPermitType(AccountManager:getUin())
  if permit_type == WorldAuthorityConfig.PlayerType.Normal and permit_type_self < WorldAuthorityConfig.PlayerType.Normal or permit_type_self == WorldAuthorityConfig.PlayerType.Owner then
    local permit_value = RentPermitsMgr:GetPermitValue(uin, CS_PERMIT_MUTE)
    permit_value = permit_value == 0 and true or false
    RentPermitsMgr:SetPermitValue(uin, CS_PERMIT_MUTE, permit_value, function(uin, pos, value)
      local option_btn = getglobal("RoomUIFrameFuncOption")
      local mute_btn = getglobal(option_btn:GetName() .. "MuteBtn")
      local mute_text = getglobal(mute_btn:GetName() .. "Name")
      local iUin = option_btn:GetClientID()
      if iUin ~= uin then
        return
      end
      if value == true then
        ShowGameTips(GetS(30029))
        getglobal("RoomUIFrameFuncOptionMuteBtnNormal"):ChangeTextureTemplate("TemplateBkg23")
        getglobal("RoomUIFrameFuncOptionMuteBtnPushedBG"):ChangeTextureTemplate("TemplateBkg23")
        getglobal("RoomUIFrameFuncOptionMuteBtnIcon"):SetTexUV("icon_chat_close")
        mute_text:SetText(GetS(30029))
        ClientCurGame:sendChat(GetS(9688), 1, uin)
      else
        ShowGameTips(GetS(30030))
        getglobal("RoomUIFrameFuncOptionMuteBtnNormal"):ChangeTextureTemplate("TemplateBkg24")
        getglobal("RoomUIFrameFuncOptionMuteBtnPushedBG"):ChangeTextureTemplate("TemplateBkg24")
        getglobal("RoomUIFrameFuncOptionMuteBtnIcon"):SetTexUV("icon_chat")
        mute_text:SetText(GetS(20614))
        ClientCurGame:sendChat(GetS(9689), 1, uin)
      end
    end)
  end
  return true
end

function RentPermitCtrl:SetPlayerMuteBtnState(uin)
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    return false
  end
  local option_btn = getglobal("RoomUIFrameFuncOption")
  local mute_btn = getglobal(option_btn:GetName() .. "MuteBtn")
  local mute_text = getglobal(mute_btn:GetName() .. "Name")
  local mute_pic = getglobal(mute_btn:GetName() .. "Normal")
  if uin == nil or uin == AccountManager:getUin() then
    mute_btn:Disable()
    mute_pic:SetGray(true)
    return
  end
  local permit_type = RentPermitsMgr:GetPermitType(uin)
  local permit_type_self = RentPermitsMgr:GetPermitType(AccountManager:getUin())
  local permit_pos = WorldAuthorityConfig.AuthorityType.Banned
  local permit_value = RentPermitsMgr:GetPermitValue(uin, permit_pos)
  if permit_value == 1 then
    getglobal("RoomUIFrameFuncOptionMuteBtnNormal"):ChangeTextureTemplate("TemplateBkg23")
    getglobal("RoomUIFrameFuncOptionMuteBtnPushedBG"):ChangeTextureTemplate("TemplateBkg23")
    getglobal("RoomUIFrameFuncOptionMuteBtnIcon"):SetTexUV("icon_chat_close")
    mute_text:SetText(GetS(30029))
  elseif permit_type == WorldAuthorityConfig.PlayerType.Normal and permit_type_self < WorldAuthorityConfig.PlayerType.Normal or permit_type_self == WorldAuthorityConfig.PlayerType.Owner then
    getglobal("RoomUIFrameFuncOptionMuteBtnNormal"):ChangeTextureTemplate("TemplateBkg24")
    getglobal("RoomUIFrameFuncOptionMuteBtnPushedBG"):ChangeTextureTemplate("TemplateBkg24")
    getglobal("RoomUIFrameFuncOptionMuteBtnIcon"):SetTexUV("icon_chat")
    mute_text:SetText(GetS(20614))
  else
    getglobal("RoomUIFrameFuncOptionMuteBtnNormal"):ChangeTextureTemplate("TemplateBkg24")
    getglobal("RoomUIFrameFuncOptionMuteBtnPushedBG"):ChangeTextureTemplate("TemplateBkg24")
    getglobal("RoomUIFrameFuncOptionMuteBtnIcon"):SetTexUV("icon_chat")
    mute_text:SetText(GetS(20614))
  end
  if permit_type == WorldAuthorityConfig.PlayerType.Normal and permit_type_self < WorldAuthorityConfig.PlayerType.Normal or permit_type_self == WorldAuthorityConfig.PlayerType.Owner then
    mute_btn:Enable()
    mute_pic:SetGray(false)
  else
    mute_btn:Disable()
    mute_pic:SetGray(true)
  end
  return true
end

function RentPermitCtrl:ShowRentBlacklistPanel()
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    return false
  end
  local roomId = GetGameInfo():GetCurrentRentRoomId()
  local room_uin = GetGameInfo():GetCurrentRentRoomUin()
  local data = {room_id = roomId, room_uin = room_uin}
  GetInst("UIManager"):Open("CloudServerBlackList", data)
  return true
end

function RentPermitCtrl:ShowRentNotice()
  local ui_notice = getglobal("RoomUIFrameSetOptionNotice")
  local ui_title = getglobal(ui_notice:GetName() .. "Title")
  local ui_notice_text = getglobal(ui_notice:GetName() .. "EditDefaultTxt")
  local ui_notice_edit = getglobal(ui_notice:GetName() .. "Edit")
  local ui_report = getglobal(ui_notice:GetName() .. "Report")
  ui_report:Hide()
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    ui_notice:Hide()
    return
  else
    ui_notice:Show()
    if CheckIsNeeModify() then
      local room_info = RentPermitCtrl.rentRoomInfo
      if room_info and room_info.isOneKeyRentRoom then
        ui_notice:Hide()
        return
      end
    end
  end
  ui_notice_edit:Show()
  local permit_type = RentPermitsMgr:GetPermitType(AccountManager:getUin())
  local ui_musicPlayer = getglobal("RoomUIFrameSetOptionMusicPlayer")
  if permit_type >= CS_AUTHORITY_MANAGER then
    ui_title:SetText(GetS(9577), 61, 69, 70)
    ui_notice:Show()
    ui_notice_edit:Hide()
    if permit_type == CS_AUTHORITY_MANAGER then
    end
  end
  if not GetInst("QQMusicPlayerManager") or GetInst("QQMusicPlayerManager"):IsMusicPlayerOpened() then
  end
  local myAuthority = PermitsCallModuleScript("getCSAuthority", AccountManager:getUin())
  if not myAuthority or myAuthority.Type <= CS_AUTHORITY_MANAGER then
  end
  local roomId = GetGameInfo():GetCurrentRentRoomId()
  local room_uin = GetGameInfo():GetCurrentRentRoomUin()
  
  local function callback(ret)
    print(ret)
    if ret and ret.ret == 0 then
      self.noticeInfo = ret
      if ret.notice ~= nil and ret.notice ~= "" then
        local noticestring = ns_http.func.url_decode(ret.notice)
        ui_notice_text:SetText(noticestring)
        if IsCSNoticeInLock(ret.notice_lock_time) then
          ui_notice_text:Hide()
          ui_report:Hide()
          return
        end
        ui_notice_text:Show()
      else
        ui_notice_text:SetText("")
      end
    else
      ns_error_msg.show(ret)
    end
  end
  
  CloudServerNetMgr:GetNotice(roomId, callback, nil, room_uin)
  local room_info = RentPermitCtrl.rentRoomInfo
  if room_info.isCloudArchive then
    ui_title:SetText(GetS(848), 61, 69, 70)
  else
    ui_title:SetText(GetS(9577), 61, 69, 70)
  end
end

function RentPermitCtrl:OpenNoticeEditBtnClick()
  local room_info = RentPermitCtrl.rentRoomInfo
  if room_info and room_info.notice_enter_report == 1 then
    ShowGameTips(GetS(9806))
    return
  end
  if room_info and room_info.isOneKeyRentRoom and not room_info.isCloudArchive then
    return
  end
  if self.noticeInfo and next(self.noticeInfo) and IsCSNoticeInLock(self.noticeInfo.notice_lock_time) then
    ShowGameTips(GetS(9788, os.date("%Y-%m-%d %H:%M", self.noticeInfo.notice_lock_time)))
    return
  end
  getglobal("CloudServerNotice"):Show()
end

function RentPermitCtrl:CloseNoticeEditBtnClick()
  getglobal("CloudServerNotice"):Hide()
end

function RentPermitCtrl:CloudServerNotice_OnShow()
  local textStr = GetS(9588)
  local childText = getglobal("CloudServerNoticeOnlyAStartName")
  local absWdith = 136
  local absHeight = 100
  local scale = UIFrameMgr:GetScreenScale()
  local realWidth = math.ceil(absWdith / scale)
  local realHeight = math.ceil(absHeight / scale)
  childText:SetAutoWrap(true)
  childText:SetSize(realWidth, realHeight + 4)
  childText:SetText(textStr)
  childText:SetPoint("topleft", "CloudServerNoticeOnlyAStartBkg", "topright", 8, 2)
  local text = getglobal("CloudServerManagementRightPage4NoticeEditDefaultTxt"):GetText()
  if text == "" then
    getglobal("CloudServerNoticeTextEdit"):SetText(GetS(9648))
  else
    getglobal("CloudServerNoticeTextEdit"):SetText(text)
  end
end

function RentPermitCtrl:CloudServerNotice_OnFocusGained()
  print("CloudServerNotice_OnFocusGained")
  local text = ReplaceFilterString(this:GetText())
  print("text = ", text)
  if text == GetS(9648) then
    getglobal("CloudServerNoticeTextEdit"):SetText("")
  end
end

function RentPermitCtrl:CloudServerNotice_OnFocusLost()
  print("RentPermitCtrl:CloudServerNotice_OnFocusLost(): ")
  local text = ReplaceFilterString(this:GetText())
  if text == "" then
    this:SetText(GetS(9648))
  else
    this:SetText(text)
  end
end

function RentPermitCtrl:SureChangeNoticeBtnClick()
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.RENTSEV_NOTICE, RentPermitCtrl.SureChangeNoticeBtnClick) then
    return
  end
  local ui_notice = getglobal("RoomUIFrameSetOptionNotice")
  if ui_notice:IsShown() == false then
    GetInst("UIManager"):GetCtrl("CloudServerManagement"):ChangeNoticeSureBtnClicked()
    return
  end
  local ui_notice_input = getglobal("CloudServerNoticeTextEdit")
  local ui_notice_text = getglobal(ui_notice:GetName() .. "EditDefaultTxt")
  local ui_report = getglobal(ui_notice:GetName() .. "Report")
  local text = ui_notice_input:GetText()
  if text == GetS(9648) then
    text = ""
  end
  if DefMgr:checkFilterString(text) or FilterMgr.GetFilterScore(text) then
    ShowGameTipsWithoutFilter(GetS(121), 3)
    ui_notice_input:SetText("")
    return
  end
  text = escape(text)
  local paramStr = "notice"
  local param = "&" .. paramStr .. "=" .. text .. "&pub_name=" .. gFunc_urlEscape(AccountManager:getNickName())
  if self:IsRentRoom() then
    param = param .. "&ext=1"
  end
  local roomId = GetGameInfo():GetCurrentRentRoomId()
  local room_uin = GetGameInfo():GetCurrentRentRoomUin()
  local key = "CSChangeNotice_" .. room_uin .. "_" .. roomId
  local curDate = os.date("%Y-%m-%d", getServerTime())
  local keyValue = getkv(key) or curDate .. "_0"
  local valueTab = split(keyValue, "_") or {curDate, "0"}
  if curDate == valueTab[1] and tonumber(valueTab[2]) >= 5 then
    ShowGameTips(GetS(9791))
    return
  end
  print(url)
  
  local function callback(ret)
    if ret then
      if ret.ret == 0 then
        if curDate == valueTab[1] then
          local num = tonumber(valueTab[2]) + 1
          setkv(key, curDate .. "_" .. num)
        else
          setkv(key, curDate .. "_1")
        end
        if text ~= nil and text ~= "" then
          local noticestring = ns_http.func.url_decode(text)
          ui_notice_text:SetText(noticestring)
          ui_notice_input:SetText("")
          local permit_type = RentPermitsMgr:GetPermitType(AccountManager:getUin())
          if permit_type >= CS_AUTHORITY_MANAGER then
            ui_report:Show()
          else
            ui_report:Hide()
          end
        else
          ui_notice_text:SetText("")
          ui_notice_input:SetText("")
          ui_report:Hide()
        end
        RentPermitCtrl:ShowRentNoticePopup()
      elseif ret.ret == 11 then
        ShowGameTipsWithoutFilter(GetS(100218), 3)
      elseif ret.ret == 12 then
        ShowGameTips(GetS(121), 3)
      end
    end
  end
  
  CloudServerNetMgr:SetRoomInfoInWorld(roomId, room_uin, param, callback)
  getglobal("CloudServerNotice"):Hide()
end

function RentPermitCtrl:CloudServerNoticeOnlyATickedClicked()
  if self.noticeOnlyAShow then
    self.noticeOnlyAShow = false
    getglobal("CloudServerNoticeOnlyAStartTick"):Hide()
  else
    self.noticeOnlyAShow = true
    getglobal("CloudServerNoticeOnlyAStartTick"):Show()
  end
end

function RentPermitCtrl:RentChangePlayerTeam(op_uin, team_id)
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    return false
  end
  if ClientCurGame and ClientCurGame:RentChangePlayerTeam(op_uin, team_id) then
    print("change rent player team success")
  end
  return true
end

function RentPermitCtrl:UpdateRentBlacklist()
  local roomId = GetGameInfo():GetCurrentRentRoomId()
  local room_uin = GetGameInfo():GetCurrentRentRoomUin()
  
  local function callback(ret)
    self:RespUpdateBlacklist(ret)
  end
  
  CloudServerNetMgr:GetAllPlayerList(roomId, callback, nil, true, room_uin)
end

function RentPermitCtrl:RespUpdateBlacklist(ret)
  print(ret)
  if ret and ret.ret == 0 then
    local blacklist = {}
    if blacklist == nil then
      return
    end
    local num = ClientCurGame:getNumPlayerBriefInfo()
    for i = 1, num do
      local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
      if briefInfo then
        for k, v in pairs(blacklist) do
          if tonumber(v) == tonumber(briefInfo.uin) then
            RentPermitCtrl:KickPlayer(v, 2)
            blacklist[k] = nil
            break
          end
        end
      end
    end
  else
    ns_error_msg.show(ret, 3)
  end
end

function RentPermitCtrl:ShowRentNoticePopup()
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    return false
  end
  if AccountManager:getMultiPlayer() == 0 then
    return false
  end
  local roomId = GetGameInfo():GetCurrentRentRoomId()
  local room_uin = GetGameInfo():GetCurrentRentRoomUin()
  
  local function callback(ret)
    print(ret)
    if ret and ret.ret == 0 then
      self.noticeInfo = ret
      if ret.notice then
        RentPermitCtrl:ShowNoticeDetail(ret)
      end
    else
      ns_error_msg.show(ret, 3)
    end
  end
  
  CloudServerNetMgr:GetNotice(roomId, callback, nil, room_uin)
end

function RentPermitCtrl:ShowNoticeDetail(ret)
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    return false
  end
  local notice = ret.notice
  local notice_sender = ret.notice_sender
  if notice and notice == "" then
    return false
  end
  if IsCSNoticeInLock(ret.notice_lock_time) then
    return
  end
  local publish_time = notice_sender ~= nil and notice_sender.pub_time or 1
  if notice_sender and notice_sender.notice_once and notice_sender.notice_once == 1 and not CSRoomNoticeMgr:NeedNotice(CloudServerRoomAuthorityMgr.CurrentKey, publish_time) then
    return false
  end
  local ui_parent = getglobal("CSNoticeFrame")
  local ui_notice = getglobal(ui_parent:GetName() .. "Notice")
  local ui_title = getglobal(ui_parent:GetName() .. "Title")
  local ui_pubname = getglobal(ui_parent:GetName() .. "NoticePubName")
  local ui_pubtime = getglobal(ui_parent:GetName() .. "NoticePubTime")
  local ui_report = getglobal(ui_parent:GetName() .. "Report")
  ui_report:Hide()
  if notice_sender == nil then
    ui_notice:SetText(notice)
    ui_title:SetText(GetS(848))
    ui_pubname:SetText("")
    ui_pubtime:SetText("")
  else
    ui_notice:SetText(notice)
    local room_name = ""
    if notice_sender.room_name then
      room_name = notice_sender.room_name
    end
    local titlestr = "#cFF723A\227\128\144" .. GetS(848) .. "\227\128\145#n" .. room_name
    ui_title:SetText(titlestr)
    local AuthorityType = CS_AUTHORITY_ROOM_OWNER
    if notice_sender.pub_uin then
      local authority = PermitsCallModuleScript("getCSAuthority", notice_sender.pub_uin)
      if authority and authority.Type ~= CS_AUTHORITY_ROOM_OWNER then
        AuthorityType = CS_AUTHORITY_SUPER_MANAGER
      end
    end
    local stringtmp = ""
    if notice_sender.pub_name then
      stringtmp = "#cFF723A\227\128\144" .. GetS(WorldAuthorityConfig.PlayerString[AuthorityType]) .. "\227\128\145#n" .. notice_sender.pub_name
    else
      stringtmp = "#cFF723A\227\128\144" .. GetS(WorldAuthorityConfig.PlayerString[AuthorityType]) .. "\227\128\145#n"
    end
    ui_pubname:SetText(stringtmp)
    stringtmp = ""
    if notice_sender.pub_time then
      local time = os.date("*t", notice_sender.pub_time)
      stringtmp = string.format("%d/%d/%d", time.year, time.month, time.day)
    end
    ui_pubtime:SetText(stringtmp)
  end
  ui_parent:Show()
  local onedata = {
    key = CloudServerRoomAuthorityMgr.CurrentKey,
    notice_once = notice_sender and notice_sender.notice_once and notice_sender.notice_once == 1 and true or false,
    pub_time = publish_time
  }
  CSRoomNoticeMgr:UpdateCSNoticeOnceRoomList(onedata)
  return true
end

function RentPermitCtrl:GetInviteExtendData()
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    return nil
  end
  local room_info = RentPermitCtrl.rentRoomInfo
  local t_extendData = {}
  if not room_info.isOneKeyRentRoom then
    local uin, roomid
    if room_info._k_ then
      uin, roomid = getRoomUinAndRoomID(room_info._k_)
    end
    t_extendData.RoomType = "Rent_Room"
    t_extendData.InviterName = AccountManager:getNickName()
    t_extendData.RoomName = room_info.room_name or ""
    t_extendData.RoomUin = uin or 0
    t_extendData.RoomId = roomid or 1
    t_extendData.PlayerNum = room_info.player_count or 0
    t_extendData.PlayerMaxNum = room_info.player_max or 10
    t_extendData.RoomVer = GetClientInfo():clientVersionFromStr(room_info.ver) or GetClientInfo():GetClientVersion()
    t_extendData.Password = room_info.password or ""
    t_extendData.Type = "InviteJoinRoom"
    t_extendData.WorldID = room_info.fromowid or 0
  else
    t_extendData.RoomType = "Onekey_Rent_Room"
    t_extendData.InviterName = AccountManager:getNickName()
    t_extendData.RoomName = room_info.room_name or ""
    t_extendData.RoomUin = room_info.room_uin or 0
    t_extendData.RoomId = -2
    t_extendData.PlayerNum = room_info.player_count or 0
    t_extendData.PlayerMaxNum = room_info.player_max or 10
    t_extendData.RoomVer = GetClientInfo():clientVersionFromStr(room_info.ver) or GetClientInfo():GetClientVersion()
    t_extendData.Password = table_tostring({
      pw = room_info.password or "",
      rid = room_info.room_id,
      rtdbg = room_info.isRentDebug
    })
    t_extendData.Type = "InviteJoinRoomA"
    t_extendData.WorldID = room_info.fromowid or 0
  end
  return t_extendData
end

function RentPermitCtrl:CheckIsRentRoomInvite(room_uin, room_id)
  if room_id == nil or room_id == -1 then
    return nil
  end
  if room_id == -2 then
    return 2
  else
    return 1
  end
end

function RentPermitCtrl:EnterInviteRoom(room_uin, room_id, password, version, rtb)
  if room_id == nil or room_id == -1 then
    standReportEvent(28, "MINI_POPUP_FRIENDSINVITE_1", "room_invite_error", "active", {
      standby3 = "EnterInviteRoom roomid is nil"
    })
    return false
  end
  if room_id == -2 then
    local idpw = safe_string2table(password)
    if not idpw then
      ShowGameTips(GetS(26014))
    else
      rtb.standby1 = 15
      rtb.standby2 = idpw.rid
      rtb.standby3 = 1
      local isCloudArchiveRoomID = false
      if idpw.rid and type(idpw.rid) == "string" then
        local roomTable = string.split(idpw.rid, "_")
        if #roomTable == 2 and tonumber(roomTable[1]) ~= nil and tonumber(roomTable[2]) ~= nil then
          isCloudArchiveRoomID = true
        end
      end
      if room_uin ~= 1000 and isCloudArchiveRoomID then
        local room_k = idpw.rid
        DebugCloudArchiveLog("\232\162\171\233\130\128\232\175\183\232\191\155\229\133\165\228\186\145\229\173\152\230\161\163: room_k = ", room_k)
        local o_uin, roomid = getRoomUinAndRoomID(room_k)
        InsertStandReportGameJoinParamArg({
          sceneid = 28,
          cardid = "MINI_POPUP_FRIENDSINVITE_1",
          compid = "Accept"
        })
        GetInst("CloudArchiveService"):ReqLoadCloudArchiveInfo(o_uin, room_k, function(fullData)
          GetInst("CloudArchiveService"):EnterCloudArchiveGame(fullData, nil, nil, function(isOK)
          end)
        end)
      else
        local ret, tips = GetInst("RoomService"):ReqJoinDesQuickupCSRoom(idpw.rid, {
          rtb = rtb,
          act_key = idpw.actk
        })
        if not ret then
          ShowGameTips(tips or GetS(26014))
          standReportEvent(28, "MINI_POPUP_FRIENDSINVITE_1", "room_invite_error", "active", {
            standby3 = "ReqJoinDesQuickupCSRoom: " .. GetS(26014)
          })
          return false
        end
      end
    end
    return true
  end
  EnterShareCloudRoom(room_uin, room_id, password, version)
  return true
end

function RentPermitCtrl:SetRentRoomInfo(room_info)
  if room_info == nil then
    return
  end
  RentPermitCtrl.rentRoomInfo = room_info
  if self:IsPersonalQuickUpRentRoom() then
    local room_id = self:GetRentRoomID()
    if room_id then
      RentPermitCtrl.rentRoomInfo.hostUin = tonumber(string.match(room_id or "", "^%d+")) or 1000
    end
  end
end

function RentPermitCtrl:GetRentRoomID()
  if "table" ~= type(RentPermitCtrl.rentRoomInfo) then
    return nil
  end
  local room_info = RentPermitCtrl.rentRoomInfo
  if not room_info.isOneKeyRentRoom then
    return room_info._k_
  else
    return room_info.room_id
  end
end

function RentPermitCtrl:GetRentRoomOriDesc()
  if not self:IsQuickUpRentRoom() then
    return nil
  end
  if "table" ~= type(RentPermitCtrl.rentRoomInfo) then
    return nil
  end
  return RentPermitCtrl.rentRoomInfo.oriDesc
end

function RentPermitCtrl:GetRoomName()
  if not self:IsRentRoom() then
    return ""
  end
  if "table" ~= type(RentPermitCtrl.rentRoomInfo) then
    return ""
  end
  local room_info = RentPermitCtrl.rentRoomInfo
  return room_info.room_name or ""
end

function RentPermitCtrl:GetGroupInviteExtendData(groupid, text, extendType)
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    return nil
  end
  local room_info = RentPermitCtrl.rentRoomInfo
  local t_extendData = {}
  if not room_info.isOneKeyRentRoom then
    local uin, roomid
    if room_info._k_ then
      uin, roomid = getRoomUinAndRoomID(room_info._k_)
    end
    local shareData = {}
    shareData.RoomType = "Rent_Room"
    shareData.InviterName = AccountManager:getNickName()
    shareData.RoomName = room_info.room_name or ""
    shareData.RoomUin = uin or 0
    shareData.RoomId = roomid or 1
    shareData.PlayerNum = room_info.player_count or 0
    shareData.PlayerMaxNum = room_info.player_max or 10
    shareData.RoomVer = GetClientInfo():clientVersionFromStr(room_info.ver) or GetClientInfo():GetClientVersion()
    shareData.Password = room_info.password or ""
    shareData.Type = "InviteJoinRoom"
    t_extendData.Type = extendType or "SendMsg"
    t_extendData.uin = AccountManager:getUin()
    t_extendData.text = text
    t_extendData.groupid = groupid
    t_extendData.shareData = shareData
  else
    local shareData = {}
    shareData.RoomType = "Onekey_Rent_Room"
    shareData.InviterName = AccountManager:getNickName()
    shareData.RoomName = room_info.room_name or ""
    shareData.RoomUin = room_info.room_uin or 0
    shareData.RoomId = -2
    shareData.PlayerNum = room_info.player_count or 0
    shareData.PlayerMaxNum = room_info.player_max or 10
    shareData.RoomVer = GetClientInfo():clientVersionFromStr(room_info.ver) or GetClientInfo():GetClientVersion()
    shareData.Password = table_tostring({
      pw = room_info.password or "",
      rid = room_info.room_id,
      actk = room_info.act_key,
      rtdbg = room_info.isRentDebug
    })
    shareData.Type = "InviteJoinRoomA"
    t_extendData.Type = extendType or "SendMsg"
    t_extendData.uin = AccountManager:getUin()
    t_extendData.text = text
    t_extendData.groupid = groupid
    t_extendData.shareData = shareData
  end
  return t_extendData
end

function RentPermitCtrl:ReportCSNotice()
  local room_info = RentPermitCtrl.rentRoomInfo
  local uin = 0
  local roomid = 1
  local wid = 0
  if room_info and room_info._k_ then
    if room_info._k_ then
      uin, roomid = getRoomUinAndRoomID(room_info._k_)
    end
    wid = room_info.fromowid or 0
  elseif room_info and room_info.isOneKeyRentRoom then
    uin = getRoomUinAndRoomID(RentPermitCtrl:GetRentRoomID()) or 0
    roomid = RentPermitCtrl:GetRentRoomID()
  end
  GetInst("UIManager"):Open("CloudServerReportingSys", {
    tid = 112,
    opUin = uin,
    nickname = "",
    wid = wid,
    title = GetS(10517) .. "#c1ec832" .. GetS(848),
    roomId = roomid
  })
end

function RentPermitCtrl:CSNoticeFrameReportBtnOnClicked()
  self:ReportCSNotice()
end

function RentPermitCtrl:CSNoticeFrameOnClicked()
  local room_info = RentPermitCtrl.rentRoomInfo
  local uin = 0
  if room_info and room_info._k_ then
    uin, _ = getRoomUinAndRoomID(room_info._k_)
  end
  local permit_type = RentPermitsMgr:GetPermitType(AccountManager:getUin())
  if permit_type >= CS_AUTHORITY_MANAGER and self.noticeInfo and self.noticeInfo.notice and self.noticeInfo.notice ~= "" then
    local ui_parent = getglobal("CSNoticeFrame")
    local ui_report = getglobal(ui_parent:GetName() .. "Report")
    if ui_report:IsShown() then
      ui_report:Hide()
    else
      ui_report:Show()
    end
  end
end

function RentPermitCtrl:NoticeReportBtnOnClicked()
  self:ReportCSNotice()
end

function RentPermitCtrl:Notice_OnClick()
  local permit_type = RentPermitsMgr:GetPermitType(AccountManager:getUin())
  if permit_type >= CS_AUTHORITY_MANAGER and self.noticeInfo and self.noticeInfo.notice and self.noticeInfo.notice ~= "" then
    local ui_notice = getglobal("RoomUIFrameSetOptionNotice")
    local ui_report = getglobal(ui_notice:GetName() .. "Report")
    if ui_report:IsShown() then
      ui_report:Hide()
    else
      ui_report:Show()
    end
  end
end
