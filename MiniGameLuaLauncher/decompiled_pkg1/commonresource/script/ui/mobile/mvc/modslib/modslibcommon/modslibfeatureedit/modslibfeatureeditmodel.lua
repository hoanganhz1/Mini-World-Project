local ModsLibFeatureEditModel = Class("ModsLibFeatureEditModel", ClassList.UIBaseModel)

function ModsLibFeatureEditModel:Create(param)
  return ClassList.ModsLibFeatureEditModel.new(param)
end

function ModsLibFeatureEditModel:Init()
  self.data.uiwidgetlist = {}
end

function ModsLibFeatureEditModel:IsEditEquip()
  if CurEditorClass == "item" and CurrentEditDef.Type == ITEM_TYPE_EQUIP then
    return true
  end
  return false
end

function ModsLibFeatureEditModel:SetParam()
  if CurEditorClass == "status" or self:IsEditEquip() then
    local feature_item_data = t_CurSelectedFeature[CurEditFeatureIndex]
    CurEditFeatureItemData = {
      data = {}
    }
    for k, v in pairs(feature_item_data) do
      CurEditFeatureItemData.data[k] = v
    end
    self.data.uiwidgetlist = CurEditFeatureItemData.data.uilist
  else
    local feature_item_data = t_CurSelectedFeature[CurEditFeatureIndex]
    CurEditFeatureItemData = {}
    for k, v in pairs(feature_item_data) do
      CurEditFeatureItemData[k] = v
    end
  end
end

function ModsLibFeatureEditModel:GetUIWidgetDataList()
  return self.data.uiwidgetlist
end

function ModsLibFeatureEditModel:ClearUIWidget()
  if CurEditorClass == "status" then
    local dst = t_CurSelectedFeature[CurEditFeatureIndex]
    for k, v in pairs(CurEditFeatureItemData.data) do
      dst[k] = CurEditFeatureItemData.data[k]
    end
    if dst.uilist then
      for i = 2, #dst.uilist do
        dst.uilist[i].CurValue = dst.Value[i - 1]
      end
    end
  end
end

function ModsLibFeatureEditModel:DeleteFeature()
  table.remove(t_CurSelectedFeature, CurEditFeatureIndex)
end

function ModsLibFeatureEditModel:ConfirmFeature()
  if CurEditorClass == "status" or self:IsEditEquip() then
    local dst = t_CurSelectedFeature[CurEditFeatureIndex]
    for k, v in pairs(CurEditFeatureItemData.data) do
      dst[k] = CurEditFeatureItemData.data[k]
    end
    if dst.uilist then
      for i = 2, #dst.uilist do
        dst.Value[i - 1] = dst.uilist[i].CurValue
      end
    end
  else
    local dst = t_CurSelectedFeature[CurEditFeatureIndex]
    for k, v in pairs(dst) do
      dst[k] = CurEditFeatureItemData[k]
    end
  end
end
