local BasicSettingPlayerAttrModel = Class("BasicSettingPlayerAttrModel", ClassList.UIBaseModel)

function BasicSettingPlayerAttrModel:Create(param)
  return ClassList.BasicSettingPlayerAttrModel.new(param)
end

function BasicSettingPlayerAttrModel:Init()
  self.data.curChildPageIndex = 1
  self:ClearWidgetIndex()
end

function BasicSettingPlayerAttrModel:Reset()
end

function BasicSettingPlayerAttrModel:GetWidgetIndexByTemplateType(templateType)
  return self.data.ctrlIndexList[templateType] or 0
end

function BasicSettingPlayerAttrModel:SetWidgetIndexByTemplateType(templateType, newIndex)
  self.data.ctrlIndexList[templateType] = newIndex
end

function BasicSettingPlayerAttrModel:ClearWidgetIndex()
  self.data.ctrlIndexList = {
    1,
    1,
    1,
    1,
    1,
    1,
    1,
    1,
    1,
    1
  }
end

function BasicSettingPlayerAttrModel:ClearRelevanceFlag()
  self.data.relevanceList = {}
end

function BasicSettingPlayerAttrModel:SetRelevanceFlag(relevanceKey, bFlag)
  self.data.relevanceList[relevanceKey] = bFlag
end

function BasicSettingPlayerAttrModel:GetRelevanceFlag(relevanceKey)
  return self.data.relevanceList[relevanceKey]
end

function BasicSettingPlayerAttrModel:SetCurChildPageIndex(childpageIndex)
  self.data.curChildPageIndex = childpageIndex
end

function BasicSettingPlayerAttrModel:GetCurChildPageIndex()
  return self.data.curChildPageIndex
end
