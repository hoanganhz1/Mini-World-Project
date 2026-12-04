local NewMiniWorksMainCtrl = Class("NewMiniWorksMainCtrl", ClassList.UIBaseCtrl)

function NewMiniWorksMainCtrl:Create(param)
  return ClassList.NewMiniWorksMainCtrl.new(param)
end

function NewMiniWorksMainCtrl:Init(param)
  self.define = {}
  self.define.topBegin = 28
  self.define.MapHeight = 226
  self.define.MapHorizalSpace = 18
  self.define.MapWidth = 252
  self.define.MapVerticalSpace = 20
  self.define.MapTopicHeight = 50
  self.define.downloadBtHeight = 43
  self.define.MapBottomHeight = 126
  self.define.MapMoreBtHeight = 44
  self.define.MapMoreBtOffset = 26
  self.define.MapBottomNoMoreBtHeight = self.define.MapBottomHeight - self.define.MapMoreBtHeight
  self.define.SpecialHeight = 250
  self.define.SpecialListNameHeight = 58
  self.define.SpecialTitleHeight = 192
  self.define.SpecialTitleHorizalSpace = 22
  self.define.SpecialListBottom = 112
  self.define.SpecialMoreBtOffset = 32
  self.define.SpecialListMapWidth = 200
  self.define.SpecialListMapHorizalSpace = 18
  self.define.SpecialMoreBtWidth = 90
  self.loadData = false
  self.define.mapLabelText = {
    418,
    418,
    419,
    420,
    421,
    422,
    423,
    3027
  }
  self.recommand = {index = 1}
  self.idsLoadTime = 0
  self.firstLoad = true
  self.define.specialPos = {
    335,
    553,
    771,
    989,
    1207,
    1425
  }
end

function NewMiniWorksMainCtrl:Start()
  self.isClose = false
  self.rootNode = self.view.root
  if not self.rootNode then
    return
  end
  self.content = self.rootNode:getChild("mainContent")
  self.view.content = self.content
  self.scrollPlane = self.content:getScrollPane()
  self.scrollPlane:setMouseWheelEnabled(true)
  self.rootNode:SetFrameStrata(FS_MEDIUM)
  self.rootNode:center(false)
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local width = scence:getWidth()
  local offset = UIFrameMgr:GetScreenEdge() / UIFrameMgr:GetScreenScaleX()
  local leftPos = 174 + offset
  self.rootNode:setWidth(width - leftPos - offset)
  self.rootNode:setPosition(leftPos, 55)
  self.rootNode:addRelation(scence, Size_RelationType)
  self.rootNode:addRelation(scence, Left_Left_RelationType)
  self.rootNode:addRelation(scence, Top_Top_RelationType)
  self.rootNode:SetFrameLevel(1200)
  self.content:SetFrameLevel(1200)
  local bg = self.rootNode:getChild("topBg")
  bg:SetFrameLevel(1300)
  local searchBt = self.rootNode:getChild("searchBt")
  searchBt:SetFrameLevel(1300)
  self.config = {}
  self:RspConfigCallBack(1)
end

function NewMiniWorksMainCtrl:GetConfig(config)
  if not config or not config.project then
    ShowGameTips(GetS(41474), 3)
    return
  end
  if config.assign and config.assign > 0 then
    local project = config.project[config.assign]
    if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MoreGame) then
      project = config.project[2]
    end
    if not project then
      ShowGameTips(GetS(41474), 3)
      return
    end
    return project
  end
  if not config.keys then
    ShowGameTips(GetS(41474), 3)
    return
  end
  if not SetAndGetABTest then
    ShowGameTips("abtest error!!!", 3)
    return
  end
  local selectIndex = 1
  for i = 1, #config.keys do
    if ABTestMgr.IsABHitExpAccount(config.keys[i]) then
      selectIndex = i
      break
    end
  end
  local project = config.project[selectIndex]
  if not project then
    ShowGameTips(GetS(41474), 3)
    return
  end
  return project
end

function NewMiniWorksMainCtrl:RspConfigCallBack(is_first)
  if not ns_data or not ns_data.server_map_homepage then
    self.loadData = false
    GetInst("NewMiniWorksInterFace"):ShowErrorFrame()
    return
  end
  local checkCfg = ns_data.server_map_homepage.MiniWorksConfig
  local miniWorksCfg = GetInst("VisualCfgMgr"):GetCfg("MiniWorks")
  if miniWorksCfg and miniWorksCfg.MiniWorks and miniWorksCfg.MiniWorks.homepage and miniWorksCfg.MiniWorks.homepage.cfg then
    checkCfg = miniWorksCfg.MiniWorks.homepage.cfg
  end
  self.config = self:GetConfig(checkCfg)
  if self.config and self.view:InitView(self.config) then
    self.loadData = true
  else
    self.loadData = false
    GetInst("NewMiniWorksInterFace"):ShowErrorFrame()
    return
  end
  self:InitDownloadBtCallBack()
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.rootNode, "GE_WORLD_CHANGE", function(comp, idx, obj)
    if self.rootNode:isVisible() then
      local ge = GameEventQue:getCurEvent()
      local owid = ge.body.worldchange.owid
      self.view:RefreshBt(ge.body.worldchange.owid, ge.body.worldchange.fromowid)
    end
  end)
  local rootNode = self.rootNode
  local viewPage = self.view
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    if rootNode and not tolua.isnull(rootNode) and rootNode:isVisible() then
      local ge = GameEventQue:getCurEvent()
      viewPage:RefreshBt(ge.body.worldchange.owid, ge.body.worldchange.fromowid)
    end
  end)
  self:RequireAll(is_first)
end

function NewMiniWorksMainCtrl:InitDownloadBtCallBack()
  local function downloadClickCallBack(obj, context)
    local mapTem = obj:getParent()
    
    self.view:InitDownloadBt(mapTem)
    local data = mapTem:getCustomData()
    local sucess, owid, index, ttype = self:ParseCustomData(data)
    local slotName = string.gsub(mapTem:getName(), "mapTem", "")
    local index1 = index
    if ttype == 1 then
      index1 = mapTem:getParent():getParent():getCustomData()
    end
    if self.config[index1] and self.config[index1].item_id then
      standReportEvent("3", self.config[index1].item_id, "DownloadMap", "click", {
        cid = tostring(owid),
        slot = slotName
      })
    end
    if sucess and self.config[index] then
      if GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_DOWNLOAD, owid) then
        local c1 = mapTem:getController("c1")
        c1:setSelectedIndex(1)
        standReportEvent("3", self.config[index].item_id, "DownloadMap", "map_download", {
          cid = tostring(owid),
          slot = slotName
        })
      else
        standReportEvent("3", self.config[index].item_id, "DownloadMap", "map_download_failed", {
          cid = tostring(owid),
          slot = slotName
        })
      end
    end
  end
  
  local function downloadingCallBack(obj, context)
    local mapTem = obj:getParent()
    local c1 = mapTem:getController("c1")
    c1:setSelectedIndex(2)
    local data = mapTem:getCustomData()
    local sucess, owid, index, ttype = self:ParseCustomData(data)
    if sucess then
      GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_PAUSE_DOWNLOAD, owid)
    end
    local slotName = string.gsub(mapTem:getName(), "mapTem", "")
    local index1 = index
    if ttype == 1 then
      index1 = mapTem:getParent():getParent():getCustomData()
    end
    if self.config[index1].item_id then
      standReportEvent("3", self.config[index1].item_id, "DownloadMap", "map_pause", {
        cid = tostring(owid),
        slot = slotName
      })
    end
  end
  
  local function pauseCallBack(obj, context)
    local mapTem = obj:getParent()
    local c1 = mapTem:getController("c1")
    c1:setSelectedIndex(1)
    local data = mapTem:getCustomData()
    local sucess, owid, index, ttype = self:ParseCustomData(data)
    if sucess then
      GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_CONTINUE_DOWNLOAD, owid)
    end
    local slotName = string.gsub(mapTem:getName(), "mapTem", "")
    local index1 = index
    if ttype == 1 then
      index1 = mapTem:getParent():getParent():getCustomData()
    end
    if self.config[index1].item_id then
      standReportEvent("3", self.config[index1].item_id, "DownloadMap", "map_continue", {
        cid = tostring(owid),
        slot = slotName
      })
    end
  end
  
  local function runGameCallBack(obj, context)
    local mapTem = obj:getParent()
    local data = mapTem:getCustomData()
    local sucess, owid, index = self:ParseCustomData(data)
    if sucess then
      GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_ENTERWORLD, owid, {
        cardId = self.config[index].item_id
      })
    end
  end
  
  local function waitDownloadCallBack(obj, context)
    local mapTem = obj:getParent()
    local data = mapTem:getCustomData()
    local sucess, owid, index = self:ParseCustomData(data)
    if sucess then
      GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(nil, owid)
    end
  end
  
  local function refreshCallBack(obj, context)
    local index = obj:getCustomData()
    if 0 < index then
      self:RequireMaps(index)
    end
    if self.config[index].item_id then
      standReportEvent("3", self.config[index].item_id, "RefreshButton", "click")
    end
  end
  
  local function picClickCallBack(obj, context)
    local mapTem = obj:getParent()
    local data = mapTem:getCustomData()
    local sucess, owid, index, ctype = self:ParseCustomData(data)
    if sucess then
      ShowMiniWorksMapDetailByMapID(owid)
      print("####Ping####: ShowMiniWorksMapDetailByMapID open MapDetail:", owid)
    end
    local index1
    if ctype == 0 then
      index1 = index
    elseif ctype == 1 then
      index1 = mapTem:getParent():getParent():getCustomData()
    end
    if index1 and type(index1) == "number" and self.config[index1] and self.config[index1].item_id then
      standReportEvent("3", self.config[index1].item_id, "MapCard", "click", {
        cid = tostring(owid)
      })
    end
  end
  
  local function mapMoreBtCallBack(obj, context)
    local parent = obj:getParent()
    local index = parent:getCustomData()
    self:OpenMoreMapDetail(obj, context)
    print("mapMoreBtCallBack_config:", self.config)
    print("mapMoreBtCallBack_config_index:", index)
    if self.config and self.config[index] and self.config[index].item_id then
      standReportEvent("3", self.config[index].item_id, "ClickMore", "click")
    end
  end
  
  local function specialListMoreBtCallBack(obj, context)
    local parent = obj:getParent()
    local index1 = parent:getParent():getCustomData()
    local index2 = parent:getCustomData()
    self:OpenTopicDetail(obj, context)
    local cfgData = self.config[index1]
    if cfgData and cfgData.item_id then
      standReportEvent("3", cfgData.item_id, "More", "click", {
        standby1 = cfgData.data[index2].id
      })
    end
  end
  
  local function specialLoaderCallBack(obj, context)
    local parent = obj:getParent()
    local index1 = parent:getParent():getCustomData()
    local index2 = obj:getCustomData()
    if index1 and type(index1) == "number" and index2 and type(index2) == "number" then
      if index2 == 1 then
        if check_topic_link_open() then
          local web = ClientUrl:GetUrlString("HttpDeveloperCenter", "/activity/apply-quality-map/index.html")
          local tmpCfg = ns_version.work_space
          if tmpCfg and tmpCfg.vipInviteUrl then
            web = tmpCfg.vipInviteUrl
          end
          local url = string.format("s6_%s?from=2&portrait=1", web)
          print("NewMiniWorksMainCtrl:specialLoaderCallBack url:", url)
          open_http_link(url)
        else
          self:OpenTopicDetail(obj, context)
        end
      else
        self:OpenTopicDetail(obj, context)
      end
    end
    local cfgData = self.config[index1]
    if cfgData and cfgData.item_id then
      standReportEvent("3", cfgData.item_id, "SubjectCard", "click", {
        standby1 = cfgData.data[index2].id
      })
    end
  end
  
  local function specialMoreBtCallBack(obj, context)
    local index = obj:getCustomData()
    MiniworksGotoLabel(4)
    local index = obj:getCustomData()
    local cfgData = self.config[index]
    if cfgData and cfgData.item_id then
      standReportEvent("3", cfgData.item_id, "ClickMore", "click")
    end
  end
  
  local function joinNowBtCallBack(obj, context)
    local mapTem = obj:getParent()
    local data = mapTem:getCustomData()
    local index1 = mapTem:getParent():getCustomData()
    local slotName = string.gsub(mapTem:getName(), "mapTem", "")
    local sucess, owid, index = self:ParseCustomData(data)
    if sucess then
      standReportEvent(3, self.config[index1].item_id, "QuickStart", "click", {
        cid = tostring(owid),
        slot = slotName
      })
      GetInst("NewMiniWorksService"):RequestJoinNow(owid, self.config[index1].item_id)
    end
  end
  
  local function shieldBtCallBack(obj, context)
    local param = {}
    local mapTem = obj:getParent()
    local data = mapTem:getCustomData()
    local index1 = mapTem:getParent():getCustomData()
    local slotName = string.gsub(mapTem:getName(), "mapTem", "")
    local sucess, owid, index = self:ParseCustomData(data)
    self.curParentFrameName = mapTem
    if sucess then
      ReqMapInfo({owid}, function(maps)
        if maps and 0 < #maps then
          local map = maps[1]
          param.label = map.label
          param.mapID = owid
          param.author = map.author_name
          GetInst("MiniUIManager"):OpenUI("shieldFrame", "miniui/miniworld/mapShield", "MapShieldAutoGen", param)
        end
      end)
    end
  end
  
  local function undoBtCallBack(obj, context)
    local mapTem = obj:getParent()
    local data = mapTem:getCustomData()
    local sucess, owid, index = self:ParseCustomData(data)
    local mapShieldCacheList = GetMapShieldCacheList() or {}
    for i = 1, #mapShieldCacheList do
      if tostring(owid) == tostring(mapShieldCacheList[i].value) then
        table.remove(mapShieldCacheList, i)
        break
      end
    end
    self:HideShieldCover(mapTem)
  end
  
  local downloadBt, downloadIngBt, pauseBt, runGameBt, child, list, layout, mapName, mapTem, specialTitlenum, specialTitle, refreshBt, moreBt, waitBt, specialMoreBt, joinNowBt, shieldBtn, undoBtn
  local config = self.config
  for i = 1, #config do
    child = self.content:getChild("child" .. i)
    if config[i].type == 0 then
      layout = config[i].layout
      if layout <= 0 then
        layout = 1
      elseif 4 < layout then
        layout = 4
      end
      local max = layout * 4
      for j = 1, max do
        mapTem = child:getChild("mapTem" .. j)
        downloadBt = mapTem:getChild("downloadBt")
        downloadIngBt = mapTem:getChild("downloadIngBt")
        pauseBt = mapTem:getChild("pauseBt")
        runGameBt = mapTem:getChild("runGameBt")
        waitBt = mapTem:getChild("waitDownloadBt")
        loader = mapTem:getChild("mapImage")
        joinNowBt = mapTem:getChild("joinNowBt1")
        shieldBtn = mapTem:getChild("shieldBtn")
        undoBtn = mapTem:getChild("undoBtn")
        GetInst("MiniUIEventDispatcher"):addEventListener(downloadBt, UIEventType_Click, downloadClickCallBack)
        GetInst("MiniUIEventDispatcher"):addEventListener(downloadIngBt, UIEventType_Click, downloadingCallBack)
        GetInst("MiniUIEventDispatcher"):addEventListener(pauseBt, UIEventType_Click, pauseCallBack)
        GetInst("MiniUIEventDispatcher"):addEventListener(runGameBt, UIEventType_Click, runGameCallBack)
        GetInst("MiniUIEventDispatcher"):addEventListener(waitBt, UIEventType_Click, waitDownloadCallBack)
        GetInst("MiniUIEventDispatcher"):addEventListener(loader, UIEventType_Click, picClickCallBack)
        GetInst("MiniUIEventDispatcher"):addEventListener(joinNowBt, UIEventType_Click, joinNowBtCallBack)
        GetInst("MiniUIEventDispatcher"):addEventListener(shieldBtn, UIEventType_Click, shieldBtCallBack)
        GetInst("MiniUIEventDispatcher"):addEventListener(undoBtn, UIEventType_Click, undoBtCallBack)
        if GetMapShieldConfig() then
          shieldBtn:setVisible(true)
        end
      end
      refreshBt = child:getChildByPath("top.refreshBt")
      GetInst("MiniUIEventDispatcher"):addEventListener(refreshBt, UIEventType_Click, refreshCallBack)
      moreBt = child:getChild("moreBt")
      GetInst("MiniUIEventDispatcher"):addEventListener(moreBt, UIEventType_Click, mapMoreBtCallBack)
    elseif config[i].type == 1 then
      specialTitlenum = config[i].data and #config[i].data or 0
      for i = 1, specialTitlenum do
        specialTitle = child:getChild("title" .. i)
        if specialTitle then
          list = specialTitle
          for j = 1, 6 do
            mapTem = list:getChild("mapTem" .. j)
            downloadBt = mapTem:getChild("downloadBt")
            downloadIngBt = mapTem:getChild("downloadIngBt")
            pauseBt = mapTem:getChild("pauseBt")
            runGameBt = mapTem:getChild("runGameBt")
            waitBt = mapTem:getChild("waitDownloadBt")
            loader = mapTem:getChild("mapImage")
            GetInst("MiniUIEventDispatcher"):addEventListener(downloadBt, UIEventType_Click, downloadClickCallBack)
            GetInst("MiniUIEventDispatcher"):addEventListener(downloadIngBt, UIEventType_Click, downloadingCallBack)
            GetInst("MiniUIEventDispatcher"):addEventListener(pauseBt, UIEventType_Click, pauseCallBack)
            GetInst("MiniUIEventDispatcher"):addEventListener(runGameBt, UIEventType_Click, runGameCallBack)
            GetInst("MiniUIEventDispatcher"):addEventListener(waitBt, UIEventType_Click, waitDownloadCallBack)
            GetInst("MiniUIEventDispatcher"):addEventListener(loader, UIEventType_Click, picClickCallBack)
          end
          moreBt = list:getChild("moreBt")
          GetInst("MiniUIEventDispatcher"):addEventListener(moreBt, UIEventType_Click, specialListMoreBtCallBack)
        end
        loader = specialTitle:getChild("img")
        GetInst("MiniUIEventDispatcher"):addEventListener(loader, UIEventType_Click, specialLoaderCallBack)
      end
      specialMoreBt = child:getChild("moreBtn")
      GetInst("MiniUIEventDispatcher"):addEventListener(specialMoreBt, UIEventType_Click, specialMoreBtCallBack)
    end
  end
  
  local function searchClickCallBack(obj, context)
    standReportEvent("54", "SEARCH_ENTRY_NEW", "SearchEntryNew", "click", {standby1 = 3})
    GetInst("NSearchPlatformService"):ShowSearchPlatform(NSearchPlatformEntrance.MiniWorks)
    return
  end
  
  local searchBt = self.rootNode:getChild("searchBt")
  GetInst("MiniUIEventDispatcher"):addEventListener(searchBt, UIEventType_Click, searchClickCallBack)
end

function NewMiniWorksMainCtrl:OpenMoreMapDetail(obj, context, jumpIdx1, jumpIdx2)
  local index
  local index2 = self.recommand.index
  if obj then
    local parent = obj:getParent()
    index = parent:getCustomData()
    EnterMainMenuInfo.MiWorkMoreMapDetailIndex1 = index
    EnterMainMenuInfo.MiWorkMoreMapDetailIndex2 = index2
  end
  if jumpIdx1 and jumpIdx2 then
    index = jumpIdx1
    index2 = jumpIdx2
  end
  if index and type(index) == "number" then
    UIPackage:addPackage("miniui/miniworld/common_comp")
    GetInst("MiniUIManager"):OpenUI("MiniWorksDetails", "miniui/miniworld/newMiniWorks", "MiniWorksDetailsAutoGen", {
      config = self.config,
      fromeIdx = index,
      cachePos = index2
    })
  end
end

function NewMiniWorksMainCtrl:OpenTopicDetail(obj, context, jumpIdx1, jumpIdx2)
  local index1, index2
  if obj then
    local parent = obj:getParent()
    index1 = parent:getParent():getCustomData()
    index2 = parent:getCustomData()
    EnterMainMenuInfo.MiWorkTopicIndex1 = index1
    EnterMainMenuInfo.MiWorkTopicIndex2 = index2
  end
  if jumpIdx1 and jumpIdx2 then
    index1 = jumpIdx1
    index2 = jumpIdx2
  end
  if index1 and type(index1) == "number" and index2 and type(index2) == "number" then
    UIPackage:addPackage("miniui/miniworld/common_comp")
    GetInst("MiniUIManager"):OpenUI("MiniWorksTopics", "miniui/miniworld/newMiniWorks", "MiniWorksTopicsAutoGen", {
      config = self.config[index1].data[index2],
      item_id = self.config[index1].item_id
    })
  end
end

function NewMiniWorksMainCtrl:Refresh()
  self.isClose = false
  local guide_condition = GetInst("GuideCondition")
  local guide_config = GetInst("GuideConfig")
  if guide_condition and guide_config and not guide_config:IsUseOldConfig() then
    guide_condition:SetViewPageTimes(GuidePage.MoreWords)
  end
  GetInst("MiniUIGuideMgr"):U1CheckGuide({
    SceneId = EGuideScene.MoreGame
  })
  if self.loadData then
    if self.content then
      self.content:getScrollPane():scrollTop()
    end
    if not self.firstLoad then
      self:RequireAll()
    else
      self.firstLoad = false
    end
  else
    ReqMainPageData()
  end
  getglobal("MiniWorksFrameNSearchBtn"):Hide()
  local searchBt = self.rootNode:getChild("searchBt")
  local service = GetInst("NSearchPlatformService")
  searchBt:setVisible(true)
end

function NewMiniWorksMainCtrl:Reset()
end

function NewMiniWorksMainCtrl:FGUIHandleEvent(eventName)
end

function NewMiniWorksMainCtrl:ErrorRefresh(force)
  if not self.loadData then
    ReqMainPageData()
  elseif force then
    self:RequireAll()
  end
end

function NewMiniWorksMainCtrl:RspMaps(index)
  if self.isClose then
    return
  end
  local data = self.model:GetMapData(index)
  local mapType = self.model:GetMapType(index)
  self.view:RebuildOwidToUIMap(data, self.config[index], index)
  self.view:RefreshByIndex(index, data, mapType)
end

function NewMiniWorksMainCtrl:MergeTable(tab1, tab2)
  for i = 1, #tab2 do
    table.insert(tab1, tab2[i])
  end
end

function NewMiniWorksMainCtrl:ParseCustomData(str)
  if type(str) ~= "string" then
    return false, 0, 0, 0
  end
  local _, _, owid, index, mapType = string.find(str, "(.+)|(.+)|(.+)")
  owid = tonumber(owid)
  index = tonumber(index)
  mapType = tonumber(mapType)
  return true, owid, index, mapType
end

function NewMiniWorksMainCtrl:RequireMaps(index, is_first)
  local config
  
  local function RecommandCallback(data, cindex, mapType)
    if not self.model then
      return
    end
    if not getglobal("MiniWorksFrame"):IsShown() or GetCurLabel() ~= 7 then
      return
    end
    self.model:SetMapData(cindex, data)
    self.model:SetMapType(cindex, mapType)
    self:RspMaps(cindex)
    if self.config[index].item_id then
      standReportEvent("3", self.config[index].item_id, "RefreshButton", "view")
      standReportEvent("3", self.config[index].item_id, "ClickMore", "view")
      if data then
        for _, owid in ipairs(data) do
          standReportEvent("3", self.config[index].item_id, "MapCard", "view", {
            cid = tostring(owid)
          })
        end
      end
    end
  end
  
  local function RspCallBack(data, cindex)
    if not self.model then
      return
    end
    if not getglobal("MiniWorksFrame"):IsShown() or GetCurLabel() ~= 7 then
      return
    end
    self.model:SetMapData(cindex, data)
    self:RspMaps(cindex)
    if self.config[index].item_id and self.config[index].data then
      for _, tdata in ipairs(self.config[index].data) do
        standReportEvent("3", self.config[index].item_id, "SubjectCard", "view", {
          standby1 = tdata.id
        })
        standReportEvent("3", self.config[index].item_id, "More", "view", {
          standby1 = tdata.id
        })
      end
      if data then
        for _, owid in ipairs(data) do
          standReportEvent("3", self.config[index].item_id, "MapCard", "view", {
            cid = tostring(owid)
          })
        end
      end
      standReportEvent("3", self.config[index].item_id, "ClickMore", "view")
    end
  end
  
  local function SpecialCallback(data, cindex)
    GetInst("NewMiniWorksService"):RequireMapDetails(data, cindex, RspCallBack)
  end
  
  config = self.config[index]
  if not config then
    return
  end
  if config.type == 0 then
    local layout = config.layout
    if layout <= 0 then
      layout = 1
    elseif 4 < layout then
      layout = 4
    end
    local num = layout * 4
    if config.card == 2 then
      SpecialCallback(config.map_list, index)
    else
      GetInst("NewMiniWorksService"):RequireData(config.http, num, index, RecommandCallback, is_first)
    end
  elseif config.type == 1 then
    local data = {}
    for j = 1, #config.data do
      self:MergeTable(data, config.data[j].subjectid_map)
    end
    SpecialCallback(data, index)
  end
end

function NewMiniWorksMainCtrl:RequireAll(is_first)
  self.idsLoadTime = getServerTime()
  self.view:ClearOwidToUIMap()
  for i = 1, #self.config do
    self:RequireMaps(i, is_first)
  end
end

function NewMiniWorksMainCtrl:CheckIfCacheOverTime()
  local now_ = getServerTime()
  self.idsLoadTime = self.idsLoadTime or 0
  local pastTime = ns_version and ns_version.first_page_cache_time or 300
  if now_ > self.idsLoadTime and pastTime < now_ - self.idsLoadTime then
    return true
  end
  return false
end

function NewMiniWorksMainCtrl:ShowShieldCover(shieldReason)
  self.view:ShowShieldCover(self.curParentFrameName, shieldReason)
end

function NewMiniWorksMainCtrl:HideShieldCover(parentFrameName)
  self.view:HideShieldCover(parentFrameName)
end
