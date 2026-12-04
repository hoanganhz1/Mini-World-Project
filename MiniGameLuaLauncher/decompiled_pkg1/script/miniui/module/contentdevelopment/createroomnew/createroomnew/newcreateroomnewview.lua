local NewCreateRoomNewView = Class("NewCreateRoomNewView", ClassList.UIBaseView)

function NewCreateRoomNewView:Create(param)
  return ClassList.NewCreateRoomNewView.new(param)
end

function NewCreateRoomNewView:Init(param)
  self.img = self.root:getChild("mapImg")
  self.name = self.root:getChild("mapName")
  self.typeText = self.root:getChildByPath("mapType.text")
  self.choice = self.root:getChild("roomChoice")
  local title = self.root:getChild("frameTitle")
  self.cloudCtr = self.root:getController("cloud")
  GetInst("CreateRoomChoiceNew"):InitCallBacks(self.choice, 1302)
  title:setText(GetS(9065))
  self.param = {}
end

function NewCreateRoomNewView:RefreshView(worldDesc, mapInfo)
  if not worldDesc then
    self.name:setText("-")
    self.typeText:setText("-")
    self.img:setURL("ui/snap_empty.png")
    return
  end
  local fromowid = worldDesc.fromowid
  if fromowid == 0 then
    fromowid = worldDesc.worldid
  end
  self.cloudCtr:setSelectedIndex(1)
  local imgPath = string.format("data/w%s/thumb.png_", worldDesc.worldid)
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
  self.name:setText(worldDesc.worldname)
  self.typeText:setText(GetInst("MapKindMgr"):GetKindName(worldDesc.gameLabel))
  self.param.name = worldDesc.worldname
  local noBackAndPassWord = false
  if worldDesc then
    self.widgets.start:setTitle(GetS(3068))
  end
  GetInst("CreateRoomChoiceNew"):InitParam(self.choice, noBackAndPassWord, worldDesc.gameLabel, 1302)
  GetInst("CreateRoomChoiceNew"):SetPersonalCloudMode(self.choice, false)
  local standby1 = ""
  if worldDesc.realowneruin == AccountManager:getUin() then
    standby1 = "1"
  else
    standby1 = "2"
  end
  standby1 = standby1 .. "1"
  standby1 = standby1 .. tostring(worldDesc.worldtype)
  standReportEvent(1302, "ROOM_SETTINGS", "GameStart", "view", {
    cid = owid,
    standby1 = standby1,
    alg_inter = self.define.appendReportInfo and self.define.appendReportInfo.alg_inter
  })
end

function NewCreateRoomNewView:GetParam()
  return GetInst("CreateRoomChoiceNew"):OrginizationParam(self.choice, self.param)
end
