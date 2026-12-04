local VipFromCommentModel = Class("VipFromCommentModel", ClassList.UIBaseModel)

function VipFromCommentModel:Create(param)
  return ClassList.VipFromCommentModel.new(param)
end

function VipFromCommentModel:Init(param)
  self.super:Init(param)
end

function VipFromCommentModel:GetIsUpLoad()
  return self.data.incomingParam.isUpload
end

function VipFromCommentModel:GetStoreType()
  return self.data.incomingParam.Storetype
end

function VipFromCommentModel:GetMapid()
  return self.data.incomingParam.mapid
end

function VipFromCommentModel:GetAuthorUin()
  return self.data.incomingParam.authorUin
end

function VipFromCommentModel:GetVipInfo()
  return self.data.incomingParam.para.Vipinfo
end

function VipFromCommentModel:DelVipInfo()
  self.data.incomingParam.para.Vipinfo.Vipinfo = {}
end
