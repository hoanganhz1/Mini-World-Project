local scriptprintCtrl = Class("scriptprintCtrl", ClassList.UIBaseCtrl)

function scriptprintCtrl:Create(param)
  return ClassList.scriptprintCtrl.new(param)
end

function scriptprintCtrl:Init(param)
  self.define.timerDuration = 2592000
  self.define.timerInterval = 1
  self.define.lineHeight = 18
  self.define.lineInterval = 4
  self.define.offsetHeight = 50
  self.define.frame = nil
  scriptprintDataMgr:SetCtrl(self)
end

function scriptprintCtrl:Start()
  self.define.frame = getglobal(self.define.uiName)
  self:UpdateList()
end

function scriptprintCtrl:Refresh()
  scriptprintDataMgr:SetParseState(false)
  self.view:Roll2Bottom()
  self:UpdateParseBtnState()
end

function scriptprintCtrl:UpdateList()
  local datastring, line = scriptprintDataMgr:GetLogString()
  self.view:UpdateList(datastring, line)
end

function scriptprintCtrl:AddLogCallback(log, line)
  self.view:AddLog(log, line)
end

function scriptprintCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function scriptprintCtrl:ParseBtnClick()
  local curState = scriptprintDataMgr:GetParseState()
  scriptprintDataMgr:SetParseState(not curState)
  self:UpdateParseBtnState()
end

function scriptprintCtrl:UpdateParseBtnState()
  local curState = scriptprintDataMgr:GetParseState()
  self.view:UpdateParseBtnState(curState)
end
