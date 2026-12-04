local ComboAtkTimerCtrl = Class("ComboAtkTimerCtrl", ClassList.UIBaseCtrl)

function ComboAtkTimerCtrl:Create(param)
  return ClassList.ComboAtkTimerCtrl.new(param)
end

function ComboAtkTimerCtrl:Init(param)
  self.super:Init(param)
end

function ComboAtkTimerCtrl:Start()
  self.super:Start()
  self.view:Start()
end

local isActive = false
local timeLeft = 0

function ComboAtkTimerCtrl:Refresh()
  self.super:Refresh()
  self.view:Refresh()
  local waitTimeAll = self.model:GetIncomingParam().waitTime
  timeLeft = waitTimeAll
  local icon1 = self.view.img_timer1
  local icon2 = self.view.img_timer2
  isActive = true
  local time1 = CommonUtil:getSystemTick()
  threadpool:work(function()
    while isActive do
      local duration = CommonUtil:getSystemTick() - time1
      timeLeft = timeLeft - duration * 0.001
      local ratio = timeLeft / waitTimeAll
      if ratio < 0 then
        ratio = 0
      end
      icon1:setFillAmount(ratio)
      icon2:setFillAmount(ratio)
      if 0.125 < ratio then
        icon1:setVisible(true)
        icon2:setVisible(false)
      else
        icon1:setVisible(false)
        icon2:setVisible(true)
      end
      time1 = CommonUtil:getSystemTick()
      threadpool:wait(0.01)
      if timeLeft < 0 then
        ComboAtkTimer_Close()
      end
    end
  end)
end

function ComboAtkTimerCtrl:Reset()
  self.super:Reset()
  self.view:Reset()
  isActive = false
end

function ComboAtkTimerCtrl:onRenew()
  timeLeft = self.model:GetIncomingParam().waitTime
end

return ComboAtkTimerCtrl
