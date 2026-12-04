local HotMapCtrl = Class("HotMapCtrl", ClassList.UIBaseCtrl)

function HotMapCtrl:Create(param)
  return ClassList.HotMapCtrl.new(param)
end

function HotMapCtrl:Init(param)
  self.define.commendType = 1
  self.define.comeBackEntrance = "ComeBackEntrance"
  self.curClientId = -1
  self.hotMapListCache = {}
end

function HotMapCtrl:Start()
  self:AddGameEvent()
  self.view.root:setUpdateTime(0.05)
end

function HotMapCtrl:MiniWorksFrame_OnEvent()
end

function HotMapCtrl:Reset()
end

function HotMapCtrl:Refresh()
  self.curClientId = -1
  self.hotMapListCache = {}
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

function HotMapCtrl:HotMapFrame_OnShow()
end

function HotMapCtrl:HotMapFrame_OnHide()
end

function HotMapCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MapLoadedResult, function(context)
    NewEventBridgeOldEvent(GameEventType.MapLoadedResult, context)
    arg1 = GameEventType.MapLoadedResult
    self:HotMapFrame_OnEvent()
  end)
end

function HotMapCtrl:HotMapFrame_OnEvent()
  local eventData = GameEventQue:getCurEvent()
  if arg1 == "GE_MAP_LOADED_RESULT" then
    local ret = eventData.body.maploadedresult.result
    local owid = eventData.body.maploadedresult.owid
    local fromowid = eventData.body.maploadedresult.fromowid
    if getglobal("HotMap"):IsShown() then
      local gamelabel = AllRoomManager:GetRoomLabel(ArchiveWorldDesc.gameLabel, ArchiveWorldDesc.worldtype)
      statisticsGameEventNew(1036, tostring(get_game_lang()), self.curClientId, owid, gamelabel, ret)
    end
  end
end

function HotMapCtrl:HotMapFrame_OnUpdate()
  local nowTime = AccountManager:getSvrTime()
  self.model:CheckTime(nowTime)
end

function HotMapCtrl:RefreshBtn_OnClicked()
  self.model:SetListState(0)
  self:Refresh()
end

function HotMapCtrl:SeeAllBtn_OnClick()
  JumpToMiniWorks()
  MiniworksGotoLabel(7)
  statisticsGameEventNew(1033, tostring(get_game_lang()), 2)
end

function HotMapCtrl:GetListInfo()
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

function HotMapCtrl:OnNotifyLoadError(bShow)
  if bShow then
    GetInst("MiniWorksService"):ResetServiceStatus()
    self.model:SetListState(0)
  end
end

function HotMapCtrl:OnNotifyLoadDetailComplete(commendType, init)
  if getglobal("HotMap"):IsShown() and commendType == self.define.commendType then
    self:InitHotMapFrame()
  end
end

function HotMapCtrl:InitHotMapFrame()
  self.model:SetListData(GetInst("MiniWorksService"):GetMainCommendRandom(self.define.commendType))
  self:buildList()
end

function HotMapCtrl:buildList()
  local list = self.view:GetList()
  local listWidth = list:GetRealWidth2()
  local listHeight = list:GetRealHeight2()
  list:initData(listWidth, listHeight, 3, 3)
end

function HotMapCtrl:OnScrollPosition()
  self.model:SetScroll(true)
end

function HotMapCtrl:ListItemStatusBtnClicked()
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
  end
  
  checkUI(parentFrame)
end

function HotMapCtrl:ListItemClicked()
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

function HotMapCtrl:tableCellAtIndex(tableView, idx)
  local listdata = self.model:GetListData()
  if #listdata == 0 then
    return 0
  end
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "HotMapListItem" .. uiidx, "HotMapListMapItem", "HotMapList")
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
  if not self.hotMapListCache[owid] then
    self.hotMapListCache[owid] = true
    local gamelabel = AllRoomManager:GetRoomLabel(map.label, map.worldtype)
    statisticsGameEventNew(1034, tostring(get_game_lang()), idx + 1, owid, gamelabel)
    print("hotMapListCachehotMapListCachehotMapListCache" .. owid .. "..." .. idx)
  end
  self.model:SetListState(1)
  return cell
end

function HotMapCtrl:numberOfCellsInTableView(tableView)
  local listdata = self.model:GetListData()
  return math.min(#listdata, 100)
end

function HotMapCtrl:tableCellSizeForIndex(tableView, idx)
  local colidx = math.mod(idx, 3)
  local width = self.view:GetListRealSize()
  local item_h, offset_x = 222, 10
  return offset_x + 260 * colidx, 2, 244, item_h
end

function HotMapCtrl:tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
