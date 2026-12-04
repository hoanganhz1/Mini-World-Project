local MsgGroupView = Class("MsgGroupView", ClassList.UIBaseView)

function MsgGroupView:Create(param)
  return ClassList.MsgGroupView.new(param)
end

function MsgGroupView:Init(param)
  self.super:Init(param)
end

function MsgGroupView:InitView()
end

function MsgGroupView:SetMsgGroupTabList(count)
  if self.widgets.tabList then
    self.widgets.tabList:setVirtual()
    self.widgets.tabList:setNumItems(count)
  end
end

function MsgGroupView:OnMsgGroupTabListItemRenderer(idx, sender, itemData, selIdx)
  local totalTab = self.widgets.tabList:getNumItems()
  local level = totalTab - idx + 700 + 1
  sender = tolua.cast(sender, "miniui.GButton")
  local title = GetInst("MessageCenterDataMgr"):GetTabTitle(itemData.title_id)
  sender:setTitle(title)
  sender:setSortingOrder(level)
  sender:setCustomData({idx = idx})
  local ctrl = sender:getController("selStatus")
  ctrl:setSelectedIndex(idx == selIdx and 1 or 0)
  local count = GetInst("MessageCenterDataMgr"):GetChannelMsgUnReadCount(itemData.title_id)
  NewRedDotMgr:UpdateUI(sender, NewRedDotConst.E_RedDotType.Bubble, count)
end

function MsgGroupView:SetMsgListItemTemplate(url)
  if self.widgets.msgList then
    self.widgets.msgList:setDefaultItem(url)
  end
end

function MsgGroupView:SetMsgListVirtual()
  if self.widgets.msgList then
    self.widgets.msgList:setVirtual()
    local scrollPane = self.widgets.msgList:getScrollPane()
    if scrollPane then
      scrollPane:setScrollStep(20)
    end
  end
end

function MsgGroupView:SetMsgList(count, bScrollTop)
  if self.widgets.msgList then
    self.widgets.msgList:setNumItems(count)
    self.widgets.msgList:setVisible(0 < count)
    if bScrollTop then
      self.widgets.msgList:scrollToView(0)
    end
  end
end

function MsgGroupView:OnMsgListItemRenderer(idx, sender, msgData, bReadState)
  sender = tolua.cast(sender, "miniui.GComponent")
  local title = sender:getChild("title")
  local title_content = msgData.title
  if msgData.extra and msgData.extra.title then
    title_content = msgData.extra.title
  end
  local titleStr = GenerateUBBStr_old(title_content)
  title:setText(titleStr)
  local sendLab = sender:getChild("sender")
  sendLab:setText(GetS(4082))
  local time = sender:getChild("time")
  time:setText(GetInst("MessageCenterDataMgr"):convertTime(msgData.createtime))
  self:SetMsgReadUi(sender, bReadState)
end

function MsgGroupView:OnMsgListInterGiftItemRenderer(idx, sender, msgData, bReadState)
  sender = tolua.cast(sender, "miniui.GComponent")
  if msgData and msgData.extra then
    self:GetUserInfoSetHead(sender:getChild("head1"), tonumber(msgData.extra.sender))
    local loader = sender:getChild("loader")
    local ok, ctx = pcall(JSON.decode, JSON, msgData.extra.ctx)
    if ok and type(ctx) == "table" then
      loader:setTexture(MiniuiGetItemIconTexture(ctx.id))
      local name = sender:getChild("name")
      name:setText(ctx.role_name)
      local num = ctx.num or 1
      local content = sender:getChild("content")
      local showContent = GetS(9310021, num, ctx.gift_name)
      local strlen, bdef = getStringLength(showContent, 60)
      if bdef then
        showContent = string.sub(showContent, 1, strlen) .. "..."
      end
      content:setLinkUnderLineShow(false)
      content:setText(showContent .. "  [color=#0AAA1A]<html><a href='EVENT_MSG_DETAIL'>" .. GetS(9310007) .. "</a><html>[color]")
    end
  end
  local moreCtrl = sender:getController("moreCtrl")
  moreCtrl:setSelectedIndex(0)
  local time = sender:getChild("time")
  time:setText(GetInst("MessageCenterDataMgr"):convertTime(msgData.createtime))
  self:SetMsgReadUi(sender, bReadState)
end

function MsgGroupView:OnMsgListInterCommonItemRenderer(idx, sender, msgData, bReadState)
  sender = tolua.cast(sender, "miniui.GComponent")
  local playerInfo = self:GetUserInfoSetHead(sender:getChild("head1"), msgData.send)
  local name = sender:getChild("name")
  name:setText(playerInfo.NickName)
  local content = sender:getChild("content")
  local showContent = ""
  local description = sender:getChild("description")
  local descripStr = ""
  local loader = sender:getChild("loader")
  loader:setURL("ui/snap_empty.png")
  local morePlayerCtrl = sender:getController("morePlayer")
  morePlayerCtrl:setSelectedIndex(0)
  local moreCtrl = sender:getController("moreCtrl")
  moreCtrl:setSelectedIndex(0)
  if msgData.extra then
    local extType = msgData.extra.type
    local map_id = msgData.extra.map_id
    local mapInfo = GetInst("MessageCenterDataMgr"):GetMapinfo(map_id)
    if extType and mapInfo then
      local mapName = mapInfo.name and "\"" .. mapInfo.name .. "\"" or ""
      if extType == 1 then
        showContent = msgData.content or ""
        descripStr = GetS(9310008) .. mapName
      elseif extType == 2 then
        showContent = msgData.content or ""
        descripStr = GetS(9310009)
        if msgData.extra.comment1_text then
          descripStr = descripStr .. "\"" .. msgData.extra.comment1_text .. "\""
        end
      elseif extType == 3 then
        showContent = GetS(9310010)
        if msgData.content then
          showContent = showContent .. "\"" .. msgData.content .. "\""
        end
        showContent = self:MoreAgreeMergeName(name, msgData.extra.uins, showContent)
      elseif extType == 4 then
        showContent = GetS(9310010)
        if msgData.content then
          showContent = showContent .. "\"" .. msgData.content .. "\""
        end
        showContent = self:MoreAgreeMergeName(name, msgData.extra.uins, showContent)
      elseif extType == 5 then
        showContent = msgData.content or ""
        descripStr = GetS(9310013)
      elseif extType == 6 then
        showContent = msgData.content or ""
        descripStr = GetS(9310014)
      elseif extType == 100 then
        showContent = GetS(9310011) .. mapName
        showContent = self:MoreAgreeMergeName(name, msgData.extra.uins, showContent)
      end
    end
    if msgData.extra.uins and next(msgData.extra.uins) and 1 < #msgData.extra.uins then
      self:GetUserInfoSetHead(sender:getChild("head1"), msgData.extra.uins[1])
      self:GetUserInfoSetHead(sender:getChild("head2"), msgData.extra.uins[2])
      morePlayerCtrl:setSelectedIndex(1)
    end
    if mapInfo then
      GetInst("MessageCenterDataMgr"):SetMapThumb(mapInfo, function(path)
        if tolua.isnull(loader) then
          return
        end
        loader:setURL(path or "ui/snap_empty.png")
      end)
    end
  end
  local strlen, bdef = getStringLength(showContent, 60)
  if bdef then
    showContent = string.sub(showContent, 1, strlen) .. "..."
  end
  local transeStr = TransferStrToEmoji(showContent)
  content:setLinkUnderLineShow(false)
  content:setText(transeStr .. "  [color=#0AAA1A]<html><a href='EVENT_MSG_DETAIL'>" .. GetS(9310007) .. "</a><html>[color]")
  local descWidth = content:getWidth() - name:getWidth() - 10
  local descMaxLength = descWidth / description:getFontSize() - 2
  description:setWidth(descWidth)
  local comment1_text_len, bdef = getStringLength(descripStr, descMaxLength * 3)
  if bdef then
    descripStr = string.sub(descripStr, 1, comment1_text_len) .. "...\""
  end
  description:setText(descripStr)
  local time = sender:getChild("time")
  time:setText(GetInst("MessageCenterDataMgr"):convertTime(msgData.createtime))
  self:SetMsgReadUi(sender, bReadState)
  local interDelCtrl = sender:getController("interDel")
  interDelCtrl:setSelectedIndex(msgData.changeType == 3 and 1 or 0)
end

function MsgGroupView:MoreAgreeMergeName(label, uins, showContent)
  if uins and 1 < #uins then
    local sendInfos = GetInst("MessageCenterDataMgr"):GetGrpupUserinfo(uins)
    if sendInfos and next(sendInfos) then
      local nameTab = {}
      for i, v in ipairs(sendInfos) do
        local profile = v.profile
        table.insert(nameTab, profile.RoleInfo and profile.RoleInfo.NickName)
      end
      label:setText(table.concat(nameTab, "\227\128\129"))
      showContent = string.format(GetS(9310012), #uins) .. showContent
    end
  end
  return showContent
end

function MsgGroupView:GetFormatPlayerInfo(profile)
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

function MsgGroupView:GetMsgListRect()
  local rect = {
    x = 0,
    y = 0,
    width = 0,
    height = 0
  }
  local worldPos = self.widgets.msgList:localToGlobal({0, 0})
  rect.x = worldPos.x
  rect.y = worldPos.y
  rect.width = self.widgets.msgList:getWidth()
  rect.height = self.widgets.msgList:getHeight()
  return rect
end

function MsgGroupView:GetUserInfoSetHead(node, uin)
  local sendInfo = GetInst("MessageCenterDataMgr"):GetUserinfo(uin)
  local playerInfo = self:GetFormatPlayerInfo(sendInfo.profile)
  self:SetHead(node, uin, playerInfo)
  return playerInfo
end

function MsgGroupView:SetHead(node, uin, playerInfo)
  node = tolua.cast(node, "miniui.GComponent")
  local headIcon = node:getChild("headIcon")
  local headFrame = node:getChild("headFrame")
  HeadCtrl:SetPlayerHeadIcoByUin(headIcon, uin, 0, 0, 0)
  HeadCtrl:SetPlayerHeadIcoByUin(headIcon, uin, playerInfo.Model, playerInfo.SkinID, playerInfo.HasAvatar)
  headFrame:setURL(HeadFrameCtrl:getTexPath(playerInfo.Frame))
end

function MsgGroupView:SetMsgReadUi(node, bReadState)
  node = tolua.cast(node, "miniui.GComponent")
  local red = node:getChild("red")
  red:setVisible(not bReadState)
  local bg = node:getChild("n15")
  if bReadState then
    bg:setColor({
      r = 192,
      g = 192,
      b = 192
    })
  else
    bg:setColor({
      r = 255,
      g = 255,
      b = 255
    })
  end
end
