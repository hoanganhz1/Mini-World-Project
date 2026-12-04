local MapRecommendCtrl = Class("MapRecommendCtrl", ClassList.UIBaseCtrl)

function MapRecommendCtrl:Create(param)
  return ClassList.MapRecommendCtrl.new(param)
end

function MapRecommendCtrl:Init(param)
  self.define.spanishArea = "MX,AR,CO,PE,CL,UY,PY,EC,NI,BO,VE,PA,ES,CR,HN,GT,SV,BZ,PR,HT,CU,GD,DO,JM"
  self.define.portuguese = "PT,BR,CV,AO"
  self.define.japan = "JP"
  self.define.indo = "ID"
  self.define.vn = "VN"
  self.define.thailand = "TH"
  self.define.langConfig = "3,4,5,7,10,15"
  print("MapRecommendCtrl:Init()")
  self.define.moreMapCount = 4
  self.define.moreOffsetX = 20
  self.listViewScrollCount = 3
  self.isRunTimeThread = true
  self.isScrolling = false
end

function MapRecommendCtrl:Start()
  print("MapRecommendCtrl:Start()")
end

function MapRecommendCtrl:Refresh()
  CheckDeveloperDialog()
  print("MapRecommendCtrl:Refresh()")
  print("\230\175\143\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  if standReportHomePageEnterGameParam then
    standReportHomePageEnterGameParam = false
  end
  if self:GetIsShowMore() then
    return
  end
  
  local function RecommendCallback(ret)
    print("MapRecommendCtrl:RequestRecommend ret = ", ret)
    if self.model:EqualsMode(ret, self.model:GetModestting()) then
      print("MapRecommendCtrl:Refresh() info is Equals")
      return
    end
    print("MapRecommendCtrl:Refresh() need Refresh")
    CancelAllDownloadingThumbnails()
    self.model:SetModestting(ret)
    local guideStep = GetGuideStep()
    t_autojump_service.checkScheme()
    if t_autojump_service and t_autojump_service.deeplink.type == "deeplink" and t_autojump_service.deeplink.cid and guideStep == 3 then
      self.view:ShowModelList(ret)
      
      local function _onLoadABCallback()
        if DeepLinkAbTestResult() then
          if self.FirstMapData then
            self.FirstMapData = nil
          end
          local bInRecommend = self.model:ChangeModesttingByDeepLink(t_autojump_service.deeplink.cid)
          if not bInRecommend then
            local map = {}
            map.WID = t_autojump_service.deeplink.cid
            map.Name = t_autojump_service.deeplink.mapName or ""
            self.model:SaveDeepLinkMapToModesetting(map)
            self.model:GetMapInfoByMap(map, function(mapData)
              self.model:UpdateDeepLinkMapModesetting(mapData)
              self.view:RefreshModelListView(true)
            end)
            self.view:ShowModelList(ret)
          else
            self.view:ShowModelList(ret)
          end
        end
      end
      
      if HasABTestDataFunc() then
        _onLoadABCallback()
      end
    else
      self.view:ShowModelList(ret)
    end
  end
  
  if needCache then
    self.model:GetRecommendsInfo(true, RecommendCallback)
    self.model:RequestRecommend(function(ret)
      print("MapRecommendCtrl:RequestRecommend ret = ", ret)
    end)
  else
    self.model:RequestRecommend(RecommendCallback)
  end
end

function MapRecommendCtrl:Reset()
  print("MapRecommendCtrl:Reset()")
end

function MapRecommendCtrl:OnMapClick()
  print("saveBtns = ", self.view.gameTypeAndMoreBtns)
  MiniContentHideFingerFrame()
  print("MapRecommendCtrl:OnMapClick()")
  local cellId = this:GetParentFrame():GetClientUserData(0)
  if cellId == 0 then
    cellId = 1
  end
  local map = {}
  local mode = {}
  if self.view:IsShownMore() then
    local rowIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientUserData(0)
    mode = self.curMode
    if self.moreDatas and self.moreDatas[rowIndex][cellId] then
      map = self.moreDatas[rowIndex][cellId]
    else
      map = self.model:GetMoreMapsByLabel(self.curLabel)[rowIndex][cellId]
    end
  else
    local rowId = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientUserData(0)
    mode = self.model:GetModestting()[rowId]
    map = mode.maps[cellId]
  end
  standReportDetailMapParam.cid = map.WID or map.wid
  standReportGameOpenMapParam.cid = map.WID or map.wid
  standReportGameOpenMapParam.standby1 = self:GetReportParam(map)
  self:ShowCardDetail(mode, map)
  UploadAnyEventToAppFlyer()
end

function MapRecommendCtrl:OnBottomClick()
  print("MapRecommendCtrl:OnBottomClick() ")
  local cellId = this:GetParentFrame():GetClientUserData(0)
  local map = {}
  local mode
  if self.view:IsShownMore() then
    mode = self.curMode
    map = self.model:GetMoreMapsByLabel(self.curLabel)[cellId]
  else
    local rowId = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientUserData(0)
    mode = self.model:GetModestting()[rowId]
    map = mode.maps[cellId]
  end
  self:ShowCardDetail(mode, map)
end

function MapRecommendCtrl:OnClickAuthor()
  local index = this:GetParentFrame():GetClientUserData(0)
  local developerItem = self.model:GetDeveloper()[index]
  local param = {
    uin = developerItem.UID
  }
  standReportEvent("10001", "CONTENT_PAGE_1", "Developer_show", "click", {
    standby3 = developerItem.UID
  })
  GetInst("UIManager"):Open("DeveloperDialog", param)
  self:HideGuideFinger()
  UploadAnyEventToAppFlyer()
end

function MapRecommendCtrl:ShowCardDetail(mode, map)
  local function ReportEvent()
    local eventTb = {}
    
    eventTb.cid = map.WID or map.wid
    eventTb.standby2 = map.type
    if self.view:IsShownMore() then
      eventTb.standby1 = mode.ID
      standReportEvent("10001", "CONTENT_PAGE_1_MORE", "game_show", "click", eventTb)
    else
      eventTb.standby1 = mode.ID
      standReportEvent("10001", "CONTENT_PAGE_1", "game_show", "click", eventTb)
    end
  end
  
  print("MapRecommendCtrl:OnMapClick() map=", map)
  if map.type == 99 then
    ReportEvent()
    MiniContent_CreateSurvivalMode(false)
  elseif map.type == 100 then
    EnterOwnHomeLand()
  elseif map.category == 2 then
    global_jump_ui(99, map.url)
  elseif map.category == 3 then
    global_jump_ui(map.act)
  else
    ReportEvent()
    if map.info then
      print("MapRecommendCtrl:OnMapClick() info=", map.info)
      local param = {}
      param.map = map
      param.mode = mode
      param.IsShownMore = self.view:IsShownMore()
      GetInst("UIManager"):Open("MapDialog", param)
    else
      self.model:GetMapInfoByMap(map, function(mapData)
        print("MapRecommendCtrl:OnMapClick() infos=", infos)
        print("MapRecommendCtrl:OnMapClick() info=", mapData.info)
      end)
    end
  end
end

function MapRecommendCtrl:OnClickMore()
  print("gameTypeAndMoreBtns=", self.view.gameTypeAndMoreBtns)
  print("self.saveRet=", self.model:GetModestting())
  local rowId = this:GetParentFrame():GetClientUserData(0)
  local mode = self.model:GetModestting()[rowId]
  local gameTypeName = self.model:GetTypeIconNameByModeIcon(mode.mode_icon)
  self.curLabel = mode.button_more
  self.curMode = mode
  if self.curMode.button_more == 0 then
    return
  end
  standReportEvent("10001", "CONTENT_PAGE_1", "More_button", "click", {
    standby1 = mode.ID
  })
  local maps, isNew = self.model:GetMoreMapsByLabel(mode.button_more)
  if maps and 0 < #maps then
    self.view:ShowMoreByMaps(mode, maps, gameTypeName)
    if isNew then
      return
    end
  end
  
  local function callback(ret)
    ShowLoadLoopFrame(false)
    if not self.view:IsShownMore() then
      return
    end
    local maps, isNew = self.model:GetMoreMapsByLabel(mode.button_more)
    self.moreDatas = maps
    self.view:ShowMoreByMaps(mode, maps, gameTypeName)
    print("MapRecommendCtrl:GetMoreMapsByMode() result = ", ret)
  end
  
  ShowLoadLoopFrame(true)
  self.model:SetMoreMapsByLabel(mode.button_more, mode.maps)
  self.moreDatas = self.model:GetMoreMapsByLabel(mode.button_more)
  self.view:ShowMoreByMaps(mode, self.model:GetMoreMapsByLabel(mode.button_more), gameTypeName)
  print("moreDatas=", self.moreDatas)
  self.model:GetMoreMapsByMode(mode, callback)
  local moreMaps = self.model:GetMoreMapsByLabel(mode.button_more)
  if #moreMaps <= 3 then
    getglobal("MapRecommendMoreFrameMoreListPlane"):Hide()
  end
  UploadAnyEventToAppFlyer()
end

function MapRecommendCtrl:OnClickCloseMore()
  self.view:CloseMore()
  self:Refresh()
  standReportEvent("10001", "CONTENT_PAGE_1_MORE", "close", "click")
end

function MapRecommendCtrl:GetIsShowMore()
  return self.view:IsShownMore()
end

function MapRecommendCtrl:UpdateModelList(tableView, idx)
  print("MapRecommendCtrl:UpdateModelList()")
  local index = idx + 1
  local modelData = self.model:GetModestting()[index]
  local cell = self.view:CreateModelCell(tableView, idx)
  local modeIcon = modelData.mode_icon
  local iconName = self.model:GetTypeIconNameByModeIcon(modeIcon)
  if modelData.AI == 3 then
    self.model:SetDeveloper(modelData.developer)
  end
  self.view:ShowModelCell(modelData, cell, iconName)
  return cell
end

function MapRecommendCtrl:ModelCellCount(tableView, idx)
  print("MapRecommendCtrl:ModelCellCount()", #self.model:GetModestting())
  return #self.model:GetModestting()
end

function MapRecommendCtrl:ModelCellSize(tableView, idx)
  print("MapRecommendCtrl:ModelCellSize()")
  local index = idx + 1
  local modelData = self.model:GetModestting()[index]
  if tostring(modelData.AI) == "3" then
    return 0, 20, 1216, 168
  end
  return 0, 20, 1216, 191
end

function MapRecommendCtrl:CellWillRecycle(tableView, cell)
  print("MapRecommendCtrl:CellWillRecycle()")
  if not cell then
    return
  end
  cell:Hide()
end

function MapRecommendCtrl:UpdateInternalList(tableView, idx)
  print("MapRecommendCtrl:UpdateInternalList()")
  local position = tableView:GetParentFrame():GetClientUserData(0)
  local maps = self.model:GetModestting()[position].maps
  local index = idx + 1
  local cell = self.view:CreateMapCell(tableView, idx)
  local map = maps[index]
  self.view:ShowMap(map, cell)
  cell:SetClientUserData(0, index)
  if not map.info then
    self:UpdateCell(tableView, cell, map)
  end
  local guideStep = GetGuideStep()
  guideStep = 3
  if guideStep == 3 then
    if not self.FirstMapData then
      self.FirstMapData = map
    end
    if map.WID == self.FirstMapData.WID then
      self.view:ShowGuideFinger(cell)
    else
      self.view:HideGuideFinger(cell)
    end
  end
  return cell
end

local cellTable = {}

function MapRecommendCtrl:UpdateCell(tableView, cell, data)
  cellTable[cell:GetName()] = data.WID or data.wid
  self.model:GetMapInfoByMap(data, function(mapData)
    local id = data.WID or data.wid
    if id ~= cellTable[cell:GetName()] then
      return
    end
    local map
    local index = cell:GetClientUserData(0)
    if self.view:IsShownMore() then
      map = self.model:GetMoreMapsByLabel(self.curLabel)[index]
    else
      local position = tableView:GetParentFrame():GetClientUserData(0)
      local model = self.model:GetModestting()[position] or {}
      local maps = model.maps or {}
      map = maps[index]
    end
    if not map then
      return
    end
    local wid = map.WID or map.wid
    local widData = mapData.WID or mapData.wid
    if wid == widData then
      local needShow = false
      if not (map.Cover_1 and map.Cover_1 ~= "" and mapData.Name) or mapData.Name == "" then
        needShow = true
      end
      self.model:UpdateMap(map, map.info)
      if needShow then
        self.view:ShowMap(map, cell)
      end
    end
  end)
end

function MapRecommendCtrl:InternalCellCount(tableView, idx)
  print("MapRecommendCtrl:InternalCellCount()")
  local position = tableView:GetParentFrame():GetClientUserData(0)
  local mode = self.model:GetModestting()[position]
  local count = #mode.maps
  local showNum = 0
  if type(mode.show_num) == "number" then
    showNum = mode.show_num
  elseif type(mode.show_num) == "string" then
    showNum = tonumber(mode.show_num)
  end
  if count > showNum then
    count = showNum
  end
  print("MapRecommendCtrl:InternalCellCount() result = ", count)
  return count
end

function MapRecommendCtrl:InternalCellSize(tableView, idx)
  print("MapRecommendCtrl:InternalCellSize()")
  return 18, 0, 256, 194
end

function MapRecommendCtrl:UpdateMoreList(tableView, idx)
  local index = idx + 1
  local mapData = self.model:GetMoreMapsByLabel(self.curLabel)[index]
  local modeIcon = mapData.mode_icon
  local cell = self.view:CreateMoreMapCell(tableView, idx)
  cell:SetClientUserData(0, index)
  local iconName = self.model:GetTypeIconNameByModeIcon(modeIcon)
  self.view:ShowMoreCell(mapData, cell)
  return cell
end

function MapRecommendCtrl:MoreCellCount(tableView, idx)
  return #self.moreDatas
end

function MapRecommendCtrl:MoreCellSize(tableView, idx)
  return 0, 20, 1216, 191
end

function MapRecommendCtrl:UpdateMoreInternalList(tableView, idx)
  local position = tableView:GetParentFrame():GetClientUserData(0)
  local maps = self.model:GetMoreMapsByLabel(self.curLabel)
  local index = idx + 1
  local cell = self.view:CreateMapCell(tableView, idx)
  local map = maps[position][index]
  self.view:ShowMap(map, cell)
  cell:SetClientUserData(0, index)
  if not map.info then
    self:UpdateCell(tableView, cell, map)
  end
  return cell
end

function MapRecommendCtrl:MoreInternalCellCount(tableView, idx)
  local position = tableView:GetParentFrame():GetClientUserData(0)
  local maps = self.model:GetMoreMapsByLabel(self.curLabel)
  local count = #maps[position]
  return count
end

local cellRefUiD = {}

function MapRecommendCtrl:UpdateAuthorList(tableView, idx)
  print("MapRecommendCtrl:UpdateAuthorList")
  local position = tableView:GetParentFrame():GetClientUserData(0)
  local developer = self.model:GetModestting()[position].developer
  local cell = self.view:CreateAuthorCell(tableView, idx)
  local index = idx + 1
  cell:SetClientUserData(0, index)
  local developerItem = developer[index]
  local cellName = cell:GetName()
  cellRefUiD[cellName] = developerItem.UID
  if not developerItem.RoleInfo then
    GetDeveloperProfileByUin(developerItem.UID, function(result)
      if result and result.ret == 0 and cellRefUiD[cellName] == developerItem.UID then
        developerItem.RoleInfo = result.profile.RoleInfo
        developerItem.header = result.profile.header
        self.view:ShowDeveloperItem(developerItem, cell)
      end
    end)
  end
  standReportEvent("10001", "CONTENT_PAGE_1", "Developer_show", "view", {
    standby3 = developerItem.UID
  })
  self.view:ShowDeveloperItem(developerItem, cell)
  return cell
end

function MapRecommendCtrl:AuthorCellCount(tableView, idx)
  print("MapRecommendCtrl:AuthorCellCount()")
  local position = tableView:GetParentFrame():GetClientUserData(0)
  local mode = self.model:GetModestting()[position]
  return #mode.developer or 0
end

function MapRecommendCtrl:AuthorSize(tableView, idx)
  print("MapRecommendCtrl:AuthorSize()")
  return 18, 0, 90, 120
end

function MapRecommendCtrl:GetModeIconByMapId(mapId)
  local modeIcon = self.model:GetModeIconByMapId(mapId)
  return modeIcon
end

function MapRecommendCtrl:TableCellTouched(tableView, cell)
  print("listviewListener-tableCellTouched")
end

function MapRecommendCtrl:TableCellHighlight(tableView, cell)
  print("listviewListener-tableCellHighlight")
end

function MapRecommendCtrl:ScrollViewDidScroll(tableView, cell)
  print("listviewListener-scrollViewDidScroll")
end

function MapRecommendCtrl:OnListViewUpdate()
  print("OnListViewUpdate-osdate=")
end

function MapRecommendCtrl:GetMapsPlayToday()
  return self.model:FindMapsPlayToday()
end

function StatisticsPlayMapCoutToday(mapData)
  local function GetNoRepeatMapsCount(allMaps, wid)
    if not allMaps then
      return 0
    end
    if not wid then
      return #allMaps
    end
    local bAlreadyPlay = false
    local count = #allMaps
    for k, v in pairs(allMaps) do
      if tonumber(v.WID) == tonumber(wid) then
        bAlreadyPlay = true
      end
    end
    if not bAlreadyPlay then
      count = #allMaps + 1
    end
    return count
  end
  
  local worldId = "0"
  if type(mapData) == "string" or type(mapData) == "number" then
    worldId = mapData
  else
    worldId = mapData.owid or mapData.WID or mapData.wid
  end
  local mapPlayToday = GetInst("UIManager"):GetCtrl("MapRecommend"):GetMapsPlayToday()
  local mapsCount = GetNoRepeatMapsCount(mapPlayToday, worldId)
  local KEY_NAME = "mapsPlayCountInfo"
  if 3 <= mapsCount then
    local saveTime = getkv(KEY_NAME)
    if not saveTime then
      setkv(KEY_NAME, tostring(os.time()))
      StatisticsTools:appsFlyer("More3maps_inoneday_play")
      return
    end
    local time = os.date("!*t", tonumber(saveTime))
    local curTime = os.date("!*t", os.time())
    if time.year == curTime.year and time.month == curTime.month and time.day == curTime.day then
      print("Already upload event More3maps_inoneday_play.")
      return
    end
    StatisticsTools:appsFlyer("More3maps_inoneday_play")
    setkv(KEY_NAME, tostring(os.time()))
  end
end

function MapRecommendCtrl:FingerOnLoad()
  this:setUpdateTime(0.05)
end

function MapRecommendCtrl:FingerOnUpdate()
  self.view:FingerOnUpdate()
end

function MapRecommendCtrl:HideGuideFinger()
  self.view:HideGuideFinger()
end

function MapRecommendCtrl:ShowGuideFinger()
  self.view:ShowGuideFinger()
end

function MapRecommendCtrl:GetReportParam(mapInfo)
  if not mapInfo then
    return ""
  end
  local worldDesc = AccountManager:findWorldDesc(mapInfo.WID or mapInfo.wid)
  local mapType = mapInfo.author_uin == AccountManager:getUin() and 1 or 2
  local gameMode = 1
  local gameLabel = worldDesc and worldDesc.gameLabel or 0
  if gameLabel == 0 then
    gameLabel = GetLabel2Owtype(worldDesc and worldDesc.worldtype or 0)
  end
  if gameLabel == 2 then
    gameMode = 1
  elseif gameLabel == 3 then
    gameMode = 2
  else
    gameMode = 3
  end
  local gameType = 2
  if mapInfo.type == 99 then
    if AccountManager:getMultiPlayer() == 0 then
      gameType = 1
    elseif IsArchiveMapCollaborationMode() then
      gameType = 3
    else
      gameType = 2
    end
  elseif IsArchiveMapCollaborationMode() then
    gameType = 3
  else
    gameType = 2
  end
  return tostring(mapType .. gameType .. gameMode)
end
