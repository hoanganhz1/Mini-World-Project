local NewCreateRoomView = Class("NewCreateRoomView", ClassList.UIBaseView)

function NewCreateRoomView:Create(param)
  return ClassList.NewCreateRoomView.new(param)
end

function NewCreateRoomView:Init(param)
  self.img = self.root:getChild("mapImg")
  self.name = self.root:getChild("mapName")
  self.typeText = self.root:getChildByPath("mapType.text")
  self.choice = self.root:getChild("roomChoice")
  local title = self.root:getChildByPath("frame.title.title")
  GetInst("CreateRoomChoice"):InitCallBacks(self.choice, self.define.sceneid)
  title:setText(GetS(9065))
  title = self.root:getChildByPath("start.title")
  title:setText(GetS(3068))
  self.param = {}
end

function NewCreateRoomView:RefreshView(worldDesc, mapInfo)
  if not worldDesc and not mapInfo then
    self.name:setText("-")
    self.typeText:setText("-")
    self.img:setURL("ui/snap_empty.png")
    return
  end
  local owid
  if worldDesc then
    owid = worldDesc.worldid
  elseif mapInfo then
    owid = mapInfo.owid
  end
  local imgPath = string.format("data/w%s/thumb.png_", owid)
  if gFunc_isStdioFileExist(imgPath) then
    self.img:setURL(imgPath)
  elseif mapInfo then
    self.img:setURL(mapservice.thumbnailDefaultTexture)
    
    local function callback(status, errcode, filepath, userdata)
      if GetInst("MiniUIManager"):GetUI("NewCreateRoomAutoGen") then
        if status == NewMiniWorksServiceDownloadStatus.breakLaw or status == NewMiniWorksServiceDownloadStatus.ban then
          self.img:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
        elseif status == NewMiniWorksServiceDownloadStatus.downloadSucess then
          self.img:setURL(filepath)
        end
      end
    end
    
    GetInst("NewMiniWorksService"):GetMapThumbnail(mapInfo, nil, callback)
  else
    self.img:setURL(mapservice.thumbnailDefaultTexture)
  end
  local gameLabel = 0
  local worldType = 0
  if worldDesc then
    self.name:setText(worldDesc.worldname)
    gameLabel = worldDesc.gameLabel
    if worldDesc.gameLabel == 0 then
      local owid
      if worldDesc.realowneruin == worldDesc.owneruin and worldDesc.realowneruin ~= nil then
        owid = worldDesc.worldid
      else
        owid = worldDesc.fromowid
      end
      local localMapInfo = AccountManager:findWorldDesc(owid)
      gameLabel = localMapInfo.gameLabel
      if gameLabel == 0 then
        gameLabel = GetLabel2Owtype(localMapInfo.worldtype)
      end
      self.typeText:setText(lobbyGetLabelString(gameLabel))
    else
      self.typeText:setText(lobbyGetLabelString(worldDesc.gameLabel))
    end
    self.param.name = worldDesc.worldname
    worldType = worldDesc.worldtype
  elseif mapInfo then
    self.name:setText(mapInfo.name)
    gameLabel = mapInfo.label
    self.typeText:setText(lobbyGetLabelString(gameLabel))
    worldType = mapInfo.worldtype
    self.param.name = mapInfo.name
  end
  local noBackAndPassWord = false
  if not ClientCurGame:isInGame() then
    local openFrom = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList")
    if IsUIFrameShown("lobbyMapArchiveList") then
      if openFrom and not openFrom:isMyMapList() then
        noBackAndPassWord = IsCreateCloudRoom(gameLabel)
      end
    else
      noBackAndPassWord = IsCreateCloudRoom(gameLabel)
    end
  end
  GetInst("CreateRoomChoice"):InitParam(self.choice, noBackAndPassWord)
  local standby1 = ""
  if worldDesc and worldDesc.realowneruin == AccountManager:getUin() then
    standby1 = "1"
  else
    standby1 = "2"
  end
  standby1 = standby1 .. "1"
  standby1 = standby1 .. tostring(worldType)
  standReportEvent(self.define.sceneid, "ROOM_SETTINGS", "GameStart", "view", {cid = owid, standby1 = standby1})
end

function NewCreateRoomView:GetParam()
  return GetInst("CreateRoomChoice"):OrginizationParam(self.choice, self.param)
end
