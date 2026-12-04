local view = Class("v2GameFeatureView", ClassList.UIBaseView)
local lastModule
local worldTypeTable = {
  [2] = {
    nameID = 418,
    normalIcon = "icon_adv_mini"
  },
  [3] = {
    nameID = 419,
    normalIcon = "icon_create_mini"
  },
  [4] = {
    nameID = 420,
    normalIcon = "icon_battle_mini"
  },
  [5] = {
    nameID = 421,
    normalIcon = "icon_elec_mini"
  },
  [6] = {
    nameID = 422,
    normalIcon = "icon_puzzle_mini"
  },
  [7] = {
    nameID = 423,
    normalIcon = "icon_run_mini"
  },
  [8] = {
    nameID = 3027,
    normalIcon = "icon_other_mini"
  }
}

function view:Create(param)
  return ClassList[self.className].new(param)
end

function view:Init(param)
  self.super.Init(self, param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self:SetFrameLevelUp()
end

function view:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.pageList = self.root:getChild("pageList")
  widgets.typeController = self.root:getController("c1")
  widgets.typeMark1 = self.root:getChild("mark1")
  widgets.typeMark2 = self.root:getChild("mark2")
  widgets.typeMark3 = self.root:getChild("mark3")
  widgets.typeMark4 = self.root:getChild("mark4")
  widgets.typeMark5 = self.root:getChild("mark5")
  widgets.typeMark6 = self.root:getChild("mark6")
  widgets.refreshBtn = self.root:getChild("refreshBtn")
  widgets.searchBtn = self.root:getChild("searchBtn")
  widgets.typeMark1:setVisible(false)
  widgets.typeMark2:setVisible(false)
  widgets.typeMark3:setVisible(false)
  widgets.typeMark4:setVisible(false)
  widgets.typeMark5:setVisible(false)
  widgets.typeMark6:setVisible(false)
end

function view:SetTableNum(num)
  if not tolua.isnull(self.widgets.pageList) then
    print("v2GameFeature SetTableNum: ", num)
    self.widgets.pageList:setNumItems(num)
  end
end

function view:getNextOffset(lastItem, lastOffset)
  local eachOffset = 0
  local lastItemWidth = 0
  if lastItem then
    lastItemWidth = lastItem:getWidth()
    eachOffset = 20
  end
  return lastOffset + eachOffset + lastItemWidth
end

function view:hideAllMarks()
  if not self.root then
    return
  end
  for i = 1, 6 do
    self.root:getChild("mark" .. i):setVisible(false)
  end
end

function view:UpdateTopTypeMarks(moduleData)
  if lastModule == moduleData then
    return
  end
  if not tolua.isnull(self.widgets.pageList) then
    if multiGameFeatureMgr:getV2HashTagNeedShow() then
      local num = #moduleData
      local lastOffset = 190
      local lastItem
      print("UpdateTopTypeMarks: dataLength ", num)
      if multiGameFeatureServer:getHasRecent() then
        self.widgets.typeController:setSelectedIndex(0)
        for i = 1, 6 do
          if i <= num then
            print("xxx===: ", moduleData[i].module_name)
            self.root:getChild("mark" .. i):setVisible(true)
            self.root:getChild("mark" .. i):setText(moduleData[i].module_name)
          else
            self.root:getChild("mark" .. i):setVisible(false)
          end
          lastOffset = self:getNextOffset(lastItem, lastOffset)
          lastItem = self.root:getChild("mark" .. i)
          self.root:getChild("mark" .. i):setPosition(lastOffset, 70)
        end
      else
        for i = 1, 6 do
          if i <= num + 1 then
            self.root:getChild("mark" .. i):setVisible(1 < i)
            if 1 < i then
              print("xxx===: ", moduleData[i - 1].module_name)
              self.root:getChild("mark" .. i):setText(moduleData[i - 1].module_name)
              if i <= 2 then
                if i == 1 then
                  lastOffset = self:getNextOffset(nil, lastOffset) - 190
                else
                  lastOffset = self:getNextOffset(nil, lastOffset)
                end
              else
                lastOffset = self:getNextOffset(lastItem, lastOffset)
              end
              self.root:getChild("mark" .. i):setPosition(lastOffset, 70)
              lastItem = self.root:getChild("mark" .. i)
            end
          else
            self.root:getChild("mark" .. i):setVisible(false)
          end
        end
        self.widgets.typeController:setSelectedIndex(1)
      end
      local _module = multiGameFeatureMgr.cfg.modulesetting[1]
      local _moduleId = _module and _module.module_id or 1000
      standReportEvent("10", "MINI_MUTIPLAYERLOBBY_FEACON_1", "TabSwitch", "active", {
        standby4 = _moduleId or 1000,
        standby5 = 0
      })
      lastModule = moduleData
    else
      local currPos = self.widgets.pageList:getPosition()
      self.widgets.pageList:setSize(self.widgets.pageList:getWidth(), 582)
      self.widgets.pageList:setPosition(currPos.x, 125)
      currPos = self.widgets.pageList:getPosition()
      for i = 1, 6 do
        self.root:getChild("mark" .. i):setVisible(false)
      end
      self.widgets.pageList:setSize(self.widgets.pageList:getWidth(), self.widgets.pageList:getHeight() + 40)
      self.widgets.pageList:setPosition(currPos.x, currPos.y - 40)
      lastModule = nil
    end
  end
end

function view:OnShow()
  self.openTime = os.time()
  self.m_cacheMapItems = {}
  self:SetFrameLevelUp()
end

function view:AutoAdapterMiniLobbyScreen()
  if tolua.isnull(self.root) then
    return
  end
  local MiniUIManager = GetInst("MiniUIManager")
  MiniUIManager:AdaptScreenByParam(self.root, {needAdapt = true})
end

function view:SetFrameLevelDown()
  if tolua.isnull(self.root) then
    return
  end
  local frameLevel = getglobal("RoomFrame"):GetFrameLevel() - 1
  self.root:SetFrameLevel(frameLevel)
end

function view:SetFrameLevelUp()
  if tolua.isnull(self.root) then
    return
  end
  local frameLevel = getglobal("RoomFrame"):GetFrameLevel() + 1
  self.root:SetFrameLevel(frameLevel)
  threadpool:delay(10, function()
    if tolua.isnull(self.root) then
      return
    end
    local package = UIPackage:getByName("multi_game_feature")
    if package and multiGameFeatureMgr.cfg and multiGameFeatureMgr.cfg.modulesetting then
      self:SetTableNum(#multiGameFeatureMgr.cfg.modulesetting)
    end
  end)
end

function view:CalculateShowHeight(tableIdx)
  local isRecent = multiGameFeatureServer:getHasRecent() and tableIdx == 1
  local renderData = multiGameFeatureMgr.cfg.modulesetting[tableIdx]
  local columnCount, offsetH = 0, 0
  local elementSize = 0
  for i, v in ipairs(renderData.maps) do
    local mapsize = v.mapsize
    if not isRecent then
      if mapsize == 1 or mapsize == 2 then
        elementSize = elementSize + 2
      else
        elementSize = elementSize + 1
      end
    else
      elementSize = elementSize + 1
    end
  end
  local _, appendNum = math.modf(elementSize / 4)
  local endMapSize = renderData.maps[#renderData.maps].mapsize
  if not isRecent and (appendNum ~= 0 and endMapSize == 1 or endMapSize == 2) then
    elementSize = elementSize + 2
  end
  if multiGameFeatureMgr:getV2FeatureABTestResult() == 2 then
    if multiGameFeatureServer:getHasRecent() and tableIdx == 1 then
      offsetH = 46 + math.ceil(elementSize / 5) * 120
      columnCount = 5
    else
      offsetH = 46 + math.ceil(elementSize / 3) * 255
      columnCount = 3
    end
  elseif multiGameFeatureServer:getHasRecent() and tableIdx == 1 then
    offsetH = 46 + math.ceil(elementSize / 5) * 120
    columnCount = 5
  else
    offsetH = 46 + math.ceil(elementSize / 2) * 140
    columnCount = 2
  end
  return offsetH, columnCount
end

function view:RenderTableItem(item, idx)
  local renderData = multiGameFeatureMgr.cfg.modulesetting[idx]
  local offsetH = 0
  local columnCount = 0
  offsetH, columnCount = self:CalculateShowHeight(idx)
  item:setSize(item:getWidth(), offsetH)
  local list = item:getChild("List")
  local tableName = item:getChild("tittleTxt")
  local refreshBtn = item:getChild("refreshBtn")
  local recentCountTxt = item:getChild("recentTxt")
  list:setColumnCount(columnCount)
  if columnCount == 5 then
    list:setColumnGap(20)
  elseif columnCount == 3 then
    list:setColumnGap(16)
  else
    list:setColumnGap(10)
  end
  tableName:setText(renderData.module_name)
  item:setCustomData({
    module_id = renderData.module_id,
    dataIndex = idx
  })
  if multiGameFeatureServer:getHasRecent() and idx == 1 and multiGameFeatureMgr.cfg.basesetting[1].recent_num then
    recentCountTxt:setVisible(true)
    recentCountTxt:setText(string.format(GetS(55265), multiGameFeatureMgr.cfg.basesetting[1].recent_num))
  else
    recentCountTxt:setVisible(false)
  end
  self:SetTableListByV3(idx, item)
end

local renderType = {
  mostBigHorItem = "mostBigHorItem",
  mostBigHorItem_2 = "mostBigHorItem_2",
  mostHorItem = "mostHorItem"
}

function view:DealRenderData(renderData)
  local isLeftData = true
  local groupTable = {}
  local i = 1
  while i <= #renderData do
    local mapData = renderData[i]
    local groupData = {
      renderData = {
        [1] = nil,
        [2] = nil
      },
      renderType = renderType.mostHorItem,
      index = i
    }
    if mapData.mapsize == 2 or mapData.mapsize == 1 then
      groupData.renderType = renderType.mostBigHorItem
      groupData.renderData[1] = mapData
    else
      local nextMapData = renderData[i + 1]
      if nextMapData then
        if nextMapData.mapsize == 2 or nextMapData.mapsize == 1 then
          groupData.renderType = renderType.mostHorItem
          groupData.renderData[1] = mapData
        else
          if isLeftData then
            groupData.renderType = renderType.mostHorItem
            groupData.renderData[1] = mapData
            table.insert(groupTable, deep_copy_table(groupData))
            isLeftData = not isLeftData
            groupData.renderType = renderType.mostHorItem
            groupData.renderData[1] = nextMapData
            groupData.index = i + 1
          else
            groupData.renderType = renderType.mostBigHorItem_2
            groupData.renderData[1] = mapData
            groupData.renderData[2] = nextMapData
          end
          i = i + 1
        end
      else
        if mapData.mapsize == 2 or mapData.mapsize == 1 then
          groupData.renderType = renderType.mostBigHorItem
        else
          groupData.renderType = renderType.mostHorItem
        end
        groupData.renderData[1] = mapData
      end
    end
    table.insert(groupTable, groupData)
    isLeftData = not isLeftData
    i = i + 1
  end
  return groupTable
end

function view:SetTableListByV3(tableIndex, tableItem)
  local tableList = tableItem:getChild("List")
  tableList:removeChildrenToPool()
  local renderData = multiGameFeatureMgr.cfg.modulesetting[tableIndex]
  local showData = self:DealRenderData(renderData.maps)
  if multiGameFeatureServer:getHasRecent() and tableIndex == 1 then
    MiniLog("render recent map data is", table2json(renderData.maps))
    for i, v in ipairs(renderData.maps) do
      local item = UIPackage:createObject("multi_game_feature", "recentHorItem")
      tableList:addChild(item)
      self:RenderMapItem(item, i, tableItem)
    end
  else
    MiniLog("render showData data is", table2json(showData))
    for i, v in ipairs(showData) do
      local item = UIPackage:createObject("multi_game_feature", v.renderType)
      tableList:addChild(item)
      if v.renderType == renderType.mostBigHorItem or v.renderType == renderType.mostHorItem then
        self:RenderMapItem(item, v.index, tableItem)
        item:setName(v.index)
      end
      if v.renderType == renderType.mostBigHorItem_2 then
        local cell1 = item:getChild("item_1")
        local cell2 = item:getChild("item_2")
        self:RenderMapItem(cell1, v.index, tableItem)
        cell1:setName(v.index)
        self:RenderMapItem(cell2, v.index + 1, tableItem)
        cell2:setName(v.index + 1)
      end
    end
  end
  for i, v in ipairs(showData) do
    if not multiGameFeatureServer:getHasRecent() or tableIndex == 1 then
    else
    end
  end
end

function view:getReportMapItemData(mapData, modelId)
  local slot = {}
  local cid = {}
  for i, v in ipairs(mapData) do
    table.insert(slot, i)
    table.insert(cid, v.wid)
  end
  return {
    slot = table.concat(slot, ","),
    cid = table.concat(cid, ","),
    standby4 = modelId
  }
end

local showTipTime = 0

function view:OnMapListScroll(obj, item)
  local scroll = obj:getScrollPane()
  local refreshCtrl = item:getController("refreshTip")
  local idx = item:getCustomData().module_id
  local dataIndex = item:getCustomData().dataIndex
  local refreshData = multiGameFeatureMgr.cfg.modulesetting[dataIndex]
end

function view:setShowCount(txt, count)
  local StrDownNum = count
  if tonumber(count) then
    if lang_show_as_K() and 1000 < count then
      if 1000000 <= count then
        StrDownNum = string.format("%0.1f", count / 1000 / 1000) .. "M"
      else
        StrDownNum = string.format("%0.1f", count / 1000) .. "K"
      end
    elseif 10000 < count then
      StrDownNum = string.format("%0.1f", count / 10000) .. GetS(3841)
    else
      StrDownNum = count
    end
  end
  txt:setText(string.format("%s %s", StrDownNum, GetS(3855)))
end

function view:RefreshRoomInfos(infos)
  if not infos then
    return
  end
  local _isShowRoomAndPlayer = multiGameFeatureMgr:IsShowRoomAndPlayer()
  for mapId, _roomInfo in pairs(infos) do
    local item = self.m_cacheMapItems[tostring(mapId)]
    if item then
      local _roomInfoController = item:getController("roomInfo")
      if _roomInfoController then
        if _isShowRoomAndPlayer then
          _roomInfoController:setSelectedIndex(1)
          local _roomCnt = item:getChildByPath("roomTxt")
          if _roomCnt then
            _roomCnt:setText(tostring(_roomInfo.room_count))
          end
          local _playerCnt = item:getChildByPath("playerTxt")
          if _playerCnt then
            _playerCnt:setText(tostring(_roomInfo.player_count))
          end
        else
          _roomInfoController:setSelectedIndex(0)
        end
      end
    end
  end
end

function view:RenderMapItem(item, idx, tableItem)
  local tableIndex = tableItem:getCustomData().dataIndex
  local renderData = multiGameFeatureMgr.cfg.modulesetting[tableIndex]
  local mapData = renderData.maps[idx]
  print("\230\181\139\232\175\149\229\141\149\228\184\170\229\156\176\229\155\190 mapData=", mapData.name, ",label=", mapData.wordtype, ",str=", _reportDef.classifyDict[tostring(mapData.wordtype)])
  local mapNameTxt = item:getChild("mapNameTxt")
  local likeTxt = item:getChild("likeTxt")
  local likeIcon = item:getChild("likeImg")
  local userTxt = item:getChild("userTxt")
  local mapTypeTxt = item:getChild("mapTypeTxt")
  local mapImg = item:getChild("mapImg")
  local joinBtn = item:getChild("joinBtn")
  local mapTypeImg = item:getChild("mapTypeImg")
  local mapBtn = item:getChild("btn")
  local recommendGroup = item:getChild("recommendGroup")
  local recommendMapTag = item:getChild("mapTag")
  local recommendMapTagTxt = item:getChild("mapTagTxt")
  local likeGroup = item:getChild("likeGroup")
  local mapTypeGroup = item:getChild("mapTypeGroup")
  if multiGameFeatureServer:getHasRecent() and tableIndex ~= 1 then
    if mapData.recommend_type then
      local recommendInfo = RoomRecommendInfo[mapData.recommend_type]
      recommendGroup:setVisible(true)
      recommendMapTag:setURL("ui://multi_game_feature/imgs/" .. recommendInfo.img)
      recommendMapTagTxt:setText(GetS(recommendInfo.str))
    else
      recommendGroup:setVisible(false)
    end
    likeGroup:setVisible(true)
    if IsMapCollected(mapData.wid) then
      likeIcon:setURL("ui://multi_game_feature/imgs/icon_like_n")
    else
      likeIcon:setURL("ui://multi_game_feature/imgs/icon_like_gray")
    end
    if multiGameFeatureMgr:getV2FeatureABTestResult() == 2 then
      mapTypeGroup:setVisible(true)
    end
    if multiGameFeatureMgr:getV2FeatureABTestResult() == 3 then
      self.m_cacheMapItems[tostring(mapData.wid)] = item
    end
  else
    if multiGameFeatureServer:getHasRecent() then
      recommendGroup:setVisible(false)
      likeGroup:setVisible(false)
      mapTypeGroup:setVisible(false)
    else
      recommendGroup:setVisible(true)
      likeGroup:setVisible(true)
      if IsMapCollected(mapData.wid) then
        likeIcon:setURL("ui://multi_game_feature/imgs/icon_like_n")
      else
        likeIcon:setURL("ui://multi_game_feature/imgs/icon_like_gray")
      end
      if multiGameFeatureMgr:getV2FeatureABTestResult() == 2 then
        mapTypeGroup:setVisible(true)
      end
      if mapData.recommend_type then
        local recommendInfo = RoomRecommendInfo[mapData.recommend_type]
        recommendGroup:setVisible(true)
        recommendMapTag:setURL("ui://multi_game_feature/imgs/" .. recommendInfo.img)
        recommendMapTagTxt:setText(GetS(recommendInfo.str))
      else
        recommendGroup:setVisible(false)
      end
    end
    if multiGameFeatureMgr:getV2FeatureABTestResult() == 3 then
      self.m_cacheMapItems[tostring(mapData.wid)] = item
    end
  end
  local _roomInfoController = item:getController("roomInfo")
  if _roomInfoController then
    if multiGameFeatureMgr:IsShowRoomAndPlayer() then
      _roomInfoController:setSelectedIndex(1)
    else
      _roomInfoController:setSelectedIndex(0)
    end
  end
  mapNameTxt:setText(mapData.name)
  self:setShowCount(likeTxt, mapData.collectc)
  self:RefreshRoomInfos(multiGameFeatureMgr.cfg.roomInfos)
  joinBtn:setCustomData(mapData.wid)
  local customData = {}
  customData.wid = mapData.wid
  customData.tableIndex = tableIndex
  customData.idx = idx
  item:setCustomData(customData)
  mapData.worldtype = tonumber(mapData.worldtype) or tonumber(mapData.wordtype)
  if worldTypeTable[mapData.worldtype] then
    mapTypeImg:setURL("ui://multi_game_feature/imgs/" .. worldTypeTable[mapData.worldtype].normalIcon)
    mapTypeTxt:setText(GetS(worldTypeTable[mapData.worldtype].nameID))
  end
  mapImg:setIcon(mapservice.thumbnailDefaultTexture)
  if mapData.map_cover and mapData.map_cover ~= "" then
    multiGameFeatureMgr:SetFeatureCustomImg(mapImg, mapData)
  else
    local mapInfo = {
      owid = mapData.wid,
      download_thumb_md5 = mapData.thumb_md5,
      download_node = mapData.node,
      download_dir = mapData.dir
    }
    if mapInfo.download_dir and mapInfo.download_node and mapInfo.download_thumb_md5 then
      local server_url = mapservice.thumbnailServers[1]
      local url = ServerUrlReplaceNode(server_url, mapInfo.download_node) .. tostring(mapInfo.download_node) .. "/" .. mapInfo.download_dir .. "/" .. mapInfo.download_thumb_md5 .. ".png"
      local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(url)
      if getFileExt(thumbnail_) == "png" then
        thumbnail_ = thumbnail_ .. "_"
      end
      
      local function SetCoverPicCallback(mapImg, fileName)
        if mapImg and not tolua.isnull(mapImg) then
          mapImg:setIcon(fileName)
        end
      end
      
      if gFunc_isStdioFileExist(thumbnail_) and 0 < gFunc_getStdioFileSize(thumbnail_) then
        SetCoverPicCallback(mapImg, thumbnail_)
      else
        if gFunc_isStdioFileExist(thumbnail_) then
          gFunc_deleteStdioFile(thumbnail_)
        end
        ns_http.func.downloadPng(url, thumbnail_, nil, mapImg, SetCoverPicCallback)
      end
    end
  end
  if not item:getName() or not tonumber(item:getName()) then
    local function jumpToMap(obj, context)
      local customData = item:getCustomData()
      
      local wid = customData.wid
      local tableIndex = customData.tableIndex
      local idx = customData.idx
      local renderData = multiGameFeatureMgr.cfg.modulesetting[tableIndex]
      local mapData = renderData.maps[idx]
      multiGameFeatureMgr:SetCurrentOpenRoomInfo(mapData)
      local reportData = {
        cid = wid,
        slot = idx,
        standby4 = renderData.module_id or 1000
      }
      standReportEvent("10", "MINI_MUTIPLAYERLOBBY_FEACON_1", "JoinButton", "click", reportData)
      local joinInsertTb = {
        sceneid = "10",
        cardid = "MINI_MUTIPLAYERLOBBY_FEACON_1",
        compid = "JoinButton"
      }
      InsertStandReportGameJoinParamArg(joinInsertTb)
      GetInst("ReportGameDataManager"):NewGameJoinParam("10", "MINI_MUTIPLAYERLOBBY_FEACON_1", "JoinButton")
      GetInst("ReportGameDataManager"):SetJoinSlot(tostring(idx))
      GetInst("ReportGameDataManager"):SetGameJoinParamStandby4(tostring(renderData.module_id or 1000))
      setReportParamsCache("10", "MINI_MUTIPLAYERLOBBY_FEACON_1", "JoinButton", g_stat_game_src.multi_featuremap_quickjoin_to_join, {
        slot = tostring(idx),
        standby4 = tostring(renderData.module_id or 1000)
      })
      local mapIdTable = {}
      mapIdTable.mapId = tostring(wid)
      mapIdTable.type = launchGameEnterType.quickEnter
      mapIdTable.createRoomType = launchGameCreateRoomType.autoCreate
      mapIdTable.isSkipFakeLoading = true
      JsBridge:launchGame(mapIdTable)
    end
    
    local function clickMapItem()
      print("click mapItem ")
      local customData = item:getCustomData()
      local wid = customData.wid
      local tableIndex = customData.tableIndex
      local idx = customData.idx
      local renderData = multiGameFeatureMgr.cfg.modulesetting[tableIndex]
      local mapData = renderData.maps[idx]
      multiGameFeatureMgr:SetCurrentOpenRoomInfo(mapData)
      standReportEvent("10", "MINI_MUTIPLAYERLOBBY_FEACON_1", "SmallMapCard", "click", self:getMapItemClickReport(mapData, idx, renderData.module_id or 1000))
      ShowMapRoomByMapID(wid)
    end
    
    local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
    MiniUIEventDispatcher:addEventListenerWithCaller(joinBtn, UIEventType_Click, jumpToMap, self)
    MiniUIEventDispatcher:addEventListenerWithCaller(mapBtn, UIEventType_Click, clickMapItem, self)
  end
end

function view:getMapItemClickReport(mapData, idx, module_id)
  return {
    slot = idx,
    cid = mapData.wid,
    standby4 = module_id
  }
end
