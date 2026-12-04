local NewBattlePassModel = Class("NewBattlePassModel", ClassList.UIBaseModel)

function NewBattlePassModel:Create(param)
  return ClassList.NewBattlePassModel.new(param)
end

function NewBattlePassModel:Init(param)
end

function NewBattlePassModel:Reset()
  self.data.OpenedUITabId = 1
  self.data.ActorViewAngle = 0
  self.data.ReportState = false
  self.data.PauseWave = false
end

function NewBattlePassModel:SetOpenedUITabId(tabId)
  self.data.OpenedUITabId = tabId
end

function NewBattlePassModel:GetOpenedUITabId()
  return self.data.OpenedUITabId
end

function NewBattlePassModel:SetActorViewAngle(angle)
  self.data.ActorViewAngle = angle
end

function NewBattlePassModel:GetActorViewAngle()
  return self.data.ActorViewAngle
end

function NewBattlePassModel:SetReportState(state)
  self.data.ReportState = state
end

function NewBattlePassModel:GetReportState()
  return self.data.ReportState
end

function NewBattlePassModel:SetPauseWave(bPause)
  self.data.PauseWave = bPause
end

function NewBattlePassModel:GetPauseWave()
  return self.data.PauseWave
end
