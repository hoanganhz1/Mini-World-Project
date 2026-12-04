local NewbieCreateRoleModel = Class("NewbieCreateRoleModel", ClassList.UIBaseModel)

function NewbieCreateRoleModel:Create(params)
  return ClassList.NewbieCreateRoleModel.new(params)
end

function NewbieCreateRoleModel:Init(param)
  self.super:Init(param)
  Log("=======NewbieCreateRoleModel:Init()=======")
  self:SetByKey("curSelPlayerTypeID", NewbieGuideManager.NEW_PLAYER_TYPEID)
  self:SetByKey("playerInitAttrs", {
    name = "",
    age = "",
    sex = 0
  })
  self.data.curTypeSels = {}
end

function NewbieCreateRoleModel:SetCurSelPlayerTypeID(id)
  self:SetByKey("curSelPlayerTypeID", id)
end

function NewbieCreateRoleModel:GetCurSelPlayerTypeID()
  return self:GetByKey("curSelPlayerTypeID")
end

function NewbieCreateRoleModel:GetCurSelRoleInfoIndex()
  return ClientCurGame:getSelectRoleIndex()
end

function NewbieCreateRoleModel:SetPlayerInitAttr(key, value)
  self:GetByKey("playerInitAttrs")[key] = value
end

function NewbieCreateRoleModel:GetPlayerInitAttr(key)
  return self:GetByKey("playerInitAttrs")[key]
end

function NewbieCreateRoleModel:SetSelectTypeCfg(value, sel)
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
  if not bFind and sel then
    self.data.curTypeSels[#self.data.curTypeSels + 1] = value
    isSelectRight = true
  end
  return isSelectRight
end

function NewbieCreateRoleModel:GetSelectTypeCfgs()
  return self.data.curTypeSels
end

function NewbieCreateRoleModel:GetSelectTypeNums()
  return #self.data.curTypeSels
end
