local BindEmailModel = Class("BindEmailModel", ClassList.UIBaseModel)

function BindEmailModel:Create(param)
  return ClassList.BindEmailModel.new(param)
end

function BindEmailModel:Init(param)
  self.data.config = {}
  self:InitConfig()
end

function BindEmailModel:SetIncomingParam(param)
end

function BindEmailModel:GetIncomingParam()
end

function BindEmailModel:Get()
end

function BindEmailModel:GetByKey(key)
end

function BindEmailModel:SetByKey(key, data)
end

function BindEmailModel:IncreaseOperateUI()
end

function BindEmailModel:DecreaseOperateUI()
end

function BindEmailModel:GetOperateUI()
end

function BindEmailModel:GetConfig()
  return self.data.config
end

function BindEmailModel:InitConfig()
  local config = IDGetAllMarketActivity(88887777)
  if config and check_apiid_ver_conditions(config) then
    self.data.config = config
  end
end
