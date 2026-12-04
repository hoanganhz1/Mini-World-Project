local FCMLoadingModel = Class("FCMLoadingModel", ClassList.UIBaseModel)

function FCMLoadingModel:Create(param)
  return ClassList.FCMLoadingModel.new(param)
end

function FCMLoadingModel:Init(param)
  self.super:Init(param)
  self.data.isBarRunning = false
  self.data.barValue = 0
  self.data.timeout = get_FCM_download_timeout()
  self.data.tick = 0
  self.data.type = 1
end

function FCMLoadingModel:GetTick()
  return self.data.tick
end

function FCMLoadingModel:SetTick(tick)
  self.data.tick = tick
end

function FCMLoadingModel:GetIsBarRunning()
  return self.data.isBarRunning
end

function FCMLoadingModel:SetIsBarRunning(isBarRunning)
  self.data.isBarRunning = isBarRunning
end

function FCMLoadingModel:GetTimeOut()
  return self.data.timeout
end

function FCMLoadingModel:SetTimeOut(timeout)
  self.data.timeout = timeout
end

function FCMLoadingModel:GetBarValue()
  return self.data.barValue
end

function FCMLoadingModel:SetBarValue(barValue)
  self.data.barValue = barValue
end
