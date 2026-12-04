local SimpleMapDownModel = Class("SimpleMapDownModel", ClassList.UIBaseModel)

function SimpleMapDownModel:Create(param)
  return ClassList.SimpleMapDownModel.new(param)
end

function SimpleMapDownModel:Init()
  self:Reset()
end

function SimpleMapDownModel:Reset()
  self.downAutoJumpCreate = false
  self:SetIncomingParam({})
end

function SimpleMapDownModel:SetDownAutoJumpCreate(value)
  self.downAutoJumpCreate = value
end

function SimpleMapDownModel:GetDownAutoJumpCreate(value)
  return self.downAutoJumpCreate
end

function SimpleMapDownModel:GetMapInfo()
  return self:GetIncomingParam().mapInfo
end

function SimpleMapDownModel:GetApdCode()
  return self:GetIncomingParam().tipsApdCode
end
