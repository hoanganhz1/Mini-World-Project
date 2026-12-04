local IceFieldAnchorPlayView = Class("IceFieldAnchorPlayView", ClassList.UIBaseView)

function IceFieldAnchorPlayView:Create(param)
  return ClassList.IceFieldAnchorPlayView.new(param)
end

function IceFieldAnchorPlayView:Init(param)
  self.super:Init(param)
end

function IceFieldAnchorPlayView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self.widgets.loader_bg01:setURL("ui/mobile/texture0/bigtex/act_66_IceField_bg.png")
  self.widgets.loader_bg02:setURL("ui/mobile/texture0/bigtex/act_66_IceField_role.png")
end

function IceFieldAnchorPlayView:RefreshBigImg(anchor)
  if anchor then
    GetInst("IceFieldHomePageInterface"):DownloadPicAndSet(self.widgets.zb_massageLoader_message, anchor.cfgs.anchorUrl)
    self.widgets.zb_massageTitle_time:setText("\231\155\180\230\146\173\230\151\182\233\151\180\239\188\154" .. anchor.cfgs.onlineTime)
  end
end

function IceFieldAnchorPlayView:List_anchorItemRenderer(comp, idx, obj, anchor)
  local item = tolua.cast(obj, "miniui.GComponent")
  local roomName = item:getChild("name")
  local count = item:getChild("count")
  local loader_avatar = item:getChild("loader_avatar")
  local headframe = item:getChild("headframe")
  item:getController("c1"):setSelectedIndex(0)
  local title_time = item:getChildByPath("tips.m1_title_time")
  local loader_message = item:getChildByPath("tips.m1_loader_message")
  local roomDesc = anchor.room
  if anchor then
    GetInst("IceFieldHomePageInterface"):DownloadPicAndSet(loader_message, anchor.cfgs.anchorUrl)
  end
  title_time:setText("\231\155\180\230\146\173\230\151\182\233\151\180\239\188\154" .. anchor.cfgs.onlineTime)
  if roomDesc.nplayers and roomDesc.maxplayers then
    count:setText(roomDesc.nplayers .. "/" .. roomDesc.maxplayers)
  elseif roomDesc.player_max then
    local playercount = roomDesc.player_count or 0
    count:setText(playercount .. "/" .. roomDesc.player_max)
  else
    count:setText("")
  end
  local ownericon = roomDesc.ownericon or roomDesc.head_id or 1
  local ownericonframe = roomDesc.ownericonframe or 1
  local hasAvatar = roomDesc.hasAvatar or 0
  loader_avatar:setURL("")
  headframe:setURL("")
  local frameUrl = HeadFrameCtrl:getTexPath(ownericonframe) or ""
  headframe:setIcon(frameUrl)
  local owneruin
  if roomDesc._k_ then
    local ruin, rid = getRoomUinAndRoomID(roomDesc._k_)
    owneruin = ruin
  end
  local formatData = {}
  formatData.roomID = tostring(roomDesc._k_)
  formatData.roomType = GetInst("RoomService"):GetRoomTypeByID(formatData.roomID)
  if GetInst("RoomService"):IsOfficialRoomByRoomID(formatData.roomID) then
    local randomName = GetInst("PreinstallRoomNameMgr"):GetRandomOfficalRole(formatData.roomID)
    formatData.hostName = randomName or roomDesc.nick_name
  else
    formatData.hostName = roomDesc.nick_name or "\231\165\158\231\167\152\231\142\169\229\174\182"
  end
  formatData.roomName = GetInst("PreinstallRoomNameMgr"):TransShowRoomName(formatData.hostName, roomDesc.map_name, roomDesc.label)
  roomName:setText(formatData.roomName)
  HeadCtrl:SetPlayerHeadByUin(loader_avatar, owneruin, ownericon, nil, hasAvatar)
end

function IceFieldAnchorPlayView:RefreshListSelect(index)
  self.root:getController("c2"):setSelectedIndex(0)
  local num = self.widgets.list_anchor:getNumItems()
  for i = 1, num do
    local itemObj = self.widgets.list_anchor:getChildAt(i - 1)
    if index == i then
      if itemObj:getController("c1"):getSelectedIndex() == 1 then
        itemObj:getController("c1"):setSelectedIndex(0)
      else
        itemObj:getController("c1"):setSelectedIndex(1)
        self.root:getController("c2"):setSelectedIndex(1)
      end
    else
      itemObj:getController("c1"):setSelectedIndex(0)
    end
  end
end
