local RecentlyPlayedView = Class("RecentlyPlayedView", ClassList.UIBaseView)

function RecentlyPlayedView:Create(param)
  return ClassList.RecentlyPlayedView.new(param)
end

function RecentlyPlayedView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function RecentlyPlayedView:InitView()
  self.root:getChildByPath("bg"):setURL("ui/mobile/texture0/bigtex/minilobby.png")
  local screenEdgeOffset = (UIFrameMgr:GetScreenEdge() or 0) - 10
  if 0 < screenEdgeOffset then
    self.widgets.edge_obj:setWidth(screenEdgeOffset)
  else
    self.widgets.edge_obj:setWidth(0)
  end
  self.widgets.mapList:setVirtual()
  self.widgets.mapList:setNumItems(0)
end

function RecentlyPlayedView:RenderListItem(itemIdx, itemObj, itemData, pageMode)
  self:SetMapInfo(itemObj, itemData, pageMode)
  self:SetMapImg(itemObj, itemData)
end

function RecentlyPlayedView:SetMapInfo(itemObj, itemData, pageMode)
  local hostNameHead = itemObj:getChild("hostHead")
  local hostNameLbl = itemObj:getChild("hostName")
  local signKey = itemObj:getChild("signKey")
  local playerNumLbl = itemObj:getChild("playerNum")
  local roomTypeCtr = itemObj:getController("roomType")
  local mapType = itemObj:getChild("mapType")
  local mapNameLbl = itemObj:getChild("map_name")
  local mapTagLbl = itemObj:getChild("tag_name")
  local playTimeLbl = itemObj:getChild("play_time")
  local recentGroup = itemObj:getChild("group_recent")
  local collectGroup = itemObj:getChild("group_often")
  local btn_join = itemObj:getChild("btn_join")
  recentGroup:setVisible(true)
  collectGroup:setVisible(false)
  mapTagLbl:setText("")
  mapNameLbl:setText("")
  playTimeLbl:setText("")
  hostNameLbl:setText("")
  playerNumLbl:setText("")
  hostNameHead:setVisible(false)
  playerNumLbl:setVisible(false)
  signKey:setVisible(false)
  mapType:setVisible(false)
  if itemData then
    local mapInfo = itemData.mapInfo
    local roomInfo = itemData.roomInfo
    local isLittleGameType = itemData.casual_flag == 1
    local nameText = itemData.name
    if isLittleGameType then
      nameText = mapInfo and mapInfo.name
    end
    if not nameText or nameText == "" then
      nameText = "*****"
    end
    mapNameLbl:setText(GetInst("GameHallToolInterface"):CutStringByWord(nameText, 12))
    if isLittleGameType and mapInfo then
      self:SetRoomTag(mapTagLbl, mapInfo)
      mapType:setVisible(true)
    end
    self:SetPlayTimeLbl(playTimeLbl, itemData.time)
    local authorName = itemData.extinfo and itemData.extinfo.hostName
    if isLittleGameType then
      authorName = mapInfo and mapInfo.author_name or ""
    elseif not authorName or authorName == "" then
      authorName = roomInfo and roomInfo.nick_name
    end
    if not authorName or authorName == "" then
      authorName = "*****"
    end
    hostNameLbl:setText(GetInst("GameHallToolInterface"):CutStringByWord(DefMgr:filterString(authorName or ""), 9))
    local headIconObj1 = hostNameHead:getChild("m2_headIcon1")
    local headIconObj = hostNameHead:getChild("m2_headIcon")
    local headFrameObj = hostNameHead:getChild("m2_headFrame")
    headIconObj1:setURL("ui/roleicons/2.png")
    if isLittleGameType then
      if mapInfo then
        MapDescShareSetIcoAndFrame(headIconObj, headFrameObj, mapInfo)
        hostNameHead:setVisible(true)
      end
    else
      local headInfo
      if roomInfo then
        headInfo = {
          hostUin = roomInfo.uin,
          model = roomInfo.uicon or 1,
          isHeadAvt = roomInfo.has_avatar,
          iconFrame = roomInfo.uicon_box or 1,
          skinId = nil
        }
      else
        headInfo = itemData.extinfo and itemData.extinfo.headInfo
      end
      if headInfo then
        local uin = tonumber(headInfo.hostUin)
        HeadCtrl:SetPlayerHeadIcoByUin(headIconObj, uin, headInfo.model, headInfo.skinId or 0, headInfo.isHeadAvt)
        headFrameObj:setURL(HeadFrameCtrl:getTexPath(headInfo.iconFrame) or "")
        hostNameHead:setVisible(true)
      end
    end
    if not isLittleGameType and itemData.gtype == 2 and roomInfo then
      signKey:setVisible(roomInfo.has_password == 1)
    end
    if not isLittleGameType then
      local num = roomInfo and roomInfo.player_num or 0
      playerNumLbl:setText(string.format("%d/%d", num, itemData.player_count))
      playerNumLbl:setVisible(true)
    end
    roomTypeCtr:setSelectedIndex(0)
    if not isLittleGameType then
      roomTypeCtr:setSelectedIndex(itemData.gtype)
    end
  end
end

function RecentlyPlayedView:SetMapImg(itemObj, itemData)
  local mapImgImg = itemObj:getChild("map_img")
  mapImgImg:setURL(mapservice.thumbnailDefaultTexture or "ui/mobile/texture2/bigtex/img_noroom.png")
  if itemData.mapInfo then
    local mapData = itemData.mapInfo
    local thumbType, thumbPath = GetMapThumbnailPath(mapData)
    local data = {
      localType = thumbType == 0,
      path = thumbPath
    }
    if data.localType then
      mapImgImg:setURL(data.path)
      local url = roomInfo and roomInfo.thumbnail
      if url and "string" == type(url) and 0 < #url and itemData.gtype == 2 then
        GetInst("GameHallToolInterface"):DownloadPng(mapImgImg, url)
      end
    else
      GetInst("GameHallToolInterface"):DownloadPng(mapImgImg, data.path)
    end
  end
end

function RecentlyPlayedView:SetRoomTag(mapTagLbl, mapData)
  if not mapData then
    return
  end
  GetInst("MapKindMgr"):ShowKind(mapData.label, 1, 1, nil, mapTagLbl, nil, nil)
end

function RecentlyPlayedView:SetPlayTimeLbl(playTimeLbl, lastPlayTime)
  local logintime = lastPlayTime or 0
  local textStr = ""
  if logintime == 0 then
    textStr = ""
  else
    local nowTime = os.time()
    local diffTime = nowTime - logintime
    if 86400 <= diffTime then
      local day = math.floor(diffTime / 86400)
      if day == 1 then
        textStr = GetS(28921)
      elseif 1 < day and day <= 7 then
        textStr = GetS(28922, tostring(day))
      else
        textStr = GetS(28923)
      end
    elseif diffTime < 3600 then
      textStr = GetS(28924)
    elseif diffTime < 86400 then
      local nowYMD = os.date("%Y%m%d", nowTime)
      local logYMD = os.date("%Y%m%d", logintime)
      if nowYMD == logYMD then
        textStr = GetS(28925)
      else
        textStr = GetS(28921)
      end
    end
  end
  playTimeLbl:setText(textStr)
end

function RecentlyPlayedView:SetPageMode(pageMode, hnum)
  self.widgets.recentBtn:setSelected(self.define.page_mode.recently == pageMode)
  self.widgets.serverBtn:setSelected(self.define.page_mode.server == pageMode)
  self.widgets.gameBtn:setSelected(self.define.page_mode.littleGame == pageMode)
  self.widgets.noMapUI:setVisible(false)
  self.widgets.mapList:setVisible(false)
  self.widgets.noMapTitle:setText(GetS(28926))
  self:JumpToTop(self.widgets.mapList)
  if hnum then
    if hnum <= 0 then
      self.widgets.noMapUI:setVisible(true)
    else
      self.widgets.mapList:setVisible(true)
    end
    self.widgets.mapList:setNumItems(math.max(hnum, 0))
  end
end

function RecentlyPlayedView:JumpToTop(listObj)
  local plane = listObj:getScrollPane()
  plane:setPosY(plane:getPosY() - 1)
  plane:scrollToView({
    x = 0,
    y = 0,
    width = 0,
    height = 0
  }, true, true)
end
