local ResourceShopModelModel = Class("ResourceShopModelModel", ClassList.UIBaseModel)

function ResourceShopModelModel:Create(param)
  return ClassList.ResourceShopModelModel.new(param)
end

function ResourceShopModelModel:Init()
  self:Reset()
end

function ResourceShopModelModel:Reset()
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

function ResourceShopModelModel:UpdateParamInfo()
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

function ResourceShopModelModel:ReloadFoldersTable()
  self.define.foldersTable = {}
  local resClass = self.define.menuTypes[self.define.current_menu]
  local resType = 0
  local foldersNum = ResourceCenter:getResClassNum(resClass, resType)
  for i = 1, foldersNum do
    table.insert(self.define.foldersTable, ResourceCenter:getClassInfo(resClass, i - 1, resType))
  end
end

function ResourceShopModelModel:SetItemInfo(itemInfo)
  self.data.itemInfo = itemInfo
end

function ResourceShopModelModel:GetItemInfo()
  return self.data.itemInfo
end

function ResourceShopModelModel:SetCurModelResId(resId)
  self.data.modelResId = resId
end

function ResourceShopModelModel:GetCurModelResId()
  return self.data.modelResId
end

function ResourceShopModelModel:SetCurModelFileName(name)
  self.data.modelFileName = name
end

function ResourceShopModelModel:GetCurModelFileName()
  return self.data.modelFileName
end

function ResourceShopModelModel:SetCurModelResType(type)
  self.data.modelResType = type
end

function ResourceShopModelModel:GetCurModelResType()
  return self.data.modelResType
end

function ResourceShopModelModel:SetCurrentItemIndex(index)
  self.data.curItemIndex = index
end

function ResourceShopModelModel:GetCurrentItemIndex()
  return self.data.curItemIndex
end

function ResourceShopModelModel:UpdatePreViewType()
  self.data.isPreviewType = self.define.current_menu == 4
end

function ResourceShopModelModel:IsPreViewType()
  return self.data.isPreviewType
end

function ResourceShopModelModel:GetModelViewData()
  return self.data.modelViewData
end

function ResourceShopModelModel:SetModelViewData(viewData)
  self.data.modelViewData = viewData
end
