local common_inviteView = Class("common_inviteView", ClassList.UIBaseView)

function common_inviteView:Create(param)
  return ClassList.common_inviteView.new(param)
end

function common_inviteView:Init(param)
  self.super:Init(param)
end

function common_inviteView:InitView()
  self.root:SetFrameStrata(FS_FULLSCREEN)
  self.root:SetFrameLevel(1000)
  self.widgets.inviteControlName = "invite"
  self.widgets.inviteControl = self.root:getController(self.widgets.inviteControlName)
  self.widgets.headframe = self.root:getChild("headframe")
  self.widgets.headicon = self.root:getChild("headicon")
  self.widgets.nick = self.root:getChild("nickname")
  self.widgets.content = self.root:getChild("content")
  self.widgets.tag = self.root:getChild("tag")
  self.widgets.btnAgreeText = self.widgets.btn_agree:getChild("title")
  self.widgets.btnCancelText = self.widgets.btn_cancel:getChild("title")
  self.widgets.teamTagText = self.root:getChild("type1_text")
  self.widgets.roomTagText = self.root:getChild("type2_text")
  self.widgets.friendTagText = self.root:getChild("type3_text")
  self.widgets.homelandTagText = self.root:getChild("type4_text")
  self.widgets.playerCount = self.root:getChild("count")
  self.widgets.friendText = self.root:getChild("friendtxt")
  self.widgets.teamTagText:setText(GetS(711))
  self.widgets.roomTagText:setText(GetS(21862))
  self.widgets.friendTagText:setText(GetS(9200218))
  self.widgets.homelandTagText:setText(GetS(395))
  self.widgets.btnAgreeText:setText(GetS(1316))
  self.widgets.friendText:setText(GetS(209))
  self.widgets.btnCancelText:setText(GetS(26042))
  MiniLog("merci 1111111")
end

function common_inviteView:ShowFrameInfo()
  local msgInfo = g_CommonInviteData.msg[1]
  if msgInfo and msgInfo.data then
    MiniLog("merci msgInfo.data ", msgInfo.data)
    if msgInfo.type == self.define.inviteType.teamInvite then
      self:ShowTeamInviteInfo(msgInfo.data)
    elseif msgInfo.type == self.define.inviteType.roomInvite then
      self:ShowRoomInviteInfo(msgInfo.data)
    elseif msgInfo.type == self.define.inviteType.applyFriend then
      self:ShowFriendApplyInfo(msgInfo.data)
    elseif msgInfo.type == self.define.inviteType.homelandInivte then
      self:ShowHomelandInviteInfo(msgInfo.data)
    end
  end
end

function common_inviteView:RunInThread(func, data)
  if threadpool.running then
    func(data)
  else
    local isCallFnc = false
    threadpool:work(function()
      if not isCallFnc then
        isCallFnc = true
        func(data)
      end
    end)
  end
end

function common_inviteView:ShowTeamInviteInfo(_data)
  local function callfunc(data)
    if tolua.isnull(self.widgets.inviteControl) then
      return
    end
    self.widgets.inviteControl:setSelectedIndex(0)
    local fridData = GetFriendDataByUin(data.uin, true)
    if fridData then
      HeadCtrl:SetPlayerHeadByUin(self.widgets.headicon, fridData.uin, fridData.headmodel, fridData.headskin, fridData.HasAvatar)
      HeadFrameCtrl:SetPlayerheadFrame_FGUI(self.widgets.headframe, fridData.headframe)
      local nickName = self:GetNickName(fridData.name)
      G_VipNamePreFixEntrency(self.widgets.nick, fridData.uin, nickName, self.widgets.nick:getColor())
    elseif data.playerDesc then
      HeadCtrl:SetPlayerHeadByUin(self.widgets.headicon, data.uin, data.playerDesc.model, data.playerDesc.skinID, data.playerDesc.hasAvatar)
      HeadFrameCtrl:SetPlayerheadFrame_FGUI(self.widgets.headframe, data.playerDesc.frame)
      local nickName = self:GetNickName(data.playerDesc.nickName)
      G_VipNamePreFixEntrency(self.widgets.nick, data.uin, nickName, self.widgets.nick:getColor())
    end
    self.widgets.content:setText(GetS(9200219))
    self.widgets.playerCount:setText(GenerateUBBStr(GetS(9200222, data.PlayerNum, data.PlayerMaxNum)))
  end
  
  self:RunInThread(callfunc, _data)
end

function common_inviteView:ShowRoomInviteInfo(data)
  if tolua.isnull(self.widgets.inviteControl) then
    return
  end
  self.widgets.inviteControl:setSelectedIndex(1)
  local fridData = GetFriendDataByUin(data.uin, true)
  if fridData then
    HeadCtrl:SetPlayerHeadByUin(self.widgets.headicon, fridData.uin, fridData.headmodel, fridData.headskin, fridData.HasAvatar)
    HeadFrameCtrl:SetPlayerheadFrame_FGUI(self.widgets.headframe, fridData.headframe)
    local nickName = self:GetNickName(fridData.name)
    G_VipNamePreFixEntrency(self.widgets.nick, fridData.uin, nickName, self.widgets.nick:getColor())
    self.widgets.content:setText(GenerateUBBStr(GetS(9200220, data.RoomName)))
    self.widgets.playerCount:setText(GenerateUBBStr(GetS(9200222, data.PlayerNum, data.PlayerMaxNum)))
  end
end

function common_inviteView:ShowHomelandInviteInfo(data)
  if tolua.isnull(self.widgets.inviteControl) then
    return
  end
  self.widgets.inviteControl:setSelectedIndex(3)
  local fridData = GetFriendDataByUin(data.uin, true)
  if fridData then
    HeadCtrl:SetPlayerHeadByUin(self.widgets.headicon, fridData.uin, fridData.headmodel, fridData.headskin, fridData.HasAvatar)
    HeadFrameCtrl:SetPlayerheadFrame_FGUI(self.widgets.headframe, fridData.headframe)
    local nickName = self:GetNickName(fridData.name)
    G_VipNamePreFixEntrency(self.widgets.nick, fridData.uin, nickName, self.widgets.nick:getColor())
    self.widgets.content:setText(GenerateUBBStr(GetS(9200223, nickName)))
  end
end

function common_inviteView:ShowFriendApplyInfo(data)
  if tolua.isnull(self.widgets.inviteControl) then
    return
  end
  self.widgets.inviteControl:setSelectedIndex(2)
  self.widgets.content:setText(GetS(9200221))
  HeadCtrl:SetPlayerHeadByUin(self.widgets.headicon, data.uin, data.headmodel, data.headskin, data.HasAvatar)
  HeadFrameCtrl:SetPlayerheadFrame_FGUI(self.widgets.headframe, data.headframe)
  local nickName = self:GetNickName(data.name)
  G_VipNamePreFixEntrency(self.widgets.nick, data.uin, nickName, self.widgets.nick:getColor())
end

function common_inviteView:GetCheckState()
  return self.widgets.check:isSelected()
end

function common_inviteView:SetCheckState(val)
  self.widgets.check:setSelected(val)
end

function common_inviteView:ShowDownTimeText(time)
  self.widgets.btnCancelText:setText(GetS(190006, time))
end

function common_inviteView:ShowWordText(word)
  if not tolua.isnull(self.widgets.tag) then
    self.widgets.tag:setText(word)
  end
end

function common_inviteView:GetNickName(name)
  local nickName = ReplaceFilterString(name or "")
  nickName = string.gsub(nickName, "<", "&lt;")
  local len = Utf8StringLen(nickName)
  if len > self.define.nameLength then
    nickName = Utf8StringSub(nickName, self.define.nameLength) .. "..."
  end
  return nickName or ""
end
