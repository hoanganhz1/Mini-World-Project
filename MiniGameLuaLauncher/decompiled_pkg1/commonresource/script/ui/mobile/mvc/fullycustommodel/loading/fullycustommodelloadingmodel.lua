local FullyCustomModelLoadingModel = Class("FullyCustomModelLoadingModel", ClassList.UIBaseModel)

function FullyCustomModelLoadingModel:Create(param)
  return ClassList.FullyCustomModelLoadingModel.new(param)
end

function FullyCustomModelLoadingModel:Init()
  self.data.isBarRunning = false
  self.data.barValue = 0
  self.data.timeout = get_FCM_download_timeout()
  self.data.tick = 0
  self.data.type = 1
end

function FullyCustomModelLoadingModel:GetTick()
  return self.data.tick
end

function FullyCustomModelLoadingModel:SetTick(tick)
  self.data.tick = tick
end

function FullyCustomModelLoadingModel:GetIsBarRunning()
  return self.data.isBarRunning
end

function FullyCustomModelLoadingModel:SetIsBarRunning(isBarRunning)
  self.data.isBarRunning = isBarRunning
end

function FullyCustomModelLoadingModel:GetTimeOut()
  return self.data.timeout
end

function FullyCustomModelLoadingModel:SetTimeOut(timeout)
  self.data.timeout = timeout
end

function FullyCustomModelLoadingModel:GetBarValue()
  return self.data.barValue
end

function FullyCustomModelLoadingModel:SetBarValue(barValue)
  self.data.barValue = barValue
end
