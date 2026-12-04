local CreationTipModel = Class("CreationTipModel", ClassList.UIBaseModel)

function CreationTipModel:Create(param)
  return ClassList.CreationTipModel.new(param)
end

function CreationTipModel:Init(param)
  self.super:Init(param)
end

function CreationTipModel:GetWorldDesc()
  local param = self:GetIncomingParam()
  if param and tonumber(param.wid) then
    return AccountManager:findWorldDesc(tonumber(param.wid))
  end
end

function CreationTipModel:GetCloseBack()
  local param = self:GetIncomingParam()
  if param and type(param.closecb) == "function" then
    return param.closecb
  end
  return function()
  end
end

function CreationTipModel:GetWorldid()
  local param = self:GetIncomingParam()
  if param and tonumber(param.wid) then
    return tonumber(param.wid)
  end
  return 0
end
