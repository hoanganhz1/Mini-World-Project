local GameHallContentPageCtrl = ClassEx("GameHallContentPageCtrl", ClassList.UIBaseCtrl)

function GameHallContentPageCtrl:Create(param)
  return ClassList.GameHallContentPageCtrl.new(param)
end

function GameHallContentPageCtrl:Init(param)
  self.super:Init(param)
  self.def_loadType = {reload = 0, append = 1}
  self.pauseReqData = false
end

function GameHallContentPageCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.curShowIdx = 0
end

function GameHallContentPageCtrl:Refresh(showingData)
  CancelAllDownloadingThumbnails()
  self.super:Refresh()
  self.cfg = self.model:GetIncomingParam().cfg
  if showingData then
    self.model:GetIncomingParam().lastShowingData = showingData
  end
  local lastShowingData = self.model:GetIncomingParam().lastShowingData or {}
  self.model:GetIncomingParam().lastShowingData = nil
  self:ReportBaseViewEvent()
  local matchedLastDataIdx
  if "table" == type(lastShowingData) and lastShowingData.cfgToken then
    for index, sub in ipairs(self.cfg.subPages or {}) do
      if sub.GetCfgToken and sub:GetCfgToken() == lastShowingData.cfgToken then
        matchedLastDataIdx = index - 1
        break
      end
    end
  end
  local firstIdx
  if matchedLastDataIdx then
    firstIdx = self.view:Refresh(self.cfg, matchedLastDataIdx)
  else
    firstIdx = self.view:Refresh(self.cfg)
  end
  if firstIdx then
    if firstIdx == matchedLastDataIdx then
      self:ControllerTab_OnChanged(firstIdx, lastShowingData.data)
    else
      self:ControllerTab_OnChanged(firstIdx)
    end
  end
end

function GameHallContentPageCtrl:Reset()
  for index, value in ipairs(self.view:GetPageInfos()) do
    if value.code then
      value.code:onRemove()
    end
  end
  self.super:Reset()
end

function GameHallContentPageCtrl:onPause()
  self:PauseCurPage()
end

function GameHallContentPageCtrl:FGUIHandleEvent(eventName)
end

function GameHallContentPageCtrl:PauseCurPage()
  local code = self.view:GetPageCode(self.curShowIdx)
  if code and code.onPause then
    code:onPause()
  end
end

function GameHallContentPageCtrl:ReportBaseViewEvent()
  self:StandbyReport(self.cfg.RptCardID, "-", "view")
  for index, value in ipairs(self.cfg.subPages) do
    self:StandbyReport(self.cfg.RptCardID, value.RptCompID, "view")
  end
end

function GameHallContentPageCtrl:CheckNodeIsNull(node)
  return tolua.isnull(node or self.view.root)
end

function GameHallContentPageCtrl:Btn_searchClick(obj, context)
  self:UpStandbyReport("SearchBox", "click")
  NewSearchBtn_OnClick()
end

function GameHallContentPageCtrl:Btn_createClick(obj, context)
  self:UpStandbyReport("CreatRoom", "click")
  RoomFrameBottomCreateRoom_OnClick(true)
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
    if curGuideData and curGuideData.meta.type == "creatroomguide" then
      local tb = {}
      tb.standby1 = curGuideData.meta.type
      local guideReport = GetInst("GuideReport")
      tb.standby2 = curGuideData.stepIndex
      guideReport:ReportData("Next", "click", tb)
    end
  end
  GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
    SceneId = EGuideScene.MultiLobby
  })
end

function GameHallContentPageCtrl:Btn_teamClick(obj, context)
  self:UpStandbyReport("Server", "click")
  GetInst("CreateServerManager"):ShowServerFrame()
end

function GameHallContentPageCtrl:btn_scanClick(obj, context)
  self:UpStandbyReport("Scan", "click")
  RoomFrameRoomLeftScanBtn_OnClick(true)
end

function GameHallContentPageCtrl:ControllerTab_OnChanged(pageidx, showingData)
  if self:CheckNodeIsNull() then
    return
  end
  self:PauseCurPage()
  local code = self.view:GetPageCode(pageidx)
  if code and code.onShow then
    code:onShow(showingData)
    self.curShowIdx = pageidx
  end
end

function GameHallContentPageCtrl:List_titleClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(item) + 1
  local tabInfo = self.cfg.subPages[index]
  if tabInfo and tabInfo.RptCompID then
    self:StandbyReport(self.cfg.RptCardID, tabInfo.RptCompID, "click")
  end
end

function GameHallContentPageCtrl:List_titleItemRenderer(comp, idx, obj)
  local luaidx = idx + 1
  obj = tolua.cast(obj, "miniui.GComponent")
  local title = tolua.cast(obj:getChild("title"), "miniui.GLabel")
  obj:setVisible(true)
  if string.find(self.cfg.subPages[luaidx].title, "%[hide%]", nil, false) then
    obj:setVisible(false)
  end
  title:setText(self.cfg.subPages[luaidx].title)
end

function GameHallContentPageCtrl:StandbyReport(cID, oID, event, eventTb)
  if self.cfg.RptSceneID and cID and oID then
    GetInst("GameHallToolInterface"):StandbyReport(self.cfg.RptSceneID, cID, oID, event, eventTb)
  end
end

function GameHallContentPageCtrl:UpStandbyReport(oID, event, eventTb)
  if self.cfg.RptSceneID and self.cfg.RptUpCardID and oID then
    GetInst("GameHallToolInterface"):StandbyReport(self.cfg.RptSceneID, self.cfg.RptUpCardID, oID, event, eventTb)
  end
end

function GameHallContentPageCtrl:GetShowingDatas()
  local code = self.view:GetPageCode(self.curShowIdx)
  if code and code.GetShowingDatas and code.GetCfgToken then
    return {
      cfgToken = code:GetCfgToken(),
      data = code:GetShowingDatas()
    }
  end
end

function GameHallContentPageCtrl:GetCfgToken()
  return self.cfg.cfg_token
end

function GameHallContentPageCtrl:GetPageCodeWithName(name)
  return self.view:GetPageCodeWithName(name)
end
