local TeamupChatView = Class("TeamupChatView", ClassList.UIBaseView)

local function GetDisplayMsgText(msgData)
  return GetInst("SocialHallDataMgr"):GetDisplayMsgText(msgData)
end

function TeamupChatView:Create(param)
  return ClassList.TeamupChatView.new(param)
end

function TeamupChatView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(1504)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function TeamupChatView:InitView()
  self.widgets.SpeechRecognizePanel = self.root:getChildByPath("Bottom.SpeechRecognizePanel")
  self.widgets.chatEdit = self.root:getChildByPath("Bottom.chat_edit")
  self.widgets.chatEditBkg = self.root:getChildByPath("Bottom.bg_ChatEditBkg")
  self.widgets.btnSendText = self.widgets.bottomBtn_send:getChild("lbl_text")
  self.widgets.loading = self.widgets.SpeechRecognizePanel:getChild("LoadingIcon")
  self.widgets.speechIcon = self.widgets.SpeechRecognizePanel:getChild("SpeechIcon")
  self.widgets.progressBar = self.widgets.SpeechRecognizePanel:getChild("ProgressBar")
  self.ani_controler = self.root:getController(self.define.ani_controller)
  self.widgets.bkg = self.root:getChild("bg_bkg")
  self.widgets.bkg:SetFrameLevel(1502)
  self.widgets.bottomBtn_Bubble:setVisible(false)
end

function TeamupChatView:SetSubFrameLevel(val)
  self.widgets.bkg:SetFrameLevel(val)
end

function TeamupChatView:ShowChatView(val)
  self.ani_controler:setSelectedIndex(val)
end

function TeamupChatView:Teamup_SetSpeechRecognizePanelVisible(isshow)
  if isshow then
    self.widgets.SpeechRecognizePanel:setVisible(true)
    self.widgets.bottomBtn_Cancel:setVisible(true)
    self.widgets.bottomBtn_SpeechRecognize:setVisible(false)
    self.widgets.chatEdit:setVisible(false)
    self.widgets.chatEditBkg:setVisible(false)
    self:Teamup_SetSpeechRecognizePanelState(1)
  else
    self.widgets.SpeechRecognizePanel:setVisible(false)
    self.widgets.bottomBtn_Cancel:setVisible(false)
    if check_apiid_ver_conditions(ns_version.speechRecognizeCfg) and GetClientInfo():isAndroid() then
      self.widgets.bottomBtn_SpeechRecognize:setVisible(true)
      standReportEvent("1005", "TEAM_MATCH_CONTAINER", "SpeechToTextButton", "view")
    end
    self.widgets.chatEdit:setVisible(true)
    self.widgets.chatEditBkg:setVisible(true)
    self.widgets.bottomBtn_send:setTouchable(true)
    self.widgets.btnSendText:setText(GetS(4717))
  end
end

function TeamupChatView:Teamup_SetSpeechRecognizePanelState(state)
  self.widgets.loading:setVisible(false)
  self.widgets.speechIcon:setVisible(false)
  if state == 1 then
    self.widgets.speechIcon:setVisible(true)
    self.widgets.btnSendText:setText(GetS(8000008))
    self.widgets.bottomBtn_send:setTouchable(true)
  elseif state == 2 then
    self.widgets.loading:setVisible(true)
    self.widgets.btnSendText:setText(GetS(8000031))
    self.widgets.bottomBtn_send:setTouchable(false)
  end
end

function TeamupChatView:Teamup_SetSpeechRecognizeTips(curSpeechTickTime)
  self.widgets.progressBar:setWidth(270 / MAX_SPEECH_RECOGNIZE_TICK * (MAX_SPEECH_RECOGNIZE_TICK - curSpeechTickTime + 0.1))
end

function TeamupChatView:ShowChatContent(obj, index, msglist)
  local msgData = msglist[index]
  if not msgData then
    return
  end
  if tolua.isnull(obj) then
    return
  end
  obj = tolua.cast(obj, "miniui.GComponent")
  local msg_controller = obj:getController(self.define.msg_controller)
  local Bkg = obj:getChildByPath("ChatInfo.Bkg")
  local HeadIcon = obj:getChildByPath("ChatInfo.HeadIcon")
  local HeadFrame = obj:getChildByPath("ChatInfo.HeadFrame")
  local SysStr = obj:getChild("SysStr")
  local Name = obj:getChildByPath("ChatInfo.Name")
  local Text = obj:getChildByPath("ChatInfo.Text")
  local OriginText = obj:getChildByPath("ChatInfo.OriginText")
  local TextBtn = obj:getChildByPath("ChatInfo.TextBtn")
  local MessageFunction = obj:getChildByPath("ChatInfo.MessageFunction")
  local ReportBtn = obj:getChildByPath("ChatInfo.MessageFunction.btn_Report")
  local LeftPoint = obj:getChildByPath("ChatInfo.LeftPoint")
  local RightPoint = obj:getChildByPath("ChatInfo.RightPoint")
  MessageFunction:setVisible(false)
  local chatInfo = obj:getChild("ChatInfo")
  local direction_controller
  if not tolua.isnull(chatInfo) then
    direction_controller = chatInfo:getController(self.define.direction_controller)
  end
  if index == 1 then
    msg_controller:setSelectedIndex(0)
    obj:setHeight(self.define.warning_Height)
    local tipsTxt = obj:getChildByPath("warning.TipsTxt")
    if not tolua.isnull(tipsTxt) then
      tipsTxt:setText(GetDisplayMsgText(msgData))
      tipsTxt:setColor({
        r = 73,
        g = 70,
        b = 63
      })
    end
  elseif msgData.isSysMsg then
    msg_controller:setSelectedIndex(2)
    if msgData.sysMsgType == self.define.SysMsgType.TimeShow then
      local time = os.date("*t", msgData.sysTs or 0)
      local time_str = string.format("%d-%d-%d      %d:%02d:%02d", time.year, time.month, time.day, time.hour, time.min, time.sec)
      SysStr:setText(time_str or "")
      SysStr:setColor({
        r = 181,
        g = 181,
        b = 181
      })
    elseif msgData.sysMsgType == self.define.SysMsgType.TeamTransfer or msgData.sysMsgType == self.define.SysMsgType.TeamAdd or msgData.sysMsgType == self.define.SysMsgType.TeamKick or msgData.sysMsgType == self.define.SysMsgType.TeamQuit then
      SysStr:setText(GetDisplayMsgText(msgData))
      SysStr:setColor({
        r = 51,
        g = 160,
        b = 236
      })
    end
    obj:setHeight(self.define.system_Height)
  else
    msg_controller:setSelectedIndex(1)
    local isCaptain = msgData.uin == GetMiniCaptainUin()
    local showMsg = isCaptain and msgData.text or ReplaceFilterString(GetDisplayMsgText(msgData)) or ""
    local finalStr = TransferStrToEmoji(showMsg)
    OriginText:setText(finalStr)
    OriginText:setVisible(false)
    local textwidth = OriginText:getTextSize().width
    if textwidth > self.define.msg_Width then
      Text:setWidth(self.define.msg_Width)
    else
      Text:setWidth(textwidth)
    end
    if msgData.uin == AccountManager:getUin() then
      if direction_controller then
        direction_controller:setSelectedIndex(1)
      end
      Text:setText(finalStr)
      local bubble_id = msgData.bubble or 0
      GetInst("ChatBubbleMgr"):SetChatBubbleTextureByID(Bkg, bubble_id, Text, finalStr, {
        0,
        0,
        0
      })
      G_VipNamePreFixEntrency(Name, msgData.uin, AccountManager:getNickName(), {
        r = 185,
        g = 185,
        b = 185
      })
      HeadCtrl:CurrentIconHead(HeadIcon)
      HeadFrameCtrl:CurrentHeadFramePic(HeadFrame)
      local temppos = RightPoint:getPosition()
      local namewidth = Name:getTextSize().width
      Name:setX(temppos.x - namewidth)
      local textwidth = Text:getTextSize().width
      Text:setX(temppos.x - textwidth - 16)
      local bkgHeight = Bkg:getSize().height
      if self.define.bkgPos_Height + bkgHeight > self.define.item_defaultHeight then
        obj:setHeight(self.define.bkgPos_Height + bkgHeight)
      else
        obj:setHeight(self.define.item_defaultHeight)
      end
    else
      if direction_controller then
        direction_controller:setSelectedIndex(0)
      end
      Text:setText(finalStr)
      local bubble_id = msgData.bubble or 0
      GetInst("ChatBubbleMgr"):SetChatBubbleTextureByID(Bkg, bubble_id, Text, finalStr, {
        0,
        0,
        0
      })
      local nick = GetInst("TeamupService"):GetNameFromUin(msgData.uin)
      G_VipNamePreFixEntrency(Name, msgData.uin, nick, {
        r = 185,
        g = 185,
        b = 185
      })
      local temppos = LeftPoint:getPosition()
      Name:setX(temppos.x)
      Text:setX(temppos.x + 16)
      local bkgHeight = Bkg:getSize().height
      if self.define.bkgPos_Height + bkgHeight > self.define.item_defaultHeight then
        obj:setHeight(self.define.bkgPos_Height + bkgHeight)
      else
        obj:setHeight(self.define.item_defaultHeight)
      end
      threadpool:work(function()
        GetInst("TeamupService"):GetProfileByUin(msgData.uin, function(uin, profile)
          if tolua.isnull(HeadIcon) then
            return
          end
          local playerInfo = self:GetFormatPlayerInfo(profile)
          HeadCtrl:SetPlayerHeadIcoByUin(HeadIcon, msgData.uin, playerInfo.Model, playerInfo.SkinID, playerInfo.HasAvatar)
          if tolua.isnull(HeadFrame) then
            return
          end
          HeadFrameCtrl:SetPlayerheadFrame_FGUI(HeadFrame, playerInfo.Frame)
        end)
      end)
      if not tolua.isnull(TextBtn) then
        self:RemoveListener(TextBtn)
        local key = GetInst("MiniUIEventDispatcher"):addEventListener(TextBtn, UIEventType_Click, function(obj, context)
          if MessageFunction:isVisible() then
            MessageFunction:setVisible(false)
          else
            MessageFunction:setVisible(true)
            MessageFunction:setVisible(false)
          end
        end)
        TextBtn:setCustomData({
          key = tonumber(key)
        })
      end
      if not tolua.isnull(ReportBtn) then
        self:RemoveListener(ReportBtn)
        local key = GetInst("MiniUIEventDispatcher"):addEventListener(ReportBtn, UIEventType_Click, function(obj, context)
          local content = self:GetReportContent(msglist, index)
          GetInst("ReportManager"):OpenReportView({
            tid = GetInst("ReportManager"):GetTidTypeTbl().chat,
            op_uin = msgData.uin,
            chatType = GetInst("ReportManager"):GetChatSubSelTypeTbl().onlineChat,
            content = content
          })
        end)
        ReportBtn:setCustomData({
          key = tonumber(key)
        })
      end
    end
  end
end

function TeamupChatView:GetFormatPlayerInfo(profile)
  profile = profile or {}
  local playerInfo = {
    NickName = profile.RoleInfo and profile.RoleInfo.NickName or "",
    SkinID = profile.RoleInfo and profile.RoleInfo.SkinID or 0,
    Model = profile.RoleInfo and profile.RoleInfo.Model or 0,
    HasAvatar = profile.RoleInfo and profile.RoleInfo.HasAvatar or 0,
    Frame = profile.head_frame_id or 0
  }
  return playerInfo
end

function TeamupChatView:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end

function TeamupChatView:GetReportContent(msglist, index)
  local content = {}
  content.index = 1
  content.list = {}
  local count = 0
  local maxCount = 6
  local contentList = {}
  for i = index, 1, -1 do
    local data = msglist[i]
    if data and not data.isSystemMsg and count < maxCount then
      count = count + 1
      table.insert(contentList, 1, {
        data.uin,
        GetDisplayMsgText(data)
      })
    end
  end
  content.index = count
  local count = 0
  local maxCount = 5
  for i = index + 1, index + 5 do
    local data = msglist[i]
    if data and not data.isSystemMsg and count < maxCount then
      count = count + 1
      table.insert(contentList, {
        data.uin,
        GetDisplayMsgText(data)
      })
    end
  end
  content.list = contentList
  return JSON:encode(content)
end
