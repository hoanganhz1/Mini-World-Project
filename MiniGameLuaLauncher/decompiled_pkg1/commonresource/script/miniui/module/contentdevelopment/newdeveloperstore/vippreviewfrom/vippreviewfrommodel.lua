local VipPreviewFromModel = Class("VipPreviewFromModel", ClassList.UIBaseModel)

function VipPreviewFromModel:Create(param)
  return ClassList.VipPreviewFromModel.new(param)
end

function VipPreviewFromModel:Init(param)
  self.super:Init(param)
end

function VipPreviewFromModel:GetParam()
  local param = {}
  param.authorUin = self.data.incomingParam.authorUin
  param.mapid = self.data.incomingParam.mapid
  return param
end

function VipPreviewFromModel:GetIsUpLoad()
  return self.data.incomingParam.isUpload
end

function VipPreviewFromModel:GetStoreType()
  return self.data.incomingParam.Storetype
end

function VipPreviewFromModel:GetMapid()
  return self.data.incomingParam.mapid
end

function VipPreviewFromModel:GetAuthorUin()
  return self.data.incomingParam.authorUin
end

function VipPreviewFromModel:GetVipInfo()
  return self.data.incomingParam.Vipinfo
end

function VipPreviewFromModel:GetOneMonthCustnum()
  return GetInst("NewDeveloperStoreInterface"):GetVipCustnum(31)
end
