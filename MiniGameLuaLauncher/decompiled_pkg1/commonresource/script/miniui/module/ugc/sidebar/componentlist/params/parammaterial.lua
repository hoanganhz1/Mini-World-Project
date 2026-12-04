local ParamMaterial = ClassEx("ParamMaterial", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamMaterial:Init(params)
  self.value = self:GetValue()
  self.status = 0
  self.openNumberInput = false
  self.selected = false
  self:CreateUI()
end

function ParamMaterial:CreateUI()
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

function ParamMaterial:OnValueChanged(value)
  self.value = value
  self:RefreshValue(value)
end

function ParamMaterial:RefreshFromActor(value)
  self.value = value
  self:RefreshValue(value)
end

function ParamMaterial:SetData(value)
  self.value = value
  self.selected = true
  self:PreviewComponentValue(value, self.config.ItemKey)
end

function ParamMaterial:SaveData()
  if self.selected then
    self:CreateModifyPropertyCmd(self.value)
    self.selected = false
  end
end

function ParamMaterial:RegisterUIEvent()
  self.iconClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.iconBtn, UIEventType_Click, function(obj, context)
    self:ShowSelector()
  end)
end

function ParamMaterial:UnRegisterUIEvent()
  if self.iconClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.iconBtn, self.iconClick)
    self.iconClick = nil
  end
end

function ParamMaterial:OnRemove()
  self:UnRegisterUIEvent()
  self.curIndex = nil
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamMaterial:RefreshValue(value)
  if not value or type(value) ~= "string" or value == "" then
    self.iconImg:setAlpha(0)
    self.modelName:setText("")
    return
  end
  self.iconImg:setAlpha(1)
  local ops = utils.split(value, "_")
  if ops[1] == "mat" then
    local csvConfig = GetInst("CsvConfig")
    local row = csvConfig:GetOneLineById("ResMaterial", tonumber(ops[2]))
    if not row then
      return
    end
    if row.Name then
      self.modelName:setText(row.Name)
    end
    if row.Icon then
      GetInst("UGCCommon"):RefItemIcon(self.iconImg, SceneEditorUIDef.selectorResource.material, value)
    end
  else
    self.modelName:setText("")
  end
end

function ParamMaterial:GetEvents()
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
        self:SetData(param.value)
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

function ParamMaterial:ShowSelector()
  self.openSelector = true
  self._msgHandler:dispatcher(SceneEditorUIDef.common.Open_Selector_View, {
    obj = self.objId,
    value = self.value,
    selectCfg = ComponentSelectorCfg.SelectorCfg.MATERIAL
  })
end
