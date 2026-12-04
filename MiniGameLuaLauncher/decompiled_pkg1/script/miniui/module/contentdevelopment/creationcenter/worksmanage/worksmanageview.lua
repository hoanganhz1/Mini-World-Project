local WorksManageView = Class("WorksManageView", ClassList.UIBaseView)

function WorksManageView:Create(param)
  return ClassList.WorksManageView.new(param)
end

function WorksManageView:Init(param)
  self.super:Init(param)
  self.tabBtns = {}
  self.define.StatusTextDic = {}
end

function WorksManageView:InitView()
  self.root:center(false)
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local width = scence:getWidth()
  local offset = UIFrameMgr:GetScreenEdge()
  local leftPos = 174 + offset
  self.root:setWidth(width - leftPos - offset)
  self.root:setPosition(leftPos, 55)
  self.root:addRelation(scence, Size_RelationType)
  self.root:addRelation(scence, Left_Left_RelationType)
  self.root:addRelation(scence, Top_Top_RelationType)
  self.root:SetFrameLevel(8)
  self.widgets.noMapUI:getChild("img"):setURL("ui/mobile/texture2/bigtex/img_noreview.png")
  self:InitTabBtn()
  self:RefreshArchiveNum()
end

function WorksManageView:InitTabBtn()
  self.widgets.tabList:setNumItems(#self.define.TAB_CLASSIFY)
  for idx, data in ipairs(self.define.TAB_CLASSIFY) do
    local tabBtn = self.widgets.tabList:getChildAt(idx - 1)
    tabBtn:setText(GetS(data.titleId))
    self.tabBtns[idx] = tabBtn
  end
end

function WorksManageView:ShowNoMapUI(ctrollerIdx)
  self.widgets.noMapUI:getController("nomap_ctroller"):setSelectedIndex(ctrollerIdx - 1)
  self.widgets.noMapUI:setVisible(true)
end

function WorksManageView:HideNoMapUI()
  self.widgets.noMapUI:setVisible(false)
end

function WorksManageView:RenderListItem(itemIdx, itemObj, mapInfo)
  local mapDesc = AccountManager:findWorldDesc(mapInfo.worldid)
  self:SetMapInfo(itemIdx, itemObj, mapInfo, mapDesc)
  self:SetStatus(itemIdx, itemObj, mapInfo, mapDesc)
  self:SetMapImg(itemIdx, itemObj, mapInfo)
end

function WorksManageView:SetMapInfo(itemIdx, itemObj, mapInfo, mapDesc)
  local mapNameLbl = itemObj:getChild("map_name")
  local loginTimeLbl = itemObj:getChild("login_time")
  if mapInfo and mapDesc then
    mapNameLbl:setText(mapDesc.worldname)
    if mapDesc.logintime and mapDesc.logintime > 0 then
      loginTimeLbl:setText(os.date("%Y-%m-%d %H:%M", mapDesc.logintime))
    else
      loginTimeLbl:setText(GetS(512))
    end
  else
    mapNameLbl:setText("-")
    loginTimeLbl:setText("-")
  end
end

function WorksManageView:SetStatus(itemIdx, itemObj, mapInfo, mapDesc)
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
    local mapBtn = itemObj:getChild("map_btn")
    mapBtn:setGrayed(false)
    mapBtn:setTouchable(true)
    mapBtn:setVisible(true)
    if tagStatusIdx == 0 then
      tagCtrl:setSelectedIndex(5)
    elseif tagStatusIdx == 1 then
      tagCtrl:setSelectedIndex(6)
    elseif tagStatusIdx == 2 then
      tagCtrl:setSelectedIndex(3)
      mapBtn:setGrayed(true)
      mapBtn:setTouchable(false)
    elseif tagStatusIdx == 3 then
      tagCtrl:setSelectedIndex(7)
      mapBtn:setGrayed(true)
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
end

function WorksManageView:SetMapImg(itemIdx, itemObj, mapInfo)
  local mapImgImg = itemObj:getChild("map_img")
  local imgPath = string.format("data/w%s/thumb.png_", mapInfo.worldid)
  mapImgImg:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
  if gFunc_isStdioFileExist(imgPath) then
    mapImgImg:setURL(imgPath)
  end
end

function WorksManageView:RefreshArchiveNum()
  local curNum = GetCreateArchiveNum()
  local maxNum = CreateArchiveMaxNum()
  local str = curNum .. "/" .. maxNum
  self.widgets.expansionLbl:setText(str)
end

function WorksManageView:isCanEdit(worldInfo)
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
