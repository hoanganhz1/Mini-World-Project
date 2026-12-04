local MiniWorksMapTemplateModel = Class("MiniWorksMapTemplateModel", ClassList.UIBaseModel)

function MiniWorksMapTemplateModel:Create(param)
  return ClassList.MiniWorksMapTemplateModel.new(param)
end

function MiniWorksMapTemplateModel:Init()
  self.data.curFilter = 1
  self.data.curOrder = 1
  self.data.curBuyType = 0
  self.data.mapsData = {}
  self.data.isScrolling = false
  self.data.scrollTime = 1
end

function MiniWorksMapTemplateModel:SetFilterAndSort(filter, sort)
  self.data.curFilter = filter
  self.data.curOrder = sort
end

function MiniWorksMapTemplateModel:GetFilterAndSort()
  return self.data.curFilter, self.data.curOrder
end

function MiniWorksMapTemplateModel:SetBuyType(buyType)
  self.data.curBuyType = buyType
end

function MiniWorksMapTemplateModel:GetBuyType()
  return self.data.curBuyType
end

function MiniWorksMapTemplateModel:SetMapsData(data)
  self.data.mapsData = data
end

function MiniWorksMapTemplateModel:GetMapsData()
  return self.data.mapsData
end

function MiniWorksMapTemplateModel:GetMapsDataByIndex(index)
  return self.data.mapsData[index]
end

function MiniWorksMapTemplateModel:SetScroll(isScroll)
  self.data.isScrolling = isScroll
end

function MiniWorksMapTemplateModel:IsScroll()
  return self.data.isScrolling
end

function MiniWorksMapTemplateModel:CheckTime(nowTime)
  if self.data.scrollTime > 0 then
    self.data.scrollTime = self.data.scrollTime - 1
  else
    self.data.isScrolling = false
  end
end
