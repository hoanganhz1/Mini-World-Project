local TeamupArchiveSelectorCtrl = Class("TeamupArchiveSelectorCtrl", ClassList.UIBaseCtrl)

function TeamupArchiveSelectorCtrl:Create(param)
  return ClassList.TeamupArchiveSelectorCtrl.new(param)
end

function TeamupArchiveSelectorCtrl:Init(param)
  self.super:Init(param)
  self.define.listShowType = {recommend = 1, locals = 2}
  self.define.mode = {leader = 1, member = 2}
  self.define.createNewWorldEvt = "Teamup.ArchiveSelector.CreatedNewWorld"
  self.define.ReportMain = "1006"
  self.define.tab_controller = "tab"
  self.define.btn_op_controller = "btn_op"
  self:InitEvent()
end

function TeamupArchiveSelectorCtrl:InitEvent()
  self.creatnewworld_event = nil
  SandboxLua.eventDispatcher:CreateEvent(nil, self.define.createNewWorldEvt)
  self.creatnewworld_event = SandboxLua.eventDispatcher:SubscribeEvent(nil, self.define.createNewWorldEvt, function(context)
    local data = context:GetParamData()
    if data and data.worldid then
      local worldInfo = AccountManager:findWorldDesc(data.worldid)
      if worldInfo then
        self.view:SetSelectWorldid(worldInfo.worldid)
      end
    end
  end)
  self.worldChange_event = nil
  SandboxLua.eventDispatcher:CreateEvent(nil, GameEventType.WorldChange)
  self.worldChange_event = SandboxLua.eventDispatcher:SubscribeEvent(nil, GameEventType.WorldChange, function(context)
    if tolua.isnull(self.view.root) then
      return
    end
    local ge = GameEventQue:getCurEvent()
    local owid = ge.body.worldchange.fromowid
    local worldid = ge.body.worldchange.owid
    local bolExist = false
    if self.model:GetOwid(owid) then
      bolExist = true
    end
    if self.model:GetWorldid(worldid) then
      bolExist = true
    end
    if bolExist then
      self.view:RefreshRecommendMapDownloadStataus(owid)
      self.view:RefreshArchiveMapDownloadStataus(worldid)
    end
  end)
  self.worldListChange_event = nil
  SandboxLua.eventDispatcher:CreateEvent(nil, GameEventType.WorldListChange)
  self.worldListChange_event = SandboxLua.eventDispatcher:SubscribeEvent(nil, GameEventType.WorldListChange, function(context)
    self.view:RefreshLocalArchives()
  end)
end

function TeamupArchiveSelectorCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function TeamupArchiveSelectorCtrl:Refresh()
  self.super:Refresh()
  self.model:Refresh()
  self:ReportEvent("TEAM_MAP_CONTAINER", "-", "view")
  self:ReportEvent("TEAM_MAP_CONTAINER", "Recommadation", "view")
  if self.model:CurMode() == self.define.mode.leader then
    self:ReportEvent("TEAM_MAP_CONTAINER", "MyMapArchive", "view")
  end
  self:ReportEvent("TEAM_MAP_CONTAINER", "CreatNewMap", "view")
  self:ReportEvent("TEAM_MAP_CONTAINER", "Close", "view")
  self.view:Refresh(self.model:CurMode(), self.model:RecommendMaps())
end

function TeamupArchiveSelectorCtrl:Reset()
  self.super:Reset()
  self:RemoveEvent()
  self.model:Reset()
end

function TeamupArchiveSelectorCtrl:RemoveEvent()
  if self.creatnewworld_event then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, self.define.createNewWorldEvt, self.creatnewworld_event)
    self.creatnewworld_event = nil
  end
  if self.worldChange_event then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, GameEventType.WorldChange, self.worldChange_event)
    self.worldChange_event = nil
  end
  if self.worldListChange_event then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, GameEventType.WorldListChange, self.worldListChange_event)
    self.worldListChange_event = nil
  end
end

function TeamupArchiveSelectorCtrl:FGUIHandleEvent(eventName)
end

function TeamupArchiveSelectorCtrl:Btn_closeClick(obj, context)
  self:ReportEvent("TEAM_MAP_CONTAINER", "Close", "click")
  GetInst("MiniUIManager"):CloseUI("TeamupArchiveSelectorAutoGen")
  if GetInst("TeamupGuideService") then
    GetInst("TeamupGuideService"):TryCompleteStep(GetInst("TeamupGuideService").def_Step.Step_ArchiveSelect, self.view.widgets.guideStep4)
  end
end

function TeamupArchiveSelectorCtrl:ContentFrameBtn_ArchiveTab1Click(obj, context)
  self:ReportEvent("TEAM_MAP_CONTAINER", "Recommadation", "click")
  self.view:SwitchShowType(self.define.listShowType.recommend)
end

function TeamupArchiveSelectorCtrl:ContentFrameBtn_ArchiveTab2Click(obj, context)
  self:ReportEvent("TEAM_MAP_CONTAINER", "MyMapArchive", "click")
  self.view:SwitchShowType(self.define.listShowType.locals)
end

function TeamupArchiveSelectorCtrl:ContentFrameBtn_CreateNewBtnClick(obj, context)
  self:ReportEvent("TEAM_MAP_CONTAINER", "CreatNewMap", "click")
  if GetCreateArchiveNum() >= CreateArchiveMaxNum() then
    MessageBox(4, GetS(10))
    getglobal("MessageBoxFrame"):SetClientString("\229\136\155\229\187\186\229\156\176\229\155\190\228\184\138\233\153\144")
    return
  end
  ResetCreateWorldMods()
  OpenNewMiniUICreateWorld()
  IsShowRegulationsTips = true
  getglobal("RegulationsTipsFrame"):Show()
end

function TeamupArchiveSelectorCtrl:ReportEvent(cID, oID, event, evtTab)
  local sID = self.define.ReportMain
  standReportEvent(sID, cID, oID, event, evtTab)
end

function TeamupArchiveSelectorCtrl:ContentFrameList_MapItemRenderer(comp, idx, obj)
  local index = idx + 1
  local datas = self.model:RecommendMaps()
  self.view:MapItemRenderer(obj, datas[index], index, true)
end

function TeamupArchiveSelectorCtrl:ContentFrameList_ArchiveItemRenderer(comp, idx, obj)
  self.view:ContentFrameList_ArchiveItemRenderer(comp, idx, obj)
end

function TeamupArchiveSelectorCtrl:RigisterClickEvent(sender, event, call)
  if sender then
    event = event or UIEventType_Click
    local cData = sender:getCustomData() or {}
    if cData.eventKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(sender, cData.eventKey)
      cData.eventKey = nil
      sender:setCustomData(cData)
    end
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(sender, event, function(obj, context)
      if call then
        call(obj, context)
      end
    end)
    cData.eventKey = key
    sender:setCustomData(cData)
  end
end
