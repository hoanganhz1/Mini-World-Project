local MapUploadDetailsView = Class("MapUploadDetailsView", ClassList.UIBaseView)

function MapUploadDetailsView:Create(param)
  return ClassList.MapUploadDetailsView.new(param)
end

function MapUploadDetailsView:Init(param)
  self.root:SetFrameLevel(2001)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.preIndex = 0
  self.curIndex = 0
  self.pages = {}
  self.idxCacheByOwid = {}
  self.mapLabelText = {
    427,
    418,
    419,
    420,
    421,
    422,
    423,
    3027,
    7570
  }
end

function MapUploadDetailsView:InitUI()
  self.widgets.tabList:setNumItems(#self.define.TAB_CLASSIFY)
  for idx, data in ipairs(self.define.TAB_CLASSIFY) do
    local tabBtn = self.widgets.tabList:getChildAt(idx - 1)
    tabBtn:setText(GetS(data.titleId))
    local mapObject = UIPackage:createObject("newMapUpload", "map_list")
    self.root:addChild(mapObject)
    mapObject:addRelation(self.widgets.tabList, Left_Left_RelationType)
    mapObject:addRelation(self.widgets.tabList, Top_Bottom_RelationType)
    mapObject:setPosition(self.widgets.tabList:getX() - 4, self.widgets.tabList:getY() + 60)
    mapObject:setVisible(false)
    local mapList = mapObject:getChild("list")
    mapList:getScrollPane():setMouseWheelEnabled(true)
    self.pages[idx] = {}
    self.pages[idx].tabBtn = tabBtn
    self.pages[idx].mapObj = mapObject
    self.pages[idx].mapList = mapList
  end
  self.root:getChildByPath("frame.bg"):setURL("ui/mobile/texture0/bigtex/minilobby.png")
  local offset = UIFrameMgr:GetScreenEdge()
  if 0 < offset then
    local sWidth = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode():getWidth()
    self.root:getChildByPath("frame.img_bg"):setWidth(sWidth - offset * 2)
  end
  self.widgets.noMapUI:getChild("img"):setURL("ui/mobile/texture2/bigtex/img_noreview.png")
  self:InitStatusUI()
end

function MapUploadDetailsView:InitStatusUI()
  local statusNode = self.widgets.statusUI
  statusNode:SetFrameLevel(2002)
  self:HideStatusUI()
  local textCfg = {
    {
      GetS(32058),
      GetS(32063)
    },
    {
      GetS(32059),
      GetS(32065)
    },
    {
      GetS(32060),
      GetS(32064)
    },
    {
      GetS(32061),
      GetS(32066)
    },
    {
      GetS(32062),
      GetS(32067)
    }
  }
  statusNode:getChildByPath("statusInfo.m2_name"):setText(GetS(32057))
  for i = 1, 5 do
    local text = string.gsub(string.sub(textCfg[i][1], 9), "#n", "")
    statusNode:getChildByPath(string.format("statusInfo.m2_item%sTx1", i)):setText(text)
    statusNode:getChildByPath(string.format("statusInfo.m2_item%sTx2", i)):setText(textCfg[i][2])
  end
end

function MapUploadDetailsView:ShowNoMapUI(ctrollerIdx)
  self.widgets.noMapUI:getController("nomap_ctroller"):setSelectedIndex(ctrollerIdx - 1)
  self.widgets.noMapUI:setVisible(true)
end

function MapUploadDetailsView:HideNoMapUI()
  self.widgets.noMapUI:setVisible(false)
end

function MapUploadDetailsView:ShowStatusUI()
  self.widgets.statusUI:setVisible(true)
end

function MapUploadDetailsView:HideStatusUI()
  self.widgets.statusUI:setVisible(false)
end

function MapUploadDetailsView:ShowPage(index)
  if self.preIndex ~= self.curIndex then
    self.preIndex = self.curIndex
  end
  self.curIndex = index
  if self.preIndex ~= 0 then
    self.pages[self.preIndex].mapObj:setVisible(false)
  end
  if not self.pages[index].mapObj:isVisible() then
    self.pages[index].mapObj:setVisible(true)
  end
end

function MapUploadDetailsView:GetCurPageIdx()
  return self.curIndex
end

function MapUploadDetailsView:RenderListItem(pageIdx, itemIdx, itemObj, mapInfo, callback)
  if not self.idxCacheByOwid[pageIdx] then
    self.idxCacheByOwid[pageIdx] = {}
  end
  local owid = mapInfo.worldid
  self.idxCacheByOwid[pageIdx][owid] = {itemIdx, mapInfo}
  local mapDesc = AccountManager:findWorldDesc(owid)
  self:SetMapImg(itemIdx, itemObj, mapInfo)
  self:SetMapInfo(itemIdx, itemObj, mapInfo, mapDesc)
  self:SetStatus(pageIdx, itemIdx, itemObj, mapInfo, mapDesc, callback)
end

function MapUploadDetailsView:RefreshProcess(pageIdx, owid, fromowid, callback)
  local list = self.pages[pageIdx].mapList
  local itemData = self.idxCacheByOwid[pageIdx][owid]
  local itemIdx = itemData[1]
  if itemIdx then
    local itemObj = list:getChildAt(itemIdx - 1)
    if itemObj then
      local mapDesc = AccountManager:findWorldDesc(owid)
      self:SetProcess(pageIdx, itemIdx, itemObj, itemData[2], mapDesc, itemData[3], callback)
    end
  end
end

function MapUploadDetailsView:SetMapInfo(itemIdx, itemObj, mapInfo, mapDesc)
  local mapTagLbl = itemObj:getChild("tag_name")
  local mapNameLbl = itemObj:getChild("map_name")
  local mapSizeLbl = itemObj:getChild("map_size")
  local createTimeLbl = itemObj:getChild("create_time")
  local loginTimeLbl = itemObj:getChild("login_time")
  if mapInfo and mapDesc then
    local lableType = GetLabel2Owtype(mapDesc.worldtype)
    local typeStr = GetS(self.mapLabelText[lableType])
    local mapowneruin = mapDesc.owneruin
    local maprealowneruin = mapDesc.realowneruin
    if mapowneruin == maprealowneruin then
      if mapDesc.worldtype == 4 then
        typeStr = GetS(3807)
      elseif mapDesc.worldtype == 5 then
        typeStr = GetS(3806)
      end
    end
    mapTagLbl:setText(typeStr)
    mapNameLbl:setText(mapDesc.worldname)
    local worldid = mapInfo.worldid
    local openpushtype = mapDesc.openpushtype
    local mapFileSize = mapDesc.fileSize or -1
    if openpushtype < 3 then
      mapFileSize = OWorldUtils:getMapSize(worldid)
    end
    if mapFileSize == 0 then
      mapSizeLbl:setText("")
    elseif 0 < mapFileSize then
      mapSizeLbl:setText(string.format("%0.2f", mapFileSize / 1048576) .. "M")
    end
    if mapDesc.createtime and 0 < mapDesc.createtime then
      createTimeLbl:setText(TimerApi.getLocalTime("%Y-%m-%d", mapDesc.createtime) .. GetS(1062))
    else
      createTimeLbl:setText("")
    end
    if mapDesc.logintime == 0 then
      loginTimeLbl:setText(GetS(512))
    else
      local curTime = os.time()
      local times = math.floor(mapDesc.logintime / 86400) * 86400
      if 86400 <= curTime - times then
        if GetApartDay(curTime, times) == 1 then
          loginTimeLbl:setText(GetS(513) .. GetS(516))
        else
          loginTimeLbl:setText(GetApartDay(curTime, times) .. GetS(514) .. GetS(516))
        end
      else
        loginTimeLbl:setText(os.date("%H", mapDesc.logintime) .. ":" .. os.date("%M", mapDesc.logintime) .. GetS(516))
      end
    end
  else
    mapTagLbl:setText("-")
    mapNameLbl:setText("-")
    mapSizeLbl:setText("-")
    createTimeLbl:setText("-")
    loginTimeLbl:setText("-")
  end
end

function MapUploadDetailsView:SetMapImg(itemIdx, itemObj, mapInfo)
  local mapImgImg = itemObj:getChild("map_img")
  local imgPath = string.format("data/w%s/thumb.png_", mapInfo.worldid)
  if gFunc_isStdioFileExist(imgPath) then
    mapImgImg:setURL(imgPath)
  else
    mapImgImg:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
  end
end

function MapUploadDetailsView:SetStatus(pageIdx, itemIdx, itemObj, mapInfo, mapDesc, callback)
  local worldDesc = mapDesc
  local worldid = mapInfo.worldid
  local worldtype = worldDesc.worldtype
  local worldname = worldDesc.worldname
  local multilangname = worldDesc.multilangname
  local mapowneruin = worldDesc.owneruin
  local maprealowneruin = worldDesc.realowneruin
  local translate_currentlang = worldDesc.translate_currentlang
  local opencode = worldDesc.OpenCode
  local cloudserverid = worldDesc.cloudServerID
  local fromowid = worldDesc.fromowid
  local worldopen = worldDesc.open
  local openpushtype = worldDesc.openpushtype
  local gamelabel = worldDesc.gameLabel
  local opensvr = worldDesc.OpenSvr
  local mapFileSize = worldDesc.fileSize
  local env_ = get_game_env()
  local recently_openworldid = 0
  if AccountManager:getMyWorldList().getRecentlyOpenedWorldId then
    recently_openworldid = AccountManager:getMyWorldList():getRecentlyOpenedWorldId()
  end
  local isDownLoadMap = maprealowneruin ~= 0 and maprealowneruin ~= 1 and mapowneruin ~= maprealowneruin
  local isRecordMap = worldtype == 9
  local colorController = itemObj:getController("lblcolor_controller")
  local statusLbl = itemObj:getChild("status_lbl")
  local tagStatusIdx
  local tagStatusText = ""
  local tagStatusEnum = MapStatusEnum.UNUPLOAD
  statusLbl:setText(tagStatusText)
  itemObj:getController("button_controller"):setSelectedIndex(0)
  if not isDownLoadMap then
    if 0 < worldopen then
      if worldopen == 1 then
        tagStatusText = GetS(25807)
        tagStatusEnum = MapStatusEnum.UPLOADED
        tagStatusIdx = 0
      elseif worldopen == 2 then
        tagStatusText = GetS(13208)
        tagStatusEnum = MapStatusEnum.SAVED
        tagStatusIdx = 1
      end
    end
    local checkid = fromowid
    if checkid == 0 then
      checkid = worldid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkid)
    local mapAppealStatus = MapAppealStatus(checkid)
    if worldopen ~= 0 then
      if mapIsBreakLaw == 2 then
        tagStatusText = GetS(32042)
        tagStatusEnum = MapStatusEnum.BAN
        tagStatusIdx = 2
      elseif opensvr == 4 or opensvr == 14 then
        tagStatusText = GetS(16266)
        tagStatusEnum = MapStatusEnum.APPEAL
        tagStatusIdx = 3
      end
    end
    if env_ < 10 and worldopen == 1 and not isDownLoadMap and opensvr == 2 then
      tagStatusText = GetS(25811)
      tagStatusEnum = MapStatusEnum.CANMODIFY
      tagStatusIdx = 4
    end
    if not (not (env_ < 10) or worldopen ~= 1 or isDownLoadMap) and opensvr == 9 or worldopen ~= 0 and (mapIsBreakLaw == 1 or mapAppealStatus == 0) then
      tagStatusText = GetS(10656)
      tagStatusEnum = MapStatusEnum.RE_EXAMINE
      tagStatusIdx = 5
    end
    if env_ < 10 and worldopen == 1 and not isDownLoadMap and opensvr == 0 then
      tagStatusText = GetS(20309)
      tagStatusEnum = MapStatusEnum.REVIEW
      tagStatusIdx = 6
    end
    if tagStatusIdx == 2 or tagStatusIdx == 3 or tagStatusIdx == 5 or tagStatusIdx == 6 then
      colorController:setSelectedIndex(tagStatusIdx)
      statusLbl:setText(tagStatusText)
      if tagStatusIdx == 2 or tagStatusIdx == 3 then
        itemObj:getController("infocolor_controller"):setSelectedIndex(1)
      end
    else
      if tagStatusIdx == 4 then
        itemObj:getChild("tag_group"):getController("tagController"):setSelectedIndex(1)
      elseif tagStatusIdx == 1 then
        itemObj:getChild("tag_group"):getController("tagController"):setSelectedIndex(2)
      end
      local bupdate = false
      if openpushtype == 1 or openpushtype == 2 then
        if tagStatusIdx == 1 then
          bupdate = true
        end
      elseif not (0 < worldopen) or 4 <= openpushtype then
      elseif worldopen == 2 then
        if not if_open_mapupload_autonymcheck() or AccountSafetyCheck:MiniAutonymCheckState() then
          bupdate = true
        end
      elseif openpushtype == 0 then
        bupdate = true
      end
      if self.idxCacheByOwid[pageIdx][worldid] then
        table.insert(self.idxCacheByOwid[pageIdx][worldid], bupdate)
      end
      if openpushtype ~= 3 then
        if bupdate then
          itemObj:getController("button_controller"):setSelectedIndex(3)
          if callback then
            callback("Update")
          end
        else
          itemObj:getController("button_controller"):setSelectedIndex(1)
          if callback then
            callback("Upload")
          end
        end
      end
    end
  end
end

function MapUploadDetailsView:SetProcess(pageIdx, itemIdx, itemObj, mapInfo, mapDesc, bupdate, callback)
  if mapDesc.openpushtype == 0 then
    if callback then
      callback(pageIdx)
    end
  elseif mapDesc.openpushtype == 1 then
    if not bupdate then
      itemObj:getController("button_controller"):setSelectedIndex(2)
    else
      itemObj:getController("button_controller"):setSelectedIndex(4)
    end
    if mapDesc.openpushprocess then
      itemObj:getChild("processbar"):setValue(mapDesc.openpushprocess)
    end
  elseif mapDesc.openpushtype == 2 then
  end
end
