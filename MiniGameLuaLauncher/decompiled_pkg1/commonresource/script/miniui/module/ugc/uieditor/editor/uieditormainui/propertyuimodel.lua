local PropertyUIModel = ClassEx("PropertyUIModel", ClassList.UIEditorBaseNode)

function PropertyUIModel:Init(param)
  self:InitData(param)
end

function PropertyUIModel:InitData(param)
  if not param then
    return
  end
  self.parent = param.parent
  self.model = param.model
end

function PropertyUIModel:SetContrller(controller)
  self._controller = controller
end

function PropertyUIModel:GetData()
  if self.model then
    return self.model:getCurrentNodeData()
  end
end

function PropertyUIModel:GetStateListLenght()
  if self.model and self.model.GetAllStates then
    local list = self.model:GetAllStates()
    if list then
      return #list
    end
  end
  return 0
end
