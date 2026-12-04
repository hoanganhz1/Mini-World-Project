local NewHotMapModel = Class("NewHotMapModel", ClassList.UIBaseModel)

function NewHotMapModel:Create(param)
  return ClassList.NewHotMapModel.new(param)
end

function NewHotMapModel:Init()
  self.listData = {}
  self.data.listinfoState = 0
end

function NewHotMapModel:Refresh()
  self.data.isScrolling = false
  self.data.scrollTime = 1
end

function NewHotMapModel:SetListData(d)
  self.listData = d
end

function NewHotMapModel:GetListData()
  return self.listData
end

function NewHotMapModel:SetScroll(b)
  self.data.isScrolling = b
  self.data.scrollTime = b and 1 or 0
end

function NewHotMapModel:IsScroll()
  return self.data.isScrolling
end

function NewHotMapModel:CheckTime(nowtime)
  if self.data.scrollTime > 0 then
    self.data.scrollTime = self.data.scrollTime - 1
  else
    self.data.isScrolling = false
  end
end

function NewHotMapModel:SetListState(s)
  self.data.listinfoState = s
end

function NewHotMapModel:GetListState()
  return self.data.listinfoState
end

function NewHotMapModel:SetListChean(b)
  self.data.isChean = b
end

function NewHotMapModel:IsListNoaml(b)
  return self.data.isChean
end
