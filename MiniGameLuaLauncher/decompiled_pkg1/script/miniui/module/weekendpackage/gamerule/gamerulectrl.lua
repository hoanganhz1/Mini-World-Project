local GameRuleCtrl = Class("GameRuleCtrl", ClassList.UIBaseCtrl)

function GameRuleCtrl:Create(param)
  return ClassList.GameRuleCtrl.new(param)
end

function GameRuleCtrl:Init(param)
end

function GameRuleCtrl:Start()
end

function GameRuleCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  if param and param.showInActivityFrame then
    self.view.root:SetFrameStrata(FS_HIGH)
    self.view.root:SetFrameLevel(5004)
  end
  standReportEvent("2105", "ACTIVITIES_RULE", "", "view")
end

function GameRuleCtrl:Reset()
end

function GameRuleCtrl:FGUIHandleEvent(eventName)
end

function GameRuleCtrl:N2BtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("GameRuleAutoGen")
end
