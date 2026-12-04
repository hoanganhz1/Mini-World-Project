local VipPrivilegeUseModel = Class("VipPrivilegeUseModel", ClassList.UIBaseModel)

function VipPrivilegeUseModel:Create(param)
  return ClassList.VipPrivilegeUseModel.new(param)
end

function VipPrivilegeUseModel:Init(param)
  self.super:Init(param)
end
