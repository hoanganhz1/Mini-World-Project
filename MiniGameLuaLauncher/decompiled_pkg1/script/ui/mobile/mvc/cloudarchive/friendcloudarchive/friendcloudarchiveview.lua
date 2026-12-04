local FriendCloudArchiveView = Class("FriendCloudArchiveView", ClassList.UIBaseView)

function FriendCloudArchiveView:Create(param)
  return ClassList.FriendCloudArchiveView.new(param)
end

function FriendCloudArchiveView:Init(param)
  self.root:makeFullScreen()
end

function FriendCloudArchiveView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChildByPath("TitleFrame.btn_close")
  self.widgets.title = self.root:getChildByPath("TitleFrame.title1")
  self.widgets.cloudArchiveList = self.root:getChild("CloudArchiveList")
  self.widgets.emptyImage = self.root:getChild("img_EmptyPos")
  self.widgets.emptyLable = self.root:getChild("txt_Empty")
  self.widgets.emptyImage:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
end

function FriendCloudArchiveView:SetFrameLevel(level)
  self.root:SetFrameLevel(level)
end

function FriendCloudArchiveView:UpdateCell(item, idx, dataList, clickFn)
  DebugCloudArchiveLog("FriendCloudArchiveView:UpdateCell", idx)
  local cellData = dataList[idx]
  if not cellData then
    DebugCloudArchiveLog("UpdateCell fail, data is null")
    return
  end
  local mapImg = item:getChild("cover")
  local mapName = item:getChild("mapName")
  local mapDesc = item:getChild("mapDesc")
  local JoinBtn = item:getChild("JoinBtn")
  local JoinBtnImg = JoinBtn:getChild("n0")
  local JoinBtnText = JoinBtn:getChild("n1")
  local PlayerCount = item:getChild("PlayerCount")
  local roomName = cellData.room_name or cellData.origin_name
  mapName:setText(tostring(roomName))
  mapDesc:setText(tostring(cellData.room_memo))
  local countStr = string.format("[color=#0AAA1A]%s[/color]/%s", cellData.player_count or "0", cellData.player_max)
  PlayerCount:setText(countStr)
  JoinBtnText:setText(GetS(55183))
  
  local function clickJoin()
    DebugCloudArchiveLog("cell clickJoin", cellData.room_name)
    if clickFn then
      clickFn(idx, cellData)
    end
  end
  
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListener(JoinBtn, UIEventType_Click, clickJoin)
  JoinBtnImg = tolua.cast(JoinBtnImg, "miniui.GImage")
  if cellData.stat == 1 then
    JoinBtnImg:setGrayed(false)
    JoinBtn:setTouchable(true)
  else
    JoinBtnImg:setGrayed(true)
    JoinBtn:setTouchable(false)
  end
end

function FriendCloudArchiveView:UpdateCellMapImage(item, idx, dataList, imgPath)
  if not tolua.isnull(item) then
    local mapImg = item:getChild("cover")
    mapImg:setIcon(imgPath)
  end
end

function FriendCloudArchiveView:SetArchiveNum(num)
  self.widgets.cloudArchiveList:setNumItems(num)
end

function FriendCloudArchiveView:SetTitle(titleName)
  self.widgets.title:setText(titleName)
end

function FriendCloudArchiveView:ShowEmptyTips(isShow)
  self.widgets.emptyImage:setVisible(isShow)
  self.widgets.emptyLable:setVisible(isShow)
end
