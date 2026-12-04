local view = Class("multiGameFeatureView", ClassList.UIBaseView)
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
end

function view:SetTableNum(num)
  if not tolua.isnull(self.widgets.pageList) then
    self.widgets.pageList:setNumItems(num)
  end
end

function view:OnShow()
  self.openTime = os.time()
  self:SetFrameLevelUp()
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
    self:SetTableNum(#multiGameFeatureMgr.cfg.modulesetting)
  end)
end

function view:RenderTableItem(item, idx)
  local renderData = multiGameFeatureMgr.cfg.modulesetting[idx]
  local list = item:getChild("List")
  local tableName = item:getChild("tittleTxt")
  local refreshBtn = item:getChild("refreshBtn")
  tableName:setText(renderData.module_name)
  item:setCustomData({
    module_id = renderData.module_id,
    dataIndex = idx
  })
  if renderData.button_refresh then
    refreshBtn:setVisible(tonumber(renderData.button_refresh) == 1)
  end
  if not item:getName() or not tonumber(item:getName()) then
    local MiniUIComponents = GetInst("MiniUIComponents")
    local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
    
    local function refreshFunc()
      print("invoke refresh start")
      local idx = item:getCustomData().module_id
      local refreshCtrl = item:getController("refreshTip")
      if refreshCtrl:getSelectedIndex() == 1 then
        refreshCtrl:setSelectedIndex(0)
      end
      standReportEvent("10", "MINI_MUTIPLAYERLOBBY_FEACON_1", "Refresh", "click", {
        standby4 = renderData.module_id or 1000
      })
      multiGameFeatureServer:setRefreshData(tonumber(idx))
      multiGameFeatureServer:ReqConfig()
    end
    
    local function renderMapItem(_, comp, idx, obj)
      local ctrl = GetInst("MiniUIManager"):GetCtrl("multiGameFeature")
      ctrl:RenderMapItem(comp, idx, obj, item)
    end
    
    MiniUIComponents:setCallbackWithCaller(list, "GList.itemRenderer", renderMapItem, self)
    MiniUIEventDispatcher:addEventListenerWithCaller(refreshBtn, UIEventType_Click, refreshFunc, self)
    MiniUIEventDispatcher:addEventListenerWithCaller(list, UIEventType_Scroll, function(this, obj)
      this:OnMapListScroll(obj, item)
    end, self)
  end
  if renderData.module_name == GetS(55264) and multiGameFeatureServer:getHasMoreRecent() then
    list:setNumItems(#renderData.maps + 1)
  else
    list:setNumItems(#renderData.maps)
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
  if not refreshData.button_refresh or tonumber(refreshData.button_refresh) ~= 1 then
    return
  end
  if scroll and scroll.isRightMost then
    local b = scroll:isRightMost()
    if b and multiGameFeatureMgr:GetCanShowTip(idx) and os.time() - self.openTime > 2 then
      showTipTime = os.time()
      multiGameFeatureMgr:SetHasShowTip(idx)
      threadpool:delay(5, function()
        if not tolua.isnull(refreshCtrl) then
          refreshCtrl:setSelectedIndex(0)
        end
      end)
      refreshCtrl:setSelectedIndex(1)
      standReportEvent("10", "MINI_MUTIPLAYERLOBBY_FEACON_1", "Remindpopup", "view", {
        standby4 = refreshData.module_id or 1000
      })
    elseif 1 < os.time() - showTipTime then
      print("\232\191\152\229\142\159\228\186\134")
      local refreshCtrl = item:getController("refreshTip")
      refreshCtrl:setSelectedIndex(0)
    end
  end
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
  txt:setText(StrDownNum)
end

function view:RenderMapItem(item, idx, tableItem)
  local tableIndex = tableItem:getCustomData().dataIndex
  local renderData = multiGameFeatureMgr.cfg.modulesetting[tableIndex]
  local mapData = renderData.maps[idx]
  if idx == #renderData.maps then
    print("render to end")
  end
  local mapNameTxt = item:getChild("mapNameTxt")
  local likeTxt = item:getChild("likeTxt")
  local userTxt = item:getChild("userTxt")
  local mapTypeTxt = item:getChild("mapTypeTxt")
  local mapImg = item:getChild("mapImg")
  local joinBtn = item:getChild("joinBtn")
  local mapTypeImg = item:getChild("mapTypeImg")
  local mapBtn = item:getChild("btn")
  local noneTipTxt = item:getChild("noneTipTxt")
  local renderCtrl = item:getController("mapContent")
  if GetS(55265) then
    noneTipTxt:setText(string.format(GetS(55265), multiGameFeatureServer:getMaxNum()))
  else
    noneTipTxt:setText(string.format("\228\187\133\229\177\149\231\164\186\230\156\128\232\191\145\230\184\184\231\142\169\231\154\132%s\229\188\160\229\156\176\229\155\190", multiGameFeatureServer:getMaxNum()))
  end
  if not mapData then
    renderCtrl:setSelectedIndex(1)
    return
  else
    renderCtrl:setSelectedIndex(0)
  end
  mapNameTxt:setText(mapData.name)
  self:setShowCount(likeTxt, mapData.collectc)
  self:setShowCount(userTxt, mapData.play_count)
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
      local mapIdTable = {}
      mapIdTable.mapId = tostring(wid)
      mapIdTable.type = launchGameEnterType.quickEnter
      mapIdTable.createRoomType = launchGameCreateRoomType.autoCreate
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
  local mapData = renderData.maps[idx]
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_FEACON_1", "SmallMapCard", "view", self:getMapItemClickReport(mapData, idx, renderData.module_id or 1000))
end

function view:getMapItemClickReport(mapData, idx, module_id)
  return {
    slot = idx,
    cid = mapData.wid,
    standby4 = module_id
  }
end
