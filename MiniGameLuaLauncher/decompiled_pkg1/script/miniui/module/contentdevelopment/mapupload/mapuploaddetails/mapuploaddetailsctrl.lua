local MapUploadDetailsCtrl = Class("MapUploadDetailsCtrl", ClassList.UIBaseCtrl)

function MapUploadDetailsCtrl:Create(param)
  return ClassList.MapUploadDetailsCtrl.new(param)
end

function MapUploadDetailsCtrl:Init(param)
  self.define.TAB_CLASSIFY = {
    {key = "ALL", titleId = 3820},
    {key = "NOT_UPLOAD", titleId = 32026},
    {key = "UPLOADED", titleId = 32027},
    {key = "ABNORMAL", titleId = 111201}
  }
  self.define.reportMsgs = {
    {
      itemId = "MINI_UPLOADMAP_ALL",
      compId = "AllMaps"
    },
    {
      itemId = "MINI_UPLOADMAP_UNLOAD",
      compId = "Unload"
    },
    {
      itemId = "MINI_UPLOADMAP_UPDATE",
      compId = "Uploaded"
    },
    {
      itemId = "MINI_UPLOADMAP_ABNORMAL",
      compId = "Abnormal"
    }
  }
end

function MapUploadDetailsCtrl:ReportEventCallback(itemId, compId, eventName, cid, slot)
  local param = {}
  if cid then
    param.cid = tostring(cid)
  end
  if slot then
    param.slot = tostring(slot)
  end
  standReportEvent("49", itemId, compId, eventName, param)
end

function MapUploadDetailsCtrl:Start()
  self.isAddRender = {}
  self.view:InitUI()
  local pIdx = self.model:GetFromIndex()
  self.view.pages[pIdx].tabBtn:setSelected(true)
  self:ShowPage(pIdx)
  for index, mapInfo in ipairs(self.view.pages) do
    local msg = self.define.reportMsgs[index]
    self:ReportEventCallback(msg.itemId, msg.compId, "view")
    GetInst("MiniUIEventDispatcher"):addEventListener(mapInfo.tabBtn, UIEventType_Click, function(obj, context)
      self:ShowPage(index)
      self:ReportEventCallback(msg.itemId, msg.compId, "click")
    end)
  end
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.view.root, "GE_WORLD_CHANGE", function(comp, idx, obj)
    local event = GameEventQue:getCurEvent()
    self:RefreshProcess(event.body.worldchange.owid, event.body.worldchange.fromowid)
  end)
  self.worldChangeCallBack = SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    local event = GameEventQue:getCurEvent()
    self:RefreshProcess(event.body.worldchange.owid, event.body.worldchange.fromowid)
  end)
end

function MapUploadDetailsCtrl:RefreshProcess(owid, fromowid)
  self.view:RefreshProcess(self.view:GetCurPageIdx(), owid, fromowid, function(pageIdx)
    self:ShowPage(pageIdx, true)
  end)
end

function MapUploadDetailsCtrl:ShowPage(index, isRefresh)
  self.view:HideNoMapUI()
  if self.view.pages[index].mapObj:isVisible() and not isRefresh then
    return
  end
  self:ReportEventCallback(self.define.reportMsgs[index].itemId, "Statues", "view")
  self.model:RefreshMapInfo(index, self.define.TAB_CLASSIFY[index].key)
  local mapNum = #self.model:GetMapInfo(index)
  if mapNum == 0 then
    self.view:ShowNoMapUI(index)
  end
  if not self.isAddRender[index] then
    self.isAddRender[index] = true
    self:AddListRenderEvent(index)
  end
  self.view:ShowPage(index)
  self.view.pages[index].mapList:setNumItems(mapNum)
end

function MapUploadDetailsCtrl:AddListRenderEvent(index)
  local mapPageInfo = self.view.pages[index]
  GetInst("MiniUIComponents"):setCallback(mapPageInfo.mapList, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderListItem(index, idx + 1, obj)
  end)
end

function MapUploadDetailsCtrl:RenderListItem(pageIdx, itemIdx, obj)
  local mapInfo = self.model:GetMapInfo(pageIdx)[itemIdx]
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  self:AddItemBtnsEvent(pageIdx, itemIdx, itemObj, mapInfo)
  self.view:RenderListItem(pageIdx, itemIdx, itemObj, mapInfo, function(compId)
    self:ReportEventCallback(self.define.reportMsgs[pageIdx].itemId, compId, "view", mapInfo.worldid, itemIdx)
  end)
  self:ReportEventCallback(self.define.reportMsgs[pageIdx].itemId, "Mapcard", "view", mapInfo.worldid)
end

function MapUploadDetailsCtrl:ReturnBtnClick()
  UnsubscribeGameEvent(nil, GameEventType.WorldChange, self.worldChangeCallBack)
  GetInst("MiniUIManager"):CloseUI("MapUploadDetailsAutoGen")
end

function MapUploadDetailsCtrl:StatusBtnClick()
  local pageIdx = self.view:GetCurPageIdx()
  self.view.pages[pageIdx].mapObj:setTouchable(false)
  self.view:ShowStatusUI()
  self:ReportEventCallback(self.define.reportMsgs[pageIdx].itemId, "Statues", "click")
end

function MapUploadDetailsCtrl:StatusUIClick()
  local pageIdx = self.view:GetCurPageIdx()
  self.view.pages[pageIdx].mapObj:setTouchable(true)
  self.view:HideStatusUI()
end

function MapUploadDetailsCtrl:UploadAndUpdate(worldid, itemObj)
  local worldDesc = AccountManager:findWorldDesc(worldid)
  if not worldDesc then
    return
  end
  local env_ = get_game_env()
  if env_ < 10 and worldDesc.open == 1 and worldDesc.OpenSvr == 9 then
    ShowGameTipsWithoutFilter(GetS(10655), 3)
    return
  end
  local isChecking = delegate(function()
    local owid = worldDesc.fromowid
    if owid == 0 then
      owid = worldDesc.worldid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(owid)
    if mapIsBreakLaw == 1 then
      return true
    end
    local mapAppealStatus = MapAppealStatus(owid)
    if mapAppealStatus == 0 then
      return true
    end
    local env_ = get_game_env()
    if env_ < 10 and worldDesc.open == 1 and worldDesc.OpenSvr == 0 then
      return true
    end
    return false
  end)
  if isChecking then
    print("=====do uncheck operator=======")
    MessageBox(5, GetS(10654))
    getglobal("MessageBoxFrame"):SetClientString("\230\146\164\233\148\128\229\174\161\230\160\184")
    return
  end
  if ns_data.IsGameFunctionProhibited("m", 10577, 10578) then
    return
  end
  print("worlddesclang", worldDesc.worldid)
  if GetChannelConfig():getVersionParamInt("ShareExsitMod", 1) ~= 1 and worldDesc ~= nil and AccountManager:isExistMod(worldDesc.worldid) then
    ShowGameTipsWithoutFilter(GetS(3809), 3)
    return
  end
  local owid = worldDesc.fromowid
  if owid == 0 then
    owid = worldDesc.worldid
  end
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(owid)
  if mapIsBreakLaw == 1 then
    ShowGameTipsWithoutFilter(GetS(25810), 3)
    return
  elseif mapIsBreakLaw == 2 then
    ShowGameTipsWithoutFilter(GetS(3634), 3)
    return
  end
  local mapAppealStatus = MapAppealStatus(owid)
  if mapAppealStatus == 2 then
    ShowGameTipsWithoutFilter(GetS(25814), 3)
    return
  end
  curShareMapInfo.worldid = 0
  curShareMapInfo.multilangname = ""
  curShareMapInfo.multilangdesc = ""
  if worldDesc then
    curShareMapInfo.worldid = worldDesc.worldid
    curShareMapInfo.multilangname = worldDesc.multilangname
    curShareMapInfo.multilangdesc = worldDesc.multilangdesc
  end
  if NewShareArchiveFrame then
    local param = {}
    param.shareType = 1
    param.worldId = worldid
    
    function param.uploadError(isSuccessful)
      if not isSuccessful and itemObj then
        itemObj:getController("button_controller"):setSelectedIndex(5)
      end
    end
    
    GetInst("UIManager"):Open("ShareArchive", param)
  else
    getglobal("ShareArchiveInfoFrame"):SetClientUserData(1, 2)
    getglobal("ShareArchiveInfoFrame"):Show()
  end
end

function MapUploadDetailsCtrl:AddItemBtnsEvent(pageIdx, itemIdx, itemObj, mapInfo)
  local worldid = mapInfo.worldid
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChild("upload"), UIEventType_Click, function(obj, context)
    self:UploadAndUpdate(worldid, itemObj)
    self:ReportEventCallback(self.define.reportMsgs[pageIdx].itemId, "Upload", "click", worldid, itemIdx)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChild("update"), UIEventType_Click, function(obj, context)
    self:UploadAndUpdate(worldid, itemObj)
    self:ReportEventCallback(self.define.reportMsgs[pageIdx].itemId, "Update", "click", worldid, itemIdx)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChild("retrybtn"), UIEventType_Click, function(obj, context)
    self:UploadAndUpdate(worldid, itemObj)
  end)
end
