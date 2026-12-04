local ParamModel = ClassEx("ParamModel", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamModel:Init(params)
  self.value = self:GetValue()
  self.status = 0
  self.openNumberInput = false
  self.selected = false
  self:CreateUI()
end

function ParamModel:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "model_param")
  self.iconBtn = self.uiNode:getChild("iconBtn")
  self.iconImg = self.iconBtn:getChild("icon")
  self.modelName = self.uiNode:getChild("modelName")
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self)
  self:RefreshValue(self.value)
end

function ParamModel:OnValueChanged(value, extData)
  self.value = value
  self.extData = extData
  self:RefreshValue(value)
end

function ParamModel:SetData(value)
  self.value = value
  self.selected = true
  self:PreviewComponentValue(value, self.config.ItemKey)
end

function ParamModel:SaveData()
  if self.selected then
    self:CreateModifyPropertyCmd(self.value, nil, nil, self.extData)
    self.selected = false
  end
end

function ParamModel:RegisterUIEvent()
  self.iconClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.iconBtn, UIEventType_Click, function(obj, context)
    self:ShowSelector()
  end)
end

function ParamModel:UnRegisterUIEvent()
  if self.iconClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.iconBtn, self.iconClick)
    self.iconClick = nil
  end
end

function ParamModel:OnRemove()
  self:UnRegisterUIEvent()
  self.curIndex = nil
  self.extData = nil
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamModel:RefreshValue(value)
  if not value or type(value) ~= "string" then
    self.modelName:setText("")
    return
  end
  local name, _ = GetInst("VisualCodeDataManager"):GetResoureName(SceneEditorUIDef.selectorResource.model, value)
  self.modelName:setText(name)
  GetInst("UGCCommon"):RefItemIcon(self.iconImg, SceneEditorUIDef.selectorResource.model, value)
  self:RefreshModelAttrArray()
end

function ParamModel:GetEvents()
  local events = {
    [SceneEditorUIDef.common.OnHide_Selector_View] = function(eventName, param)
      if not self.openSelector then
        return
      end
      self.openSelector = false
      self:SaveData()
    end,
    [SceneEditorUIDef.common.OnSelected_Selector_Item] = function(eventName, param)
      if not self.openSelector then
        return
      end
      if param and param.value then
        local compParam = param.value
        self:SetData(compParam)
      end
    end,
    [SceneEditorUIDef.common.OnDeleted_Selector_Item] = function(eventName, param)
      if not self.openSelector or not param then
        return
      end
    end
  }
  return events
end

function ParamModel:ShowSelector()
  self.extData = self:GetModelAttrArray()
  self.openSelector = true
  self._msgHandler:dispatcher(SceneEditorUIDef.common.Open_Selector_View, {
    obj = self.objId,
    value = self.value,
    selectCfg = ComponentSelectorCfg.SelectorCfg.MODEL
  })
end

function ParamModel:GetModelType(param)
  if not param or type(param) ~= "string" or not param then
    return nil
  end
  local strList = utils.split(param, "_")
  if not strList or #strList < 2 then
    return nil
  end
  local modelType, extraData
  if strList[1] == "newModel" then
    local index = strList[2] and tonumber(strList[2]) or 0
    local model = GetInst("CsvConfig"):GetOneLineById("ResModel", index)
    if model then
      if model.ResourceType == 1 then
        modelType = ModelType_Base
        extraData = tonumber(model.File)
      elseif model.ResourceType == 2 then
        modelType = ModelType_Object
      elseif model.ResourceType == 3 then
        modelType = ModelType_Normal
      end
    end
  elseif strList[1] == "block" then
    modelType = ModelType_Object
    extraData = tonumber(strList[2])
  elseif strList[1] == "mob" then
    modelType = ModelType_Normal
  elseif strList[1] == "item" then
    modelType = ModelType_Normal
  elseif strList[1] == "custom" then
    modelType = ModelType_Custom
  elseif strList[1] == "fullycustom" then
    modelType = ModelType_FullyCustom
  elseif strList[1] == "UGCObj" then
    modelType = ModelType_UGCObj
  elseif strList[1] == "UGCOmod" then
    modelType = ModelType_UGCOmod
  end
  return {modelType = modelType, extraData = extraData}
end

function ParamModel:IsShowMatAndColor(param)
  local modelInfo = self:GetModelType(param)
  if not modelInfo or not modelInfo.modelType then
    return true
  end
  if modelInfo.modelType == ModelType_Object and modelInfo.extraData or modelInfo.modelType == ModelType_Custom or modelInfo.modelType == ModelType_FullyCustom then
    return false
  end
  return true
end

function ParamModel:RefreshModelAttrArray()
  local component, property
  self.objId = GetInst("ParamsManager"):GetObjId()
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(self.objId)
  if sceneNode then
    component = sceneNode:GetComponentByName(self.componentId)
    if component then
      property = component:GetProperty(self.id)
      if property then
        local comp = property:GetInstanceComponent()
        if comp and comp.SetChangedCallback then
          local function RefreshMatAndColorShowState(submeshNum, valueTables)
            if self.extData then
              submeshNum = self.extData.submeshNum
              
              valueTables = self.extData.valTable
            end
            if not submeshNum then
              return
            end
            local materialScriptNode = GetInst("ParamsManager"):GetParam("Model", "materialArray")
            local colorScriptNode = GetInst("ParamsManager"):GetParam("Model", "colorArray")
            local pureColorScirptNode = GetInst("ParamsManager"):GetParam("Model", "pureColor")
            if materialScriptNode and materialScriptNode.RefreshAttribute then
              materialScriptNode:RefreshAttribute(submeshNum, valueTables and valueTables.mats or nil)
            end
            if colorScriptNode and colorScriptNode.RefreshAttribute then
              colorScriptNode:RefreshAttribute(submeshNum, valueTables and valueTables.colors or nil)
            end
            if pureColorScirptNode and pureColorScirptNode.RefreshAttribute then
              pureColorScirptNode:RefreshAttribute(valueTables and valueTables.pureColor)
            end
            local modelScriptNode = GetInst("ParamsManager"):GetParam("Model", "model")
            if modelScriptNode and modelScriptNode.SetValue then
              modelScriptNode:SetValue()
            end
          end
          
          comp:SetChangedCallback(RefreshMatAndColorShowState)
        end
      end
    end
  end
end

function ParamModel:GetModelAttrArray()
  if not self.componentId or self.componentId ~= "Model" then
    return nil
  end
  local component, property
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(self.objId)
  if sceneNode then
    component = sceneNode:GetComponentByName(self.componentId)
    if component then
      property = component:GetProperty(self.id)
      if property then
        local comp = property:GetInstanceComponent()
        if comp and comp.GetDataTable then
          return comp:GetDataTable()
        end
      end
    end
  end
  return nil
end
