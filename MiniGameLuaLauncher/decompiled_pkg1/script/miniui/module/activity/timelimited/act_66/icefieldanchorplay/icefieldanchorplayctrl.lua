local IceFieldAnchorPlayCtrl = Class("IceFieldAnchorPlayCtrl", ClassList.UIBaseCtrl)

function IceFieldAnchorPlayCtrl:Create(param)
  return ClassList.IceFieldAnchorPlayCtrl.new(param)
end

function IceFieldAnchorPlayCtrl:Init(param)
  self.super:Init(param)
end

function IceFieldAnchorPlayCtrl:Start()
  self.super:Start()
  self.view:InitView()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root:getChild("click"), UIEventType_Click, function(obj, context)
    self.view:RefreshListSelect(-1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root:getChild("click"), UIEventType_TouchBegin, function(obj, context)
    self.view:RefreshListSelect(-1)
  end)
end

function IceFieldAnchorPlayCtrl:Refresh()
  self.super:Refresh()
  standReportEvent("9837", "ICE_SHEET_ADVENTURE_WITH_LIVE_STREAMER", "-", "view")
  self.view.root:getController("c2"):setSelectedIndex(0)
  self:RefreshList()
end

function IceFieldAnchorPlayCtrl:CheckRoomIsOpen(roomInfo)
  local lefttime = roomInfo.expire_time - getServerTime()
  local roomuin, roomid = getRoomUinAndRoomID(roomInfo._k_)
  if roomInfo.stat == 0 then
    if lefttime <= 0 then
      if roomuin ~= AccountManager:getUin() then
        return false
      else
        return false
      end
    else
      return false
    end
  end
  return true
end

function IceFieldAnchorPlayCtrl:RefreshList()
  self.view.widgets.list_anchor:setNumItems(0)
  threadpool:work(function()
    local fliterList = {}
    local anchorList = GetInst("IceFieldHomePageInterface"):GetAnchorList()
    if anchorList then
      for i, v in pairs(anchorList) do
        local roomUin, rid = getRoomUinAndRoomID(v.id)
        if roomUin and rid then
          local roomlist, loginSuc = GetInst("RoomService"):ReqRoomListByUinSync(roomUin, rid, true, {connect_mode = "any"})
          if loginSuc and roomlist and 0 < #roomlist then
            local r = roomlist[1]
            if self:CheckRoomIsOpen(r) then
              table.insert(fliterList, {
                cfgs = table.clone(v),
                room = r
              })
            end
          end
        end
      end
    end
    fliterList = self.model:SetAnchorList(fliterList)
    self.view.widgets.list_anchor:setNumItems(#fliterList)
    if 0 < #fliterList then
      self.view:RefreshBigImg(fliterList[1])
    end
    local paramStr = ""
    for i, anchor in pairs(fliterList) do
      local roomDesc = anchor.room
      local owneruin
      if roomDesc._k_ then
        local ruin, rid = getRoomUinAndRoomID(roomDesc._k_)
        owneruin = ruin
      end
      if i ~= #fliterList then
        paramStr = paramStr .. tostring(owneruin) .. "_"
      else
        paramStr = paramStr .. tostring(owneruin)
      end
    end
    standReportEvent("9837", "ICE_SHEET_ADVENTURE_WITH_LIVE_STREAMER", "StreamerMap", "view", {standby1 = paramStr})
  end)
  return {}
end

function IceFieldAnchorPlayCtrl:List_anchorItemRenderer(comp, idx, obj)
  local fliterList = self.model:GetAnchorList()
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local click = item:getChild("click")
  local btn_join = item:getChild("btn_join")
  local roomDesc = fliterList[idx].room
  self.view:List_anchorItemRenderer(comp, idx, obj, fliterList[idx])
  if click.eventKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(click, click.eventKey)
    click.eventKey = nil
  end
  click.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(click, UIEventType_Click, function(obj, context)
    self.view:RefreshListSelect(idx)
  end)
  if btn_join.eventKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn_join, btn_join.eventKey)
    btn_join.eventKey = nil
  end
  btn_join.eventKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn_join, UIEventType_Click, function(obj, context)
    local suc = GetInst("RoomService"):EnterRoomByDesc(0, false, roomDesc)
    if suc then
      GetInst("IceFieldHomePageData"):SetEnterMapFrom(4)
    end
    local owneruin
    if roomDesc._k_ then
      local ruin, rid = getRoomUinAndRoomID(roomDesc._k_)
      owneruin = ruin
    end
    local paramStr = tostring(owneruin)
    standReportEvent("9837", "ICE_SHEET_ADVENTURE_WITH_LIVE_STREAMER", "JoinIn", "click", {standby1 = paramStr})
  end)
end

function IceFieldAnchorPlayCtrl:Reset()
  self.super:Reset()
end

function IceFieldAnchorPlayCtrl:Remove()
  self.super:Reset()
end

function IceFieldAnchorPlayCtrl:FGUIHandleEvent(eventName)
end

function IceFieldAnchorPlayCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("IceFieldAnchorPlayAutoGen")
end
