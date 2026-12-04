local NewbieSkinTryPlayModel = Class("NewbieSkinTryPlayModel", ClassList.UIBaseModel)

function NewbieSkinTryPlayModel:Create(params)
  return ClassList.NewbieSkinTryPlayModel.new(params)
end

function NewbieSkinTryPlayModel:Init(param)
  self.super:Init(param)
  print("=======NewbieSkinTryPlayModel:Init()=======")
  self.data.skinCfgs = {}
  self.data.curSelectSkin = {}
  self.data.curModelViewAngle = 0
  self.data.curTypeSels = {}
  self.data.curStyleIndex = 0
  self.data.curSexIndex = 0
  self.data.isNewPlayerType = false
end

function NewbieSkinTryPlayModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
  self:SetSkinCfg(self:GetIncomingParam().skins or {})
  self:SetIsNewPlayerType(self:GetIncomingParam().isNewPlayerType or false)
end

function NewbieSkinTryPlayModel:SetModleViewAngle(angle)
  self.data.curModelViewAngle = angle
end

function NewbieSkinTryPlayModel:GetModleViewAngle()
  return self.data.curModelViewAngle
end

function NewbieSkinTryPlayModel:SetSkinCfg(cfgs)
  cfgs = cfgs or {}
  print("SetSkinCfg", cfgs)
  for k, v in pairs(cfgs) do
    if v then
      self.data.skinCfgs[#self.data.skinCfgs + 1] = v
      if #self.data.skinCfgs >= self.define.maxSkinCfgNum then
        break
      end
    end
  end
end

function NewbieSkinTryPlayModel:GetSkinCfgs()
  return self.data.skinCfgs
end

function NewbieSkinTryPlayModel:SetStyleIndex(index)
  self.data.curStyleIndex = index
end

function NewbieSkinTryPlayModel:GetStyleIndex()
  return self.data.curStyleIndex
end

function NewbieSkinTryPlayModel:SetSexIndex(index)
  self.data.curSexIndex = index
end

function NewbieSkinTryPlayModel:GetSexIndex()
  return self.data.curSexIndex
end

function NewbieSkinTryPlayModel:GetSkinCfg(index)
  local cfg = {}
  if self.data.skinCfgs[index] then
    cfg = self.data.skinCfgs[index]
  end
  return cfg
end

function NewbieSkinTryPlayModel:GetSkinCfgIndex(cfg)
  cfg = cfg or {}
  local selIndex = 1
  for index = 1, #self.data.skinCfgs do
    if self.data.skinCfgs[index] == cfg then
      selIndex = index
    end
  end
  return selIndex
end

function NewbieSkinTryPlayModel:SetSelectSkinCfg(cfg)
  cfg = cfg or {}
  self.data.curSelectSkin = cfg
end

function NewbieSkinTryPlayModel:GetSelectSkinCfg()
  return self.data.curSelectSkin
end

function NewbieSkinTryPlayModel:SetSelectTypeCfg(value, sel)
  local isSelectRight = false
  if not value then
    return isSelectRight
  end
  local bFind = false
  for index = 1, #self.data.curTypeSels do
    if self.data.curTypeSels[index] == value then
      bFind = true
      if not sel then
        table.remove(self.data.curTypeSels, index)
      end
      break
    end
  end
  if not bFind then
    self.data.curTypeSels[#self.data.curTypeSels + 1] = value
    isSelectRight = true
  end
  return isSelectRight
end

function NewbieSkinTryPlayModel:GetSelectTypeCfgs()
  return self.data.curTypeSels
end

function NewbieSkinTryPlayModel:SetIsNewPlayerType(isNew)
  self.data.isNewPlayerType = isNew
end

function NewbieSkinTryPlayModel:IsNewPlayerType()
  return self.data.isNewPlayerType
end
