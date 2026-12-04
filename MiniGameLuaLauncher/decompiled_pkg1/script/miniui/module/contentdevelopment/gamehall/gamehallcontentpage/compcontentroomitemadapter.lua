local CompContentRoomItemAdapter = ClassEx("CompContentRoomItemAdapter", ClassList.CompContenItemAdapterBase)

function CompContentRoomItemAdapter:Init(delegate)
  self.def_empty_png = "ui/snap_empty.png"
  self.delegate = delegate
end

function CompContentRoomItemAdapter:Destory()
  self.delegate = nil
end

function CompContentRoomItemAdapter:ParseNode(node, token, cardStyle)
  local mappingTab = {
    controllers = {
      "roomType",
      "showHostHead",
      "showHostName",
      "lockStatus",
      "friendRoomStyle",
      "friendRoomA",
      "friendRoomB"
    },
    widgets = {
      {
        "loader_texture",
        "miniui.GLoader"
      },
      "bg_for_touch",
      {
        "btn_join",
        "miniui.GButton"
      },
      "hostHead",
      {
        "roomName",
        "miniui.GRichTextField"
      },
      {
        "hostName",
        "miniui.GLabel"
      },
      {
        "playerNum",
        "miniui.GLabel"
      },
      {
        "mapName",
        "miniui.GLabel"
      },
      "friendHead1_A",
      "friendHead2_A",
      {
        "friendName_A",
        "miniui.GLabel"
      },
      "friendHead1_B",
      "friendHead2_B",
      {
        "friendName_B",
        "miniui.GLabel"
      }
    }
  }
  local parseInfo = GetInst("GameHallToolInterface"):ParseNode(node, mappingTab)
  self:RegisterEvtAndToken(node, parseInfo, token)
  return parseInfo
end

function CompContentRoomItemAdapter:RegisterEvtAndToken(node, parseInfo, token)
  if parseInfo.widgets.bg_for_touch then
    self:ReAddEventListener(parseInfo.widgets.bg_for_touch, UIEventType_Click, function(obj, context)
      self:OnClickBg(obj, context, token, node)
    end)
  end
  if parseInfo.widgets.loader_texture then
    self:ReAddEventListener(parseInfo.widgets.loader_texture, UIEventType_Click, function(obj, context)
      self:OnClickTextureLoader(obj, context, token, node)
    end)
  end
  if parseInfo.widgets.btn_join then
    self:ReAddEventListener(parseInfo.widgets.btn_join, UIEventType_Click, function(obj, context)
      self:OnClickMapName(obj, context, token, node)
    end)
  end
end

function CompContentRoomItemAdapter:Render(data, node, cardUseState)
  local parseInfo = self:ParseNode(node, data.token)
  local viewOids = {}
  viewOids = self:RenderContent(parseInfo.widgets, parseInfo.controllers, data.data, cardUseState)
  return self:GetTk(node), viewOids
end

function CompContentRoomItemAdapter:CheckUseEnable(value)
  if nil == value then
    return true
  elseif true == value then
    return true
  elseif 1 == value then
    return true
  end
  return false
end

function CompContentRoomItemAdapter:RenderContent(widgetTab, controllerTab, data, cardUseState)
  cardUseState = cardUseState or {}
  self:RenderTextureLoader(widgetTab.loader_texture, data.thumbnail)
  local typeIcon = "<img src='ui://zpnj4gmwe7ih2u'>"
  if AllRoomManager.RoomType.CloudServer == data.roomType or AllRoomManager.RoomType.QuickupCloudServer == data.roomType then
    typeIcon = "<img src='ui://zpnj4gmwe7ih2v'>"
  end
  local tools = GetInst("GameHallToolInterface")
  widgetTab.roomName:setText(typeIcon .. tools:CutStringByWord(data.roomName, 18))
  widgetTab.hostName:setText(tools:CutStringByWord(data.hostName, 7))
  if data.isShowPlayerNum and data.isShowPlayerNum == 0 then
    widgetTab.playerNum:setVisible(false)
  else
    widgetTab.playerNum:setVisible(true)
  end
  widgetTab.playerNum:setText(string.format("%d/%d", data.playerNum, data.roomCap))
  widgetTab.mapName:setText(tools:CutStringByWord(data.mapName, 8))
  local headInfo = data.hostHead
  local headIconObj1 = widgetTab.hostHead:getChild("m2_headIcon1")
  local headIconObj = widgetTab.hostHead:getChild("m2_headIcon")
  local headFrameObj = widgetTab.hostHead:getChild("m2_headFrame")
  headIconObj1:setURL("ui/roleicons/2.png")
  HeadCtrl:SetPlayerHeadIcoByUin(headIconObj, tonumber(data.hostUin), headInfo.model, headInfo.skinId or 0, headInfo.isHeadAvt)
  headFrameObj:setURL(HeadFrameCtrl:getTexPath(headInfo.iconFrame) or "")
  controllerTab.showHostName:setSelectedIndex(self:CheckUseEnable(cardUseState.hostName) and 1 or 0)
  controllerTab.showHostHead:setSelectedIndex(self:CheckUseEnable(cardUseState.hostHead) and 1 or 0)
  controllerTab.lockStatus:setSelectedIndex(data.hasPwd and 1 or 0)
  local RptCompID = {}
  if data.roomType == AllRoomManager.RoomType.Normal then
    RptCompID = {"RoomCard"}
  elseif AllRoomManager.RoomType.CloudServer == data.roomType or AllRoomManager.RoomType.QuickupCloudServer == data.roomType then
    RptCompID = {"ServerCard"}
  end
  return RptCompID
end

function CompContentRoomItemAdapter:RenderTextureLoader(node, url)
  if tolua.isnull(node) then
    return
  end
  node:setURL(self.def_empty_png)
  if "string" == type(url) and 0 < #url then
    GetInst("GameHallToolInterface"):DownloadPng(node, url)
  end
end

function CompContentRoomItemAdapter:OnClickBg(obj, context, token, node)
  if self.delegate and "function" == type(self.delegate.OnClickCall) then
    self.delegate.OnClickCall(self.delegate, "OnClickBg", token)
  end
end

function CompContentRoomItemAdapter:OnClickTextureLoader(obj, context, token, node)
  if self.delegate and "function" == type(self.delegate.OnClickCall) then
    self.delegate.OnClickCall(self.delegate, "OnClickBg", token)
  end
end

function CompContentRoomItemAdapter:OnClickMapName(obj, context, token, node)
  if self.delegate and "function" == type(self.delegate.OnClickCall) then
    self.delegate.OnClickCall(self.delegate, "OnClickMapName", token)
  end
end

function CompContentRoomItemAdapter:ShowFriendRoomInfo(widgetTab, controllerTab, data)
  if ns_version.friend_playing_room and check_apiid_ver_conditions(ns_version.friend_playing_room) then
    local friendNum = 0
    local friendName = ""
    local friendHead1IconObj, friendHead1FrameObj, friendHead2IconObj, friendHead2FrameObj, friendNameObj, friendNameContent, frienInfo
    if GetInst("mainDataMgr"):CommonUinAbTestHit("exp_rec_room_01") and GetInst("mainDataMgr"):CommonUinAbTestHit("exp_room_friends_01") then
      friendNum, friendName, frienInfo = self:GetFriendInfo(data.roomID, true)
      if 0 < friendNum then
        controllerTab.friendRoomStyle:setSelectedIndex(1)
        local friendRoomIndex = 2 < friendNum and 2 or friendNum - 1
        controllerTab.friendRoomA:setSelectedIndex(friendRoomIndex)
        friendHead1IconObj = widgetTab.friendHead1_A:getChild("m2_headIcon")
        friendHead1FrameObj = widgetTab.friendHead1_A:getChild("m2_headFrame")
        friendHead2IconObj = widgetTab.friendHead2_A:getChild("m2_headIcon")
        friendHead2FrameObj = widgetTab.friendHead2_A:getChild("m2_headFrame")
        friendNameObj = widgetTab.friendName_A
        if friendNum == 1 then
          friendNameContent = GenerateUBBStr(GetS(9200105, friendName))
        elseif friendNum == 2 then
          friendNameContent = GenerateUBBStr(GetS(9200106, friendName))
        elseif 2 < friendNum then
          friendNameContent = GenerateUBBStr(GetS(9200107, friendName))
        end
      else
        controllerTab.friendRoomStyle:setSelectedIndex(0)
      end
    elseif GetInst("mainDataMgr"):CommonUinAbTestHit("exp_rec_room_01") and GetInst("mainDataMgr"):CommonUinAbTestHit("exp_room_friends_02") then
      friendNum, friendName, frienInfo = self:GetFriendInfo(data.roomID, false)
      if 0 < friendNum then
        controllerTab.friendRoomStyle:setSelectedIndex(2)
        local friendRoomIndex = 2 < friendNum and 2 or friendNum - 1
        controllerTab.friendRoomB:setSelectedIndex(friendRoomIndex)
        friendHead1IconObj = widgetTab.friendHead1_B:getChild("m2_headIcon")
        friendHead1FrameObj = widgetTab.friendHead1_B:getChild("m2_headFrame")
        friendHead2IconObj = widgetTab.friendHead2_B:getChild("m2_headIcon")
        friendHead2FrameObj = widgetTab.friendHead2_B:getChild("m2_headFrame")
        friendNameObj = widgetTab.friendName_B
        if friendNum == 1 then
          friendNameContent = GenerateUBBStr(GetS(9200105, friendName))
        elseif friendNum == 2 then
          friendNameContent = GenerateUBBStr(GetS(9200107, friendName))
        elseif 2 < friendNum then
          friendNameContent = GenerateUBBStr(GetS(9200107, friendName))
        end
      else
        controllerTab.friendRoomStyle:setSelectedIndex(0)
      end
    else
      controllerTab.friendRoomStyle:setSelectedIndex(0)
    end
    if friendNum == 1 and friendHead1IconObj and friendHead1FrameObj then
      local headInfo = frienInfo[1]
      if headInfo then
        HeadCtrl:SetPlayerHeadByUin(friendHead1IconObj, headInfo.uin, headInfo.headmodel, headInfo.headskin, headInfo.HasAvatar)
        friendHead1FrameObj:setURL(HeadFrameCtrl:getTexPath(headInfo.headframe) or "")
      end
    elseif 2 <= friendNum and friendHead1IconObj and friendHead1FrameObj and friendHead2IconObj and friendHead2FrameObj then
      local headInfo1 = frienInfo[1]
      local headInfo2 = frienInfo[2]
      if headInfo1 and headInfo2 then
        HeadCtrl:SetPlayerHeadByUin(friendHead1IconObj, headInfo1.uin, headInfo1.headmodel, headInfo1.headskin, headInfo1.HasAvatar)
        friendHead1FrameObj:setURL(HeadFrameCtrl:getTexPath(headInfo1.headframe) or "")
        HeadCtrl:SetPlayerHeadByUin(friendHead2IconObj, headInfo2.uin, headInfo2.headmodel, headInfo2.headskin, headInfo2.HasAvatar)
        friendHead2FrameObj:setURL(HeadFrameCtrl:getTexPath(headInfo2.headframe) or "")
      end
    end
    if friendNameObj then
      friendNameObj:setText(friendNameContent)
    end
  end
end

function CompContentRoomItemAdapter:GetFriendInfo(roomID, uiStyle)
  local friendNum = 0
  local friendNameTab = {}
  local friendName = ""
  local friendlist = GetFriendList()
  local namelength = uiStyle and 7 or 4
  local friendinfo = {}
  for _, v in pairs(friendlist) do
    local is_ingame = v.is_ingame
    local _roomID = v.ingame_exdata and v.ingame_exdata.roomID or nil
    print("merci roomID ", is_ingame, _roomID, roomID)
    if is_ingame == true and _roomID and tostring(_roomID) == tostring(roomID) and v.uin ~= GetMiniCaptainUin() then
      friendNum = friendNum + 1
      if v.name then
        local nickname = v.name
        local len = Utf8StringLen(v.name)
        if namelength < len then
          nickname = Utf8StringSub(v.name, namelength) .. "..."
        end
        table.insert(friendNameTab, nickname)
      end
      table.insert(friendinfo, v)
    end
  end
  if next(friendNameTab) then
    if uiStyle and 2 <= friendNum then
      friendName = friendNameTab[1] .. "\227\128\129" .. friendNameTab[2]
    else
      friendName = friendNameTab[1]
    end
  end
  print("merci friendNum ", friendNum)
  return friendNum, friendName, friendinfo
end
