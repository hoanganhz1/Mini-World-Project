local TriggerAdInMapCtrl = Class("TriggerAdInMapCtrl", ClassList.UIBaseCtrl)

function TriggerAdInMapCtrl:Create(param)
  return ClassList.TriggerAdInMapCtrl.new(param)
end

function TriggerAdInMapCtrl:Init(param)
  self.define.timeOut = 15
  self.define.itemIndex = 0
  self.define.intervalTime = 2
end

function TriggerAdInMapCtrl:Start()
  self.view.root:setUpdateTime(1)
end

function TriggerAdInMapCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  local timeSwitch = true
  local timeval = self.define.timeOut
  if ns_version and ns_version.ad_trigger_tips_time then
    local val = tonumber(ns_version.ad_trigger_tips_time)
    if val then
      if val == 0 then
        timeSwitch = false
      end
      timeval = val
    end
  end
  self.model:SetTimeSwitchOn(timeSwitch)
  local adName = param and param.adname or ""
  self.model:SetTimeVal(timeval)
  self.view:RefreshUI(timeval, adName, timeSwitch)
end

function TriggerAdInMapCtrl:Reset()
end

function TriggerAdInMapCtrl:doCancelCallBack()
  local param = self.model:GetIncomingParam()
  if param and param.cancelCall then
    param.cancelCall()
  end
end

function TriggerAdInMapCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function TriggerAdInMapCtrl:CancelBtnClicked()
  self:doCancelCallBack()
  GetInst("UIManager"):FadeOut(self.define.uiName, 0.3)
end

function TriggerAdInMapCtrl:OnTimeOut()
  self:CancelBtnClicked()
end

function TriggerAdInMapCtrl:OnUpdate()
  local isTimeSwitchOn = self.model:IsTimeSwitchOn()
  if not isTimeSwitchOn then
    return
  end
  local val = self.model:GetTimeVal()
  val = val - 1
  self.model:SetTimeVal(val)
  if val <= 0 then
    self:OnTimeOut()
  else
    self.view:updateTimeText(val)
  end
end

function TriggerAdInMapCtrl:OkBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  local param = self.model:GetIncomingParam()
  if param and param.okCall then
    param.okCall()
  end
end
