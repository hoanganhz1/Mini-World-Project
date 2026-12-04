local ctrl = Class("activityWholeCreateRankCtrl", ClassList.UIBaseCtrl)

function ctrl:Create(param)
  return ClassList[self.className].new(param)
end

function ctrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.share_btn, UIEventType_Click, self.shareBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.close_btn, UIEventType_Click, self.closeBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.rank_list, UIEventType_ClickItem, self.rankItemClick, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.rank_list, "GList.itemRenderer", self.rankListRender, self)
end

function ctrl:OnShow()
  self:RegisterEvents()
end

function ctrl:Start()
  self:RegisterUIEvents()
  self.view:OnStart()
  self:RefreshRankList()
  threadpool:work(function()
    self:GetMapInfo()
  end)
end

function ctrl:GetMapInfo()
  local mapIds = {}
  for i, mapIdInfo in ipairs(activity_whole_create_cfg.voteRank) do
    table.insert(mapIds, mapIdInfo.mapId)
  end
  CommonFunction_GetBaseMapInfo(mapIds, function(ret)
    self:OnGetMapInfo(ret)
  end)
end

function ctrl:OnGetMapInfo(ret)
  print("OnGetMapInfo is", ret)
  local SyncReqMapInfo = ret
  local define = self.define
  define.mapData = SyncReqMapInfo
  self:RefreshRankList()
end

function ctrl:RefreshRankList()
  self.view:SetRankNum(#activity_whole_create_cfg.voteRank)
end

function ctrl:OnRemove()
  self:UnRegisterEvents()
end

function ctrl:RegisterEvents()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.EnterRoom_OnQuickEnterRoom, self.OnQuickEnterRoom, self)
  eventMgr:register(EnumGameEvent.EnterRoom_OnNormalEnterRoom, self.OnNormalEnterRoom, self)
  eventMgr:register(EnumGameEvent.Tool_SnapImgSuccess, self.SnapImgSuccess, self)
end

function ctrl:UnRegisterEvents()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.EnterRoom_OnQuickEnterRoom, self.OnQuickEnterRoom, self)
  eventMgr:unRegister(EnumGameEvent.EnterRoom_OnNormalEnterRoom, self.OnNormalEnterRoom, self)
  eventMgr:unRegister(EnumGameEvent.Tool_SnapImgSuccess, self.SnapImgSuccess, self)
end

function ctrl:shareBtnOnClick()
  print("\231\130\185\229\135\187\228\186\134\229\133\168\230\176\145\229\136\155\233\128\160\232\138\130\230\138\149\231\165\168\231\149\140\233\157\162")
  self:GetCurrentScreenImg()
end

function ctrl:closeBtnOnClick()
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  mgr:CloseRankView()
end

function ctrl:rankListRender(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local rank_item = self.view:RankListRender(item, idx)
  item:setName(idx)
end

function ctrl:rankItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local idx = tonumber(item:getName())
  if idx then
    local mapData = self.define.mapData[idx]
    local mapId = mapData.map_info.owid
    ShowMiniWorksMapDetailByMapID(mapId)
  end
end

function ctrl:GetCurrentScreenImg()
  self.view:OnOpenShare()
  SetSnapshottypeValue(102)
  SnapshotForShare:requestSaveSnapshot(1)
end

function ctrl:SnapImgSuccess()
  local filepath = activity_whole_create_cfg.sharePhotoPath
  if gFunc_isStdioFileExist(filepath) then
    gFunc_deleteStdioFile(filepath)
  end
  if SnapshotForShare:isSnapshotFinished() then
    MiniLog("SnapshotForShare:isSnapshotFinished() ")
    if SnapshotForShare:saveSnapshot(filepath) then
      ShareToDynamic:SetPicName(filepath)
      t_share_data.imgPath = filepath
      MiniLog("DealSnapEnd ")
      self:DealSnapEnd()
    else
      ShowGameTips("saveSnapshot err")
    end
  end
end

function ctrl:DealSnapEnd()
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  mgr:OpenShareView()
  self.view:RestView()
end

function ctrl:OnQuickEnterRoom()
  self:closeBtnOnClick()
end

function ctrl:OnNormalEnterRoom()
  self:closeBtnOnClick()
end
