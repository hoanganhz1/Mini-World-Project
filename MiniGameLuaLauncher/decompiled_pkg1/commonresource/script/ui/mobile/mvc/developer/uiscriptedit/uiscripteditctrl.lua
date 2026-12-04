local uiScriptEditCtrl = Class("uiScriptEditCtrl", ClassList.UIBaseCtrl)

function uiScriptEditCtrl:Create(param)
  return ClassList.uiScriptEditCtrl.new(param)
end

function uiScriptEditCtrl:Init(param)
  self.define.defaultText = "default"
  self.define.leftTabMax = 2
  self.define.selectTypeEnum = {
    none = 0,
    type1 = 1,
    type2 = 2
  }
  self.CurEditUI = nil
  self.index = 1
  self.isOpen = false
end

function uiScriptEditCtrl:Start()
  self.model:SetTitles("UIEdit")
  UITemplateBaseFuncMgr:registerFunc("uiScriptEditCloseBtn", function()
    self:CloseBtnClicked()
  end)
end

function uiScriptEditCtrl:UIInit()
  for i = 1, self.define.leftTabMax do
    local tabBtnInfo = self.model:LeftTabBtnInfo(i)
    local nameId = tabBtnInfo.nameId
    if i == 1 and UGCModeMgr and UGCModeMgr:IsUGCMode() then
      nameId = 300251
    end
    self.view:SetLeftTab(i, nameId, tabBtnInfo.name)
  end
  local hideTrigger = self.model:GetIncomingParam().hideTrigger
  if hideTrigger and hideTrigger == true then
    self.view:SetTriggerTabVisible(false)
  else
    self.view:SetTriggerTabVisible(true)
  end
end

function uiScriptEditCtrl:SelectLeftTab(index)
  for i = 1, self.define.leftTabMax do
    local tabBtnInfo = self.model:LeftTabBtnInfo(i)
    if i == index then
      self.view:SelectLeftTab(i, tabBtnInfo.name)
    else
      self.view:DeselectLeftTab(i, tabBtnInfo.name)
    end
  end
end

function uiScriptEditCtrl:leftTabBtnClicked(tab)
  local index = tab or this:GetClientID()
  self:SelectLeftTab(index)
  self.model:SetLeftTabBtnsIndex(index)
  local uiid = self.model:GetIncomingParam().OpenUIID
  DeveloperSwitchTab(200, index + 1, nil, {uid = uiid})
end

function uiScriptEditCtrl:Refresh()
  standReportEvent("3402", "UIEDITE_TRIGGER_TOOLS_CONTAINER", "-", "view", {
    cid = tostring(G_GetFromMapid())
  })
  self:UIInit()
  local index = self.model:GetLeftTabBtnsIndex()
  if index == 3 and (not UGCModeMgr or not UGCModeMgr:IsUGCMode()) then
    index = 1
  elseif index == 1 and UGCModeMgr and UGCModeMgr:IsUGCMode() then
    index = 2
  end
  self:SelectLeftTab(index)
  local uiid = self.model:GetIncomingParam().OpenUIID
  local btnid = self.model:GetIncomingParam().btnid
  local indexInComingParam = self.model:GetIncomingParam().leftTabBtnIndex
  DeveloperSwitchTab(200, indexInComingParam or index + 1, nil, {uid = uiid})
  self.isOpen = true
  if btnid and GetInst("UIManager"):GetCtrl("DeveloperEditTrigger") then
    GetInst("UIManager"):GetCtrl("DeveloperEditTrigger"):AddCustomUIBtnTrigger(btnid)
  end
  if self.model:GetIncomingParam().isCreate == true and GetInst("UIManager"):GetCtrl("DeveloperEditTrigger") then
    GetInst("UIManager"):GetCtrl("DeveloperEditTrigger"):AddCustomUIPageTrigger()
  end
  self:GetDebugFrame()
end

function uiScriptEditCtrl:Reset()
  standReportEvent("3402", "UIEDITE_TRIGGER_TOOLS_CONTAINER", "Close", "click", {
    cid = tostring(G_GetFromMapid())
  })
  self.model:SetSelectTimes(0)
  SaveCurWorldArchivePropSetting()
  self:Close()
end

function uiScriptEditCtrl:CloseBtnClicked()
  if self.model:GetIncomingParam() then
    local uiid = self.model:GetIncomingParam().OpenUIID
    if uiid and UIEditorDef and UIEditorDef.ui_editor_open_ui_project then
      UIEditorDef:ui_editor_open_ui_project({uiid = uiid})
    end
  end
  self.model:SetIncomingParam(nil)
  self:Close()
end

function uiScriptEditCtrl:Close()
  CloseAllDeveloperWindow()
  GetInst("MiniUIManager"):HideUI("DebugFrameAutoGen")
  if self.debugFrameCtrl then
    self.debugFrameCtrl:setOwner(nil)
  end
  DeveloperGlobalSwitchTab = true
  self.isOpen = false
  GetInst("UIManager"):Close(self.define.uiName)
end

function uiScriptEditCtrl:IsOpen()
  return self.isOpen
end

function uiScriptEditCtrl:TransformGameplayMode()
  if SceneEditorUIInterface and SceneEditorUIInterface.CloseResourcePool then
    SceneEditorUIInterface:CloseResourcePool()
  end
  CurMainPlayer:changeGameMode(if_open_scene_fallback())
  if CurWorld:isGameMakerRunMode() and (CurMainPlayer:getCurToolID() == ITEM_COLORED_GUN or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG_SMALL) then
    local curOpId = 0
    local val = 0
    curOpId, val = CurWorld:getRuleOptionID(33, curOpId, val)
    if val ~= 0 and CurMainPlayer:getTeam() ~= 0 then
      CurMainPlayer:setSelectedColor(GetTeamColor(CurMainPlayer:getTeam()))
      SetGunMagazine(0, 0)
    end
  end
  self:Close()
  GetInst("ResourceLibDataManager"):LoadUIProject()
end

function uiScriptEditCtrl:ReSetBtnClicked()
  MessageBox(5, GetS(754))
  GetInst("MessageBoxFrameMgr"):SetClientString("\230\152\175\229\144\166\230\129\162\229\164\141\233\187\152\232\174\164\232\174\190\231\189\174")
end

function uiScriptEditCtrl:DebugBtnClick()
  local bopen = ScriptSupportDebug:getDebugOnOff()
  local btState = 0
  if bopen then
    btState = 1
  end
  standReportEvent("3402", "UIEDITE_TRIGGER_TOOLS_CONTAINER", "TestButton", "click", {
    cid = tostring(G_GetFromMapid()),
    button_state = tostring(btState)
  })
end

function uiScriptEditCtrl:DebugInfoBtnClick()
  if CurWorld and CurWorld.getOWID then
    standReportEvent("3402", "UIEDITE_TRIGGER_TOOLS_CONTAINER", "DebugInterfaceButton", "click", {
      cid = tostring(G_GetFromMapid())
    })
  end
end

function uiScriptEditCtrl:GetDebugFrame()
  local debugCtrl = GetInst("MiniUIManager"):GetCtrl("DebugFrame")
  if debugCtrl then
    self.debugFrameCtrl = debugCtrl
  else
    GetInst("MiniUIManager"):OpenUI("debugFrame", "miniui/miniworld/ugc_devTools", "DebugFrameAutoGen", {disableOperateUI = true})
    self.debugFrameCtrl = GetInst("MiniUIManager"):GetCtrl("DebugFrame")
  end
  if self.debugFrameCtrl then
    self.debugFrameCtrl:setOwner(self)
  end
end
