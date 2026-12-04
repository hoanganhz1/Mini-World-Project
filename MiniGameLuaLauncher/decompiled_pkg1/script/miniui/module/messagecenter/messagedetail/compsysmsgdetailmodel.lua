local CompSysMsgDetailModel = Class("CompSysMsgDetailModel", ClassList.UIBaseModel)

function CompSysMsgDetailModel:Create(param)
  return ClassList.CompSysMsgDetailModel.new(param)
end

function CompSysMsgDetailModel:Init(param)
  self.super:Init(param)
end

function CompSysMsgDetailModel:SetDetailData(data)
  self.current = data
end

function CompSysMsgDetailModel:GetDetailData()
  return self.current or {}
end
