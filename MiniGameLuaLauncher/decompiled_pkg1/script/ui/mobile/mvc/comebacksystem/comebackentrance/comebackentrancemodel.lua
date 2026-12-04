local ComeBackEntranceModel = Class("ComeBackEntranceModel", ClassList.UIBaseModel)

function ComeBackEntranceModel:Create(param)
  print("ComeBackEntranceModel | Create")
  return ClassList.ComeBackEntranceModel.new(param)
end

function ComeBackEntranceModel:Init()
  self.data.curTimerId = 0
end

function ComeBackEntranceModel:Refresh()
  self.data.curTabIndex = 0
end

function ComeBackEntranceModel:GetCurTabIndex()
  return self.data.curTabIndex
end

function ComeBackEntranceModel:SetCurTabIndex(index)
  self.data.curTabIndex = index
end

function ComeBackEntranceModel:GetComeBackTimerId()
  return self.data.curTimerId
end

function ComeBackEntranceModel:SetComeBackTimerId(timerId)
  self.data.curTimerId = timerId
end
