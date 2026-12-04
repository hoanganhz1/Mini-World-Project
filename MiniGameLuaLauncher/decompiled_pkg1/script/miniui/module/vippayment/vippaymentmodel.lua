local VipPaymentModel = Class("VipPaymentModel", ClassList.UIBaseModel)

function VipPaymentModel:Create(param)
  return ClassList.VipPaymentModel.new(param)
end

function VipPaymentModel:Init(param)
  self.super:Init(param)
end

function VipPaymentModel:isDeveloper()
  if self.data.incomingParam and self.data.incomingParam.authorUin then
    return true
  end
  return false
end

function VipPaymentModel:GetPayEndCallFun()
  if self.data.incomingParam then
    return self.data.incomingParam.callfun
  else
    return nil
  end
end

function VipPaymentModel:GetMapId()
  if self.data.incomingParam then
    return self.data.incomingParam.mapid
  else
    return nil
  end
end

function VipPaymentModel:GetAuthorUin()
  if self.data.incomingParam then
    return self.data.incomingParam.mapid
  else
    return nil
  end
end

function VipPaymentModel:GetDeveloperPlayParam()
  local param = {}
  if self.data.incomingParam then
    param.map_uin = self.data.incomingParam.authorUin
    param.map_id = self.data.incomingParam.mapid
    if self.data.incomingParam.studioid then
      param.studio_id = self.data.incomingParam.studioid
      param.studio_leader = self.data.incomingParam.studioleader
    end
  end
  return param
end
