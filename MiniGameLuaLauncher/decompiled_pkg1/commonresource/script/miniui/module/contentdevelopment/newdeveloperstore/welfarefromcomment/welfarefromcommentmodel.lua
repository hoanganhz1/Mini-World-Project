local WelfareFromCommentModel = Class("WelfareFromCommentModel", ClassList.UIBaseModel)

function WelfareFromCommentModel:Create(param)
  return ClassList.WelfareFromCommentModel.new(param)
end

function WelfareFromCommentModel:Init(param)
  self.super:Init(param)
  self.runClassNames = {
    {
      classname = "AdvertiseShowComponent"
    },
    {
      classname = "WelfareShowComponent"
    }
  }
  self.editClassNames = {
    {
      classname = "AdvertiseComponent"
    },
    {
      classname = "WelfareComponent"
    }
  }
  self.topNames = {
    GetS(23101),
    GetS(23102)
  }
end

function WelfareFromCommentModel:GetClassName(index)
  if self.data.incomingParam.Storetype == 1 then
    return self.editClassNames[index].classname
  elseif self.data.incomingParam.Storetype == 2 then
    return self.runClassNames[index].classname
  end
end

function WelfareFromCommentModel:GetTopName(index)
  return self.topNames[index]
end

function WelfareFromCommentModel:GetTopNames()
  return self.topNames
end

function WelfareFromCommentModel:GetParam(index)
  local param = {}
  param.Storetype = self:GetStoreType()
  param.authorUin = self:GetAuthorUin()
  param.mapid = self:GetMapid()
  param.isUpload = self:GetIsUpLoad()
  param.para = {}
  if index == 1 then
    param.para.adInfo = self.data.incomingParam.para.WelfareInfo.para1
  else
    param.para.WareInfo = self.data.incomingParam.para.WelfareInfo.para2
  end
  return param
end

function WelfareFromCommentModel:GetIsUpLoad()
  return self.data.incomingParam.isUpload
end

function WelfareFromCommentModel:GetStoreType()
  return self.data.incomingParam.Storetype
end

function WelfareFromCommentModel:GetMapid()
  return self.data.incomingParam.mapid
end

function WelfareFromCommentModel:GetAuthorUin()
  return self.data.incomingParam.authorUin
end
