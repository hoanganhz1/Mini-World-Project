local SuccBoxCtrl = Class("SuccBoxCtrl", ClassList.UIBaseCtrl)

function SuccBoxCtrl:Create(param)
  return ClassList.SuccBoxCtrl.new(param)
end

function SuccBoxCtrl:Init(param)
end

function SuccBoxCtrl:Start()
end

function SuccBoxCtrl:Refresh()
  local params = self.model:GetIncomingParam()
  self.view:InitView(params.data)
end

function SuccBoxCtrl:Reset()
end

function SuccBoxCtrl:SuccBoxClose()
  GetInst("UIManager"):Close("SuccBox")
end

function SuccBoxCtrl:CancelBtn_OnClick()
  self:SuccBoxClose()
end

function SuccBoxCtrl:SureBtn_OnClick()
  if IsUIFrameShown("HomelandShop") then
    GetInst("UIManager"):GetCtrl("HomelandShop"):CloseBtnClicked()
  end
  self:SuccBoxClose()
  EnterHomeLandInfo = {
    step = HomeLandInterativeStep.RELOAD_OWN_HOME_LAND
  }
  ExitHomeLandAndTurnToNextOperate()
end
