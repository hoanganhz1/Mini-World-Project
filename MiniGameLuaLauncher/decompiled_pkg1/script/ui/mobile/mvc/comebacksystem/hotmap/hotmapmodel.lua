local HotMapModel = Class("HotMapModel", ClassList.UIBaseModel)

function HotMapModel:Create(param)
  return ClassList.HotMapModel.new(param)
end

function HotMapModel:Init()
  self.listData = {}
  self.data.listinfoState = 0
end

function HotMapModel:Refresh()
  self.data.isScrolling = false
  self.data.scrollTime = 1
end

function HotMapModel:SetListData(d)
  self.listData = d
end

function HotMapModel:GetListData()
  return self.listData
end

function HotMapModel:SetScroll(b)
  self.data.isScrolling = b
  self.data.scrollTime = b and 1 or 0
end

function HotMapModel:IsScroll()
  return self.data.isScrolling
end

function HotMapModel:CheckTime(nowtime)
  if self.data.scrollTime > 0 then
    self.data.scrollTime = self.data.scrollTime - 1
  else
    self.data.isScrolling = false
  end
end

function HotMapModel:SetListState(s)
  self.data.listinfoState = s
end

function HotMapModel:GetListState()
  return self.data.listinfoState
end

function HotMapModel:SetListChean(b)
  self.data.isChean = b
end

function HotMapModel:IsListNoaml(b)
  return self.data.isChean
end
