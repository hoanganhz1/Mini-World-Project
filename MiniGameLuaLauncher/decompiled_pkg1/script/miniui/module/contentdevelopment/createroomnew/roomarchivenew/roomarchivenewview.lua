local RoomArchiveNewView = Class("RoomArchiveNewView", ClassList.UIBaseView)

function RoomArchiveNewView:Create(param)
  return ClassList.RoomArchiveNewView.new(param)
end

function RoomArchiveNewView:Init(param)
end

function RoomArchiveNewView:InitList()
  self.archive = self.root:getChild("archivelist")
  self.archiveList = self.widgets.archivelistArchiveList
  self.archiveList:setVirtual()
  self.listTabControl = self.archive:getController("c2")
  self.errorFrameControl = self.archive:getController("c3")
  self.listEmpty = self.archive:getController("c1")
  self.widgets.archivelistTab1:setCustomData(1)
  self.widgets.archivelistTab2:setCustomData(2)
  self.widgets.archivelistTab3:setCustomData(3)
  local title = self.root:getChild("frameTitle")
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

function RoomArchiveNewView:RefreshList()
end

function RoomArchiveNewView:RefreshMap(obj, data, idx)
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
  standReportEvent(self.define.sceneId, self.define.ReportMap[curPage], "SmallMapCard", "view", {
    cid = worldid,
    slot = idx + 1
  })
  local imgPath
  data = data.thumbData
  imgPath = string.format("data/w%s/thumb.png_", worldid)
  if gFunc_isStdioFileExist(imgPath) then
    img:setURL(imgPath)
  else
    img:setURL("ui/snap_empty.png")
  end
  name:setText(data.name or "-")
  typeText:setText(GetInst("MapKindMgr"):GetKindName(data.label))
  local timeCon = obj:getController("timeCon")
  local typeCon = obj:getController("typeCon")
  local cloudtype = obj:getController("cloudtype")
  local fromowid = data.fromowid
  cloudtype:setSelectedIndex(1)
  if not data.canOnline then
    typeCon:setSelectedIndex(1)
  else
    typeCon:setSelectedIndex(0)
  end
  if curPage == self.define.mapType.My then
    local timeText = obj:getChild("loginTime")
    timeCon:setSelectedIndex(0)
    local timeString = GetInst("lobbyInterface"):GetLoginString(data.lastLogin)
    timeText:setText(timeString)
  else
    timeCon:setSelectedIndex(1)
  end
end

function RoomArchiveNewView:GetCurPage()
  if not self.listTabControl or tolua.isnull(self.listTabControl) then
    return 0
  end
  return self.listTabControl:getSelectedIndex() + 1
end

function RoomArchiveNewView:SetCurPage(index, num)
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

function RoomArchiveNewView:RefreshBt(fromid, personalCloudMode)
  self:SetRunGameBtnPersonalMode(personalCloudMode)
  if personalCloudMode then
    local stageCon = self.runGameBt:getController("stageCon")
    local runType = self.runGameBt:getController("runType")
    stageCon:setSelectedIndex(4)
    runType:setSelectedIndex(1)
  else
    local reportParam = {
      sid = 13,
      cid = "CREAT_ROOM_CONTAINER"
    }
    GetInst("lobbyInterface"):RefreshDownloadButton(self.runGameBt, fromid, true, reportParam)
  end
end

function RoomArchiveNewView:SetRunGameBtnPersonalMode(value)
  local customData = self.runGameBt:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  customData.PersonalMode = value and true or false
  self.runGameBt:setCustomData(customData)
end

function RoomArchiveNewView:GetRunGameBtnPersonalMode(value)
  local customData = self.runGameBt:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  return customData.PersonalMode
end

function RoomArchiveNewView:ShowOrHideBt(show)
  local con = self.root:getController("runBtState")
  if show then
    con:setSelectedIndex(0)
  else
    con:setSelectedIndex(1)
  end
end

function RoomArchiveNewView:ShowErrorFrame()
  self.errorFrameControl:setSelectedIndex(1)
end

function RoomArchiveNewView:ResetErrorFrame()
  self.errorFrameControl:setSelectedIndex(0)
end

function RoomArchiveNewView:IsWork()
  return not tolua.isnull(self.root)
end
