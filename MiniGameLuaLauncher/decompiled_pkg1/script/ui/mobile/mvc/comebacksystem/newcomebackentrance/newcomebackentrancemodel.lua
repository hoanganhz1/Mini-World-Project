local NewComeBackEntranceModel = Class("NewComeBackEntranceModel", ClassList.UIBaseModel)

function NewComeBackEntranceModel:Create(param)
  print("NewComeBackEntranceModel | Create")
  return ClassList.NewComeBackEntranceModel.new(param)
end

function NewComeBackEntranceModel:Init()
  self.data.curTimerId = 0
end

function NewComeBackEntranceModel:Refresh()
  self.data.curTabIndex = 0
end

function NewComeBackEntranceModel:GetCurTabIndex()
  return self.data.curTabIndex
end

function NewComeBackEntranceModel:SetCurTabIndex(index)
  self.data.curTabIndex = index
end

function NewComeBackEntranceModel:GetComeBackTimerId()
  return self.data.curTimerId
end

function NewComeBackEntranceModel:SetComeBackTimerId(timerId)
  self.data.curTimerId = timerId
end
