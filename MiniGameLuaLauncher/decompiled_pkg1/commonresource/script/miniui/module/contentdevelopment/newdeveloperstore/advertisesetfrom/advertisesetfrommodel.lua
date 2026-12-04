local AdvertiseSetFromModel = Class("AdvertiseSetFromModel", ClassList.UIBaseModel)

function AdvertiseSetFromModel:Create(param)
  return ClassList.AdvertiseSetFromModel.new(param)
end

function AdvertiseSetFromModel:Init(param)
  self.super:Init(param)
end

function AdvertiseSetFromModel:IsAdd()
  if self.data.incomingParam and self.data.incomingParam.para then
    return false
  end
  return true
end

function AdvertiseSetFromModel:GetPara()
  if self.data.incomingParam then
    return self.data.incomingParam.para
  else
    return nil
  end
end

function AdvertiseSetFromModel:GetIsUpLoad()
  return self.data.incomingParam.isUpload
end

function AdvertiseSetFromModel:GetStoreType()
  return self.data.incomingParam.Storetype
end

function AdvertiseSetFromModel:GetMapid()
  return self.data.incomingParam.mapid
end

function AdvertiseSetFromModel:GetAuthorUin()
  return self.data.incomingParam.authorUin
end
