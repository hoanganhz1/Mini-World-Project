local RoleAttrFrameModel = Class("RoleAttrFrameModel", ClassList.UIBaseModel)

function RoleAttrFrameModel:Create(param)
  return ClassList.RoleAttrFrameModel.new(param)
end

function RoleAttrFrameModel:Init(param)
  self.super:Init(param)
  self.curSelectIdx = self.define.TypeIdxList.Role
end

function RoleAttrFrameModel:SetCurSelectIdx(idx)
  self.curSelectIdx = idx
end

function RoleAttrFrameModel:GetCurSelectIdx()
  return self.curSelectIdx
end

return RoleAttrFrameModel
