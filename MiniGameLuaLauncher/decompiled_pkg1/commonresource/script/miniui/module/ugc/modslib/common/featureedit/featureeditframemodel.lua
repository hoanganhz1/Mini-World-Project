local FeatureEditFrameModel = ClassEx("FeatureEditFrameModel", ClassList.UIBaseModel)

function FeatureEditFrameModel:Create(param)
  return ClassList.FeatureEditFrameModel.new(param)
end

function FeatureEditFrameModel:Init()
  self.data.uiwidgetlist = {}
  self.allComponent = {}
  self.allComponent[self.define.ComponentType.Option] = {
    URL = "ui://ugc_featureedit/OptionPanel",
    ScriptClass = ClassList.EditOptionPanel
  }
  self.allComponent[self.define.ComponentType.Slider] = {
    URL = "ui://ugc_featureedit/SliderPanel",
    ScriptClass = ClassList.EditSliderPanel
  }
  self.allComponent[self.define.ComponentType.Switch] = {
    URL = "ui://ugc_featureedit/SwitchPanel",
    ScriptClass = ClassList.EditSwitchPanel
  }
  self.allComponent[self.define.ComponentType.Selection] = {
    URL = "ui://ugc_featureedit/SelectIconPanel",
    ScriptClass = ClassList.EditSelectIconPanel
  }
  self.allComponent[self.define.ComponentType.Line] = {
    URL = "ui://ugc_featureedit/TitlePanel",
    ScriptClass = ClassList.EditTitlePanel
  }
end

function FeatureEditFrameModel:IsEditEquip()
  if CurEditorClass == "item" and CurrentEditDef.Type == ITEM_TYPE_EQUIP then
    return true
  end
  return false
end

function FeatureEditFrameModel:SetParam()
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

function FeatureEditFrameModel:GetUIWidgetDataList()
  return self.data.uiwidgetlist
end

function FeatureEditFrameModel:SaveUIWidgetData(index, value)
  local uiwidgetlist = self:GetUIWidgetDataList()
  if not uiwidgetlist or index > #uiwidgetlist then
    return
  end
  if uiwidgetlist[index] then
    uiwidgetlist[index].CurValue = value
  end
end

function FeatureEditFrameModel:GetUIWidgetDataList()
  return self.data.uiwidgetlist
end

function FeatureEditFrameModel:ClearUIWidget()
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

function FeatureEditFrameModel:DeleteFeature()
  table.remove(t_CurSelectedFeature, CurEditFeatureIndex)
end

function FeatureEditFrameModel:ConfirmFeature()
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
    for k, v in pairs(CurEditFeatureItemData) do
      dst[k] = CurEditFeatureItemData[k]
    end
  end
end

function FeatureEditFrameModel:GetComponentInfoByType(type)
  if self.allComponent[type] then
    return self.allComponent[type]
  end
  return nil
end

function FeatureEditFrameModel:GetScriptClassByUIType(type)
  local componentInfo = self:GetComponentInfoByType(type)
  if componentInfo then
    return componentInfo.ScriptClass
  end
  return nil
end

function FeatureEditFrameModel:GetComponentURLByType(type)
  local componentInfo = self:GetComponentInfoByType(type)
  if componentInfo then
    return componentInfo.URL
  end
  return nil
end
