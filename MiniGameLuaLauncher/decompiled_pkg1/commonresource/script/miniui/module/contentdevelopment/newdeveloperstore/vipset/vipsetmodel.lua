local VipSetModel = Class("VipSetModel", ClassList.UIBaseModel)

function VipSetModel:Create(param)
  return ClassList.VipSetModel.new(param)
end

function VipSetModel:Init(param)
  self.super:Init(param)
end

function VipSetModel:GetVipInfo()
  return self.data.incomingParam.vipinfo
end

function VipSetModel:GetIsUpLoad()
  return self.data.incomingParam.isUpload
end

function VipSetModel:GetStoreType()
  return self.data.incomingParam.Storetype
end

function VipSetModel:GetMapid()
  return self.data.incomingParam.mapid
end

function VipSetModel:GetAuthorUin()
  return self.data.incomingParam.authorUin
end
