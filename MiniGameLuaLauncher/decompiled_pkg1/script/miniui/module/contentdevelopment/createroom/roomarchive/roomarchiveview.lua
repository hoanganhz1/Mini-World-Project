local RoomArchiveView = Class("RoomArchiveView", ClassList.UIBaseView)

function RoomArchiveView:Create(param)
  return ClassList.RoomArchiveView.new(param)
end

function RoomArchiveView:Init(param)
end

function RoomArchiveView:InitList()
  self.archive = self.root:getChild("archivelist")
  self.archiveList = self.widgets.archivelistArchiveList
  self.archiveList:setVirtual()
  self.listTabControl = self.archive:getController("c2")
  self.errorFrameControl = self.archive:getController("c3")
  self.listEmpty = self.archive:getController("c1")
  self.widgets.archivelistTab1:setCustomData(1)
  self.widgets.archivelistTab2:setCustomData(2)
  self.widgets.archivelistTab3:setCustomData(3)
  local title = self.root:getChildByPath("frame.title.title")
  title:setText(GetS(9065))
  self.roomChoice = self.root:getChild("roomChoice")
  self.runGameBt = self.root:getChild("downloadBt")
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local width = scence:getWidth()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(5000)
  self.root:center(true)
  self.root:addRelation(scence, Size_RelationType)
  self.root:addRelation(scence, Left_Left_RelationType)
  self.root:addRelation(scence, Top_Top_RelationType)
end

function RoomArchiveView:RefreshList()
end

function RoomArchiveView:RefreshMap(obj, data, idx)
  local name = obj:getChild("name")
  local img = obj:getChild("img")
  local typeText = obj:getChildByPath("type.text")
  if not data then
    name:setText("-")
    typeText:setText("-")
    img:setURL("ui/snap_empty.png")
    return
  end
  local worldid = data.worldid
  local curPage = self:GetCurPage()
  standReportEvent(13, self.define.ReportMap[curPage], "SmallMapCard", "view", {
    cid = worldid,
    slot = idx + 1
  })
  local imgPath
  data = data.thumbData
  if curPage == self.define.mapType.History then
    local worldInfo = AccountManager:findWorldDesc(worldid)
    if worldInfo then
      imgPath = string.format("data/w%s/thumb.png_", worldInfo.worldid)
      if gFunc_isStdioFileExist(imgPath) then
        img:setURL(imgPath)
      else
        img:setURL("ui/snap_empty.png")
      end
    else
      img:setURL("ui/snap_empty.png")
    end
  else
    imgPath = string.format("data/w%s/thumb.png_", worldid)
    if data.have and gFunc_isStdioFileExist(imgPath) then
      img:setURL(imgPath)
    else
      img:setURL("ui/snap_empty.png")
    end
  end
  name:setText(data.name or "-")
  typeText:setText(GetInst("MapKindMgr"):GetKindName(data.label))
  local timeCon = obj:getController("timeCon")
  local typeCon = obj:getController("typeCon")
  if curPage == self.define.mapType.My then
    local timeText = obj:getChild("loginTime")
    timeCon:setSelectedIndex(0)
    local timeString = GetInst("lobbyInterface"):GetLoginString(data.lastLogin)
    timeText:setText(timeString)
    if not data.canOnline then
      typeCon:setSelectedIndex(1)
    else
      typeCon:setSelectedIndex(0)
    end
  else
    timeCon:setSelectedIndex(1)
    typeCon:setSelectedIndex(0)
  end
end

function RoomArchiveView:GetCurPage()
  if not self.listTabControl then
    return 0
  end
  return self.listTabControl:getSelectedIndex() + 1
end

function RoomArchiveView:SetCurPage(index, num)
  if self.listTabControl then
    self.listTabControl:setSelectedIndex(index - 1)
    if num <= 0 then
      self.listEmpty:setSelectedIndex(1)
      self:ShowOrHideBt(false)
      return
    end
    self:ShowOrHideBt(true)
    self.listEmpty:setSelectedIndex(0)
    self.archiveList:setNumItems(num)
    self.archiveList:setSelectedIndex(0)
  end
end

function RoomArchiveView:RefreshBt(fromid)
  GetInst("lobbyInterface"):RefreshDownloadButton(self.runGameBt, fromid, true, {
    sid = 13,
    cid = "CREAT_ROOM_CONTAINER"
  })
end

function RoomArchiveView:ShowOrHideBt(show)
  local con = self.root:getController("runBtState")
  if show then
    con:setSelectedIndex(0)
  else
    con:setSelectedIndex(1)
  end
end

function RoomArchiveView:ShowErrorFrame()
  self.errorFrameControl:setSelectedIndex(1)
end

function RoomArchiveView:ResetErrorFrame()
  self.errorFrameControl:setSelectedIndex(0)
end

function RoomArchiveView:IsWork()
  return not tolua.isnull(self.root)
end
