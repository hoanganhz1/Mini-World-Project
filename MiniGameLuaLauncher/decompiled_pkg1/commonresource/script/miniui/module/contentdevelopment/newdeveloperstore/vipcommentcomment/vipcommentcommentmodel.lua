local VIPCommentCommentModel = Class("VIPCommentCommentModel", ClassList.UIBaseModel)

function VIPCommentCommentModel:Create(param)
  return ClassList.VIPCommentCommentModel.new(param)
end

function VIPCommentCommentModel:Init(param)
  self.super:Init(param)
end

function VIPCommentCommentModel:GetParam()
  local param = {}
  param.authorUin = self.data.incomingParam.authorUin
  param.mapid = self.data.incomingParam.mapid
  return param
end

function VIPCommentCommentModel:GetIsUpLoad()
  return self.data.incomingParam.isUpload
end

function VIPCommentCommentModel:GetStoreType()
  return self.data.incomingParam.Storetype
end

function VIPCommentCommentModel:GetMapid()
  return self.data.incomingParam.mapid
end

function VIPCommentCommentModel:GetAuthorUin()
  return self.data.incomingParam.authorUin
end

function VIPCommentCommentModel:GetVipInfo()
  return self.data.incomingParam.para.Vipinfo
end

function VIPCommentCommentModel:GetOneMonthCustnum()
  return GetInst("NewDeveloperStoreInterface"):GetVipCustnum(31)
end
