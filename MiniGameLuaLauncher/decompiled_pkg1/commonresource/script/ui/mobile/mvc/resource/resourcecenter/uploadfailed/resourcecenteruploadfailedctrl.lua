local ResourceCenterUploadFailedCtrl = Class("ResourceCenterUploadFailedCtrl", ClassList.UIBaseCtrl)

function ResourceCenterUploadFailedCtrl:Create(param)
  return ClassList.ResourceCenterUploadFailedCtrl.new(param)
end

function ResourceCenterUploadFailedCtrl:Init(param)
end

function ResourceCenterUploadFailedCtrl:Start()
end

function ResourceCenterUploadFailedCtrl:Refresh()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(true)
  end
  self.view:InitView()
end

function ResourceCenterUploadFailedCtrl:Reset()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
  self.model:SetIncomingParam(nil)
end

function ResourceCenterUploadFailedCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function ResourceCenterUploadFailedCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ResourceCenterUploadFailedCtrl:ConfirmBtnClicked()
  self:CloseBtnClicked()
end

function ResourceCenterUploadFailedCtrl:ShowPlayVideoFailTip()
  self.view:SetVideoFailTip()
end
