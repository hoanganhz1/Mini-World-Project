local TaskHelpCtrl = Class("TaskHelpCtrl", ClassList.UIBaseCtrl)

function TaskHelpCtrl:Create(param)
  return ClassList.TaskHelpCtrl.new(param)
end

function TaskHelpCtrl:Init(param)
  self.super:Init(param)
end

function TaskHelpCtrl:Start()
  self.super:Start()
  local createInfo = self.model:GetCreatorInfo()
  local modeType = self.model:GetModeType()
  self.view:InitView(createInfo, modeType)
end

function TaskHelpCtrl:Refresh()
  self.super:Refresh()
end

function TaskHelpCtrl:Reset()
  self.super:Reset()
end

function TaskHelpCtrl:CloseBtnClick()
  GetInst("MiniUIManager"):CloseUI("TaskHelpAutoGen")
end
