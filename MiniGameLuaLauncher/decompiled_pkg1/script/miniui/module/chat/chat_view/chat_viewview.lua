local chat_viewView = Class("chat_viewView", ClassList.UIBaseView)

function chat_viewView:Create(param)
  return ClassList.chat_viewView.new(param)
end

function chat_viewView:Init(param)
  self.super:Init(param)
  self.ChattingFriendUin = -1
  self.nEditBoxMaxLen = 40
  self.nMsgNotSendTime = 5
  self.ChatMsgFlagList = {}
  self.nMaxMsgNum = 99
end

function chat_viewView:InitView()
  self.widgets.contentBtn_room:getController("c1"):setSelectedIndex(0)
  self.widgets.contentBtn_frient:getController("c1"):setSelectedIndex(1)
  self.widgets.contentBtn_frient2:getController("c1"):setSelectedIndex(1)
  local roomtTitle_on = self.widgets.contentBtn_room:getChild("title_on")
  local roomtTitle_off = self.widgets.contentBtn_room:getChild("title_off")
  local friendtTitle_on = self.widgets.contentBtn_frient:getChild("title_on")
  local friendtTitle_off = self.widgets.contentBtn_frient:getChild("title_off")
  roomtTitle_on:setText(GetS(8000001))
  roomtTitle_off:setText(GetS(8000001))
  friendtTitle_on:setText(GetS(8000002))
  friendtTitle_off:setText(GetS(8000002))
  if check_apiid_ver_conditions(ns_version.speechRecognizeCfg) then
    self.widgets.btn_voice:setVisible(true)
  else
    self.widgets.btn_voice:setVisible(false)
  end
end

function chat_viewView:InitDraggable()
  local _groot = self.root
  local moveW = GetScreenWidth()
  local moveH = GetScreenHeight()
  moveW = moveW > _groot:getSize().width and moveW or _groot:getSize().width
  moveH = moveH > _groot:getSize().height and moveH or _groot:getSize().height
  local spaceX = 25
  local rect = _groot:transformRect({
    x = spaceX,
    y = 0,
    width = moveW - spaceX,
    height = moveH
  }, _groot)
  if rect and rect.x then
    rect.x = rect.x - _groot:getX()
    self.widgets.content:setDragBounds(rect)
  end
end

function chat_viewView:ContentRoom_chatListItemRenderer(obj, msg, index)
  local item = tolua.cast(obj, "miniui.GButton")
  local ctrl = item:getController("msgType")
  local systips = tolua.cast(item:getChild("msg"), "miniui.GRichTextField")
  systips:setText("")
  local chattype = msg.chattype
  local speaker = ReplaceFilterString(msg.speaker)
  local content = GenerateUBBStr(msg.content)
  local tanslate = msg.t_translate
  local doNotFilter = msg.doNotFilter
  local extend = msg.extend
  if content ~= "" and (chattype == self.define.roomMsgType.normal or chattype == self.define.roomMsgType.roomTips) then
    if not doNotFilter then
      content = DefMgr:filterString(content)
    end
    local loader = tolua.cast(item:getChild("loader"), "miniui.GLoader")
    if chattype == self.define.roomMsgType.normal then
      if not CheckIsInteractiveMsg then
        return
      end
      if CheckIsInteractiveMsg(nil, content, true) then
        systips:setText("1")
        ctrl:setSelectedIndex(1)
        local nameText = tolua.cast(item:getChild("name"), "miniui.GRichTextField")
        local nickName = ReplaceFilterString(AccountManager:getNickName())
        local uin = AccountManager:getUin()
        if speaker ~= "" and nickName ~= speaker then
          uin = GetRoomPlayerUin2Name(speaker)
        end
        if uin ~= 0 then
          if ReportChatCon:CheckUinBlacklist(uin) then
            return
          end
          if IsMaskPlayersSpeaking(uin) then
            return
          end
          color = {
            r = 244,
            g = 178,
            b = 34
          }
          local blueVipStr = AccountManager:getBlueVipIconStr(uin)
          local text = "<a href='index'>" .. speaker .. getSpectatorIconStr(uin) .. "</a>\239\188\154"
          local bVip = GetInst("MembersSysMgr"):IsMemberByUin(tonumber(uin))
          if bVip then
            nameText:setLinkColor({
              r = 209,
              g = 59,
              b = 59
            })
          else
            nameText:setLinkColor({
              r = 244,
              g = 178,
              b = 34
            })
          end
          G_VipNamePreFixEntrency(nameText, uin, text, {
            r = 100,
            g = 222,
            b = 50
          }, false, blueVipStr, true)
        end
        local loader = tolua.cast(item:getChild("loader"), "miniui.GLoader")
        SetInteractiveAnimation(nil, loader, msg.time, content, true)
      else
        ctrl:setSelectedIndex(0)
        if speaker == "" then
          local nickName = ReplaceFilterString(AccountManager:getNickName())
          local blueVipStr = AccountManager:getBlueVipIconStr(AccountManager:getUin())
          local text = nickName .. getSpectatorIconStr(AccountManager:getUin()) .. "\239\188\154[color=#ffffff]" .. content .. "[/color]"
          G_VipNamePreFixEntrency(systips, AccountManager:getUin(), text, {
            r = 100,
            g = 222,
            b = 50
          }, false, blueVipStr, true)
        else
          local nickName = ReplaceFilterString(AccountManager:getNickName())
          local translateContent = content
          if ClientCurGame and ClientCurGame.getHostUin and if_open_google_translate_room(ClientCurGame:getHostUin()) and tanslate.translatedText ~= nil and tanslate.translatedText ~= "" then
            translateContent = tanslate.translatedText
          end
          local color = {
            r = 244,
            g = 178,
            b = 34
          }
          local blueVipStr = ""
          local text = speaker .. "\239\188\154[color=#ffffff]" .. translateContent .. "[/color]"
          local uin
          if nickName == speaker then
            uin = AccountManager:getUin()
            color = {
              r = 100,
              g = 222,
              b = 50
            }
            text = speaker .. "\239\188\154[color=#ffffff]" .. translateContent .. "[/color]"
          else
            uin = GetRoomPlayerUin2Name(speaker)
          end
          if uin ~= 0 then
            if ReportChatCon:CheckUinBlacklist(uin) then
              return
            end
            if IsMaskPlayersSpeaking(uin) then
              return
            end
            color = {
              r = 244,
              g = 178,
              b = 34
            }
            blueVipStr = AccountManager:getBlueVipIconStr(uin)
            text = "<a href='index'>" .. speaker .. getSpectatorIconStr(uin) .. "</a>\239\188\154[color=#ffffff]" .. translateContent .. "[/color]"
            local bVip = GetInst("MembersSysMgr"):IsMemberByUin(tonumber(uin))
            if bVip then
              systips:setLinkColor({
                r = 209,
                g = 59,
                b = 59
              })
            else
              systips:setLinkColor({
                r = 244,
                g = 178,
                b = 34
              })
            end
          end
          G_VipNamePreFixEntrency(systips, uin, text, color, false, blueVipStr, true)
        end
      end
    else
      ctrl:setSelectedIndex(0)
      local text = content
      systips:setText(string.format("[color=#f4b222]%s[/color]", text))
    end
    self:ShowWeaponIcon(extend, tolua.cast(item:getChild("loader_weapon"), "miniui.GLoader"), msg)
  elseif chattype == self.define.roomMsgType.systemTips then
    ctrl:setSelectedIndex(0)
    local _, text = AssociateCtrl:parseText(content)
    text = EmojiParser:parseText(text)
    systips:setText(string.format("[color=#F3FAFF]%s[/color]", text))
    systips:setWidth(systips:getTextSize().width)
  end
end

function chat_viewView:ChangeFastChatVisivle(isRoomChat)
  local msg = self.widgets.edit_box:getText()
  if msg == "" and isRoomChat then
    self.widgets.contentBtn_fast:setVisible(true)
    self.widgets.contentBtn_send:setVisible(false)
  else
    self.widgets.contentBtn_fast:setVisible(false)
    self.widgets.contentBtn_send:setVisible(true)
  end
end

function chat_viewView:ContentFriend_listItemRenderer(obj, friendData, t_msgNum)
  local item = tolua.cast(obj, "miniui.GButton")
  local tfName = item:getChild("m2_userName")
  local userStatus = item:getChild("m2_userStatus")
  local iconAvt = item:getChild("m2_headIcon")
  local iconAvtFrame = item:getChild("m2_headBord")
  local bg_msgNum = item:getChild("bg_msgNum")
  local txt_msgNum = item:getChild("txt_msgNum")
  local MiniNickname = ReplaceFilterString(friendData.name) or ""
  G_VipNamePreFixEntrency(tfName, friendData.uin, MiniNickname, {
    r = 243,
    g = 250,
    b = 255
  }, false)
  if friendData.headurl and friendData.headurl ~= "" then
    HeadCtrl:SetPlayerHead(iconAvt, 1, friendData.headurl)
  else
    self:SetHeadImg(iconAvt, friendData)
  end
  local frameFile = PEC_GetHeadFrameName(friendData.headframe)
  iconAvtFrame:setIcon(frameFile)
  local bOnline = friendData.is_online or false
  local bInGaming = friendData.is_ingame or false
  if not bOnline then
    local offlineStr = FriendMgr:GetOfflineLoginTimeStr(friendData.lastLoginTime)
    userStatus:setText(offlineStr)
    userStatus:setColor({
      r = 211,
      g = 219,
      b = 235
    })
  elseif bInGaming then
    userStatus:setText(GetS(4711))
    userStatus:setColor({
      r = 255,
      g = 218,
      b = 10
    })
  else
    userStatus:setText(GetS(4715))
    userStatus:setColor({
      r = 90,
      g = 234,
      b = 10
    })
  end
  bg_msgNum:setVisible(false)
  txt_msgNum:setVisible(false)
  for key, value in pairs(t_msgNum or {}) do
    if key == friendData.uin and 0 < value then
      bg_msgNum:setVisible(true)
      txt_msgNum:setVisible(true)
      txt_msgNum:setText(value)
    end
  end
end

function chat_viewView:ContentFriend_chatListItemRenderer(obj, msgData)
  local item = tolua.cast(obj, "miniui.GButton")
  local ctrl = item:getController("msgType")
  local chatType = item:getController("chatType")
  local systips = tolua.cast(item:getChild("msg"), "miniui.GRichTextField")
  local loader = tolua.cast(item:getChild("loader"), "miniui.GLoader")
  local iconAvt = item:getChild("m2_headIcon")
  local iconAvtFrame = item:getChild("m2_headBord")
  local btn_jump = item:getChild("btn_jump")
  local btn_notSend = item:getChild("btn_notSend")
  local ani_load = item:getChild("ani_load")
  local bg_msgTips = item:getChild("bg_msgTips")
  local btn_copy = item:getChild("btn_copy")
  local btn_report = item:getChild("btn_report")
  bg_msgTips:setVisible(false)
  btn_copy:setVisible(false)
  btn_report:setVisible(false)
  if msgData.isSystemMsg then
    ctrl:setSelectedIndex(0)
    chatType:setSelectedIndex(2)
  elseif msgData.uin == AccountManager:getUin() then
    chatType:setSelectedIndex(1)
  else
    chatType:setSelectedIndex(0)
  end
  local bubble_id = 0
  local t_extend
  local isFriendUin = msgData.uin ~= AccountManager:getUin()
  local friendData = isFriendUin and GetFriendDataByUin(msgData.uin) or nil
  self.ChattingFriendUin = msgData.uin
  if msgData.extend_data and 0 < string.len(msgData.extend_data) then
    local url_decode_jsonStr = url_decode(msgData.extend_data)
    local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
    t_extend = JSON:decode(base64_decode_jsonStr)
    if t_extend then
      bubble_id = t_extend.bubble
    end
  end
  if msgData.isSystemMsg then
    systips:setVisible(true)
    if msgData.isAntiFraud then
      systips:setText(GenerateUBBStr(msgData.text or ""))
    else
      systips:setText(GenerateUBBStr(ReplaceFilterString(msgData.text or "")))
    end
  else
    local time = os.date("*t", msgData.time or 0)
    local time_str = string.format("%d-%d-%d      %d:%02d:%02d", time.year, time.month, time.day, time.hour, time.min, time.sec)
    local isCaptain = msgData.uin == GetMiniCaptainUin()
    local showMsg = isCaptain and msgData.text or ReplaceFilterString(msgData.text) or ""
    repeat
      if if_open_google_translate_friend_chat() and msgData.translate and next(msgData.translate) ~= nil and msgData.translate[1].isShow then
        local showMsgTranslate = msgData.translate[1].translatedText
        showMsgTranslate = isCaptain and showMsgTranslate or ReplaceFilterString(showMsgTranslate)
      else
      end
      do break end -- pseudo-goto
      break -- pseudo-goto
    until true
    if CheckIsInteractiveMsg(msgData.extend_data) then
      systips:setText("1")
      ctrl:setSelectedIndex(1)
      SetInteractiveAnimation(msgData.extend_data, loader, msgData.time)
    else
      ctrl:setSelectedIndex(0)
      local ubbStr = GenerateUBBStr(showMsg)
      local finalStr = TransferStrToEmoji(ubbStr)
      systips:setText(finalStr)
    end
    self:SetShareJumpBtnTxt(t_extend, systips, btn_jump)
    if self.ChatMsgFlagList[self.ChattingFriendUin] == nil then
      self.ChatMsgFlagList[self.ChattingFriendUin] = {}
    end
    if msgData.is_success == false then
      if msgData.not_send == true then
        btn_notSend:setVisible(true)
        ani_load:setVisible(false)
        self.ChatMsgFlagList[self.ChattingFriendUin] = nil
      else
        btn_notSend:setVisible(false)
        ani_load:setVisible(true)
        table.insert(self.ChatMsgFlagList[self.ChattingFriendUin], {obj = item, data = msgData})
      end
    else
      btn_notSend:setVisible(false)
      ani_load:setVisible(false)
      self.ChatMsgFlagList[self.ChattingFriendUin] = nil
    end
    local usingNewVersion = self:CheckMsgFromNewVersion(msgData)
    if usingNewVersion and msgData.uin ~= AccountManager:getUin() then
      btn_jump:setVisible(true)
    end
    if msgData.uin == AccountManager:getUin() then
      HeadCtrl:CurrentIconHead(iconAvt)
      HeadFrameCtrl:CurrentHeadFramePic(iconAvtFrame)
    elseif friendData then
      if friendData.headurl and friendData.headurl ~= "" then
        HeadCtrl:SetPlayerHead(iconAvt, 1, friendData.headurl)
      else
        self:SetHeadImg(iconAvt, friendData)
      end
      local frameFile = PEC_GetHeadFrameName(friendData.headframe)
      iconAvtFrame:setIcon(frameFile)
    end
    if self:GetShareJumpBtnState(msgData) then
      btn_jump:setVisible(true)
    else
      btn_jump:setVisible(false)
    end
  end
end

function chat_viewView:UpdateNotSendBtn()
  if not self.ChatMsgFlagList or next(self.ChatMsgFlagList) == nil then
    return
  end
  if not GetInst("MiniUIManager"):IsShown("chat_viewAutoGen") then
    return
  end
  for k, val in pairs(self.ChatMsgFlagList) do
    for i, v in pairs(val) do
      if v and next(v) ~= nil then
        if v.data.time_count == nil then
          v.data.time_count = 0
        end
        local btn_notSend = v.obj:getChild("btn_notSend")
        local ani_load = v.obj:getChild("ani_load")
        if v.data.time_count >= self.nMsgNotSendTime then
          if k == self.ChattingFriendUin then
            btn_notSend:setVisible(true)
            ani_load:setVisible(false)
          else
          end
          val[i] = nil
        else
          v.data.time_count = v.data.time_count + 0.5
          btn_notSend:setVisible(false)
          ani_load:setVisible(true)
        end
      end
    end
  end
end

function chat_viewView:UpdateCopyAndReportBtn(index, msgData)
  if msgData.isSystemMsg then
    return
  end
  if self:GetShareJumpBtnState(msgData) then
    return
  end
  local chatList = self.widgets.contentFriend_chatList
  local gird_index = chatList:itemIndexToChildIndex(index)
  local isFriendUin = msgData.uin ~= AccountManager:getUin()
  local items = chatList:getChildren()
  for i, v in ipairs(items or {}) do
    local obj = tolua.cast(v, "miniui.GButton")
    local bg_msgTips = obj:getChild("bg_msgTips")
    local btn_report = obj:getChild("btn_report")
    local btn_copy = obj:getChild("btn_copy")
    if gird_index == i then
      if isFriendUin then
        btn_report:setVisible(not btn_report:isVisible())
      end
      bg_msgTips:setVisible(not bg_msgTips:isVisible())
      btn_copy:setVisible(not btn_copy:isVisible())
    else
      bg_msgTips:setVisible(false)
      btn_copy:setVisible(false)
      btn_report:setVisible(false)
    end
  end
end

function chat_viewView:SetShareJumpBtnTxt(t_extend, systips, btn_jump)
  if not t_extend then
    return false
  end
  local t_share_data = _G.t_share_data
  local title = t_extend.title
  local txt_jump = btn_jump:getChild("txt_jump")
  txt_jump:setText(GetS(8000019))
  if t_extend.shareType == t_share_data.ShareType.URL then
  elseif t_extend.shareType == t_share_data.ShareType.ACHIEVE then
    systips:setText(GenerateUBBStr(GetS(20606, GetS(title))))
  elseif t_extend.shareType == t_share_data.ShareType.SKIN or t_extend.shareType == t_share_data.ShareType.CHAMELEON then
    systips:setText(GetS(8000014))
  elseif t_extend.shareType == t_share_data.ShareType.WEAPON then
    local nSkinId = t_extend.skinId
    if not nSkinId then
      return false
    end
    local weaponDef = GetInst("ShopDataManager"):FindCurrentWeaponDef(nSkinId)
    if not weaponDef then
      return false
    end
    systips:setText(GetS(8000010, weaponDef.Name))
  elseif t_extend.shareType == t_share_data.ShareType.RIDE then
    systips:setText(GetS(8000011))
  elseif t_extend.shareType == t_share_data.ShareType.ROLE then
    systips:setText(GetS(8000009))
  elseif t_extend.shareType == t_share_data.ShareType.AVATAR then
    systips:setText(GetS(8000012))
  elseif t_extend.shareType == t_share_data.ShareType.BATTLE_VICTORY or t_extend.shareType == t_share_data.ShareType.BATTLE_FAILURE then
    systips:setText(GetS(8000018, t_extend.InviterName))
    txt_jump:setText(GetS(8000024))
  elseif t_extend.shareType == t_share_data.ShareType.MAP then
    local owid = t_extend.fromowid
    
    local function RespShowMiniWorksMapDetailByMapID(maps)
      if maps and 0 < #maps then
        local map = maps[1]
        local mapname = map.name or ""
        local download_num = map.download_count or 0
        systips:setText(GetS(8000015, download_num, mapname))
      else
      end
    end
    
    if owid then
      ReqMapInfo({owid}, RespShowMiniWorksMapDetailByMapID)
    end
  elseif t_extend.Type == "InviteJoinTeam" then
    local fridData = GetFriendDataByUin(self.ChattingFriendUin)
    systips:setText(GetS(8000017, ReplaceFilterString(fridData.name)))
    txt_jump:setText(GetS(8000023))
  elseif t_extend.Type == "InviteJoinRoom" or t_extend.Type == "InviteJoinRoomA" then
    systips:setText(GetS(8000016, t_extend.InviterName, t_extend.RoomName))
    txt_jump:setText(GetS(8000022))
  end
end

function chat_viewView:GetShareJumpBtnState(msgData)
  local t_extend
  if msgData.extend_data and string.len(msgData.extend_data) > 0 then
    local url_decode_jsonStr = url_decode(msgData.extend_data)
    local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
    t_extend = JSON:decode(base64_decode_jsonStr)
  end
  if not t_extend then
    return false
  end
  local t_share_data = _G.t_share_data
  if t_extend.shareType == t_share_data.ShareType.URL or t_extend.shareType == t_share_data.ShareType.SKIN or t_extend.shareType == t_share_data.ShareType.CHAMELEON or t_extend.shareType == t_share_data.ShareType.WEAPON or t_extend.shareType == t_share_data.ShareType.RIDE or t_extend.shareType == t_share_data.ShareType.ROLE or t_extend.shareType == t_share_data.ShareType.AVATAR or t_extend.shareType == t_share_data.ShareType.BATTLE_VICTORY or t_extend.shareType == t_share_data.ShareType.BATTLE_FAILURE or t_extend.shareType == t_share_data.ShareType.MAP or t_extend.Type == "InviteJoinTeam" or t_extend.Type == "InviteJoinRoom" or t_extend.Type == "InviteJoinRoomA" then
    return true
  else
    return false
  end
  return false
end

function chat_viewView:SetHeadImg(headImg, friendInfo)
  pcall(function()
    HeadCtrl:SetPlayerHeadIcoByUin(headImg, friendInfo.uin, friendInfo.headmodel, friendInfo.headskin, friendInfo.HasAvatar)
  end)
end

function chat_viewView:CheckMsgFromNewVersion(msgData)
  if not msgData or not msgData.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(msgData.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local t_extend = JSON:decode(base64_decode_jsonStr)
  if t_extend and t_extend.src_user_version == 2 then
    return true
  end
  return false
end

function chat_viewView:UpdateAchieveNewMsgTips(num)
  if 0 < num then
    self.widgets.btn_newMsgTis:setVisible(true)
    num = num > self.nMaxMsgNum and string.format("%d+", self.nMaxMsgNum) or num
    self.widgets.txt_msgNum:setText(GetS(8000027, num))
  else
    self.widgets.btn_newMsgTis:setVisible(false)
  end
end

function chat_viewView:UpdateRoomNewMsgTips(num)
  self:UpdateMsgTips(num, self.widgets.contentBtn_room)
end

function chat_viewView:UpdateFriendNewMsgTips(num)
  self:UpdateMsgTips(num, self.widgets.contentBtn_frient)
  self:UpdateMsgTips(num, self.widgets.contentBtn_frient2)
end

function chat_viewView:UpdateMsgTips(num, btn)
  local bg_newMsg = btn:getChild("bg_newMsg")
  local txt_newMsg = btn:getChild("txt_newMsg")
  if 0 < num then
    bg_newMsg:setVisible(true)
    txt_newMsg:setVisible(true)
    num = num > self.nMaxMsgNum and string.format("%d+", self.nMaxMsgNum) or num
    txt_newMsg:setText(num)
  else
    bg_newMsg:setVisible(false)
    txt_newMsg:setVisible(false)
  end
end

function chat_viewView:UpdateChatMsgNum(num)
  local bg_newMsg = getglobal("MultiChatBtnRedTag")
  local txt_newMsg = getglobal("MultiChatBtnMsgNum")
  if 0 < num then
    bg_newMsg:Show()
    txt_newMsg:Show()
    num = num > self.nMaxMsgNum and string.format("%d+", self.nMaxMsgNum) or num
    txt_newMsg:SetText(num)
  else
    bg_newMsg:Hide()
    txt_newMsg:Hide()
  end
end

function chat_viewView:SetEditBoxMaxLen(editBox)
  local msg = editBox:getText()
  local strlen, bdef = getStringLength(msg, self.nEditBoxMaxLen * 3)
  if bdef then
    local maxLen = math.ceil(strlen / 3)
    editBox:setMaxLength(maxLen)
  else
    editBox:setMaxLength(self.nEditBoxMaxLen * 3)
  end
end

function chat_viewView:ShowWeaponIcon(extend, loader, msg)
  if loader then
    loader:setURL("")
    loader:setVisible(false)
    if extend and extend ~= nil then
      local t = JSON:decode(extend)
      if not t or t.msgtype ~= "killmsg" then
        return
      end
      local uin = t.killer
      SetPlayerWeaponSkinIcon(uin, msg, loader, true)
    end
  end
end
