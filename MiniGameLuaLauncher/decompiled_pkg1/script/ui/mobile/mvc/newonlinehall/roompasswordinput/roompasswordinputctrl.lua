local RoomPassWordInputCtrl = Class("RoomPassWordInputCtrl", ClassList.UIBaseCtrl)

function RoomPassWordInputCtrl:Create(param)
  return ClassList.RoomPassWordInputCtrl.new(param)
end

function RoomPassWordInputCtrl:Init(param)
  self.define.ReportMain = "-"
  self.define.ReportCID = "-"
  self.define.ReportFunc = self:FuncHandler(self, RoomPassWordInputCtrl.ReportEvent)
end

function RoomPassWordInputCtrl:Start()
end

function RoomPassWordInputCtrl:Refresh()
  if not self.model:CheckIncomingParam() or ClientCurGame and ClientCurGame:isInGame() then
    self:CloseSelfFrame()
    return
  end
  self.view:UpdateView()
  self.view.root:AddLevelRecursive()
  local param = self.model:GetIncomingParam()
  if param.title and param.defaultText then
    self.view:updateTitleAndDefaultText(param.title, param.defaultText)
  end
  if param.popupCallfn then
    param.popupCallfn()
  end
end

function RoomPassWordInputCtrl:Reset()
  self.view:Reset()
  self.model:Reset()
end

function RoomPassWordInputCtrl:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function RoomPassWordInputCtrl:CloseSelfFrame()
  GetInst("UIManager"):Close(self.define.uiName)
end

function RoomPassWordInputCtrl:CloseBtn_OnClick()
  Log("CloseBtn_OnClick:")
  self:CloseSelfFrame()
end

function RoomPassWordInputCtrl:OnEnterPressed()
  Log("OnEnterPressed:")
  SetCurEditBox(nil)
  self:EnterBtn_OnClick()
end

function RoomPassWordInputCtrl:EnterBtn_OnClick()
  Log("EnterBtn_OnClick:")
  local param = self.model:GetIncomingParam()
  if param.clickCallfn then
    param.clickCallfn(self.model:GetCheckBoxSelStatus())
  end
  local password = self.view:GetInputWord()
  if not password or string.len(password) <= 0 then
    print("EnterBtn_OnClick error, password is empty")
    return
  end
  local cb = self.model:GetCallBack()
  self:CloseSelfFrame()
  cb(password, self.model:GetCheckBoxSelStatus())
end

function RoomPassWordInputCtrl:OnShow()
  Log("OnShow:")
end

function RoomPassWordInputCtrl:OnHide()
  Log("OnHide:")
end

function RoomPassWordInputCtrl:GetReportSID()
  return self.define.ReportMain
end

function RoomPassWordInputCtrl:GetReportCID()
  return self.define.ReportCID
end

function RoomPassWordInputCtrl:GetReportEventTb()
  local roomDesc = self.model:GetRoomDesc()
  local rdReport = AllRoomManager:CalculateRoomDescReportTb(roomDesc) or {}
  return {
    cid = rdReport.cid or "0"
  }
end

function RoomPassWordInputCtrl:ReportEvent(oID, event, evtTab)
  local sID = self:GetReportSID()
  local cID = self:GetReportCID()
  local eventTb = evtTab or self:GetReportEventTb()
  standReportEvent(sID, cID, oID, event, eventTb)
end

function RoomPassWordInputCtrl:OnRememberPassword()
  print("RoomPassWordInputCtrl:OnRememberPassword")
  local checkBtnSel = self.model:GetCheckBoxSelStatus()
  checkBtnSel = not checkBtnSel
  self.model:SetCheckBoxSelStatus(checkBtnSel)
  self.view:SetCheckBtnState(checkBtnSel)
  local param = self.model:GetIncomingParam()
  if param.clickCheckBoxfn then
    param.clickCheckBoxfn(checkBtnSel)
  end
end

function RoomPassWordInputCtrl:ShowRememberPassword()
  self.view:ShowCheckBtn(true, GetS(55139))
end

function RoomPassWordInputCtrl:GetCheckBoxSelStatus()
  return self.model:GetCheckBoxSelStatus()
end

function RoomPassWordInputCtrl:SetDefaultPassWord(str)
  local checkBtnSel = false
  if str and string.len(str) > 0 then
    self.view:SetInputWord(str)
    checkBtnSel = true
  else
    self.view:SetInputWord("")
  end
  self.model:SetCheckBoxSelStatus(true)
  self.view:SetCheckBtnState(true)
end
