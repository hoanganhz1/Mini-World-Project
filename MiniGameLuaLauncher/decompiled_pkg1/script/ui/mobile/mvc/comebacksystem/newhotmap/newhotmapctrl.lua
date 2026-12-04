local NewHotMapCtrl = Class("NewHotMapCtrl", ClassList.UIBaseCtrl)

function NewHotMapCtrl:Create(param)
  return ClassList.NewHotMapCtrl.new(param)
end

function NewHotMapCtrl:Init(param)
  self.define.commendType = 1
  self.define.comeBackEntrance = "NewComeBackEntrance"
  self.curClientId = -1
  self.HotMapListCache = {}
end

function NewHotMapCtrl:Start()
  self:AddGameEvent()
  self.view.root:setUpdateTime(0.05)
end

function NewHotMapCtrl:MiniWorksFrame_OnEvent()
end

function NewHotMapCtrl:Reset()
end

function NewHotMapCtrl:Refresh()
  self.curClientId = -1
  self.HotMapListCache = {}
  self.model:Refresh()
  self.view:Refresh()
  if GetInst("MiniWorksService"):CheckIfMainIdsEmpty() then
    GetInst("MiniWorksService"):ReqMainInfo()
    return
  end
  if self.model:GetListState() == 0 then
    GetInst("MiniWorksService"):DoMainCommendRandom(self.define.commendType)
    GetInst("MiniWorksService"):ReqMainMaps(self.define.commendType, GetInst("MiniWorksService"):GetMainCommendRandom(self.define.commendType), {justRefresh = false})
  end
end

function NewHotMapCtrl:HotMapFrame_OnShow()
  standReportEvent(14, "MAP_RECOMMEND", "-", "view")
end

function NewHotMapCtrl:HotMapFrame_OnHide()
end

function NewHotMapCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MapLoadedResult, function(context)
    NewEventBridgeOldEvent(GameEventType.MapLoadedResult, context)
    arg1 = GameEventType.MapLoadedResult
    self:HotMapFrame_OnEvent()
  end)
end

function NewHotMapCtrl:HotMapFrame_OnEvent()
  local eventData = GameEventQue:getCurEvent()
  if arg1 == "GE_MAP_LOADED_RESULT" then
    local ret = eventData.body.maploadedresult.result
    local owid = eventData.body.maploadedresult.owid
    local fromowid = eventData.body.maploadedresult.fromowid
    if getglobal("NewHotMap"):IsShown() then
      local gamelabel = AllRoomManager:GetRoomLabel(ArchiveWorldDesc.gameLabel, ArchiveWorldDesc.worldtype)
      statisticsGameEventNew(1036, tostring(get_game_lang()), self.curClientId, owid, gamelabel, ret)
    end
  end
end

function NewHotMapCtrl:HotMapFrame_OnUpdate()
  local nowTime = AccountManager:getSvrTime()
  self.model:CheckTime(nowTime)
end

function NewHotMapCtrl:RefreshBtn_OnClicked()
  self.model:SetListState(0)
  self:Refresh()
  standReportEvent(14, "MAP_RECOMMEND", "RefreshButton", "click")
end

function NewHotMapCtrl:SeeAllBtn_OnClick()
  JumpToMiniWorks()
  MiniworksGotoLabel(7)
  standReportEvent(14, "MAP_RECOMMEND", "MoreButton", "click")
  GetInst("UIManager"):Close(self.define.comeBackEntrance)
end

function NewHotMapCtrl:GetListInfo()
  local infos = {}
  local listdata = self.model:GetListData()
  local listview = self.view:GetList()
  for i = 1, #listdata do
    local item = listview:cellAtIndex(i - 1)
    if item then
      table.insert(infos, {
        name = item:GetName(),
        owid = tonumber(listdata[i])
      })
    end
  end
  return infos
end

function NewHotMapCtrl:OnNotifyLoadError(bShow)
  if bShow then
    GetInst("MiniWorksService"):ResetServiceStatus()
    self.model:SetListState(0)
  end
end

function NewHotMapCtrl:OnNotifyLoadDetailComplete(commendType, init)
  if getglobal("NewHotMap"):IsShown() and commendType == self.define.commendType then
    self:InitHotMapFrame()
  end
end

function NewHotMapCtrl:InitHotMapFrame()
  self.model:SetListData(GetInst("MiniWorksService"):GetMainCommendRandom(self.define.commendType))
  self:buildList()
end

function NewHotMapCtrl:buildList()
  local list = self.view:GetList()
  local listWidth = list:GetRealWidth2()
  local listHeight = list:GetRealHeight2()
  list:initData(listWidth, listHeight, 4, 4)
end

function NewHotMapCtrl:OnScrollPosition()
  self.model:SetScroll(true)
end

function NewHotMapCtrl:ListItemStatusBtnClicked()
  if self.model:IsScroll() then
    return
  end
  local parentFrame = this:GetParentFrame()
  
  local function checkUI(parentFrame)
    self.curClientId = parentFrame:GetClientID() + 1
    local listdata = self.model:GetListData()
    local owid = tonumber(listdata[self.curClientId])
    if not owid then
      return
    end
    ShowMapDetailInfoPanel(self.define.commendType, owid)
    local gamelabel = AllRoomManager:GetRoomLabel(ArchiveWorldDesc.gameLabel, ArchiveWorldDesc.worldtype)
    statisticsGameEventNew(1035, tostring(get_game_lang()), self.curClientId, owid, gamelabel)
    standReportEvent(14, "MAP_RECOMMEND", "Map", "click", {standby1 = owid})
  end
  
  checkUI(parentFrame)
end

function NewHotMapCtrl:ListItemClicked()
  if self.model:IsScroll() then
    return
  end
  self.curClientId = this:GetClientID() + 1
  local listdata = self.model:GetListData()
  local owid = tonumber(listdata[self.curClientId])
  if not owid then
    return
  end
  ShowMapDetailInfoPanel(self.define.commendType, owid)
end

function NewHotMapCtrl:tableCellAtIndex(tableView, idx)
  local listdata = self.model:GetListData()
  if #listdata == 0 then
    return 0
  end
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "NewHotMapListItem" .. uiidx, "NewHotMapListMapItem", "NewHotMapList")
  else
    cell:Show()
  end
  local maps = mapservice.mapInfoCache
  local owid = tonumber(listdata[idx + 1])
  local map = maps[owid]
  SetMiniWorksMainListMapItemInfo(self.define.commendType, cell:GetName(), map)
  local lab = getglobal(cell:GetName() .. "StatusBtnText")
  if lab and lab:GetText() == GetS(3123) then
    lab:SetText(GetS(4724))
  end
  if not self.HotMapListCache[owid] then
    self.HotMapListCache[owid] = true
    local gamelabel = AllRoomManager:GetRoomLabel(map.label, map.worldtype)
    statisticsGameEventNew(1034, tostring(get_game_lang()), idx + 1, owid, gamelabel)
    standReportEvent(14, "MAP_RECOMMEND", "Map", "view", {standby1 = owid})
    print("HotMapListCacheHotMapListCacheHotMapListCache" .. owid .. "..." .. idx)
  end
  self.model:SetListState(1)
  return cell
end

function NewHotMapCtrl:numberOfCellsInTableView(tableView)
  local listdata = self.model:GetListData()
  return math.min(#listdata, 100)
end

function NewHotMapCtrl:tableCellSizeForIndex(tableView, idx)
  local colidx = math.mod(idx, 4)
  local width = self.view:GetListRealSize()
  local item_h, offset_x = 222, 9
  return offset_x + (offset_x + 244) * colidx, 12, 244, item_h
end

function NewHotMapCtrl:tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
