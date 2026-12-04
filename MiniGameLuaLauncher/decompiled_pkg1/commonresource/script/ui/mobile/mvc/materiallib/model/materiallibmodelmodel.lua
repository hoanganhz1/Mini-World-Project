local MaterialLibModelModel = Class("MaterialLibModelModel", ClassList.UIBaseModel)

function MaterialLibModelModel:Create(param)
  return ClassList.MaterialLibModelModel.new(param)
end

function MaterialLibModelModel:Init()
  self:Reset()
end

function MaterialLibModelModel:Reset()
  self.data.isPreviewType = false
  self.data.modelViewData = {
    yawAngle = 0,
    pitchAngle = 0,
    cameraX = 0,
    cameraY = 0,
    cameraZ = 0,
    rotateDir = "",
    modelScale = 1,
    viewAngle = 0
  }
end

function MaterialLibModelModel:UpdateParamInfo()
  self:Reset()
  self:ReloadFoldersTable()
  local incomingParam = self:GetIncomingParam()
  if incomingParam then
    if incomingParam.itemInfo then
      self:SetItemInfo(incomingParam.itemInfo)
    end
    if incomingParam.resId ~= "" then
      self:SetCurModelResId(incomingParam.resId)
    end
    if type(incomingParam.curIndex) == "number" and incomingParam.curIndex > 0 then
      self:SetCurrentItemIndex(incomingParam.curIndex)
    end
    if incomingParam.filename and 0 < #incomingParam.filename then
      self:SetCurModelFileName(incomingParam.filename)
    end
    if incomingParam.restype then
      self:SetCurModelResType(incomingParam.restype)
    end
  end
end

function MaterialLibModelModel:ReloadFoldersTable()
  self.define.foldersTable = {}
  local resClass = self.define.menuTypes[self.define.current_menu]
  local resType = 0
  local foldersNum = ResourceCenter:getResClassNum(resClass, resType)
  for i = 1, foldersNum do
    table.insert(self.define.foldersTable, ResourceCenter:getClassInfo(resClass, i - 1, resType))
  end
end

function MaterialLibModelModel:SetItemInfo(itemInfo)
  self.data.itemInfo = itemInfo
end

function MaterialLibModelModel:GetItemInfo()
  return self.data.itemInfo
end

function MaterialLibModelModel:SetCurModelResId(resId)
  self.data.modelResId = resId
end

function MaterialLibModelModel:GetCurModelResId()
  return self.data.modelResId
end

function MaterialLibModelModel:SetCurModelFileName(name)
  self.data.modelFileName = name
end

function MaterialLibModelModel:GetCurModelFileName()
  return self.data.modelFileName
end

function MaterialLibModelModel:SetCurModelResType(type)
  self.data.modelResType = type
end

function MaterialLibModelModel:GetCurModelResType()
  return self.data.modelResType
end

function MaterialLibModelModel:SetCurrentItemIndex(index)
  self.data.curItemIndex = index
end

function MaterialLibModelModel:GetCurrentItemIndex()
  return self.data.curItemIndex
end

function MaterialLibModelModel:UpdatePreViewType()
  self.data.isPreviewType = self.define.current_menu == 4
end

function MaterialLibModelModel:IsPreViewType()
  return self.data.isPreviewType
end

function MaterialLibModelModel:GetModelViewData()
  return self.data.modelViewData
end

function MaterialLibModelModel:SetModelViewData(viewData)
  self.data.modelViewData = viewData
end
