local math = _G.math
local getglobal = _G.getglobal
local GetS = _G.GetS
local os = _G.os
local string = _G.string
local SpamPreventionView = {
  m_aMinuteOptionsUIName = {
    [1] = "NoneMute",
    [2] = "Mute5Minutes",
    [3] = "MuteInfinitely"
  }
}

function SpamPreventionView:init()
end

function SpamPreventionView:displaySpamPreventionSettings(bIsHost)
  local getglobal = getglobal
  local ui_musicPlayer = getglobal("RoomUIFrameSetOptionMusicPlayer")
  getglobal("RoomUIFrameSetOptionChatBubble"):Show()
  if bIsHost then
    getglobal("RoomUIFrameSetOptionAllMute"):Show()
    getglobal("RoomUIFrameSetOptionSpamPrevention"):Show()
  else
    getglobal("RoomUIFrameSetOptionAllMute"):Hide()
    getglobal("RoomUIFrameSetOptionSpamPrevention"):Hide()
  end
  self:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionAllMuteTitle", 30017)
  self:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionSpamPreventionTitle", 30018)
  if CurWorld then
    local owId = CurWorld:getOWID()
    local isOpenB = GetInst("ShareArchiveInterface"):WDescChatBubbleValue(owId) or false
    if not isOpenB then
      getglobal("RoomUIFrameSetOptionChatBubble"):Hide()
    end
  end
  if getglobal("RoomUIFrameSetOptionChatBubble"):IsShown() then
    local roomType = 1
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      roomType = 2
    end
    local state = GetIWorldConfig():getGameData("ChatBubble")
    local eventTb = {
      cid = tostring(G_GetFromMapid()),
      standby1 = roomType,
      button_state = state,
      standby2 = 1
    }
    standReportEvent("1003", "MINI_CHAT_BUBBLE_NEW_SWITCH", "-", "view", eventTb)
  end
end

function SpamPreventionView:displayRoomSettingsTitleTemplateWidth(szButtonName, iTitleId, isLine)
  iTitleId = iTitleId or 166
  local titleStr = ""
  if "string" == type(iTitleId) and nil == tonumber(iTitleId) then
    titleStr = iTitleId
  else
    titleStr = GetS(iTitleId)
  end
  local btn = getglobal(szButtonName)
  local rt = getglobal(szButtonName .. "Name")
  if not rt then
    return
  end
  local szTitle = "#L" .. titleStr
  szTitle = szTitle .. "#n"
  if isLine then
    szTitle = titleStr
  end
  rt:SetText(szTitle, 61, 69, 70)
  local w = rt:getLineRealWidth(0) * 1.2
  if string.find(szTitle, "#c", 0, true) then
    w = w * 0.5
  end
  if w < 170 then
    w = 170
  end
  rt:SetWidth(w)
  if not btn then
    return
  end
  btn:SetWidth(w)
end

function SpamPreventionView:displayAllMuteState(bAllMute)
  local szUIName = "AllMuteSwitch"
  local btnAllMuteSwitch = getglobal(szUIName)
  local point = getglobal(szUIName .. "Point")
  if bAllMute then
    point:SetPoint("right", szUIName, "right", 0, 0)
    btnAllMuteSwitch:SetText(GetS(21742))
  else
    point:SetPoint("left", szUIName, "left", 0, 0)
    btnAllMuteSwitch:SetText(GetS(21743))
  end
end

function SpamPreventionView:displayCurrentSpamPrevention(iSpamMinutes)
  local szText = ""
  local iHighlight = 0
  iSpamMinutes = tonumber(iSpamMinutes)
  if iSpamMinutes then
    if iSpamMinutes == 0 then
      szText = GetS(3536)
      iHighlight = 1
    elseif iSpamMinutes < 0 then
      szText = GetS(30019)
      iHighlight = 3
    elseif iSpamMinutes == 5 then
      szText = GetS(30020)
      iHighlight = 2
    else
      szText = iSpamMinutes .. GetS(4975)
      iHighlight = 2
    end
  end
  local aMinuteOptionsUIName = self.m_aMinuteOptionsUIName
  for i = 1, #aMinuteOptionsUIName do
    getglobal(aMinuteOptionsUIName[i] .. "Bg"):SetTextureTemplate("TemplateBkg8")
    getglobal(aMinuteOptionsUIName[i] .. "Name"):SetTextColor(185, 185, 185)
  end
  if 0 < iHighlight and iHighlight <= #aMinuteOptionsUIName then
    getglobal(aMinuteOptionsUIName[iHighlight] .. "Bg"):SetTextureTemplate("TemplateBkg80")
    getglobal(aMinuteOptionsUIName[iHighlight] .. "Name"):SetTextColor(255, 255, 255)
  end
  getglobal("RoomUIFrameSetOptionSpamPreventionSelectMinutesName"):SetText(szText)
end

function SpamPreventionView:displayPlayersSpeakingMaskState(bMasked)
  local iUin = getglobal("RoomUIFrameFuncOption"):GetClientID()
  local btnMaskSpeaking = getglobal("RoomUIFrameFuncOptionMaskSpeakingBtn")
  if iUin == AccountManager:getUin() then
    getglobal("RoomUIFrameFuncOptionMaskSpeakingBtnIcon"):SetTexUV("icon_tidings")
    getglobal("RoomUIFrameFuncOptionMaskSpeakingBtnName"):SetText(GetS(20613))
    btnMaskSpeaking:Disable()
    getglobal("RoomUIFrameFuncOptionMaskSpeakingBtnName"):SetTextColor(55, 54, 50)
    return
  end
  btnMaskSpeaking:Enable()
  if bMasked then
    getglobal("RoomUIFrameFuncOptionMaskSpeakingBtnNormal"):ChangeTextureTemplate("TemplateBkg23")
    getglobal("RoomUIFrameFuncOptionMaskSpeakingBtnPushedBG"):ChangeTextureTemplate("TemplateBkg23")
    getglobal("RoomUIFrameFuncOptionMaskSpeakingBtnIcon"):SetTexUV("icon_tidings_close")
    getglobal("RoomUIFrameFuncOptionMaskSpeakingBtnName"):SetText(GetS(9724))
    getglobal("RoomUIFrameFuncOptionMaskSpeakingBtnName"):SetTextColor(55, 54, 51)
  else
    getglobal("RoomUIFrameFuncOptionMaskSpeakingBtnNormal"):ChangeTextureTemplate("TemplateBkg24")
    getglobal("RoomUIFrameFuncOptionMaskSpeakingBtnPushedBG"):ChangeTextureTemplate("TemplateBkg24")
    getglobal("RoomUIFrameFuncOptionMaskSpeakingBtnIcon"):SetTexUV("icon_tidings")
    getglobal("RoomUIFrameFuncOptionMaskSpeakingBtnName"):SetText(GetS(20613))
    getglobal("RoomUIFrameFuncOptionMaskSpeakingBtnName"):SetTextColor(51, 55, 55)
  end
end

function SpamPreventionView:displayPlayerMuteState(bMute)
  local iUin = getglobal("RoomUIFrameFuncOption"):GetClientID()
  local btnMute = getglobal("RoomUIFrameFuncOptionMuteBtn")
  local btnMuteName = getglobal("RoomUIFrameFuncOptionMuteBtnName")
  getglobal("RoomUIFrameFuncOptionMuteBtnIcon"):SetTexUV("icon_chat")
  btnMute:SetText(GetS(20614))
  if RentPermitCtrl:SetPlayerMuteBtnState(iUin) then
    return
  end
  if ClientCurGame and AccountManager:getUin() ~= ClientCurGame:getHostUin() then
    btnMute:Disable()
    btnMuteName:SetTextColor(55, 54, 50)
    return
  end
  if iUin == AccountManager:getUin() then
    btnMute:Disable()
    btnMuteName:SetTextColor(55, 54, 50)
    return
  end
  if ClientCurGame and iUin == ClientCurGame:getHostUin() then
    btnMute:Disable()
    btnMuteName:SetTextColor(55, 54, 50)
    return
  end
  btnMute:Enable()
  if bMute then
    getglobal("RoomUIFrameFuncOptionMuteBtnNormal"):ChangeTextureTemplate("TemplateBkg23")
    getglobal("RoomUIFrameFuncOptionMuteBtnPushedBG"):ChangeTextureTemplate("TemplateBkg23")
    getglobal("RoomUIFrameFuncOptionMuteBtnIcon"):SetTexUV("icon_chat_close")
    btnMute:SetText(GetS(30029))
    btnMuteName:SetTextColor(55, 54, 51)
  else
    getglobal("RoomUIFrameFuncOptionMuteBtnNormal"):ChangeTextureTemplate("TemplateBkg24")
    getglobal("RoomUIFrameFuncOptionMuteBtnPushedBG"):ChangeTextureTemplate("TemplateBkg24")
    getglobal("RoomUIFrameFuncOptionMuteBtnIcon"):SetTexUV("icon_chat")
    btnMute:SetText(GetS(20614))
    btnMuteName:SetTextColor(51, 55, 55)
  end
end

function SpamPreventionView:onGameEvent(arg1)
  local ge = GameEventQue:getCurEvent()
  if arg1 == "GE_ON_CLICK" then
    self:onClick(ge.body.onUIEvent.szUIName)
  elseif arg1 == "GE_ON_CHECK" then
    self:onCheck(ge.body.onCheckListener.szUIName, ge.body.onCheckListener.bChecked)
  elseif arg1 == "GE_ON_ENTER_PRESSED" then
    self:onEnterPressed(ge.body.onUIEvent.szUIName)
  elseif arg1 == "GE_ON_MOUSE_ENTER" then
    self:onMouseEnter(ge.body.onUIEvent.szUIName)
  elseif arg1 == "GE_ON_MOUSE_LEAVE" then
    print(arg1 .. " " .. ge.body.onUIEvent.szUIName)
    self:onMouseLeave(ge.body.onUIEvent.szUIName)
  elseif arg1 == "GE_ON_MOUSE_DOWN_UPDATE" then
    self:onMouseDownUpdate(ge.body.onUIEvent.szUIName)
  elseif arg1 == "GE_ON_MOUSE_UP" then
    self:onMouseUp(ge.body.onUIEvent.szUIName)
  end
end

function SpamPreventionView:onClick(szUIName)
  if szUIName == "RoomUIFrameSetOptionSpamPreventionSelectMinutes" then
    local frameMinutes = getglobal("RoomUIFrameSetOptionSpamPreventionMinuteOptions")
    if frameMinutes:IsShown() then
      self:hideMinutesOptions()
    else
      self:showMinuteOptions()
    end
  elseif szUIName == "NoneMute" then
    if RentPermitCtrl:IsRentRoom() then
      PermitsCallModuleScript("sendCSHostAutoMuteMsg", 0)
    else
      self.mCallback:requestSetSpamPrevention(false, 0)
    end
    self:hideMinutesOptions(szUIName)
  elseif szUIName == "Mute5Minutes" then
    if RentPermitCtrl:IsRentRoom() then
      PermitsCallModuleScript("sendCSHostAutoMuteMsg", 5)
    else
      self.mCallback:requestSetSpamPrevention(true, 5)
    end
    self:hideMinutesOptions(szUIName)
  elseif szUIName == "MuteInfinitely" then
    if RentPermitCtrl:IsRentRoom() then
      PermitsCallModuleScript("sendCSHostAutoMuteMsg", -1)
    else
      self.mCallback:requestSetSpamPrevention(true, -1)
    end
    self:hideMinutesOptions(szUIName)
  elseif szUIName == "RoomUIFrameFuncOptionMaskSpeakingBtn" then
    local frameFuncOption = getglobal("RoomUIFrameFuncOption")
    local iUin = frameFuncOption:GetClientID()
    frameFuncOption:Hide()
    self.mCallback:requestMaskPlayersSpeaking(iUin)
  elseif szUIName == "RoomUIFrameFuncOptionMuteBtn" then
    local frameFuncOption = getglobal("RoomUIFrameFuncOption")
    local iUin = frameFuncOption:GetClientID()
    RentPermitCtrl:MutePlayer(iUin)
    frameFuncOption:Hide()
  elseif szUIName == "RoomUIFrameSetOptionAllMuteTitleName" then
    self:onMouseEnter(szUIName)
  elseif szUIName == "RoomUIFrameSetOptionSpamPreventionTitleName" then
    self:onMouseEnter(szUIName)
  elseif szUIName == "RoomUIFrameSetOptionRoomPermitsTitleName" then
    self:onMouseEnter(szUIName)
  elseif szUIName == "RoomUIFrameSetOptionDisableItemTitleName" then
    self:onMouseEnter(szUIName)
  elseif szUIName == "RoomUIFrameSetOptionRandSpawnTitleName" then
    self:onMouseEnter(szUIName)
  elseif szUIName == "RoomUIFrameSetOptionInvitePermitTitleName" then
    self:onMouseEnter(szUIName)
  elseif szUIName == "RoomUIFrameSetOptionChatBubbleTitleName" then
    self:onMouseEnter(szUIName)
  elseif szUIName == "RoomUIFrameSetOptionTeamAllVoiceTitleName" then
    self:onMouseEnter(szUIName)
  end
end

function SpamPreventionView:showMinuteOptions()
  local getglobal = getglobal
  local frameMinutes = getglobal("RoomUIFrameSetOptionSpamPreventionMinuteOptions")
  local textureArrow = getglobal("RoomUIFrameSetOptionSpamPreventionSelectMinutesArrow")
  local planeOption = getglobal("RoomUIFrameSetOptionPlane")
  local heightPlane = planeOption:GetHeight()
  if not frameMinutes:IsShown() then
    frameMinutes:Show()
    textureArrow:MirrorVertically()
    heightPlane = heightPlane + frameMinutes:GetHeight()
  end
  self.mCallback:requestCurrentSpamPrevention()
end

function SpamPreventionView:hideMinutesOptions(szBtnSelectMinutes)
  local getglobal = getglobal
  local frameMinutes = getglobal("RoomUIFrameSetOptionSpamPreventionMinuteOptions")
  local textureArrow = getglobal("RoomUIFrameSetOptionSpamPreventionSelectMinutesArrow")
  local planeOption = getglobal("RoomUIFrameSetOptionPlane")
  local heightPlane = planeOption:GetHeight()
  if frameMinutes:IsShown() then
    frameMinutes:Hide()
    textureArrow:MirrorVertically()
    heightPlane = heightPlane - frameMinutes:GetHeight()
  end
  if szBtnSelectMinutes then
    local fsCurMinutes = getglobal("RoomUIFrameSetOptionSpamPreventionSelectMinutesName")
    local fsSelectMinutes = getglobal(szBtnSelectMinutes .. "Name")
    fsCurMinutes:SetText(fsSelectMinutes:GetText())
  end
end

function SpamPreventionView:onCheck(szUIName, bChecked)
  if szUIName == "AllMuteSwitch" then
    self.mCallback:requestSetAllMute(bChecked)
  end
end

function SpamPreventionView:onEnterPressed(szUIName)
  if szUIName == "ChatInputBox" then
    self:sendChat(szUIName)
    getglobal("ChatInputFrame"):Hide()
  end
end

function SpamPreventionView:displayFullscreenSendChat()
  callGlobalFuncByName("Reporters", "ChatFramChatEditor_OnEnter_report")
  self:sendChat("ChatInputBox")
  getglobal("ChatInputFrame"):Hide()
  UIFrameMgr:setCurEditBox(nil)
end

function SpamPreventionView:displayRoomUIFrameSendChat()
  self:sendChat("RoomUIFrameCenterChatEdit")
  UIFrameMgr:setCurEditBox(nil)
end

function SpamPreventionView:displayRoomUIFrameSendChatMobile()
  callGlobalFuncByName("Reporters", "RoomUIFrameCenterChatEditor_OnEnter_report")
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.INMAP_CHAR, SpamPreventionView.displayRoomUIFrameSendChatMobile) then
    return
  end
  local print = Android:Localize(Android.SITUATION.SPAM_PREVENTION)
  print("displayRoomUIFrameSendChatMobile(): ")
  if GetClientInfo():isMobile() then
    self:sendChat("RoomUIFrameCenterChatEdit")
  end
end

function SpamPreventionView:onMouseEnter(szUIName)
  getglobal("RoomUIFrameSetTips"):SetSize(222, 101)
  getglobal("RoomUIFrameSetTipsBkg2"):SetSize(202, 81)
  getglobal("RoomUIFrameSetTipsText"):SetSize(185, 65)
  getglobal("RoomUIFrameSetTipsBkg"):SetAnchorOffset(0, 0)
  if szUIName == "RoomUIFrameSetOptionAllMuteTitleName" then
    self:showRoomSettingTips(szUIName, 30027)
  elseif szUIName == "RoomUIFrameSetOptionSpamPreventionTitleName" then
    self:showRoomSettingTips(szUIName, 30028)
  elseif szUIName == "RoomUIFrameSetOptionRoomPermitsTitleName" then
    getglobal("RoomUIFrameSetTips"):SetSize(302, 181)
    getglobal("RoomUIFrameSetTipsBkg2"):SetSize(282, 161)
    getglobal("RoomUIFrameSetTipsText"):SetSize(265, 145)
    getglobal("RoomUIFrameSetTipsBkg"):SetAnchorOffset(0, 40)
    self:showRoomSettingTips(szUIName, 9661)
  elseif szUIName == "RoomUIFrameSetOptionDisableItemTitleName" then
    self:showRoomSettingTips(szUIName, 1192)
  elseif szUIName == "RoomUIFrameSetOptionRandSpawnTitleName" then
    self:showRoomSettingTips(szUIName, 1194)
  elseif szUIName == "RoomUIFrameSetOptionChatBubbleTitleName" then
    self:showRoomSettingTips(szUIName, 111601)
  elseif szUIName == "RoomUIFrameSetOptionInvitePermitTitleName" then
    getglobal("RoomUIFrameSetTips"):SetSize(302, 181)
    getglobal("RoomUIFrameSetTipsBkg2"):SetSize(282, 161)
    getglobal("RoomUIFrameSetTipsText"):SetSize(265, 145)
    getglobal("RoomUIFrameSetTipsBkg"):SetAnchorOffset(0, 40)
    self:showRoomSettingTips(szUIName, 28964)
  elseif szUIName == "RoomUIFrameSetOptionTeamAllVoiceTitleName" then
    self:showRoomSettingTips(szUIName, 111272)
  end
end

function SpamPreventionView:onMouseLeave(szUIName)
  if szUIName == "RoomUIFrameSetOptionAllMuteTitleName" then
    self:hideRoomSettingTips()
  elseif szUIName == "RoomUIFrameSetOptionSpamPreventionTitleName" then
    self:hideRoomSettingTips()
  elseif szUIName == "RoomUIFrameSetOptionRoomPermitsTitleName" then
    self:hideRoomSettingTips()
  elseif szUIName == "RoomUIFrameSetOptionDisableItemTitleName" then
    self:hideRoomSettingTips()
  elseif szUIName == "RoomUIFrameSetOptionRandSpawnTitleName" then
    self:hideRoomSettingTips()
  elseif szUIName == "RoomUIFrameSetOptionInvitePermitTitleName" then
    self:hideRoomSettingTips()
  elseif szUIName == "RoomUIFrameSetOptionChatBubbleTitleName" then
    self:hideRoomSettingTips()
  elseif szUIName == "RoomUIFrameSetOptionTeamAllVoiceTitleName" then
    self:hideRoomSettingTips()
  end
end

function SpamPreventionView:onMouseDownUpdate(szUIName)
  self:onMouseEnter(szUIName)
end

function SpamPreventionView:onMouseUp(szUIName)
  self:onMouseLeave(szUIName)
end

function SpamPreventionView:sendChat(szUIName)
  if GetInst("CreditScoreService"):CheckLimitAction(2) then
    return
  end
  local ebChat = getglobal(szUIName)
  local szPlayerMsg = ebChat:GetText()
  if szPlayerMsg == nil or type(szPlayerMsg) ~= "string" or #szPlayerMsg <= 0 then
    return
  end
  if CheckFilterString(szPlayerMsg) then
    return
  end
  local isSilence = false
  if self.mCallback and self.mCallback.m_clsModel and type(self.mCallback.m_clsModel.isRoomPlayerMute) == "function" then
    isSilence = self.mCallback.m_clsModel:isRoomPlayerMute()
  end
  if not isSilence and CurMainPlayer and CurMainPlayer.onInputContent then
    CurMainPlayer:onInputContent(szPlayerMsg)
  end
  ebChat:AddStringToHistory(szPlayerMsg)
  self.mCallback:requestSendChat(szPlayerMsg)
  ebChat:Clear()
end

function SpamPreventionView:showRoomSettingTips(szRelativeToUIName, iTipsId)
  getglobal("RoomUIFrameSetTipsText"):SetText(GetS(iTipsId))
  getglobal("RoomUIFrameSetTips"):SetPoint("left", szRelativeToUIName, "right", 8, 19)
  getglobal("RoomUIFrameSetTips"):Show()
end

function SpamPreventionView:hideRoomSettingTips()
  getglobal("RoomUIFrameSetTips"):Hide()
end

local SpamPreventionModel = {
  MAX_SAME_MESSAGE_COUNT = 4,
  m_aMessages = {},
  m_iLastSendChatTime = 0,
  m_mSpeakingMasked = {},
  m_SpamPunishTimer = nil
}

function SpamPreventionModel:init()
  self.m_SpamPunishTimer = TimerFactory:newLazyTimer()
end

function SpamPreventionModel:addMessage(szMessage)
  if not PermitsCallModuleScript("getSpamPreventionMode") then
    return
  end
  if not szMessage then
    return
  end
  self.m_aMessages[#self.m_aMessages + 1] = szMessage
end

function SpamPreventionModel:hasBeenMuteByOwner()
  return PermitsCallModuleScript("isPlayerMute", AccountManager:getUin())
end

function SpamPreventionModel:areAllMute()
  return ClientCurGame and AccountManager:getUin() ~= ClientCurGame:getHostUin() and PermitsCallModuleScript("getAllMuteMode")
end

function SpamPreventionModel:isSpeakingTooFast()
  return AccountManager:getSvrTime() - self.m_iLastSendChatTime <= 0
end

function SpamPreventionModel:hasSpammed()
  if not PermitsCallModuleScript("getSpamPreventionMode") then
    return false
  end
  local aMessages = self.m_aMessages
  local length = #aMessages
  if length < self.MAX_SAME_MESSAGE_COUNT then
    return false
  end
  for i = length - self.MAX_SAME_MESSAGE_COUNT + 2, length do
    if aMessages[i - 1] ~= aMessages[i] then
      return false
    end
  end
  return true
end

function SpamPreventionModel:canSpeakAfterSpamming()
  if not PermitsCallModuleScript("getSpamPreventionMode") then
    return true
  end
  local iSpamMinutes = PermitsCallModuleScript("getSpamPreventionMinutes")
  if iSpamMinutes < 0 then
    return false
  elseif 0 < iSpamMinutes then
    local LazyTimer = self.m_SpamPunishTimer
    local hasStarted = LazyTimer:hasStarted()
    if LazyTimer:hasStarted() and 0 < LazyTimer:getResidualSeconds() then
      return false
    elseif not LazyTimer:hasStarted() then
      return false
    else
      LazyTimer:stop()
    end
  end
  self:requestClearSpamHistoryMessages()
  return true
end

function SpamPreventionModel:sendChat(szPlayerMsg, fromStr)
  self:addMessage(szPlayerMsg)
  self.m_iLastSendChatTime = AccountManager:getSvrTime()
  local isRoomOw = IsRoomOwner() and 1 or 2
  if ClientCurGame then
    ReqCheckSendChat(szPlayerMsg, fromStr, isRoomOw)
  end
end

function SpamPreventionModel:onNotifySpamPrevetionOptionChange()
  local iLastSpamPreventionMinutes = self.m_iLastSpamPreventionMinutes
  local iCurSpamPreventionMinutes = PermitsCallModuleScript("getSpamPreventionMinutes")
  if iLastSpamPreventionMinutes == iCurSpamPreventionMinutes then
    return
  end
  iLastSpamPreventionMinutes = iLastSpamPreventionMinutes or 0
  iCurSpamPreventionMinutes = iCurSpamPreventionMinutes or 0
  local LazyTimer = self.m_SpamPunishTimer
  self.m_iLastSpamPreventionMinutes = iCurSpamPreventionMinutes
  if iLastSpamPreventionMinutes == 0 then
  elseif iCurSpamPreventionMinutes == 0 then
    self:requestClearSpamHistoryMessages()
    LazyTimer:stop()
  elseif 0 < iLastSpamPreventionMinutes and iCurSpamPreventionMinutes < 0 then
    LazyTimer:pause()
  elseif iLastSpamPreventionMinutes < 0 and 0 < iCurSpamPreventionMinutes then
    if LazyTimer:hasStarted() then
      LazyTimer:resume()
    else
      LazyTimer:start(iCurSpamPreventionMinutes * 60)
    end
  end
end

function SpamPreventionModel:requestSendChat(szPlayerMsg, fromStr)
  if ns_data.IsGameFunctionProhibitedByActTime("ch", 10581, 10582) then
    return
  end
  if GetInst("CreditScoreService") and GetInst("CreditScoreService"):CheckLimitAction(2) then
    return
  end
  if AccountManager:getMultiPlayer() == 0 then
    ReqCheckSendChat(szPlayerMsg, fromStr)
    return
  end
  local szToast
  if self:isRoomPlayerMute() then
    return
  end
  if self:isSpeakingTooFast() then
    szToast = GetS(1129)
    ShowGameTips(szToast)
    return
  end
  standReportEvent("1003", "CHAT_INPUT_BOX", "SendMSG", "click")
  if self:hasSpammed() and not self:canSpeakAfterSpamming() then
    local LazyTimer = self.m_SpamPunishTimer
    local iSpamMinutes = PermitsCallModuleScript("getSpamPreventionMinutes")
    if 0 < iSpamMinutes then
      if not LazyTimer:hasStarted() then
        LazyTimer:stop()
        LazyTimer:start(iSpamMinutes * 60)
      end
      local format
      local iResidualSeconds = LazyTimer:getResidualSeconds()
      local iResidualMinutesFloor = math.floor(iResidualSeconds / 60)
      if 60 <= iResidualSeconds then
        local seconds = iResidualSeconds % 60
        if seconds == 0 then
          seconds = "00"
        end
        format = iResidualMinutesFloor .. ":" .. seconds
      elseif 10 <= iResidualSeconds then
        format = "0:" .. iResidualSeconds
      else
        format = "0:0" .. iResidualSeconds
      end
      if iResidualSeconds == iSpamMinutes * 60 then
        local nickname = AccountManager:getNickName()
        if nickname and nickname ~= "" then
          GameEventQue:postChatEvent(1, nil, GetS(9742, nickname))
        end
      end
      szToast = GetS(30025, format)
    elseif iSpamMinutes < 0 then
      szToast = GetS(30025, GetS(30019))
    else
      self:sendChat(szPlayerMsg, fromStr)
      return
    end
    ShowGameTips(szToast)
    return
  end
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    print("SpamPreventionModel:requestSendChat sendChat", szPlayerMsg)
    GetInst("SocialHallDataMgr"):SendChatFinish(true)
  end
  self:sendChat(szPlayerMsg, fromStr)
end

function SpamPreventionModel:requestSetAllMute(bAllMute)
  RentPermitCtrl:SetAllMute(bAllMute)
end

function SpamPreventionModel:requestSetSpamPrevention(bSpamPrevention, iMinutes, csAuthType)
  PermitsCallModuleScript("setSpamPreventionMinutes", iMinutes ~= 0 and iMinutes or 0)
  local szSystemMsg
  local operator = csAuthType == nil and GetS(9745) or GetS(WorldAuthorityConfig.PlayerString[csAuthType])
  if bSpamPrevention then
    if iMinutes == 5 then
      szSystemMsg = GetS(9744, operator, "#cff0000", GetS(30020))
    elseif 0 < iMinutes then
      szSystemMsg = GetS(9744, operator, "#cff0000", tostring(iMinutes) .. GetS(4975))
    else
      szSystemMsg = GetS(9744, operator, "#cff0000", GetS(30019))
    end
  else
    szSystemMsg = GetS(9744, operator, "#c30C22C", GetS(3536))
  end
  ClientCurGame:sendChat(szSystemMsg, 1)
end

function SpamPreventionModel:requestSetPlayerMuteWhitelist(iUin)
end

function SpamPreventionModel:requestMaskPlayersSpeaking(iUin, bMask)
  if not iUin then
    ShowGameTips("Invalid uin.")
    return
  end
  local bOldMask = self.m_mSpeakingMasked[iUin]
  local szToast
  if bMask then
    self.m_mSpeakingMasked[iUin] = bMask
    szToast = GetS(9313)
  elseif bOldMask == true then
    self.m_mSpeakingMasked[iUin] = false
    szToast = GetS(9314)
  else
    self.m_mSpeakingMasked[iUin] = true
    szToast = GetS(9313)
  end
  self:requestFilterMaskedChatMsgs()
  RoomInteractiveData:UpdateRoomChat()
  ShowGameTips(szToast)
end

function SpamPreventionModel:IsMaskPlayersSpeaking(uin)
  local bMask = SpamPreventionModel.m_mSpeakingMasked[uin]
  if bMask then
    return true
  else
    return false
  end
end

function IsMaskPlayersSpeaking(uin)
  return SpamPreventionModel:IsMaskPlayersSpeaking(uin)
end

function SpamPreventionModel:requestSetPlayerMute(iUin)
  if not iUin then
    ShowGameTips("Invalid uin.")
    return
  end
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    if IsRoomOwner() then
      local bMute = PermitsCallModuleScript("getPlayerPermits", iUin, CS_PERMIT_MUTE) == 1 and true or false
      local szToast = bMute and GetS(30030) or GetS(30029)
      local content = bMute and GetS(9689) or GetS(9688)
      ClientCurGame:sendChat(content, 1, iUin)
      ShowGameTips(szToast)
      PermitsCallModuleScript("setPlayerMute", iUin)
    end
  else
    local value = PermitsCallModuleScript("getCSPlayerPermits", iUin, CS_PERMIT_MUTE)
    value = value == 0 and true or false
    PermitsCallModuleScript("sendCSHostPermitMsg", iUin, CS_PERMIT_MUTE, value)
  end
end

function SpamPreventionModel:requestCurrentSpamPrevention()
  local iSpamMinutes = PermitsCallModuleScript("getSpamPreventionMinutes")
  self.mCallback:displayCurrentSpamPrevention(iSpamMinutes)
end

function SpamPreventionModel:requestNotifySettingsChange()
  self:onNotifySpamPrevetionOptionChange()
end

function SpamPreventionModel:requestFilterMaskedChatMsgs()
  RoomInteractiveData:filterMaskedChatMsgs(self.m_mSpeakingMasked)
end

function SpamPreventionModel:requestSpamPreventionSettings()
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() and ClientCurGame then
    self.mCallback:displaySpamPreventionSettings(ClientCurGame.isHost and ClientCurGame:isHost(AccountManager:getUin()) or false)
  else
    local myAuthority = PermitsCallModuleScript("getCSAuthority", AccountManager:getUin())
    if myAuthority and myAuthority.Type <= CS_AUTHORITY_MANAGER then
      self.mCallback:displaySpamPreventionSettings(true)
    else
      self.mCallback:displaySpamPreventionSettings(false)
    end
  end
  self:requestCurrentSpamPrevention()
  self:requestAllMuteState()
end

function SpamPreventionModel:requestAllMuteState()
  local state = ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() and PermitsCallModuleScript("getPlayerPermits", 0, CS_PERMIT_MUTE) or PermitsCallModuleScript("getCSPlayerPermits", 0, CS_PERMIT_MUTE)
  state = state == 1 and true or false
  self.mCallback:displayAllMuteState(state)
end

function SpamPreventionModel:requestPlayersSpeakingMaskState(iUin)
  if not iUin then
    self.mCallback:displayPlayersSpeakingMaskState(false)
    return
  end
  local bMask = self.m_mSpeakingMasked[iUin]
  if not bMask then
    self.m_mSpeakingMasked[iUin] = false
    bMask = false
  end
  self.mCallback:displayPlayersSpeakingMaskState(bMask)
end

function SpamPreventionModel:requestPlayerMuteState(iUin)
  if not iUin then
    self.mCallback:displayPlayerMuteState(false)
    return
  end
  self.mCallback:displayPlayerMuteState(PermitsCallModuleScript("getPlayerPermits", iUin, CS_PERMIT_MUTE) == 1 and true or false)
end

function SpamPreventionModel:requestClearSpamHistoryMessages()
  local aMessages = self.m_aMessages
  local iLength = #aMessages
  for i = iLength, 1, -1 do
    aMessages[i] = nil
  end
  self.m_iLastSendChatTime = 0
end

function SpamPreventionModel:requestClearSettings()
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    PermitsCallModuleScript("setPlayerGamePermits", 0, 2, CS_PERMIT_MUTE, false)
    PermitsCallModuleScript("clearMutePlayers")
    PermitsCallModuleScript("setSpamPreventionMinutes", 0)
  else
    PermitsCallModuleScript("clearMutePlayers")
    PermitsCallModuleScript("setSpamPreventionMinutes", 5)
  end
end

function SpamPreventionModel:onGameEvent(arg1)
end

function SpamPreventionModel:isRoomPlayerMute()
  local szToast
  if IsRoomOwner() then
    return false
  end
  local allmute = ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() and PermitsCallModuleScript("getCSPlayerPermits", 0, CS_PERMIT_MUTE) or PermitsCallModuleScript("getPlayerPermits", 0, CS_PERMIT_MUTE)
  if allmute == 1 then
    szToast = GetS(9684)
    ShowGameTips(szToast)
    return true
  end
  local value = ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() and PermitsCallModuleScript("getCSPlayerPermits", AccountManager:getUin(), CS_PERMIT_MUTE) or PermitsCallModuleScript("getPlayerPermits", AccountManager:getUin(), CS_PERMIT_MUTE)
  if value == 1 then
    szToast = GetS(20622)
    ShowGameTips(szToast)
    return true
  end
  return false
end

function requestCloudServerSetSpamPrevention(minutes, csAuthType)
  if minutes == 0 then
    SpamPreventionModel:requestSetSpamPrevention(false, minutes, csAuthType)
  else
    SpamPreventionModel:requestSetSpamPrevention(true, minutes, csAuthType)
  end
end

_G.SpamPreventionPresenter = {}

function SpamPreventionPresenter:init()
  MVPUtils:registerSelfViewModel(self, SpamPreventionView, SpamPreventionModel)
end

SpamPreventionPresenter:init()

function _cloudSplitenterCode(interCode)
  local hasParsKey = string.find(interCode, "@IMFC&")
  if hasParsKey then
    local decode = string.split(interCode, "_")
    if decode and type(decode) == "table" then
      return decode
    end
  end
  return {}
end

function _cloudGetEmojiID(content)
  local partern = "%[mdemo%]([1,2])&([%w%p]+)&([%w%p]+)%[/mdemo%]"
  for _, ID, _ in string.gmatch(content, partern) do
    return ID
  end
end

function CS_getPureContent(content, extend)
  if extend then
    local ok, json = pcall(JSON.decode, JSON, extend)
    if ok and json and json.extend_data then
      local old_emoji = _cloudSplitenterCode(json.extend_data)
      if next(old_emoji) then
        content = json.extend_data
      else
        local id = _cloudGetEmojiID(json.extend_data)
        if id then
          content = json.extend_data
        end
      end
    end
  end
  if 1000 < #content then
    content = string.sub(content, 1, 1000)
  end
  return content
end

function CS_Chat2HostCheck(uin, targetuin, chattype, content, extend)
  print("CS_Chat2HostCheck", uin, targetuin, chattype)
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    return true
  end
  local myAuthority = PermitsCallModuleScript("getCSAuthority", uin)
  if myAuthority.Type <= CS_AUTHORITY_MANAGER and myAuthority.Type >= CS_AUTHORITY_ROOM_OWNER then
    print("CS_Chat2HostCheck myAuthority.Type", myAuthority.Type)
    return true
  end
  if chattype == 0 then
    if PermitsCallModuleScript("getCSPlayerPermits", uin, CS_PERMIT_MUTE) == 1 or PermitsCallModuleScript("getCSPlayerPermits", 0, CS_PERMIT_MUTE) == 1 then
      return false
    end
  elseif chattype == 1 then
    return false
  end
  return true
end
