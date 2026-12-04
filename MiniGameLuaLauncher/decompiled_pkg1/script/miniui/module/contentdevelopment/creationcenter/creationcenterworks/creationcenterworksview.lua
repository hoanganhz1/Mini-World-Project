local CreationCenterWorksView = Class("CreationCenterWorksView", ClassList.UIBaseView)

function CreationCenterWorksView:Create(param)
  return ClassList.CreationCenterWorksView.new(param)
end

function CreationCenterWorksView:Init(param)
  self.super:Init(param)
  self.tabBtns = {}
  self.define.StatusTextDic = {}
end

function CreationCenterWorksView:InitCreatorWorksInfo(data, worksNum)
  self.widgets.worksCount:setText(0)
  self.widgets.playCount:setText("-")
  self.widgets.likeNum:setText("-")
  self.widgets.collectNum:setText("-")
  self.widgets.commentNum:setText("-")
  self.widgets.rewardNum:setText("-")
  if not data then
    return
  end
  if data.map_num then
    self.widgets.worksCount:setText(data.map_num)
    if worksNum and worksNum > data.map_num then
      self.widgets.worksCount:setText(worksNum)
    end
  end
  if data.play_count then
    local playStr = GetInst("CreationCenterInterface"):FormatNumStr(data.play_count)
    self.widgets.playCount:setText(playStr)
  end
  if data.comment then
    local cmtStr = GetInst("CreationCenterInterface"):FormatNumStr(data.comment)
    self.widgets.commentNum:setText(cmtStr)
  end
  if data.collect then
    local cltStr = GetInst("CreationCenterInterface"):FormatNumStr(data.collect)
    self.widgets.collectNum:setText(cltStr)
  end
  if data.praise then
    local prsStr = GetInst("CreationCenterInterface"):FormatNumStr(data.praise)
    self.widgets.likeNum:setText(prsStr)
  end
  if data.block then
    local blkStr = GetInst("CreationCenterInterface"):FormatNumStr(data.block)
    self.widgets.rewardNum:setText(blkStr)
  end
end

function CreationCenterWorksView:InitView()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self:InitTabBtn()
  self:RefreshArchiveNum()
end

function CreationCenterWorksView:InitTabBtn()
  self.widgets.tabList:setNumItems(#self.define.TAB_CLASSIFY)
  for idx, data in ipairs(self.define.TAB_CLASSIFY) do
    local tabBtn = self.widgets.tabList:getChildAt(idx - 1)
    tabBtn:setText(GetS(data.titleId))
    self.tabBtns[idx] = tabBtn
  end
end

function CreationCenterWorksView:ShowNoMapUI(ctrollerIdx)
  self.widgets.noMapUI:getController("nomap_ctroller"):setSelectedIndex(ctrollerIdx - 1)
  self.widgets.noMapUI:setVisible(true)
end

function CreationCenterWorksView:HideNoMapUI()
  self.widgets.noMapUI:setVisible(false)
end

function CreationCenterWorksView:RenderListItem(itemIdx, itemObj, mapInfo)
  local mapDesc = AccountManager:findWorldDesc(mapInfo.worldid)
  self:SetMapInfo(itemIdx, itemObj, mapInfo, mapDesc)
  self:SetMapImg(itemIdx, itemObj, mapInfo)
  self:SetBtnStatus(itemObj, mapDesc)
  self:SetStatus(itemObj, mapDesc)
end

function CreationCenterWorksView:SetMapInfo(itemIdx, itemObj, mapInfo, mapDesc)
  local mapNameLbl = itemObj:getChild("map_name")
  local createTimeLbl = itemObj:getChild("create_time")
  local editTimeLbl = itemObj:getChild("edit_time")
  local mapSizeLbl = itemObj:getChild("map_size")
  local mapTagLbl = itemObj:getChild("map_type")
  mapNameLbl:setText("-")
  createTimeLbl:setText("-")
  editTimeLbl:setText("-")
  mapSizeLbl:setText("-")
  mapTagLbl:setText("-")
  if mapInfo and mapDesc then
    mapNameLbl:setText(mapDesc.worldname)
    local createTime = mapInfo.createtime
    if createTime and 0 < createTime then
      createTimeLbl:setText(os.date("%Y-%m-%d ", createTime) .. GetS(1062))
    end
    local editTime = mapInfo.edittime
    if editTime and 0 < editTime then
      local etStr = GetInst("CreationCenterInterface"):FormatTimeStr(editTime)
      editTimeLbl:setText(etStr .. GetS(6660431))
    end
    local mapFileSize = 0
    if mapInfo.mapsize and 0 < mapInfo.mapsize then
      mapFileSize = mapInfo.mapsize
    else
      mapFileSize = mapDesc.fileSize
      if mapDesc.openpushtype < 3 then
        mapFileSize = OWorldUtils:getMapSize(mapInfo.worldid)
      end
    end
    if mapFileSize and 0 < mapFileSize then
      local timeStr = GetInst("lobbyInterface"):GetMbString(mapFileSize)
      mapSizeLbl:setText(timeStr)
    end
    self:SetMapType(mapTagLbl, mapDesc)
  end
end

function CreationCenterWorksView:SetStatus(itemObj, mapDesc)
  local worldDesc = mapDesc
  local worldid = mapDesc.worldid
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
  local tagStatusIdx
  local tagStatusText = ""
  local tagStatusEnum = MapStatusEnum.UNUPLOAD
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
        tagStatusText = GetS(16266)
        tagStatusEnum = MapStatusEnum.BAN
        tagStatusIdx = 2
      elseif opensvr == 4 or opensvr == 14 then
        tagStatusText = GetS(32042)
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
    local tagCtrl = itemObj:getChild("tag_group"):getController("tagController")
    tagCtrl:setSelectedIndex(0)
    local mapBtn = itemObj:getChildByPath("btn_group.button4")
    local btnColorCtrl = mapBtn:getController("btncolor_ctrl")
    btnColorCtrl:setSelectedIndex(0)
    mapBtn:setTouchable(true)
    mapBtn:setVisible(true)
    if tagStatusIdx == 0 then
      tagCtrl:setSelectedIndex(5)
    elseif tagStatusIdx == 1 then
      tagCtrl:setSelectedIndex(6)
    elseif tagStatusIdx == 2 then
      tagCtrl:setSelectedIndex(3)
      btnColorCtrl:setSelectedIndex(1)
      mapBtn:setTouchable(false)
    elseif tagStatusIdx == 3 then
      tagCtrl:setSelectedIndex(7)
      btnColorCtrl:setSelectedIndex(1)
      mapBtn:setTouchable(false)
    elseif tagStatusIdx == 4 then
      tagCtrl:setSelectedIndex(1)
    elseif tagStatusIdx == 5 then
      tagCtrl:setSelectedIndex(2)
    elseif tagStatusIdx == 6 then
      tagCtrl:setSelectedIndex(4)
    end
    if not self:isCanEdit(worldDesc) then
      mapBtn:setVisible(false)
    end
  end
  if not IsNewbieWorld(worldid) and CSOWorld:checkWorldHasBackup(worldid) then
    itemObj:getChild("tag_backup"):setVisible(true)
  else
    itemObj:getChild("tag_backup"):setVisible(false)
  end
  local hassOpenCode = false
  if opencode == 1 then
    hassOpenCode = true
  else
    hassOpenCode = false
  end
  local hasMod = false
  if AccountManager:isExistMod(worldid) then
    hasMod = true
  else
    hasMod = false
  end
  local hasMaterial = false
  local materialType = 0
  local materialUUID = ""
  materialUUID, materialType = AccountManager:GetNotDefaultModMaterialUUID(worldid, materialUUID, materialType)
  if materialUUID == "" then
    hasMaterial = false
  elseif isTutorialMap or mapowneruin ~= AccountManager:getUin() or materialType == 0 then
    hasMaterial = false
  else
    hasMaterial = true
  end
  local isVideoMode = false
  if worldDesc.worldtype == 9 and GetRecordPkgManager():canRecordVideo() then
    isVideoMode = true
  end
  local TempEnum = worldDesc.TempType
  local isLocal = worldDesc.openpushtype < 3
  self.define.StatusTextDic[worldid] = {
    text = tagStatusText,
    enum = tagStatusEnum,
    opencode = hassOpenCode,
    mod = hasMod,
    material = hasMaterial,
    videoMode = isVideoMode,
    useTemp = TempEnum,
    download = isLocal
  }
  local controller = itemObj:getChild("ctrl_group"):getController("ctrl_controller")
  controller:setSelectedIndex(0)
  if not IsNewbieWorld(worldid) and not isDownLoadMap then
    if worldopen == 2 and openpushtype ~= 3 and (not if_open_mapupload_autonymcheck() or AccountSafetyCheck:MiniAutonymCheckState()) then
      controller:setSelectedIndex(2)
    end
    if openpushtype == 0 then
      controller:setSelectedIndex(2)
    end
    if openpushtype == 2 then
      controller:setSelectedIndex(1)
    end
  end
  local isMyUnUpload = GetInst("lobbyDataManager"):IsMyOwnUnUploadMapArchive(worldDesc)
  if isMyUnUpload then
    controller:setSelectedIndex(1)
  end
  if tagStatusEnum == MapStatusEnum.REVIEW then
    controller:setSelectedIndex(3)
  end
  if controller:getSelectedIndex() == 0 then
    itemObj:getChild("btn_group"):setX(270)
  else
    itemObj:getChild("btn_group"):setX(385)
  end
end

function CreationCenterWorksView:SetMapImg(itemIdx, itemObj, mapInfo)
  local mapImgImg = itemObj:getChild("map_img")
  if not mapInfo.worldid then
    return
  end
  mapImgImg:setCustomData(mapInfo.worldid .. "|" .. itemIdx)
  local imgPath = string.format("data/w%s/thumb.png_", mapInfo.worldid)
  if gFunc_isStdioFileExist(imgPath) then
    mapImgImg:setURL(imgPath)
  end
end

function CreationCenterWorksView:SetMapType(mapTagLbl, mapDesc)
  if not mapDesc then
    return
  end
  GetInst("MapKindMgr"):ShowKind(mapDesc.gameLabel, 1, 1, nil, mapTagLbl, nil, nil)
  local str
  local worldtype = mapDesc.worldtype
  local mapowneruin = mapDesc.owneruin
  local maprealowneruin = mapDesc.realowneruin
  if mapowneruin == maprealowneruin then
    if worldtype == 4 then
      str = GetS(3807)
    elseif worldtype == 5 then
      str = GetS(3806)
    end
  end
  if str then
    mapTagLbl:setText(str)
  end
end

function CreationCenterWorksView:RefreshArchiveNum()
  local curNum = GetCreateArchiveNum()
  local maxNum = CreateArchiveMaxNum()
  local str = curNum .. "/" .. maxNum
  self.widgets.expansionLbl:setText(str)
end

function CreationCenterWorksView:isCanEdit(worldInfo)
  if worldInfo then
    local isMyOwnMaps = GetInst("lobbyDataManager"):IsMyOwnMapArchive(worldInfo)
    if isMyOwnMaps and (worldInfo.worldtype == 5 or worldInfo.worldtype == 4) then
      return true
    end
    return false
  else
    return false
  end
end

function CreationCenterWorksView:RefreshBtnStatus(owid, fromowid)
  local list = self.widgets.mapList
  local numcs = list:numChildren()
  local fowid = tostring(fromowid)
  print("--wzlog--numcs:", numcs)
  for i = 0, numcs - 1 do
    local itemObj = list:getChildAt(i)
    local cdatastr = itemObj:getChild("map_img"):getCustomData()
    if cdatastr then
      local cdata = utils.split(cdatastr, "|")
      local mapid = cdata[1]
      local itemIdx = cdata[2]
      print("--wzlog--cdata:", cdata)
      print("--wzlog--owid:", owid)
      print("--wzlog--fowid:", fowid)
      if mapid == fowid then
        local mapDescInfo = AccountManager:findWorldDesc(owid)
        self:SetBtnStatus(itemObj, mapDescInfo)
      end
    end
  end
end

function CreationCenterWorksView:SetBtnStatus(itemObj, mapDescInfo)
  local btnController = itemObj:getChild("btn_group"):getController("btn_controller")
  if not mapDescInfo or mapDescInfo.openpushtype == 3 then
    btnController:setSelectedIndex(0)
    return
  end
  if mapDescInfo.openpushtype == 4 then
    btnController:setSelectedIndex(1)
    if mapDescInfo.openpushprocess then
      itemObj:getChildByPath("btn_group.button2.processbar"):setValue(mapDescInfo.openpushprocess)
    end
  elseif mapDescInfo.openpushtype == 5 then
    btnController:setSelectedIndex(4)
  elseif mapDescInfo.openpushtype == 6 then
    btnController:setSelectedIndex(2)
    if mapDescInfo.openpushprocess then
      itemObj:getChildByPath("btn_group.button3.title"):setText(mapDescInfo.openpushprocess .. "%")
    end
  elseif mapDescInfo.openpushtype < 3 then
    btnController:setSelectedIndex(3)
    self:SetStatus(itemObj, mapDescInfo)
  end
end
