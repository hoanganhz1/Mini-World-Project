local MemberListCtrl = Class("MemberListCtrl", ClassList.UIBaseCtrl)

function MemberListCtrl:Create(param)
  return ClassList.MemberListCtrl.new(param)
end

function MemberListCtrl:Init(param)
  self.super:Init(param)
  self.define.mstatus = {
    notInit = 1,
    agreed = 2,
    rejected = 3,
    hadInvited = 4
  }
  self.define.intervals = 30
  self.define.statusText = {
    GetS(26064),
    GetS(60025),
    GetS(60026),
    GetS(111720)
  }
end

function MemberListCtrl:Start()
  self.super:Start()
  self.view:InitView(self)
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(7000)
  self.view.root:center(true)
end

function MemberListCtrl:Refresh()
  self.super:Refresh()
  self.model:RefreshData()
  local playerSize = self.model:GetPlayerSize()
  self.view:SetNumItems(playerSize)
  local node = self.view.root
  self.scheduler = GetInst("MiniUIScheduler"):regPrivate(node, function()
    local retReload = self.model:OnTickBySec()
    if retReload then
      self.view:ReloadPlayerList()
    end
  end, 1, 864000, nil, false)
  self.hadClickInvited = false
  standReportEvent(403, "CPORTAL_INVITATION", "-", "view")
  standReportEvent(403, "CPORTAL_INVITATION", "MembersList", "view")
end

function MemberListCtrl:Reset()
  self.super:Reset()
end

function MemberListCtrl:FGUIHandleEvent(eventName)
end

function MemberListCtrl:IsRoomHost(playerId)
  if WorldMgr then
    local ownerUin = WorldMgr:getWorldOwnerUin()
    return ownerUin == playerId
  end
  return false
end

function MemberListCtrl:InviteOnClick(obj, context)
  local pItem = obj:getParent()
  local index = pItem:getCustomData()
  standReportEvent(403, "CPORTAL_INVITATION", "Invitation", "click")
  self.hadClickInvited = true
  local player = self.model:GetPlayerInfo(index)
  if not player then
    return
  end
  if player.times and player.times > 0 then
    ShowGameTips(GetS(111721, player.time))
    return
  end
  local currUin = AccountManager:getUin()
  local currName = AccountManager:getNickName()
  local content = {
    msg = "transfer_invited",
    inviterUin = currUin,
    inviterName = currName,
    beInvitedUin = player.uin
  }
  local mapInfo = GetInst("CloudPortalInterface"):GetMapInfo()
  if mapInfo then
    content.worldName = mapInfo.mapName
  end
  if GetGameInfo():GetRoomHostType() ~= ROOM_SERVER_RENT and self:IsRoomHost(currUin) then
    SandboxLuaMsg.sendToClient(player.uin, SANDBOX_LUAMSG_NAME.GLOBAL.TELEPORT_SEND_INVITE_TOCLIENT, content)
  else
    SandboxLuaMsg.sendToHost(SANDBOX_LUAMSG_NAME.GLOBAL.TELEPORT_SEND_INVITE_TOHOST, content)
  end
  local status = self.define.mstatus.hadInvited
  self.model:SetPlayerStatus(player.uin, status)
  self.view:ReloadPlayerList()
end

function MemberListCtrl:PlayerListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  if item then
    item:setCustomData(idx + 1)
    local playerInfo = self.model:GetPlayerInfo(idx + 1)
    self.view:PlayerListItemRenderer(item, playerInfo)
  end
end

function MemberListCtrl:SetMemberStatus(uin, status)
  local newstatus = self:GetNewStatus(status)
  if newstatus == self.define.mstatus.agreed then
    GetInst("CloudPortalInterface"):AddTranferMember(uin)
  end
  self.model:SetPlayerStatus(uin, newstatus)
  self.view:ReloadPlayerList()
end

function MemberListCtrl:GetNewStatus(status)
  local newstatus = self.define.mstatus.hadInvited
  if status == "agree" then
    newstatus = self.define.mstatus.agreed
  elseif status == "reject" then
    newstatus = self.define.mstatus.rejected
  end
  return newstatus
end

function MemberListCtrl:BackBtnClick()
  local memberInfos = self.model.playerList
  GetInst("CloudPortalInterface"):SaveMemberInfos(memberInfos)
  GetInst("MiniUIManager"):CloseUI("MemberListAutoGen")
  GetInst("MiniUIManager"):OpenUI("TransferBox", "miniui/miniworld/cloudportal", "TransferBoxAutoGen", {strInfo = strInfo})
end

function MemberListCtrl:TransferBtnClick()
  GetInst("CloudPortalInterface"):PreTransfer()
  local sendPlayers = GetInst("CloudPortalInterface").transfermembers
  local inviteStatus = 1
  if self.hadClickInvited then
    inviteStatus = 1 < #sendPlayers and 1 or 2
  end
  local ok, players = pcall(JSON.encode, JSON, sendPlayers)
  local reportObj = {
    standby1 = inviteStatus,
    standby2 = ok and players or ""
  }
  standReportEvent(403, "CPORTAL_INVITATION", "CportalConfirm", "click", reportObj)
end
