local ChatMsg = {}
local mnw = _G.mnw_my_global
local ChatCfg = _G.HomeLandChatCfg
local UiNameList = {
  Bkg = "Bkg",
  SysText = "SysText",
  DateTime = "DateTime",
  URLFrame = "URLFrame",
  ShareFrame = "ShareFrame",
  ShareAchieveFrame = "ShareAchieveFrame",
  ShareMapFrame = "ShareMapFrame",
  InviteJoinRoom = "InviteJoinRoom",
  ShareFrameMoreBtn = "ShareFrameMoreBtn",
  Text = "Text",
  TextBtn = "TextBtn",
  ArrowLeft = "ArrowLeft",
  ArrowRight = "ArrowRight",
  LoadFlagImg = "LoadFlagImg",
  NotSend = "NotSend",
  ShareMapFrameArrowLeftForGroupChat = "ShareMapFrameArrowLeftForGroupChat",
  ShareMapFrameArrowRightForGroupChat = "ShareMapFrameArrowRightForGroupChat",
  TranslateSrc = "TranslateSrc",
  Head = "Head",
  HeadIcon = "HeadIcon",
  HeadBkg = "HeadBkg",
  HeadNormal = "HeadNormal",
  HeadPushedBG = "HeadPushedBG",
  RoleNameLeft = "RoleNameLeft",
  RoleNameRight = "RoleNameRight",
  MessageFunction = "MessageFunction",
  MessageFunctionBkg = "MessageFunctionBkg",
  MessageFunctionReport = "MessageFunctionReport",
  MessageFunctionTextReport = "MessageFunctionTextReport",
  MessageFunctionCopy = "MessageFunctionCopy",
  MessageFunctionTextCopy = "MessageFunctionTextCopy",
  MessageFunctionTranslate = "MessageFunctionTranslate",
  MessageFunctionTextTranslate = "MessageFunctionTextTranslate",
  MessageFunctionLine1 = "MessageFunctionLine1",
  MessageFunctionLine2 = "MessageFunctionLine2",
  MessageFunctionDownArrow = "MessageFunctionDownArrow"
}

function ChatMsg:constructor(ui)
  self:baseConstructor(ui)
  self:__initUI()
end

function ChatMsg:refreshByData(msgData, luaIdx)
  local uiRoot = self:uiRoot()
  if self:isInvalid(uiRoot) then
    return
  end
  if not msgData then
    uiRoot:Hide()
    return
  end
  local uiRootName = uiRoot:GetName()
  uiRoot:Show()
  self.m_data = msgData
  self.m_data.luaIdx = luaIdx
  self:__resetBeforeRefresh()
  if msgData.isSystemMsg then
    self:__doSysMsg(msgData)
  else
    self:__doPlayerMsg(msgData)
  end
  self:__updatePosAndSize(msgData)
  if msgData.extend_data then
    self:__doExtendData(msgData)
  end
end

function ChatMsg:getData()
  return self.m_data or {}
end

function ChatMsg:ShowLoadFlag(showLoadFlag, showNotSend)
  self:setUiVisible(self:getUiByName(UiNameList.LoadFlagImg), showLoadFlag == true)
  self:setUiVisible(self:getUiByName(UiNameList.NotSend), showNotSend == true)
end

function ChatMsg:DoFlagImgRotate()
  local obj = self:getUiByName(UiNameList.LoadFlagImg)
  if not obj:IsShown() then
    return
  end
  local angle = obj:GetAngle()
  angle = angle + 10
  if 360 < angle then
    angle = 0
  end
  obj:SetAngle(angle)
end

function ChatMsg:DoTextClicked()
  self:ShowMessageFunction(not self:getUiByName(UiNameList.MessageFunction):IsShown())
end

function ChatMsg:ShowMessageFunction(bShow)
  local uiRoot = self:uiRoot()
  local isSelf = self:__isSefMsg()
  local msgUi = self:getUiByName(UiNameList.MessageFunction)
  self:setUiVisible(msgUi, bShow == true)
  if not bShow then
    return
  end
  local btnCopy = self:getUiByName(UiNameList.MessageFunctionCopy)
  local tCopy = self:getUiByName(UiNameList.MessageFunctionTextCopy)
  local btnReport = self:getUiByName(UiNameList.MessageFunctionReport)
  local tReport = self:getUiByName(UiNameList.MessageFunctionTextReport)
  local line1 = self:getUiByName(UiNameList.MessageFunctionLine1)
  local line2 = self:getUiByName(UiNameList.MessageFunctionLine2)
  local btnTranslate = self:getUiByName(UiNameList.MessageFunctionTranslate)
  local tTranslate = self:getUiByName(UiNameList.MessageFunctionTextTranslate)
  local bkg = self:getUiByName(UiNameList.MessageFunctionBkg)
  local bkgName = bkg:GetName()
  local arrow = self:getUiByName(UiNameList.MessageFunctionDownArrow)
  local isShowReport = not isSelf
  local isShowTraslate = if_open_google_translate_friend_chat()
  self:setUiVisible(btnReport, isShowReport)
  self:setUiVisible(tReport, isShowReport)
  self:setUiVisible(btnTranslate, isShowTraslate)
  self:setUiVisible(tTranslate, isShowTraslate)
  line1:Show()
  line2:Show()
  if isShowReport == true and isShowTraslate == true then
    bkg:SetWidth(228)
    msgUi:SetWidth(228)
    arrow:SetPoint("topleft", bkgName, "bottomleft", 106, -6)
    btnCopy:SetPoint("top", bkgName, "top", 0, 8)
    tCopy:SetPoint("top", bkgName, "top", 0, 39)
  elseif isShowReport == true or isShowTraslate == true then
    line2:Hide()
    bkg:SetWidth(154)
    msgUi:SetWidth(154)
    arrow:SetPoint("topleft", bkgName, "bottomleft", 106, -6)
    local x, point = 0, "topright"
    if isShowReport == true then
      x, point = -24, "topright"
    elseif isShowTraslate == true then
      x, point = 24, "topleft"
    end
    btnCopy:SetPoint(point, bkgName, point, x, 8)
    tCopy:SetPoint(point, bkgName, point, x, 39)
  else
    line1:Hide()
    line1:Hide()
    bkg:SetWidth(77)
    msgUi:SetWidth(77)
    arrow:SetPoint("topleft", bkgName, "bottomleft", 30, -6)
    btnCopy:SetPoint("topright", bkgName, "topright", -24, 8)
    tCopy:SetPoint("topright", bkgName, "topright", -24, 39)
  end
end

function ChatMsg:DoTranslate(translateTable)
  if translateTable and translateTable[1] then
    local ui = self:getUiByName(UiNameList.TranslateSrc)
    local bShow = translateTable[1].isShow == true
    self:setUiVisible(ui, bShow)
    if bShow then
      local uiText = self:getUiByName(UiNameList.Text)
      local isCaptain = self.m_data.uin == GetMiniCaptainUin()
      local showMsgTranslate = translateTable[1].translatedText or ""
      showMsgTranslate = isCaptain and showMsgTranslate or ReplaceFilterString(showMsgTranslate)
      uiText:SetText(showMsgTranslate or "", unpack(ChatCfg.Layout.ChatMsgItem.TextColor))
      ui:SetText(TranslateLanguageSource(translateTable[1].sourceLanguage))
    end
  end
end

function ChatMsg:DoTextCopy()
end

function ChatMsg:DoTextReport()
end

function ChatMsg:DoRespSendChatMsg()
  self:ShowLoadFlag(false, false)
  local kId
  if self.m_data.not_time then
    kId = AccountManager:getUin() .. self.m_data.not_time
    HomeLandChatCall("AddOrDeleteLoadingFlagAnim", kId, nil)
  end
end

function ChatMsg:DoOnRecvFriendMsg()
end

function ChatMsg:__initUI()
  self.allUi, self.allUiName = self:cacheAllUi(UiNameList, self:uiRoot():GetName())
  self:__resetBeforeRefresh()
  self:getUiByName(UiNameList.ArrowLeft):SetSize(ChatCfg.Layout.ChatMsgItem.ArrowSize.w, ChatCfg.Layout.ChatMsgItem.ArrowSize.h)
  self:getUiByName(UiNameList.ArrowRight):SetSize(ChatCfg.Layout.ChatMsgItem.ArrowSize.w, ChatCfg.Layout.ChatMsgItem.ArrowSize.h)
  self:getUiByName(UiNameList.NotSend):addScriptFunc(ChatCfg.ScriptEventId.OnClick, "GetInst('UIManager'):GetCtrl('HomeLandChat'):MsgNotSendClicked()")
  self:getUiByName(UiNameList.Text):addScriptFunc(ChatCfg.ScriptEventId.OnClick, "GetInst('UIManager'):GetCtrl('HomeLandChat'):FriendMsgTextClicked()")
  self:getUiByName(UiNameList.TextBtn):addScriptFunc(ChatCfg.ScriptEventId.OnClick, "GetInst('UIManager'):GetCtrl('HomeLandChat'):FriendMsgTextClicked()")
  self:getUiByName(UiNameList.MessageFunctionReport):addScriptFunc(ChatCfg.ScriptEventId.OnClick, "GetInst('UIManager'):GetCtrl('HomeLandChat'):FriendMsgReportClicked()")
  self:getUiByName(UiNameList.MessageFunctionCopy):addScriptFunc(ChatCfg.ScriptEventId.OnClick, "GetInst('UIManager'):GetCtrl('HomeLandChat'):MsgCopyClicked()")
  self:getUiByName(UiNameList.MessageFunctionTranslate):addScriptFunc(ChatCfg.ScriptEventId.OnClick, "GetInst('UIManager'):GetCtrl('HomeLandChat'):MsgTranslateClicked()")
end

function ChatMsg:__resetBeforeRefresh()
  self:__resetExtendFrame()
  self:getUiByName(UiNameList.LoadFlagImg):Hide()
  self:getUiByName(UiNameList.NotSend):Hide()
  self:getUiByName(UiNameList.DateTime):Hide()
  self:getUiByName(UiNameList.TranslateSrc):Hide()
  self:getUiByName(UiNameList.ArrowLeft):Hide()
  self:getUiByName(UiNameList.ArrowRight):Hide()
  self:getUiByName(UiNameList.ShareMapFrameArrowLeftForGroupChat):Hide()
  self:getUiByName(UiNameList.ShareMapFrameArrowRightForGroupChat):Hide()
  self:getUiByName(UiNameList.Text):Show()
  self:setUiVisible(self:getUiByName(UiNameList.MessageFunctionTranslate), if_open_google_translate_friend_chat())
  self:getUiByName(UiNameList.MessageFunction):Hide()
  self:setTextureDetail(self:getUiByName(UiNameList.ArrowLeft), "ui/mobile/texture0/common.xml", "img_page_arrow.png", 0)
  self:setTextureDetail(self:getUiByName(UiNameList.ArrowRight), "ui/mobile/texture0/common.xml", "img_page_arrow.png", 4)
  self:setTextureDetail(self:getUiByName(UiNameList.ShareMapFrameArrowLeftForGroupChat), "ui/mobile/texture0/common.xml", "img_page_arrow.png", 0)
  self:setTextureDetail(self:getUiByName(UiNameList.ShareMapFrameArrowRightForGroupChat), "ui/mobile/texture0/common.xml", "img_page_arrow.png", 4)
  self:getUiByName(UiNameList.Bkg):SetPoint("topleft", self:uiRoot():GetName(), "topleft", ChatCfg.Layout.ChatMsgItem.BgPos.x, ChatCfg.Layout.ChatMsgItem.BgPos.y)
end

function ChatMsg:__resetExtendFrame()
  self:getUiByName(UiNameList.URLFrame):Hide()
  self:getUiByName(UiNameList.ShareFrame):Hide()
  self:getUiByName(UiNameList.ShareAchieveFrame):Hide()
  self:getUiByName(UiNameList.ShareMapFrame):Hide()
  self:getUiByName(UiNameList.InviteJoinRoom):Hide()
  self:getUiByName(UiNameList.ShareFrameMoreBtn):Hide()
end

function ChatMsg:__updatePosAndSize(msgData)
  local uiRoot = self:uiRoot()
  local isSelfMsg = self:__isSefMsg()
  local uiRootName = uiRoot:GetName()
  local headBkg = self:getUiByName(UiNameList.HeadBkg)
  local bkg = self:getUiByName(UiNameList.Bkg)
  local translateSrc = self:getUiByName(UiNameList.TranslateSrc)
  local textHeight = 0
  local screenScale = UIFrameMgr:GetScreenScale()
  local screenScaleX = UIFrameMgr:GetScreenScaleX()
  local screenScaleY = UIFrameMgr:GetScreenScaleY()
  local uiText = msgData.isSystemMsg and self:getUiByName(UiNameList.SysText) or self:getUiByName(UiNameList.Text)
  local arrow = isSelfMsg and self:getUiByName(UiNameList.ArrowRight) or self:getUiByName(UiNameList.ArrowLeft)
  local textStartPosy = 40
  local blankToBttom = 5
  local blankBgToBottom = 5
  local topleftX, topleftY = 10, 10
  local txtTranslateH = 0
  if translateSrc:IsShown() then
    txtTranslateH = self:getUiByName(UiNameList.TranslateSrc):GetRealHeight()
  end
  textHeight = uiText:GetTotalHeight()
  if textHeight == 0 then
    textHeight = 26
  end
  if 0 < screenScaleY then
    textHeight = textHeight / screenScaleY
  end
  local bgH = math.max(textHeight + textStartPosy + txtTranslateH + blankToBttom, ChatCfg.Layout.ChatMsgItem.BgSize.h * screenScale)
  uiText:SetSize(ChatCfg.Layout.ChatMsgItem.TextSize.w, textHeight)
  bkg:SetSize(ChatCfg.Layout.ChatMsgItem.BgSize.w, bgH)
  local totalHeight = math.max(topleftY + bgH + blankBgToBottom, ChatCfg.Layout.ChatMsgItem.Size.h * screenScale)
  if msgData.isSystemMsg then
    totalHeight = topleftY + bgH + blankBgToBottom
  end
  uiRoot:SetSize(ChatCfg.Layout.ChatMsgItem.Size.w, totalHeight)
  self:setUiHeight(totalHeight)
  local headUiPoint = isSelfMsg and "topright" or "topleft"
  local headRelativePoint = isSelfMsg and "topright" or "topleft"
  local headPosx, headposy = topleftX, topleftY
  headBkg:SetPoint(headUiPoint, uiRootName, headRelativePoint, isSelfMsg and -headPosx or headPosx, headposy)
  local arrowWidth = arrow:GetRealWidth()
  if arrowWidth == ChatCfg.Layout.ChatMsgItem.ArrowSize.w then
    arrowWidth = arrowWidth * screenScale
  end
  local bgUiPoint = isSelfMsg and "topright" or "topleft"
  local bgRelativePoint = isSelfMsg and "topright" or "topleft"
  local bgPosx = 104 * screenScale
  bgPosx = mnw.interface:ajustScreenScaleX(bgPosx)
  local bgposy = topleftY
  bkg:SetPoint(bgUiPoint, uiRootName, bgRelativePoint, isSelfMsg and -bgPosx or bgPosx, bgposy)
  local arrowUiPoint = isSelfMsg and "topright" or "topleft"
  local arrowRelativePoint = isSelfMsg and "topright" or "topleft"
  local arrowPosx = arrowWidth - 1 * screenScale
  if isSelfMsg then
    arrowPosx = arrowPosx - 1 * screenScale
  end
  arrowPosx = mnw.interface:ajustScreenScaleX(arrowPosx)
  local arrowposy = 12
  arrow:SetPoint(arrowUiPoint, bkg:GetName(), arrowRelativePoint, isSelfMsg and arrowPosx or -arrowPosx, arrowposy)
  self:getUiByName(UiNameList.Text):SetPoint("top", uiRootName .. UiNameList.Bkg, "top", 0, textStartPosy)
  local uiPoint = isSelfMsg and "right" or "left"
  local relativePoint = isSelfMsg and "topleft" or "topright"
  local posx = isSelfMsg and -10 or 10
  local posy = bkg:GetHeight() / 2
  self:getUiByName(UiNameList.LoadFlagImg):SetPoint(uiPoint, bkg:GetName(), relativePoint, posx, posy)
  self:getUiByName(UiNameList.NotSend):SetPoint(uiPoint, bkg:GetName(), relativePoint, posx, posy)
  self:ShowMessageFunction(self:getUiByName(UiNameList.MessageFunction):IsShown())
end

function ChatMsg:__doPlayerMsg(msgData)
  local uiRoot = self:uiRoot()
  local isSelfMsg = self:__isSefMsg()
  local isCaptain = msgData.uin == GetMiniCaptainUin()
  local uiRootName = uiRoot:GetName()
  local headIconName = uiRootName .. UiNameList.HeadIcon
  local uiText = self:getUiByName(UiNameList.Text)
  local translateSrc = self:getUiByName(UiNameList.TranslateSrc)
  local roleNameLeft = self:getUiByName(UiNameList.RoleNameLeft)
  local roleNameRight = self:getUiByName(UiNameList.RoleNameRight)
  local msgText = msgData.text or ""
  local showMsg = msgText or ""
  if not isCaptain or not IsIgnoreReplace(showMsg, {CheckMiniUrl = true}) then
    showMsg = ReplaceFilterString(showMsg) or ""
  end
  self:getUiByName(UiNameList.HeadIcon):Show()
  self:getUiByName(UiNameList.HeadBkg):Show()
  self:getUiByName(UiNameList.HeadNormal):Show()
  self:getUiByName(UiNameList.HeadPushedBG):Show()
  self:getUiByName(UiNameList.Bkg):Show()
  self:getUiByName(UiNameList.SysText):Hide()
  self:getUiByName(UiNameList.Text):Show()
  uiText:SetText(showMsg, unpack(ChatCfg.Layout.ChatMsgItem.TextColor))
  self:getUiByName(UiNameList.DateTime):Show()
  local time = os.date("*t", msgData.time or 0)
  local time_str = string.format("%d-%d-%d      %d:%02d:%02d", time.year, time.month, time.day, time.hour, time.min, time.sec)
  self:getUiByName(UiNameList.DateTime):SetText(time_str)
  self:setUiVisible(self:getUiByName(UiNameList.ArrowLeft), not isSelfMsg)
  self:setUiVisible(self:getUiByName(UiNameList.ArrowRight), isSelfMsg)
  roleNameLeft:Hide()
  roleNameRight:Hide()
  translateSrc:Hide()
  if not isSelfMsg and if_open_google_translate_friend_chat() then
    if msgData.translate and next(msgData.translate) ~= nil then
      if msgData.translate[1].isShow then
        local showMsgTranslate = msgData.translate[1].translatedText or ""
        showMsgTranslate = isCaptain and showMsgTranslate or ReplaceFilterString(showMsgTranslate)
        uiText:SetText(showMsgTranslate or "", unpack(ChatCfg.Layout.ChatMsgItem.TextColor))
        translateSrc:SetText(TranslateLanguageSource(msgData.translate[1].sourceLanguage))
        translateSrc:Show()
      else
        uiText:SetText(showMsg, unpack(ChatCfg.Layout.ChatMsgItem.TextColor))
      end
    else
      uiText:SetText(showMsg, unpack(ChatCfg.Layout.ChatMsgItem.TextColor))
    end
  end
  if isSelfMsg then
    local loadFlagImg = self:getUiByName(UiNameList.LoadFlagImg)
    local notSend = self:getUiByName(UiNameList.NotSend)
    self:setUiVisible(loadFlagImg, false)
    self:setUiVisible(notSend, false)
    if HeadCtrl and HeadFrameCtrl then
      HeadCtrl:CurrentHeadIcon(headIconName)
      HeadFrameCtrl:CurrentHeadFrame(uiRootName .. UiNameList.HeadNormal)
      HeadFrameCtrl:CurrentHeadFrame(uiRootName .. UiNameList.HeadPushedBG)
    end
    local kId
    if msgData.not_time then
      kId = AccountManager:getUin() .. msgData.not_time
    end
    if msgData.is_success == false then
      if msgData.not_send == true or HomeLandChatCall("isMsgSendFailed", kId) then
        notSend:Show()
        HomeLandChatCall("AddOrDeleteLoadingFlagAnim", kId, nil)
      else
        loadFlagImg:Show()
        HomeLandChatCall("AddOrDeleteLoadingFlagAnim", kId, true)
      end
    elseif msgData.not_time then
      HomeLandChatCall("AddOrDeleteLoadingFlagAnim", kId, nil)
      HomeLandChatCall("setMsgSendFailed", kId, nil)
    end
  else
    local fridData = msgData
    local fridData = GetFriendDataByUin(msgData.uin)
    if fridData and HeadCtrl and HeadFrameCtrl then
      if fridData.headurl and fridData.headurl ~= "" then
        HeadCtrl:SetPlayerHead(headIconName, 1, fridData.headurl)
      else
        HeadCtrl:SetPlayerHeadByUin(headIconName, fridData.uin, fridData.headmodel, fridData.headskin, fridData.HasAvatar)
      end
      HeadFrameCtrl:SetPlayerheadFrame(uiRootName .. UiNameList.Head, fridData.headframe)
    end
  end
end

function ChatMsg:__doSysMsg(msgData)
  self:getUiByName(UiNameList.HeadIcon):Hide()
  self:getUiByName(UiNameList.HeadBkg):Hide()
  self:getUiByName(UiNameList.HeadNormal):Hide()
  self:getUiByName(UiNameList.HeadPushedBG):Hide()
  self:getUiByName(UiNameList.RoleNameLeft):Hide()
  self:getUiByName(UiNameList.RoleNameRight):Hide()
  self:getUiByName(UiNameList.Bkg):Hide()
  self:getUiByName(UiNameList.ShareMapFrameArrowLeftForGroupChat):Hide()
  self:getUiByName(UiNameList.ShareMapFrameArrowRightForGroupChat):Hide()
  self:getUiByName(UiNameList.Text):Hide()
  self:getUiByName(UiNameList.TranslateSrc):Hide()
  self:getUiByName(UiNameList.DateTime):Hide()
  self:getUiByName(UiNameList.SysText):Show()
  self:getUiByName(UiNameList.SysText):SetText(ReplaceFilterString(msgData.text or ""), unpack(ChatCfg.Layout.ChatMsgItem.SysTextColor))
  if msgData.isTime then
    msgData.time = Group_ChangeSendTimeToSecond(msgData.time)
    local time = os.date("*t", msgData.time)
    local time_str = "0"
    if time then
      time_str = string.format("%d-%d-%d      %d:%02d:%02d", time.year, time.month, time.day, time.hour, time.min, time.sec)
    end
    self:getUiByName(UiNameList.SysText):SetText(time_str, unpack(ChatCfg.Layout.ChatMsgItem.SysTextColor))
  end
end

function ChatMsg:__doExtendData(msgData)
  local msgIsR = self:__isSefMsg()
  local msgUi = self:uiRoot()
  local msgData = msgData
  local szUiMsgFrameName = msgUi:GetName()
  local uiHeight = 150
  local ajustH = 0
  local obj
  if self:__URLShareMsgHandle(msgUi, msgData) then
    obj = self:getUiByName(UiNameList.URLFrame)
  elseif self:__SkinShareMsgHandle(msgUi, msgData) or self:__RideShareMsgHandle(msgUi, msgData) or self:__RoleShareMsgHandle(msgUi, msgData) then
    obj = self:getUiByName(UiNameList.ShareFrame)
  elseif self:__AchieveShareMsgHandle(msgUi, msgData) then
    obj = self:getUiByName(UiNameList.ShareAchieveFrame)
  elseif self:__AvatarShareMsgHandle(msgUi, msgData) then
    obj = self:getUiByName(UiNameList.ShareFrame)
    self:getUiByName(UiNameList.ShareFrameMoreBtn):Show()
  elseif self:__VictoryMapShareMsgHandle(msgUi, msgData) or self:__FailureMapShareMsgHandle(msgUi, msgData) then
    obj = self:getUiByName(UiNameList.ShareMapFrame)
  elseif self:__MapShareMsgHandle(msgUi, msgData) then
    obj = self:getUiByName(UiNameList.ShareMapFrame)
    ajustH = -57
  elseif self:__InviteJoinRoomMsgHandle(msgUi, msgData) then
    obj = self:getUiByName(UiNameList.InviteJoinRoom)
  else
    uiHeight = ChatCfg.Layout.ChatMsgItem.Size.h
    getglobal(szUiMsgFrameName .. "Text"):Show()
    local uiArrowLeft = getglobal(szUiMsgFrameName .. "ArrowLeft")
    uiArrowLeft:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    uiArrowLeft:SetTexUV("img_page_arrow.png")
    uiArrowLeft:setUvType(0)
    local uiArrowRight = getglobal(szUiMsgFrameName .. "ArrowRight")
    uiArrowRight:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    uiArrowRight:SetTexUV("img_page_arrow.png")
    uiArrowRight:setUvType(4)
  end
  if obj then
    obj:Show()
    uiHeight = obj:GetHeight()
    self:__setMyHeight(uiHeight + ajustH)
  end
end

function ChatMsg:__setMyHeight(height)
  self:uiRoot():SetHeight(height)
  self:setUiHeight(height)
end

function ChatMsg:__isSefMsg()
  return self.m_data.uin == AccountManager:getUin()
end

function ChatMsg:__InviteJoinRoomMsgHandle(uiMsgFrame, msgData)
  local ret = true
  local szMsgHeadText = "ShareMap,wid="
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local joinRoomUI = getglobal(szUiMsgFrameName .. "InviteJoinRoom")
  local uiHeadBkg = szUiMsgFrameName .. "HeadBkg"
  local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
  if msgData.extend_data then
    local url_decode_jsonStr = ns_http.func.url_decode(msgData.extend_data)
    local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
    local t_extend = JSON:decode(base64_decode_jsonStr)
    if t_extend and (t_extend.Type == "InviteJoinRoom" or t_extend.Type == "InviteJoinRoomA") then
      joinRoomUI:Show()
      getglobal(szUiMsgFrameName .. "ArrowLeft"):Hide()
      getglobal(szUiMsgFrameName .. "ArrowRight"):Hide()
      getglobal(szUiMsgFrameName .. "Bkg"):Hide()
      uiMsgText:SetText("", 61, 69, 70)
      local isGardenInviteMsg = false
      if gFunc_GetHomeGardenWorldIDByUin then
        local gardenWorldId = gFunc_GetHomeGardenWorldIDByUin(getShortUin(t_extend.RoomUin))
        if gardenWorldId == tonumber(t_extend.WorldID) then
          isGardenInviteMsg = true
        end
      end
      if msgData.uin == AccountManager:getUin() then
        joinRoomUI:SetPoint("topright", szUiMsgFrameName .. "HeadBkg", "topleft", -20, -5)
      else
        joinRoomUI:SetPoint("topleft", szUiMsgFrameName .. "HeadBkg", "topright", 20, -5)
      end
      local fridData = GetFriendDataByUin(msgData.uin)
      if fridData then
        getglobal(joinRoomUI:GetName() .. "Title"):SetText(GetS(1198, ReplaceFilterString(fridData.name)))
      end
      getglobal(joinRoomUI:GetName() .. "RoomName"):SetText(GetS(1199, t_extend.RoomName))
      local uin = getShortUin(t_extend.RoomUin)
      getglobal(joinRoomUI:GetName() .. "RoomUin"):SetText(GetS(1200, uin))
      local verText = GetS(1202)
      local myVer = math.floor(GetClientInfo():clientVersion() / 256)
      local roomVer = math.floor(t_extend.RoomVer / 256)
      if myVer ~= roomVer then
        verText = verText .. "#cEE5012" .. GetClientInfo():clientVersionToStr(t_extend.RoomVer) .. "#n"
      else
        verText = verText .. "#c268F2E" .. GetClientInfo():clientVersionToStr(t_extend.RoomVer) .. "#n"
      end
      getglobal(joinRoomUI:GetName() .. "RoomVer"):SetText(verText)
      local playerNumText = t_extend.PlayerNum .. "/" .. t_extend.PlayerMaxNum
      getglobal(joinRoomUI:GetName() .. "PlayerNum"):SetText(GetS(1201, playerNumText))
      if isGardenInviteMsg then
        if fridData then
          getglobal(joinRoomUI:GetName() .. "Title"):SetText(GetS(42001, ReplaceFilterString(fridData.name)))
        end
        local roomName = GetS(42002, t_extend.InviterName)
        getglobal(joinRoomUI:GetName() .. "RoomName"):SetText(GetS(1199, roomName))
        getglobal(joinRoomUI:GetName() .. "RoomUin"):SetText(verText)
        getglobal(joinRoomUI:GetName() .. "RoomVer"):SetText(GetS(1201, playerNumText))
        getglobal(joinRoomUI:GetName() .. "PlayerNum"):SetText("")
      end
      getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(0, t_extend.RoomUin or 0)
      getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(1, t_extend.RoomVer)
      if t_extend.RoomType and t_extend.RoomType == "Rent_Room" then
        getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(2, t_extend.RoomId)
        getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientString(t_extend.Password)
      elseif t_extend.RoomType == "Onekey_Rent_Room" then
        getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(2, -2)
        getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientString(t_extend.Password)
      else
        getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(2, -1)
        getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientString(t_extend.Password)
      end
      getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(3, t_extend.GuestInCollaborationMode and 1 or 0)
      getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(4, msgData.time)
      getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserDataLL(0, t_extend.WorldID or 1)
    else
      ret = false
      joinRoomUI:Hide()
      getglobal(szUiMsgFrameName .. "Bkg"):Show()
    end
  else
    ret = false
    joinRoomUI:Hide()
    getglobal(szUiMsgFrameName .. "Bkg"):Show()
  end
  return ret
end

function ChatMsg:__URLShareMsgHandle(uiMsgFrame, tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tostring(tMsg.extend_data))
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
  if tShareParams and tShareParams.shareType then
    tShareParams.shareType = tonumber(tShareParams.shareType)
  end
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.URL then
    return false
  end
  tShareParams = tShareParams or {}
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiURLFrameName = szUiMsgFrameName .. "URLFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  local getglobal = getglobal
  local uiShareFrame = getglobal(szUiURLFrameName)
  local uiShareTitle = getglobal(szUiURLFrameName .. "Title")
  local uiShareDivider = getglobal(szUiURLFrameName .. "Divider")
  local uiShareText = getglobal(szUiURLFrameName .. "Text")
  local btnGoto = getglobal(szUiURLFrameName .. "GotoBtn")
  local btnThumbnail = getglobal(szUiURLFrameName .. "ThumbnailBtn")
  local uiThumbnailBtnPic = getglobal(szUiURLFrameName .. "ThumbnailBtnPic")
  local nUin = friendservice.myfriends[m_nCurrentFriendEntry] and friendservice.myfriends[m_nCurrentFriendEntry].uin
  if not nUin then
    return
  end
  local szFilename = "urlsharemsg" .. nMsgFrameId .. "uin" .. nUin .. ".png_"
  local szFilepath = "/data/http/thumbs/" .. szFilename
  btnThumbnail:SetClientUserData(0, t_share_data.ShareType.URL)
  if tShareParams.imageUrl and 0 < string.len(tShareParams.imageUrl) then
    btnThumbnail:Hide()
    if gFunc_isStdioFileExist(szFilepath) then
      gFunc_deleteStdioFile(szFilepath)
    end
    Log("URLShareMsgHandle(): szCacheFilepath = " .. tostring(szCacheFilepath))
    
    function downloadCallback()
      setkv(szFilename, szFilepath)
      Log("downloadCallback(): szFilepath = " .. tostring(szFilepath))
      Log("downloadCallback(): tostring(uiThumbnailBtnPic) = " .. tostring(uiThumbnailBtnPic))
      uiThumbnailBtnPic:SetTexture(szFilepath)
      btnThumbnail:SetClientString(szFilepath)
      showPicNoStretch(uiThumbnailBtnPic:GetName())
      btnThumbnail:Show()
    end
    
    ns_http.func.downloadPng(tShareParams.imageUrl, szFilepath, nil, nil, downloadCallback)
    btnThumbnail:SetClientString(szFilepath)
  else
    uiThumbnailBtnPic:SetTexture("ui/mobile/texture2/bigtex/dnfx_gongyi.png")
    btnThumbnail:SetClientString("ui/mobile/texture2/bigtex/dnfx_gongyi.png")
    showPicNoStretch(uiThumbnailBtnPic:GetName())
    btnThumbnail:Show()
  end
  if 0 < string.len(tShareParams.title) then
    uiShareTitle:SetText(tShareParams.title)
    uiShareTitle:Show()
    uiShareDivider:Show()
    uiShareText:SetPoint("top", uiShareDivider:GetName(), "bottom", 0, 12)
  else
    uiShareTitle:Hide()
    uiShareDivider:Hide()
    uiShareText:SetPoint("topright", szUiURLFrameName, "topright", -12, 30)
  end
  uiShareText:SetText(tostring(tShareParams.content))
  btnGoto:SetClientUserData(0, tShareParams.shareType)
  if tShareParams.url then
    btnGoto:SetClientString(tShareParams.url)
  end
  return true
end

function ChatMsg:__SkinShareMsgHandle(uiMsgFrame, tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
  if not tShareParams then
    return false
  end
  if tShareParams.shareType ~= t_share_data.ShareType.SKIN and tShareParams.shareType ~= t_share_data.ShareType.CHAMELEON then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  print("SkinShareMsgHandle(): nMsgFrameId = " .. tostring(nMsgFrameId) .. " | " .. base64_decode_jsonStr)
  local getglobal = getglobal
  local uiShareFrame = getglobal(szUiShareFrameName)
  local uiShareText = getglobal(szUiShareFrameName .. "Text")
  local uiModelBkg = getglobal(szUiShareFrameName .. "ModelBkg")
  local uiModelView = getglobal(szUiShareFrameName .. "Model")
  local btnGoto = getglobal(szUiShareFrameName .. "GotoBtn")
  local nUin = friendservice.myfriends[m_nCurrentFriendEntry].uin
  local nSkinId = tShareParams.skinId
  if not nSkinId then
    return false
  end
  local tSkinDef = RoleSkinCsv:get(nSkinId)
  if not tSkinDef then
    return false
  end
  if nSkinId == 30 then
  end
  local udOldActorBody = UIActorBodyManager:getChatShareBody(nUin, nMsgFrameId)
  if udOldActorBody == nil then
    udOldActorBody = uiModelView:getActorbody(ACTOR_ATTACHED_TO_MODEL_INDEX)
  end
  if udOldActorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      uiModelView:detachActorBody(udOldActorBody, ACTOR_ATTACHED_TO_MODEL_INDEX)
    else
      udOldActorBody:detachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX)
    end
  end
  local udSkinBody = UIActorBodyManager:newShareSkinBody(nUin, nMsgFrameId, nSkinId)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    uiModelView:attachActorBody(udSkinBody, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  else
    udSkinBody:attachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  end
  uiModelView:playActorAnim(100108, 0)
  if tSkinDef.ShowTimeEffect ~= nil then
    uiModelView:playEffect(tSkinDef.ShowTimeEffect, 0)
  end
  local szFormat = GetS(1511, tSkinDef.Name)
  szFormat = szFormat .. "\n" .. tSkinDef.Desc
  uiShareText:SetText(szFormat)
  uiShareText:SetHeight(96)
  btnGoto:SetClientUserData(0, tShareParams.shareType)
  btnGoto:SetPoint("bottomright", szUiShareFrameName, "bottomright", -105, -8)
  btnGoto:SetClientUserData(1, nSkinId)
  return true
end

function ChatMsg:__RideShareMsgHandle(uiMsgFrame, tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.RIDE then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  print("RideShareMsgHandle(): nMsgFrameId = " .. tostring(nMsgFrameId) .. " | " .. base64_decode_jsonStr)
  local getglobal = getglobal
  local uiShareFrame = getglobal(szUiShareFrameName)
  local uiShareText = getglobal(szUiShareFrameName .. "Text")
  local uiModelBkg = getglobal(szUiShareFrameName .. "ModelBkg")
  local uiModelView = getglobal(szUiShareFrameName .. "Model")
  local btnGoto = getglobal(szUiShareFrameName .. "GotoBtn")
  local uiHpIcon = getglobal(szUiShareFrameName .. "HpIcon")
  local uiHp = getglobal(szUiShareFrameName .. "Hp")
  local uiSpeedIcon = getglobal(szUiShareFrameName .. "SpeedIcon")
  local uiSpeed = getglobal(szUiShareFrameName .. "Speed")
  local uiJumpIcon = getglobal(szUiShareFrameName .. "JumpIcon")
  local uiJump = getglobal(szUiShareFrameName .. "Jump")
  local nUin = friendservice.myfriends[m_nCurrentFriendEntry].uin
  local nHorseId = tShareParams.rideId
  if nHorseId == nil or nHorseId <= 0 then
    nHorseId = GetRideIdByIndex(1)
  end
  local nHorseLevel = tShareParams.rideLevel or AccountManager:getAccountData():getHorseLevel(nHorseId)
  if nHorseLevel == -1 then
    nHorseLevel = 1
  end
  local udOldActorBody = UIActorBodyManager:getChatShareBody(nUin, nMsgFrameId)
  if udOldActorBody == nil then
    udOldActorBody = uiModelView:getActorbody(ACTOR_ATTACHED_TO_MODEL_INDEX)
  end
  if udOldActorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      uiModelView:detachActorBody(udOldActorBody, ACTOR_ATTACHED_TO_MODEL_INDEX)
    else
      udOldActorBody:detachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX)
    end
  end
  local udHorseBody = UIActorBodyManager:newShareHorseBody(nUin, nMsgFrameId, nHorseId + nHorseLevel)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    uiModelView:attachActorBody(udHorseBody, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  else
    udHorseBody:attachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  end
  udHorseBody:setScale(0.5)
  uiModelView:setRotateAngle(40)
  uiModelView:playActorAnim(100108, 0)
  local tStoreHorseDef = DefMgr:getStoreHorseByID(nHorseId + nHorseLevel)
  if tStoreHorseDef == nil then
    return false
  end
  local tMonsterDef = MonsterCsv:get(tStoreHorseDef.BaseHorseID + nHorseLevel)
  local tHorseDef = DefMgr:getHorseDef(tStoreHorseDef.BaseHorseID + nHorseLevel)
  if tMonsterDef and tMonsterDef.Effect and tMonsterDef.Effect ~= "" then
    uiModelView:playEffect(tMonsterDef.Effect, 0)
  end
  if tHorseDef then
    uiHp:SetText(tHorseDef.MinHP)
    uiSpeed:SetText(tHorseDef.MinLandSpeed)
    uiJump:SetText(tHorseDef.MinJumpHeight)
    uiHpIcon:Show()
    uiHp:Show()
    uiSpeedIcon:Show()
    uiSpeed:Show()
    uiJumpIcon:Show()
    uiJump:Show()
  end
  for i = 1, 3 do
    local uiSkill = getglobal(szUiShareFrameName .. "Skill" .. i)
    local uiSkillIcon = getglobal(szUiShareFrameName .. "Skill" .. i .. "Icon")
    local uiSkillName = getglobal(szUiShareFrameName .. "Skill" .. i .. "Name")
    local tHorseAbilityDef = DefMgr:getHorseAbilityDef(tStoreHorseDef.Skill[i - 1])
    if tHorseAbilityDef then
      uiSkill:SetClientID(tStoreHorseDef.Skill[i - 1])
      uiSkillIcon:SetTexture("ui/rideskillicons/" .. tHorseAbilityDef.Icon .. ".png")
      uiSkillName:SetText(tHorseAbilityDef.Name)
      uiSkill:Show()
      if i == 2 then
        local uiSkillOne = getglobal(szUiShareFrameName .. "Skill1")
        uiSkillOne:SetPoint("topleft", uiHp:GetName(), "bottomright", -6, 2)
      elseif i == 3 then
        local uiSkillOne = getglobal(szUiShareFrameName .. "Skill1")
        uiSkillOne:SetPoint("topleft", uiHpIcon:GetName(), "bottomright", 2, 2)
      end
    else
      uiSkill:Hide()
    end
  end
  local szFormat = GetS(1513, tMonsterDef.Name)
  uiShareText:SetText(szFormat)
  uiShareText:SetHeight(21)
  uiShareText:SetPoint("topright", szUiShareFrameName, "topright", -12, 12)
  uiShareText:SetWidth(337)
  btnGoto:SetClientUserData(0, tShareParams.shareType)
  btnGoto:SetClientUserData(1, nHorseId)
  btnGoto:SetClientUserData(2, nHorseLevel)
  btnGoto:SetPoint("bottomright", szUiShareFrameName, "bottomright", -105, -8)
  return true
end

function ChatMsg:__RoleShareMsgHandle(uiMsgFrame, tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.ROLE then
    return false
  end
  if not tShareParams.roleId and nRodeIndex ~= nil then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  print("RoleShareMsgHandle(): nMsgFrameId = " .. tostring(nMsgFrameId) .. " | " .. base64_decode_jsonStr)
  local getglobal = getglobal
  local uiShareFrame = getglobal(szUiShareFrameName)
  local uiShareText = getglobal(szUiShareFrameName .. "Text")
  local uiModelView = getglobal(szUiShareFrameName .. "Model")
  local btnGoto = getglobal(szUiShareFrameName .. "GotoBtn")
  local btnMore = getglobal(szUiShareFrameName .. "MoreBtn")
  local nUin = friendservice.myfriends[m_nCurrentFriendEntry].uin
  local nRodeIndex = tShareParams.roleIndex
  local nStorePlayerIndice = tShareParams.roleId
  if not tShareParams.roleId then
    if GetInst("UIManager"):GetCtrl("ShopRole") then
      nStorePlayerIndice = GetInst("UIManager"):GetCtrl("ShopRole"):GetRoleIdByIndex(nRodeIndex)
    else
      GetInst("UIManager"):Open("ShopRole")
      GetInst("UIManager"):Close("ShopRole")
      nStorePlayerIndice = GetInst("UIManager"):GetCtrl("ShopRole"):GetRoleIdByIndex(nRodeIndex)
    end
    if not nStorePlayerIndice then
      return false
    end
  end
  local nGeniusLevel = AccountManager:getAccountData():getGenuisLv(nStorePlayerIndice)
  if nGeniusLevel < 0 then
    nGeniusLevel = 0
  end
  local tRoleDef = DefMgr:getRoleDef(nStorePlayerIndice, nGeniusLevel)
  if tRoleDef == nil then
    return false
  end
  local udOldActorBody = UIActorBodyManager:getChatShareBody(nUin, nMsgFrameId)
  if udOldActorBody == nil then
    udOldActorBody = uiModelView:getActorbody(ACTOR_ATTACHED_TO_MODEL_INDEX)
  end
  if udOldActorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      uiModelView:detachActorBody(udOldActorBody, ACTOR_ATTACHED_TO_MODEL_INDEX)
    else
      udOldActorBody:detachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX)
    end
  end
  local udRoleBody = UIActorBodyManager:newShareRoleBody(nUin, nMsgFrameId, nStorePlayerIndice - 1)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    uiModelView:attachActorBody(udRoleBody, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  else
    udRoleBody:attachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  end
  uiModelView:playEffect(1038, 0)
  uiModelView:playActorAnim(100108, 0)
  local szFormat = GetS(1512, tRoleDef.Name)
  szFormat = szFormat .. "\n" .. tRoleDef.Name .. "\239\188\154" .. tRoleDef.Desc
  uiShareText:SetText(szFormat)
  uiShareText:SetHeight(120)
  uiShareText:SetPoint("topright", szUiShareFrameName, "topright", -12, 12)
  uiShareText:SetWidth(337)
  btnGoto:SetClientUserData(0, tShareParams.shareType)
  btnGoto:SetClientUserData(1, nRodeIndex)
  btnGoto:SetPoint("bottomright", szUiShareFrameName, "bottomright", -105, -8)
  return true
end

function ChatMsg:__AchieveShareMsgHandle(uiMsgFrame, tMsg)
  print("AchieveShareMsgHandle()", tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.ACHIEVE then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareAchieveFrame"
  local getglobal = getglobal
  local ui_frame = getglobal(szUiShareFrameName .. "Frame")
  local ui_icon = getglobal(szUiShareFrameName .. "Icon")
  local ui_Mask = getglobal(szUiShareFrameName .. "Mask")
  local ui_Text = getglobal(szUiShareFrameName .. "Text")
  local id = tShareParams.id
  local level = tShareParams.level
  local title = tShareParams.title
  local icon_Res = UIAchievementMgr:GetIconResources(id)
  local frame_Res = UIAchievementMgr:GetFrameResources(level)
  ui_Mask:Hide()
  if icon_Res ~= nil then
    ui_icon:SetTextureHuiresXml("ui/mobile/texture2/achievement.xml")
    ui_icon:SetTexUV(icon_Res.icon_name .. ".png")
  end
  if frame_Res ~= nil then
    ui_frame:SetTextureHuiresXml("ui/mobile/texture2/achievement.xml")
    ui_frame:SetTexUV(frame_Res .. ".png")
  end
  if level == 4 then
    ui_Mask:Show()
    ui_Mask:SetTexture("ui/mobile/effect/ico_medalf_4.png")
    ui_Mask:SetUVAnimation(100, true)
  elseif level == 5 then
    ui_Mask:Show()
    ui_Mask:SetTexture("ui/mobile/effect/ico_medalf_5.png")
    ui_Mask:SetUVAnimation(100, true)
  end
  ui_Text:SetText(GetS(20606, GetS(title)))
  return true
end

function ChatMsg:__AvatarShareMsgHandle(uiMsgFrame, tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.AVATAR then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  print("AvatarShareMsgHandle(): nMsgFrameId = " .. tostring(nMsgFrameId) .. " | " .. base64_decode_jsonStr)
  local getglobal = getglobal
  local uiShareFrame = getglobal(szUiShareFrameName)
  local uiShareText = getglobal(szUiShareFrameName .. "Text")
  local uiModelView = getglobal(szUiShareFrameName .. "Model")
  local btnGoto = getglobal(szUiShareFrameName .. "GotoBtn")
  local btnMore = getglobal(szUiShareFrameName .. "MoreBtn")
  local nUin = friendservice.myfriends[m_nCurrentFriendEntry].uin
  if not tShareParams.seatInfo or not tShareParams.avatarId then
    return false
  end
  print("AvatarShareMsgHandle(): tShareParams.seatInfo = ", table.tostring(tShareParams.seatInfo))
  local tAvatarSeatInfo = tShareParams.seatInfo
  tAvatarSeatInfo = SeatInfoRecover(tShareParams.seatInfo)
  print("AvatarShareMsgHandle(): tAvatarSeatInfo = ", tostring(tAvatarSeatInfo))
  local nAvatarId
  if not tAvatarSeatInfo then
    nAvatarId = tShareParams.avatarId
    nAvatarId = nAvatarId or 0
    if tMsg.uin == AccountManager:getUin() then
      tAvatarSeatInfo = deep_copy_table(GetUinSeatInfo(tMsg.uin, nAvatarId))
    else
      tAvatarSeatInfo = deep_copy_table(GetUinSeatInfo(nUin, nAvatarId))
    end
  end
  print("AvatarShareMsgHandle(): tAvatarSeatInfo = ", tostring(tAvatarSeatInfo))
  if m_tFriendShareAvatarSeatInfos == nil then
    m_tFriendShareAvatarSeatInfos = {}
  end
  local tShareAvatarSeatInfo = m_tFriendShareAvatarSeatInfos[nUin]
  if tShareAvatarSeatInfo == nil or next(tShareAvatarSeatInfo) == nil then
    tShareAvatarSeatInfo = {}
  end
  tShareAvatarSeatInfo[nMsgFrameId] = tAvatarSeatInfo
  m_tFriendShareAvatarSeatInfos[nUin] = tShareAvatarSeatInfo
  local udOldActorBody = UIActorBodyManager:getChatShareBody(nUin, nMsgFrameId)
  if udOldActorBody == nil then
    udOldActorBody = uiModelView:getActorbody(ACTOR_ATTACHED_TO_MODEL_INDEX)
  end
  if udOldActorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      uiModelView:detachActorBody(udOldActorBody, ACTOR_ATTACHED_TO_MODEL_INDEX)
    else
      udOldActorBody:detachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX)
    end
  end
  local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(tAvatarSeatInfo)
  local udAvatarBody
  if 0 < skin_id then
    udAvatarBody = UIActorBodyManager:getSkinBody(skin_id)
  else
    udAvatarBody = UIActorBodyManager:newShareAvatarBody(nUin, nMsgFrameId, nMsgFrameId)
  end
  udAvatarBody = SeatInfoSetAvatarBody(udAvatarBody, deep_copy_table(tAvatarSeatInfo), tMsg.uin)
  uiModelView:setRotateAngle(40)
  if udAvatarBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      uiModelView:attachActorBody(udAvatarBody, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
    else
      udAvatarBody:attachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
    end
  end
  local szFormat = GetS(1514)
  if tAvatarSeatInfo and tAvatarSeatInfo.skin and tAvatarSeatInfo.skin[0] and tAvatarSeatInfo.skin[0].cfg and tAvatarSeatInfo.skin[0].cfg.Sex and tAvatarSeatInfo.skin[0].cfg.Sex == 2 then
    szFormat = GetS(1515)
  else
    szFormat = GetS(1514)
  end
  getglobal(szUiMsgFrameName .. "Text"):Hide()
  uiShareText:SetText(szFormat)
  uiShareText:SetPoint("topright", szUiShareFrameName, "topright", -12, 12)
  uiShareText:SetWidth(337)
  btnGoto:SetClientID(nMsgFrameId)
  btnGoto:SetClientUserData(0, t_share_data.ShareType.AVATAR)
  btnGoto:SetClientUserData(2, nUin)
  btnGoto:SetPoint("bottomleft", szUiShareFrameName, "bottomleft", 149, -8)
  return true
end

function ChatMsg:__VictoryMapShareMsgHandle(uiMsgFrame, tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.BATTLE_VICTORY then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  print("VictoryMapShareMsgHandle(): nMsgFrameId = " .. tostring(nMsgFrameId) .. " | " .. base64_decode_jsonStr)
  local getglobal = getglobal
  local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
  local szUiShareMapFrameName = szUiMsgFrameName .. "ShareMapFrame"
  local uiShareMapFrame = getglobal(szUiShareMapFrameName)
  local uiPic = getglobal(szUiShareMapFrameName .. "Pic")
  local nFromowid = tShareParams.fromowid
  if nFromowid == 0 then
    return false
  end
  uiMsgText:SetText(GetS(9327), 61, 69, 70)
  local owids = {nFromowid}
  local szUiShareMapFrameName = uiShareMapFrame:GetName()
  local userdata = {_ShareMapObjName = szUiShareMapFrameName, _msgData = tMsg}
  ReqMapInfo(owids, RespFriendsShareMaps, userdata)
  return true
end

function ChatMsg:__FailureMapShareMsgHandle(uiMsgFrame, tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.BATTLE_FAILURE then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  print("FailureMapShareMsgHandle(): nMsgFrameId = " .. tostring(nMsgFrameId) .. " | " .. base64_decode_jsonStr)
  local getglobal = getglobal
  local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
  local szUiShareMapFrameName = szUiMsgFrameName .. "ShareMapFrame"
  local uiShareMapFrame = getglobal(szUiShareMapFrameName)
  local uiPic = getglobal(szUiShareMapFrameName .. "Pic")
  local nFromowid = tShareParams.fromowid
  if nFromowid == 0 then
    return false
  end
  uiMsgText:SetText(GetS(9327), 61, 69, 70)
  local owids = {nFromowid}
  local szUiShareMapFrameName = uiShareMapFrame:GetName()
  local userdata = {_ShareMapObjName = szUiShareMapFrameName, _msgData = tMsg}
  ReqMapInfo(owids, RespFriendsShareMaps, userdata)
  return true
end

function ChatMsg:__MapShareMsgHandle(uiMsgFrame, tMsg)
  local getglobal = getglobal
  local nFromowid = 0
  local szMsgHeadText = "ShareMap,wid="
  local szUiMsgFrameName = uiMsgFrame:GetName()
  getglobal(szUiMsgFrameName .. "Bkg"):Show()
  if not tMsg.extend_data and not string.find(tMsg.text, szMsgHeadText) then
    return false
  end
  if tMsg.extend_data then
    local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
    local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
    local tShareParams = JSON:decode(base64_decode_jsonStr)
    if tShareParams and tShareParams.shareType == t_share_data.ShareType.MAP then
      nFromowid = tShareParams.fromowid
    end
  end
  if (not nFromowid or nFromowid == 0) and string.find(tMsg.text, szMsgHeadText) then
    nFromowid = tonumber(string.sub(tMsg.text, string.len(szMsgHeadText) + 1, -1)) or 0
  end
  if not nFromowid or nFromowid == 0 then
    return false
  end
  local szUiShareMapFrameName = szUiMsgFrameName .. "ShareMapFrame"
  local uiShareMapFrame = getglobal(szUiShareMapFrameName)
  local uiHeadBkg = szUiMsgFrameName .. "HeadBkg"
  local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
  getglobal(szUiMsgFrameName .. "Bkg"):Show()
  uiMsgText:SetText(GetS(9327), 61, 69, 70)
  local owids = {nFromowid}
  local userdata = {_ShareMapObjName = szUiShareMapFrameName, _msgData = tMsg}
  ReqMapInfo(owids, RespFriendsShareMaps, userdata)
  return true
end

class.define("ChatMsg", ChatMsg, mnw.UiBase)
return ChatMsg
