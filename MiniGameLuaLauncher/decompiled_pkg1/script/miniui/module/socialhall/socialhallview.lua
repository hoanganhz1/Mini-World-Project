local SocialHallView = Class("SocialHallView", ClassList.UIBaseView)

local function GetDisplayMsgText(msgData)
  return GetInst("SocialHallDataMgr"):GetDisplayMsgText(msgData)
end

function SocialHallView:Create(param)
  return ClassList.SocialHallView.new(param)
end

function SocialHallView:Init(param)
  self.super:Init(param)
  self.parent = param.rootNode or GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
end

function SocialHallView:SetSelfCtrl(ctrl)
  self.handlerCtrl = ctrl
end

function SocialHallView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(self.parent, Size_RelationType)
  local screenEdgeOffset = (UIFrameMgr:GetScreenEdge() or 0) - 10
  if 0 < screenEdgeOffset then
    self.widgets.edgeObj:setWidth(screenEdgeOffset)
  end
  self:SetListVirtrue()
  self:InitBtnsUi()
end

function SocialHallView:SetListVirtrue()
  self.widgets.chatMiniChatList:setVirtual()
  self.widgets.chatFriendList:setVirtual()
  self.widgets.chatChatList:setVirtual()
  self.widgets.allFriendList:setVirtual()
  local scrollPane = self.widgets.chatFriendList:getScrollPane()
  scrollPane:setScrollStep(20)
  local chatMiniChatListScrollPane = self.widgets.chatMiniChatList:getScrollPane()
  chatMiniChatListScrollPane:setMouseWheelEnabled(false)
end

function SocialHallView:InitBtnsUi()
  for i, v in ipairs(self.widgets.topBtns) do
    local back = v:getChild("loader")
    local icon = v:getChild("icon")
    local title = v:getChild("title")
    back:setURL(self.define.tipBtns[i].back)
    icon:setURL(self.define.tipBtns[i].icon)
    title:setText("")
  end
  for k, v in pairs(self.widgets.chatBottomBtns) do
    local back = v:getChild("loader")
    local icon = v:getChild("icon")
    back:setURL(self.define.chatBottomBtns[k].back)
    icon:setURL(self.define.chatBottomBtns[k].icon)
  end
  for i, v in ipairs(self.widgets.chatChannleBtns) do
    v:setTitle(self.define.tabs[i].title)
    local icon = v:getChild("icon")
    icon:setURL(self.define.tabs[i].icons[1])
  end
  local x, y = GetInst("SocialHallDataMgr"):GetMiniChatLastPos()
  if x and y then
    self:MiniChatListOnMove(x, y, true)
  else
    local pos = self.widgets.touchObj:getPosition()
    local miniMapCode = GetInst("MiniUIManager"):GetUI("main_minimapAutoGen")
    print("SocialHallView:InitBtnsUi miniMapCode", miniMapCode, miniMapCode and miniMapCode.rootNode)
    if miniMapCode and miniMapCode.rootNode then
      local obj = tolua.cast(miniMapCode.rootNode, "miniui.GObject")
      if not obj then
        return
      end
      local nodePos = obj:localToGlobal({x = 0, y = 0})
      local width = self.widgets.touchObj:getWidth()
      nodePos.x = nodePos.x - width / 2
      print("SocialHallView:InitBtnsUi nodePos.x", nodePos.x, width)
      self:MiniChatListOnMove(nodePos.x, pos.y, true)
    end
  end
end

function SocialHallView:SetChannleTabClick(channle)
  for i, v in ipairs(self.widgets.chatChannleBtns) do
    local icon = v:getChild("icon")
    if i == channle + 1 then
      icon:setURL(self.define.tabs[i].icons[2])
    else
      icon:setURL(self.define.tabs[i].icons[1])
    end
  end
end

function SocialHallView:SetTabsNewsCount(friendNewsCount)
  for i, v in ipairs(self.widgets.chatChannleBtns) do
    local key = self.define.tabs[i].key
    local ctrl = v:getController("news")
    ctrl:setSelectedIndex(0)
    local countText = v:getChild("count")
    if key == self.define.channleKeys.WORLD or key == self.define.channleKeys.TEAM then
      local data = GetInst("SocialHallDataMgr"):GetChannleMsg(key)
      if data.news > 0 then
        ctrl:setSelectedIndex(1)
        countText:setText(data.news)
      end
    elseif key == self.define.channleKeys.FRIEND and 0 < friendNewsCount then
      ctrl:setSelectedIndex(1)
      countText:setText(friendNewsCount)
    end
  end
end

function SocialHallView:SetListCount(sName, count)
  if self.widgets[sName] then
    self.widgets[sName]:setNumItems(count)
  end
  if sName == self.define.listNames.maxChat then
    self:SetNoChatContent(count)
  end
end

function SocialHallView:ListCountScrollBottom(sName)
  if self.widgets[sName] then
    self.widgets[sName]:getScrollPane():scrollBottom(true)
  end
end

function SocialHallView:SetVirtualListRefresh(sName, bScrollBottom)
  if self.widgets[sName] then
    self.widgets[sName]:refreshVirtualList()
    if bScrollBottom then
      self:ListCountScrollBottom(sName)
    end
  end
end

function SocialHallView:GetListFirstChildInView(sName)
  if self.widgets[sName] then
    local plane = self.widgets[sName]:getScrollPane()
    local curY = plane:getPosY()
    return curY
  end
  return 0
end

function SocialHallView:SetListScrollToView(sName, curY)
  if self.widgets[sName] then
    local plane = self.widgets[sName]:getScrollPane()
    plane:scrollToView({
      x = 0,
      y = curY,
      width = 0,
      height = 0
    }, false, true)
  end
end

function SocialHallView:OnCellReport(sender)
  ShowGameTipsWithoutFilter("OnCellReport")
end

function SocialHallView:OnAddFriendRenderer(sender)
  sender = tolua.cast(sender, "miniui.GComponent")
  local name = sender:getChild("name")
  name:setText("")
  local isAdd = sender:getController("isAdd")
  isAdd:setSelectedIndex(1)
end

function SocialHallView:RefreshSelectFriend(uin)
  local items = self.widgets.chatFriendList:getChildren()
  local uinstr = tostring(uin)
  for index, sender in ipairs(items) do
    sender = tolua.cast(sender, "miniui.GComponent")
    local selectCtr = sender:getController("select")
    local customdata = sender:getCustomData()
    if selectCtr then
      selectCtr:setSelectedIndex(customdata == uinstr and 1 or 0)
    end
  end
end

function SocialHallView:FriendListItemRenderer(sender, index, friendData, curChatUin)
  sender = tolua.cast(sender, "miniui.GComponent")
  local isAdd = sender:getController("isAdd")
  isAdd:setSelectedIndex(0)
  local uin = tonumber(friendData.uin)
  sender:setCustomData(tostring(friendData.uin))
  self:SetHeadFriend(uin, sender)
  local selectCtr = sender:getController("select")
  selectCtr:setSelectedIndex(tonumber(curChatUin) == uin and 1 or 0)
  local msgdata = GetInst("SocialHallDataMgr"):GetChannleMsg(self.define.channleKeys.FRIEND, uin)
  local newsCtr = sender:getController("news")
  local name = sender:getChild("name")
  local count = sender:getChild("count")
  local sName = friendData.name
  local strlen, bdef = getStringLength(sName, 12)
  if bdef then
    sName = string.sub(sName, 1, strlen) .. "..."
  end
  name:setText(sName)
  newsCtr:setSelectedIndex(0 < msgdata.news and 1 or 0)
  count:setText(msgdata.news)
end

function SocialHallView:setChatListTitle(channle, friendInfo, worldPlayerCount)
  local name = ""
  local fontsize = 20
  if channle == self.define.channleKeys.FRIEND then
    name = friendInfo.name or ""
    if name ~= "" then
      name = string.format("[color=#0AAA1A]%s[/color]", name)
      name = string.format(GetS(28621), name)
    end
  elseif channle == self.define.channleKeys.WORLD then
    fontsize = 16
    name = string.format(GetS(28632), worldPlayerCount)
  end
  self.widgets.chatTitle:setFontSize(fontsize)
  self.widgets.chatTitle:setText(name)
end

function SocialHallView:MiniChatListItemRenderer(sender, index, data)
  sender = tolua.cast(sender, "miniui.GComponent")
  sender:getController("type"):setSelectedIndex(0)
  local channleIdx = {
    HALL = 0,
    WORLD = 1,
    FRIEND = 2,
    TEAM = 3
  }
  local emojiSize = {width = 24, height = 24}
  sender:getController("channle"):setSelectedIndex(channleIdx[data.channle])
  local sendUin = data.msg.uin
  local contentText = GetDisplayMsgText(data.msg)
  local content = sender:getChild("content")
  local channleBack = sender:getChild("channleBack")
  local sName = ""
  if data.channle == self.define.channleKeys.HALL then
    sName = data.msg.speaker or ""
    if tonumber(sendUin) == tonumber(AccountManager:getUin()) then
      sName = AccountManager:getNickName()
    end
    local strlen, bdef = getStringLength(sName, 18)
    if bdef then
      sName = string.sub(sName, 1, strlen) .. "..."
    end
  elseif data.channle == self.define.channleKeys.TEAM then
    self:GetPlayerProfile(sendUin, function(profile)
      if not tolua.isnull(sender) then
        local playerInfo = self:GetFormatPlayerInfo(profile)
        local nameStr = playerInfo.NickName
        local strlen, bdef = getStringLength(nameStr, 18)
        if bdef then
          nameStr = string.sub(nameStr, 1, strlen) .. "..."
        end
        local transeStr = GenerateUBBStr(TransferStrToEmoji(contentText, emojiSize))
        content:setText(string.format("[color=#46F1F1]%s:[/color]%s", sName, transeStr))
        local maxWidth = 310
        local dynamicWidth = maxWidth - channleBack:getWidth()
        content:setWidth(dynamicWidth)
        sender:setHeight(content:getHeight())
      end
    end)
    return
  end
  local transeStr = GenerateUBBStr(TransferStrToEmoji(contentText, emojiSize))
  content:setText(string.format("[color=#46F1F1]%s:[/color]%s", sName, transeStr))
  local maxWidth = 310
  local dynamicWidth = maxWidth - channleBack:getWidth()
  content:setWidth(dynamicWidth)
  sender:setHeight(content:getHeight())
end

function SocialHallView:SetMiniTips(idx)
  self.widgets.miniTips_ctr:setSelectedIndex(idx)
end

function SocialHallView:SetMiniTipsFriends(count)
  self:SetMiniTips(1)
  self.widgets.miniTips:getController("type"):setSelectedIndex(1)
  local friendTips = self.widgets.miniTips:getChild("friendTips")
  friendTips:setText(string.format(GetS(28629), tostring(count)))
end

function SocialHallView:SetMiniTipsWorld(msg)
  self:SetMiniTips(1)
  self.widgets.miniTips:getController("type"):setSelectedIndex(2)
  self.widgets.miniTips:getController("channle"):setSelectedIndex(1)
  local t_extend = GetInst("SocialHallDataMgr"):TryParseExtend(msg.extend_data)
  local content = self.widgets.miniTips:getChild("content")
  local transeStr = GetDisplayMsgText(msg)
  local maxWidth = 310
  local channleBack = self.widgets.miniTips:getChild("channleBack")
  local dynamicWidth = maxWidth - channleBack:getWidth()
  content:setWidth(dynamicWidth)
  local contentString = string.format("[color=#46F1F1]%s:[/color]%s", t_extend.nickname, transeStr)
  local strlen, bdef = getStringLength(contentString, 64)
  if bdef then
    contentString = string.sub(contentString, 1, strlen) .. "..."
  end
  content:setText(GenerateUBBStr(TransferStrToEmoji(contentString)))
end

function SocialHallView:ChatListItemRenderer(sender, index, channle, msg)
  sender = tolua.cast(sender, "miniui.GComponent")
  if self["ItemRenderer_" .. channle] then
    self:ReSetCellController(sender)
    self["ItemRenderer_" .. channle](self, sender, index, channle, msg)
  end
  self:SetContentAligent(sender, msg)
  self:SetChatBubble(sender, msg)
end

function SocialHallView:ReSetCellController(sender)
  local cellControllers = {
    sender:getController("isMe"),
    sender:getController("isShare"),
    sender:getController("sendfail"),
    sender:getChild("content"):getController("isMe"),
    sender:getChild("contentInvite"):getController("type")
  }
  for i, v in ipairs(cellControllers) do
    v:setSelectedIndex(0)
  end
end

function SocialHallView:SetContentAligent(sender, msg, channle)
  print("SocialHallView:SetContentAligent ext")
  local content = sender:getChild("content")
  local contentInvite = sender:getChild("contentInvite")
  local ctrl_isMe = sender:getController("isMe")
  local ctrl_isShare = sender:getController("isShare")
  local ctrl_sendfail = sender:getController("sendfail")
  local ctrl_isShare_idx = ctrl_isShare:getSelectedIndex()
  local ctrlContent_isMe = content:getController("isMe")
  local ctrl_showTranslate = sender:getController("showTranslate")
  local contentText = sender:getChildByPath("content.content")
  local clen = sender:getChildByPath("content.clen")
  local contentBg = sender:getChildByPath("content.contentBg")
  local img_translateOK = sender:getChildByPath("content.img_translateOK")
  local bisMe = tonumber(msg.uin) == tonumber(AccountManager:getUin())
  ctrl_showTranslate:setSelectedIndex(0)
  ctrl_isMe:setSelectedIndex(bisMe and 1 or 0)
  ctrlContent_isMe:setSelectedIndex(bisMe and 1 or 0)
  ctrl_sendfail:setSelectedIndex(0)
  if bisMe and msg.not_send == true or msg.is_success == false then
    local nowTime = getServerTime()
    local sendTime = msg.time
    if nowTime - sendTime > self.define.resendDelayTime then
      ctrl_sendfail:setSelectedIndex(1)
    end
  end
  if ctrl_isShare_idx == 0 then
    local clenWidth = clen:getTextSize().width
    local contentDefaultWidth = 350
    local textWidth = clenWidth < contentDefaultWidth and clenWidth or contentDefaultWidth
    contentText:setWidth(textWidth)
    if msg.usingTranslate then
      img_translateOK:setVisible(true)
      contentBg:setWidth(textWidth + 40)
    else
      img_translateOK:setVisible(false)
      contentBg:setWidth(textWidth + 20)
    end
    local contentSize = content:getSize()
    local tagetPos
    if not bisMe then
      tagetPos = sender:getChild("n22"):getPosition()
      content:setPosition(tagetPos.x + contentSize.width * 0.5 + 5, 0)
    else
      tagetPos = sender:getChild("n23"):getPosition()
      content:setPosition(tagetPos.x - contentSize.width * 0.5 - 5, 0)
    end
    sender:setHeight(contentSize.height + 6)
    local enableTrans = not bisMe and gFunc_if_open_socialenv_translate_map_comment() and gFunc_if_str_need_translate(msg.text or msg.content)
    ctrl_showTranslate:setSelectedIndex(enableTrans and 1 or 0)
  else
    local contentInviteSize = contentInvite:getSize()
    local tagetPos
    if not bisMe then
      tagetPos = sender:getChild("n22"):getPosition()
      contentInvite:setPosition(tagetPos.x + contentInviteSize.width * 0.5 + 5, 0)
    else
      tagetPos = sender:getChild("n23"):getPosition()
      contentInvite:setPosition(tagetPos.x - contentInviteSize.width * 0.5 - 5, 0)
    end
    local contentInviteSize = contentInvite:getSize()
    sender:setHeight(contentInviteSize.height)
  end
end

function SocialHallView:PlayChatTranslateCircle(btnObj)
  local icon_text = btnObj:getChild("n2")
  local icon_circle = btnObj:getChild("n3")
  icon_text:setVisible(false)
  icon_circle:setVisible(true)
end

function SocialHallView:StopChatTranslateCircle(btnObj)
  local icon_text = btnObj:getChild("n2")
  local icon_circle = btnObj:getChild("n3")
  icon_text:setVisible(true)
  icon_circle:setVisible(false)
end

function SocialHallView:ItemRenderer_HALL(sender, index, channle, msg)
  sender = tolua.cast(sender, "miniui.GComponent")
  local head = sender:getChild("head")
  self:SetHeadFriend(msg.uin, head)
  local name = sender:getChildByPath("content.name")
  local content = sender:getChildByPath("content.content")
  local clen = sender:getChildByPath("content.clen")
  name:setText(msg.speaker)
  local transeStr = GenerateUBBStr(TransferStrToEmoji(GetDisplayMsgText(msg)))
  local t_extendShareType = msg.extend and msg.extend.shareType or ""
  if t_extendShareType == "link_joinTeam" then
    transeStr = transeStr .. string.format("[color=#0AAA1A]<html><a href='ON_LINK_JOINTEAM'>%s</a><html>[color]", GetS(28623))
  elseif t_extendShareType == "link_organizeTeam" then
    transeStr = transeStr .. string.format("[color=#0AAA1A]<html><a href='ON_LINK_ORGANIZETEAM'>%s</a><html>[color]", GetS(28623))
  end
  content:setText(transeStr)
  clen:setText(transeStr)
end

function SocialHallView:ItemRenderer_WORLD(sender, index, channle, msg)
  sender = tolua.cast(sender, "miniui.GComponent")
  local head = sender:getChild("head")
  self:SetHeadFriend(msg.uin, head)
  local name = sender:getChildByPath("content.name")
  local content = sender:getChildByPath("content.content")
  local clen = sender:getChildByPath("content.clen")
  local transeStr = GenerateUBBStr(TransferStrToEmoji(GetDisplayMsgText(msg)))
  content:setText(transeStr)
  clen:setText(transeStr)
  local t_extend = GetInst("SocialHallDataMgr"):TryParseExtend(msg.extend_data)
  name:setText(t_extend.nickname)
end

function SocialHallView:ItemRenderer_FRIEND(sender, index, channle, msg)
  sender = tolua.cast(sender, "miniui.GComponent")
  local uinKeys, friends = self.handlerCtrl.model:GetFriends()
  local head = sender:getChild("head")
  self:SetHeadFriend(msg.uin, head)
  local ctrl_isShare = sender:getController("isShare")
  ctrl_isShare:setSelectedIndex(0)
  local name = sender:getChildByPath("content.name")
  local content = sender:getChildByPath("content.content")
  local clen = sender:getChildByPath("content.clen")
  local nameStr = uinKeys[tonumber(msg.uin)] and uinKeys[tonumber(msg.uin)].name or ""
  if tonumber(msg.uin) == AccountManager:getUin() then
    nameStr = AccountManager:getNickName()
  end
  name:setText(nameStr)
  local transeStr = GenerateUBBStr(TransferStrToEmoji(GetDisplayMsgText(msg)))
  content:setText(transeStr)
  clen:setText(transeStr)
  local itemReport = sender:getChild("itemReport")
  local t_extend = GetInst("SocialHallDataMgr"):TryParseExtend(msg.extend_data)
  if t_extend and next(t_extend) then
    local valuesText = {}
    local titlesText = {}
    for i = 1, 4 do
      local textWidget = sender:getChildByPath("contentInvite.value" .. i)
      table.insert(valuesText, textWidget)
    end
    for i = 1, 4 do
      local textWidget = sender:getChildByPath("contentInvite.title" .. i)
      table.insert(titlesText, textWidget)
    end
    local contentInvite = sender:getChild("contentInvite")
    local ctrl_contentInvite = contentInvite:getController("type")
    local title = sender:getChildByPath("contentInvite.title")
    local myVer = math.floor(GetClientInfo():clientVersion() / 256)
    local shareVer = myVer
    local t_extendType = t_extend.Type or ""
    local shareType = t_extend.shareType
    contentInvite:setHeight(contentInvite:getInitSize().height)
    if t_extendType == "InviteJoinTeam" then
      ctrl_isShare:setSelectedIndex(1)
      ctrl_contentInvite:setSelectedIndex(0)
      shareVer = math.floor(t_extend.TeamVer / 256)
      local titleString = GenerateUBBStr(GetS(26116, nameStr))
      title:setText(titleString)
      valuesText[1]:setText(os.date("%Y-%m-%d %H:%M:%S", t_extend.InviteTime))
      valuesText[2]:setText(t_extend.PlayerNum .. "/" .. t_extend.PlayerMaxNum)
      valuesText[3]:setText(GetClientInfo():clientVersionToStr(t_extend.TeamVer))
      titlesText[1]:setText(GetS(55707))
      titlesText[2]:setText(GetS(55708))
      titlesText[3]:setText(GetS(55698))
    elseif string.find(t_extendType, "InviteJoinRoom") then
      ctrl_isShare:setSelectedIndex(1)
      ctrl_contentInvite:setSelectedIndex(1)
      shareVer = math.floor(t_extend.RoomVer / 256)
      local titleString = GenerateUBBStr(GetS(1198, nameStr))
      title:setText(titleString)
      valuesText[1]:setText(t_extend.RoomName)
      valuesText[2]:setText(getShortUin(t_extend.RoomUin))
      valuesText[3]:setText(GetClientInfo():clientVersionToStr(t_extend.RoomVer))
      valuesText[4]:setText(t_extend.PlayerNum .. "/" .. t_extend.PlayerMaxNum)
      titlesText[1]:setText(GetS(55697))
      titlesText[2]:setText(GetS(55695))
      titlesText[3]:setText(GetS(55698))
      titlesText[4]:setText(GetS(55696))
      contentInvite:setHeight(contentInvite:getInitSize().height + 30)
    elseif t_extendType == "SendFriendGift" then
      local showContent = nameStr .. GetS(28630)
      clen:setText(showContent)
      content:setText(showContent)
    elseif shareType and shareType ~= t_share_data.ShareType.TEXT then
      itemReport:setVisible(false)
      local showContent = nameStr .. GetS(28630)
      clen:setText(showContent)
      content:setText(showContent)
    end
    valuesText[3]:setColor(myVer == shareVer and {
      r = 38,
      g = 143,
      b = 46
    } or {
      r = 238,
      g = 80,
      b = 18
    })
  end
end

function SocialHallView:ItemRenderer_TEAM(sender, index, channle, msg)
  sender = tolua.cast(sender, "miniui.GComponent")
  local head = sender:getChild("head")
  self:SetHeadFriend(msg.uin, head)
  local name = sender:getChildByPath("content.name")
  local content = sender:getChildByPath("content.content")
  local clen = sender:getChildByPath("content.clen")
  name:setText("")
  self:GetPlayerProfile(msg.uin, function(profile)
    if not tolua.isnull(name) then
      local playerInfo = self:GetFormatPlayerInfo(profile)
      name:setText(playerInfo.NickName)
    end
  end)
  local transeStr = GenerateUBBStr(TransferStrToEmoji(GetDisplayMsgText(msg)))
  content:setText(transeStr)
  clen:setText(transeStr)
end

function SocialHallView:SetHeadFriend(uin, headComp)
  local uinKeys, friends = self.handlerCtrl.model:GetFriends()
  local friendData = uinKeys[tonumber(uin)]
  headComp = tolua.cast(headComp, "miniui.GComponent")
  local headIcon = headComp:getChild("headIcon")
  local headFrame = headComp:getChild("headFrame")
  uin = uin or AccountManager:getUin()
  self:AddHeadToPool(headIcon)
  headIcon:setCustomData(tonumber(uin) or 0)
  if friendData then
    local model = friendData.headmodel or 0
    local skin = friendData.headskin or 0
    local hasAvatar = friendData.HasAvatar or 0
    local frame = friendData.headframe or 0
    if not self:SetHeadFromPool(headIcon, uin) then
      HeadCtrl:SetPlayerHeadIcoByUin(headIcon, uin, 0, 0, 0)
      HeadCtrl:SetPlayerHeadIcoByUin(headIcon, uin, model, skin, hasAvatar)
    end
    headFrame:setURL(HeadFrameCtrl:getTexPath(frame))
  else
    local iconSetted = self:SetHeadFromPool(headIcon, uin)
    if not iconSetted then
      HeadCtrl:SetPlayerHeadIcoByUin(headIcon, uin, 0, 0, 0)
    end
    self:GetPlayerProfile(uin, function(profile)
      if not tolua.isnull(headIcon) and not tolua.isnull(headFrame) then
        local playerInfo = self:GetFormatPlayerInfo(profile)
        if not iconSetted then
          HeadCtrl:SetPlayerHeadIcoByUin(headIcon, uin, playerInfo.Model, playerInfo.SkinID, playerInfo.HasAvatar)
        end
        headFrame:setURL(HeadFrameCtrl:getTexPath(playerInfo.Frame))
      end
    end)
  end
end

function SocialHallView:GetPlayerProfile(uin, call)
  GetInst("SocialHallDataMgr"):GetPlayerProfile(uin, call)
end

function SocialHallView:GetFormatPlayerInfo(profile)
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

function SocialHallView:GetInputContent()
  local content = self.widgets.input:getText()
  return content
end

function SocialHallView:AddInputContent(str)
  local content = self:GetInputContent()
  self.widgets.input:setText(content .. str)
end

function SocialHallView:ClearInput()
  self.widgets.input:setText("")
end

function SocialHallView:SetInputText(text)
  self.widgets.input:setText(text)
end

function SocialHallView:SetInputPromptText(channle, count)
  local text = " "
  if channle == self.define.channleKeys.WORLD then
    text = string.format(GetS(28631), tostring(count))
  end
  self.widgets.input:setPrompt(text)
  self.widgets.input:setAutoSize(3)
end

function SocialHallView:SetInputFocus(bFocus)
  self.widgets.input:setFocus(bFocus)
end

function SocialHallView:SetChatBubble(sender, msg)
  local t_extend = GetInst("SocialHallDataMgr"):TryParseExtend(msg.extend_data)
  local useBubbleCtrl = sender:getController("useBubble")
  local content = sender:getChild("content")
  local bubbleLoader = content:getChild("bubbleLoader")
  local contentText = content:getChild("content")
  local bubble = t_extend.bubble or 0
  useBubbleCtrl:setSelectedIndex(0 < bubble and 1 or 0)
  GetInst("ChatBubbleMgr"):SetChatBubbleTextureByID(bubbleLoader, bubble, contentText, contentText:getText())
end

function SocialHallView:SetTeamBtnVisible(channleKey)
  local bVisible = channleKey == self.define.channleKeys.FRIEND or channleKey == self.define.channleKeys.HALL
  self.widgets.chatBottomBtns.teamBtn:setVisible(bVisible)
end

function SocialHallView:SetChatCompVisible(bVisible)
  self.widgets.chatComp:setVisible(bVisible)
  if not bVisible then
    self:SetNoChatContent(1)
  end
end

function SocialHallView:SetTeamBtnTipsVisible(idx)
  local ctrl = self.widgets.chatBottomBtns.teamBtn:getController("bTips")
  if ctrl then
    ctrl:setSelectedIndex(idx)
  end
end

function SocialHallView:MiniChatListOnMove(x, y, force)
  if not force and GetInst("SocialHallDataMgr"):GetMiniChatPosLockSwitch() then
    return
  end
  self.miniChatMinX = tonumber(self.miniChatMinX) or 0
  local size = self.widgets.touchObj:getSize()
  local winSize = GRoot:getInstance():getSize()
  local rangePos = {
    x = {
      min = self.miniChatMinX + size.width / 2,
      max = winSize.width - size.width / 2
    },
    y = {
      min = size.height / 2 + 70,
      max = winSize.height - size.height / 2 - 100
    }
  }
  x = x < rangePos.x.min and rangePos.x.min or x
  x = x > rangePos.x.max and rangePos.x.max or x
  y = y < rangePos.y.min and rangePos.y.min or y
  y = y > rangePos.y.max and rangePos.y.max or y
  self.widgets.touchObj:setPosition(x, y)
end

function SocialHallView:SetMiniChatMinX(x)
  self.miniChatMinX = tonumber(x) or 0
  local x, y = GetInst("SocialHallDataMgr"):GetMiniChatLastPos()
  if x and y then
    self:MiniChatListOnMove(x, y, true)
  else
    local pos = self.widgets.touchObj:getPosition()
    self:MiniChatListOnMove(pos.x, pos.y, true)
  end
end

function SocialHallView:AllFriendListItemRenderer(sender, idx, data)
  sender = tolua.cast(sender, "miniui.GComponent")
  local head = sender:getChild("head")
  local name = sender:getChild("name")
  local isOnline = sender:getController("isOnline")
  self:SetHeadFriend(data.uin, head)
  local sDesName = data.name
  name:setText(sDesName)
  isOnline:setSelectedIndex(data.is_online and 1 or 0)
end

function SocialHallView:SetAllFriendVisible(bVisible)
  self.widgets.allFriendWidget:setVisible(bVisible)
end

function SocialHallView:SetNoChatContent(count)
  local idx = 0 < count and 1 or 0
  self.widgets.noChat_ctr:setSelectedIndex(idx)
end

function SocialHallView:SetChatContentAligment()
  local idx = self.widgets.listType_ctr:getSelectedIndex()
  local screenEdgeOffset = (UIFrameMgr:GetScreenEdge() or 0) - 10
  screenEdgeOffset = 0 < screenEdgeOffset and screenEdgeOffset or 0
  if idx == 0 then
    self.widgets.chatComp:setPosition(screenEdgeOffset + 128, 0)
  elseif idx == 1 then
    self.widgets.chatComp:setPosition(screenEdgeOffset + 239, 0)
  end
end

function SocialHallView:SetInputSizeModeShrink()
  local text = self.widgets.input:getText()
  print("SocialHallView:SetInputSizeModeShrink() text:", text)
  if string.len(text) == 0 then
    self.widgets.input:setAutoSize(3)
  end
end

function SocialHallView:SetInputSizeModeAuto()
  self.widgets.input:setAutoSize(0)
end

function SocialHallView:AddHeadToPool(obj)
  if self.__AddHeadToPoolOnceError or not gFunc_isFileExist("ui/snap_empty.png") then
    return
  end
  
  local function exeFunc()
    if tolua.type(obj) == "miniui.GLoader" then
      if not (obj:getURL() == "" and obj:IsContentLoaded()) or not obj:getContent() then
        return
      end
      if self.widgets.headPool:numChildren() >= 40 then
        self.widgets.headPool:removeChildAt(self.widgets.headPool:numChildren() - 1)
      end
      local objContent = obj:getContent()
      objContent = tolua.cast(objContent, "cc.Sprite")
      if not objContent.getSpriteFrame or not objContent.setSpriteFrame then
        return
      end
      local bindUin = tonumber(obj:getCustomData()) or 0
      local poolObj = self.widgets.headPool:getChild(tostring(bindUin))
      if bindUin <= 0 or poolObj then
        return
      end
      poolObj = GLoader:create()
      poolObj:setVisible(false)
      tolua.cast(poolObj:getContent(), "cc.Sprite"):setSpriteFrame(objContent:getSpriteFrame())
      poolObj:setName(tostring(bindUin))
      self.widgets.headPool:addChildAt(poolObj, 0)
    end
  end
  
  local isOk = SafeCallFunc(exeFunc)
  if not isOk then
    self.__AddHeadToPoolOnceError = true
  end
end

function SocialHallView:SetHeadFromPool(obj, bindUin)
  if self.__SetHeadFromPoolOnceError then
    return false
  end
  
  local function exeFunc()
    if tolua.type(obj) == "miniui.GLoader" and obj:getContent() then
      local poolObj = self.widgets.headPool:getChild(tostring(bindUin))
      if not poolObj then
        return
      end
      self.widgets.headPool:setChildIndex(poolObj, 0)
      local align = obj:getAlign()
      if not gFunc_isFileExist("ui/snap_empty.png") then
        return false
      end
      obj:setURL("ui/snap_empty.png")
      tolua.cast(obj:getContent(), "cc.Sprite"):setSpriteFrame(tolua.cast(poolObj:getContent(), "cc.Sprite"):getSpriteFrame())
      obj:setAlign(align ~= 0 and 0 or 1)
      obj:setAlign(align)
      return true
    end
    return false
  end
  
  local isOk, ret = SafeCallFunc(exeFunc)
  if not isOk then
    self.__SetHeadFromPoolOnceError = true
    return false
  end
  return ret
end
