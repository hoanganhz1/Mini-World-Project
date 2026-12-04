local NRSConnectLostCtrl = Class("NRSConnectLostCtrl", ClassList.UIBaseCtrl)

function NRSConnectLostCtrl:Create(param)
  return ClassList.NRSConnectLostCtrl.new(param)
end

function NRSConnectLostCtrl:Init(param)
  self.autoJumpCreate = false
  self.define.ReportMain = "10"
end

function NRSConnectLostCtrl:Start()
end

function NRSConnectLostCtrl:Refresh()
  local txt = self.model:GetDesc()
  local type = self.model:GetShowType()
  self:RefreshUIShow(txt, type)
  self:ReportEvent("-", "view")
  self:ReportEvent("ReturnPlayerLobby", "view")
  if type == 0 then
    self:ReportEvent("SwitchMap", "view")
    self:ReportEvent("SwitchRoom", "view")
  else
    self:ReportEvent("CreatRoom", "view")
  end
end

function NRSConnectLostCtrl:Reset()
end

function NRSConnectLostCtrl:OnUpdate()
end

function NRSConnectLostCtrl:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function NRSConnectLostCtrl:CloseSelfFrame()
  GetInst("UIManager"):Close(self.define.uiName)
end

function NRSConnectLostCtrl:RefreshUIShow(txt, type)
  if MiniBaseManager and MiniBaseManager:isMiniBaseGame() then
    if type and type == 0 then
      type = 1
    end
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_GameLaunchFinish", MNSandbox.SandboxContext():SetData_Number("code", 1))
  end
  self.view:UpdateView(txt, type)
end

function NRSConnectLostCtrl:CloseBtnClicked()
  self:ReportEvent("ReturnPlayerLobby", "click")
  if ClientCurGame and ClientCurGame:isInGame() then
    self:CloseSelfFrame()
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_PreLeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_LeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 1))
    HideAllFrame(nil, false)
    for i = 1, #t_BackMainMenuNeedHideFrame do
      local frame = getglobal(t_BackMainMenuNeedHideFrame[i])
      if frame and frame:IsShown() then
        frame:Hide()
      end
    end
    EnterMainMenuInfo.LoginRoomServer = true
    GetClientGameManagerPtr():gotoGame("MainMenuStage")
  else
    self:CloseSelfFrame()
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_PreLeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_LeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 1))
    LobbyFrameRoomBtn_OnClick(true)
  end
end

function NRSConnectLostCtrl:SwitchMap()
  self:ReportEvent("SwitchMap", "click")
  local ex = {
    mapwid = 0,
    filterMapwid = self.model:GetMapwid(),
    filterHostId = self.model:GetHostUin(),
    reportGameJoinParam = {
      sceneid = self:GetReportSID(),
      cardid = self:GetReportCID(),
      compid = "SwitchMap"
    }
  }
  if ClientCurGame and ClientCurGame:isInGame() then
    self:CloseSelfFrame()
    HideAllFrame(nil, false)
    for i = 1, #t_BackMainMenuNeedHideFrame do
      local frame = getglobal(t_BackMainMenuNeedHideFrame[i])
      if frame and frame:IsShown() then
        frame:Hide()
      end
    end
    EnterMainMenuInfo.LoginRoomServer = true
    EnterMainMenuInfo.LoginRoomServerEx = ex
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_PreLeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_LeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 1))
    GetClientGameManagerPtr():gotoGame("MainMenuStage")
  else
    self:CloseSelfFrame()
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_PreLeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_LeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 1))
    LobbyFrameRoomBtn_OnClick(true)
    GetInst("UIManager"):Open("RoomMatch", ex)
  end
end

function NRSConnectLostCtrl:SwitchRoom()
  self:ReportEvent("SwitchRoom", "click")
  local ex = {
    mapwid = self.model:GetMapwid(),
    filterMapwid = 0,
    filterHostId = self.model:GetHostUin(),
    reportGameJoinParam = {
      sceneid = self:GetReportSID(),
      cardid = self:GetReportCID(),
      compid = "SwitchRoom"
    }
  }
  if ClientCurGame and ClientCurGame:isInGame() then
    self:CloseSelfFrame()
    HideAllFrame(nil, false)
    for i = 1, #t_BackMainMenuNeedHideFrame do
      local frame = getglobal(t_BackMainMenuNeedHideFrame[i])
      if frame:IsShown() then
        frame:Hide()
      end
    end
    EnterMainMenuInfo.LoginRoomServer = true
    EnterMainMenuInfo.LoginRoomServerEx = ex
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_PreLeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_LeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 1))
    GetClientGameManagerPtr():gotoGame("MainMenuStage")
  else
    self:CloseSelfFrame()
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_PreLeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_LeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 1))
    LobbyFrameRoomBtn_OnClick(true)
    GetInst("UIManager"):Open("RoomMatch", ex)
  end
end

function NRSConnectLostCtrl:LeftBtnClicked()
  local type = self.model:GetShowType()
  if type == 2 then
    self:SwitchRoom()
  else
    self:SwitchMap()
  end
end

function NRSConnectLostCtrl:MiddleBtnClicked()
  Log("MiddleBtnClicked:")
  self:ReportEvent("CreatRoom", "click")
  if ClientCurGame and ClientCurGame:isInGame() then
    self:CloseSelfFrame()
    HideAllFrame(nil, false)
    for i = 1, #t_BackMainMenuNeedHideFrame do
      local frame = getglobal(t_BackMainMenuNeedHideFrame[i])
      if frame and frame:IsShown() then
        frame:Hide()
      end
    end
    EnterMainMenuInfo.LoginRoomServer = true
    EnterMainMenuInfo.LoginRoomServerEx = {ToCreateRoom = true}
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_PreLeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_LeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 1))
    GetClientGameManagerPtr():gotoGame("MainMenuStage")
  else
    self:CloseSelfFrame()
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_PreLeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_LeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 1))
    LobbyFrameRoomBtn_OnClick(true)
    FastOpenOnLine(0, nil, nil, nil, "ConnectLost")
  end
end

function NRSConnectLostCtrl:RightBtnClicked()
  local type = self.model:GetShowType()
  if type == 2 then
    self:CloseSelfFrame()
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_PreLeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_LeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 1))
    if ClientCurGame and ClientCurGame:isInGame() then
      GoToMainMenu()
    end
  else
    self:SwitchRoom()
  end
end

function NRSConnectLostCtrl:GetReportSID()
  return "1003"
end

function NRSConnectLostCtrl:GetReportCID()
  local type = self.model:GetShowType()
  local cause = self.model:GetIncomingParam().cause
  if 0 == type then
    if 2 == cause then
      return "ROOM_CLOSE_POPUP"
    elseif 5 == cause or 0 == cause then
      return "STRIKE_OUT_POPUP"
    else
      return "OTHER_OUT_POPUP"
    end
  else
    return "MATCH_FAILED_POPUP"
  end
end

function NRSConnectLostCtrl:GetReportEventTb()
  return self.model:GetIncomingParam().reportTb or {}
end

function NRSConnectLostCtrl:ReportEvent(oID, event)
  local sID = self:GetReportSID()
  local cID = self:GetReportCID()
  local eventTb = self:GetReportEventTb()
  standReportEvent(sID, cID, oID, event, eventTb)
end
