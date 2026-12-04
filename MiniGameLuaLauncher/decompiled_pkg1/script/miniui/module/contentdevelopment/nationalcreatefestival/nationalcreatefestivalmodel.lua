local NationalCreateFestivalModel = Class("NationalCreateFestivalModel", ClassList.UIBaseModel)

function NationalCreateFestivalModel:Create(param)
  return ClassList.NationalCreateFestivalModel.new(param)
end

function NationalCreateFestivalModel:Init(param)
  self.super:Init(param)
end

function NationalCreateFestivalModel:SetTaskData(data)
  self.tastData = data or {}
end

function NationalCreateFestivalModel:GetTaskDataByIndex(index)
  if self.tastData and self.tastData.tasks then
    return self.tastData.tasks[index]
  end
end

function NationalCreateFestivalModel:GetTaskDataByByTaskId(taskId)
  if self.tastData and self.tastData.tasks then
    return self.tastData.tasks[taskId]
  end
end

function NationalCreateFestivalModel:SetGoodsData(data)
  self.goodsData = data
end

function NationalCreateFestivalModel:GetGoodDataByIndex(index)
  if self.goodsData and self.goodsData.t_remain then
    return self.goodsData.t_remain[index]
  end
end
