local RoomDetailView = Class("RoomDetailView", ClassList.UIBaseView)

function RoomDetailView:Create(param)
  return ClassList.RoomDetailView.new(param)
end

function RoomDetailView:Init(param)
  self.super:Init(param)
  self.def_empty_png = "ui/snap_empty.png"
end

function RoomDetailView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function RoomDetailView:SetThumbnail(thumbUrl, isRecentlyOpen, itemData)
  local mapImgImg = self.widgets.loader_map
  mapImgImg:setURL(mapservice.thumbnailDefaultTexture or "ui/mobile/texture2/bigtex/img_noroom.png")
  if isRecentlyOpen then
    local roomInfo = itemData.roomInfo
    local norRoomShow = roomInfo and roomInfo.create_time and itemData.createTime and tostring(roomInfo.create_time) == tostring(itemData.createTime)
    if not norRoomShow then
      thumbUrl = nil
    end
  end
  local url = thumbUrl
  if url and "string" == type(url) and 0 < #url then
    GetInst("GameHallToolInterface"):DownloadPng(mapImgImg, url)
  elseif itemData and itemData.mapInfo then
    local mapData = itemData.mapInfo
    local thumbType, thumbPath = GetMapThumbnailPath(mapData)
    local data = {
      localType = thumbType == 0,
      path = thumbPath
    }
    if data.localType then
      mapImgImg:setURL(data.path)
    else
      GetInst("GameHallToolInterface"):DownloadPng(mapImgImg, data.path)
    end
  end
end

function RoomDetailView:SetRoomName(name)
  local roomName = ReplaceFilterString(name or "")
  self.widgets.lbl_roomName:setText(roomName)
end

function RoomDetailView:SetHostHead(uin, hostHead)
  HeadCtrl:SetPlayerHeadByUin(self.widgets.loader_head, uin, hostHead.model, hostHead.skinId, hostHead.isHeadAvt)
  self.widgets.loader_headframe:setURL(HeadFrameCtrl:getTexPath(hostHead.iconFrame) or "")
end

function RoomDetailView:SetRoomHostName(name)
  self.widgets.lbl_hostName:setText(ReplaceFilterString(name or ""))
end

function RoomDetailView:SetIsHasKey(hasKey)
  hasKey = hasKey or false
  self.widgets.key:setVisible(hasKey)
end

function RoomDetailView:SetMapPlayingCount(playNum, capNum)
  self.widgets.lbl_playerNum:setText(playNum .. "/" .. capNum)
end

function RoomDetailView:SetMapName(name)
  local destNname = GetInst("GameHallToolInterface"):CutStringByWord(ReplaceFilterString(name), 30)
  self.widgets.rtx_mapName:setText(destNname)
end

function RoomDetailView:RenderTextureLoader(node, url)
  if tolua.isnull(node) then
    return
  end
  node:setURL(self.def_empty_png)
  if "string" == type(url) and 0 < #url then
    GetInst("GameHallToolInterface"):DownloadPng(node, url)
  end
end
