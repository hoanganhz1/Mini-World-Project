local EditSliderPanel = ClassEx("EditSliderPanel", ClassList.EditComponentBase)

function EditSliderPanel:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
  end
  self:Refresh()
end

function EditSliderPanel:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
    self.widgets.leftBtn = self.root:getChild("leftBtn")
    self.widgets.rightBtn = self.root:getChild("rightBtn")
    self.widgets.slider = self.root:getChild("slider")
    self.widgets.slider:setMouseWheelEnabled(false)
    self.widgets.value = self.root:getChild("value")
    self:OnRemove()
    self.widgets.leftBtn:addEventListener(UIEventType_Click, function(context)
      self:LeftBtnClicked()
    end)
    self.widgets.rightBtn:addEventListener(UIEventType_Click, function(context)
      self:RightBtnClicked()
    end)
    self.widgets.slider:addEventListener(UIEventType_Changed, function(context)
      self:SliderValueChanged()
    end)
  end
end

function EditSliderPanel:OnRemove()
end

function EditSliderPanel:Refresh()
  if self.param then
    local data = self.param
    local stringId = data.StringId
    if stringId then
      self.widgets.title:setText(GetS(stringId))
    end
    local sliderConf = data.sliderConf and data.sliderConf or GetInst("ModsLibDataManager"):GetStatusEffectSliderConf(data.Type)
    if sliderConf then
      local value = Decimalround(data.CurValue, 1)
      self.isNumerical = false
      if sliderConf.NumericalType == 3 then
        self.isNumerical = true
        self.widgets.value:setText(tonumber(value) and tonumber(value) * 0.1 or value)
      elseif data.sliderConf then
        self.getValueStr = data.GetDesc
        self.widgets.value:setText(self.getValueStr(value))
      else
        self.widgets.value:setText(value)
      end
      local slider = self.widgets.slider
      self.sliderMin = sliderConf.Min
      self.sliderMax = sliderConf.Max
      local stepValue = Decimalround(sliderConf.Step, 1)
      self.sliderStep = stepValue
      slider:setUseNewCalpre(true)
      slider:setMin(sliderConf.Min)
      slider:setMax(sliderConf.Max)
      slider:setValue(value)
      self.showValue = value
      self.showValue = Decimalround(self.showValue, 1)
    end
  end
end

function EditSliderPanel:UpdateValueTxt(value, type)
  local index = self.idx
  local step, min, max = 1, 1, 1
  local feature_item_data, feature_item_uidata, param_uidata = CurEditFeatureItemData
  if CurEditorClass == "status" or self.model:IsEditEquip() then
    local uiwidgetlist = self.model:GetUIWidgetDataList()
    if not uiwidgetlist or index > #uiwidgetlist then
      return
    end
    local uiwidgetinfo = uiwidgetlist[index]
    step = uiwidgetinfo.step or self.sliderStep
    min = uiwidgetinfo.min or self.sliderMin
    max = uiwidgetinfo.max or self.sliderMax
  else
    feature_item_uidata = GetFeatureTable()[feature_item_data.name]
    param_uidata = feature_item_uidata.Parameters[index]
    step = param_uidata.Step
    min = param_uidata.Min
    max = param_uidata.Max
  end
  if type == 1 then
    value = value - step
    if min > value then
      value = min
    end
  elseif type == 2 then
    value = value + step
    if max < value then
      value = max
    end
  end
  if math.abs(value - self.showValue) - step >= -1.0E-6 then
    local nStep = math.floor(math.abs(value - self.showValue) / step + 0.5)
    if nStep <= 0 then
      return value
    end
    if value < self.showValue then
      nStep = -1 * nStep
    end
    local newShowVal = self.showValue + nStep * step
    if 1.0E-6 < min - newShowVal or 1.0E-6 < newShowVal - max then
      return value
    end
    value = newShowVal
    self.showValue = newShowVal
    self.showValue = Decimalround(self.showValue, 1)
  end
  if self.isNumerical then
    value = value * 0.1
  else
    value = Decimalround(value, 0)
  end
  value = Decimalround(value, 1)
  if self.getValueStr then
    self.widgets.value:setText(self.getValueStr(value))
  else
    self.widgets.value:setText(value)
  end
  if CurEditorClass == "status" or self.model:IsEditEquip() then
    self.model:SaveUIWidgetData(index, self.showValue)
  else
    param_uidata.Save(feature_item_data, param_uidata.Name, self.showValue)
  end
  return self.showValue
end

function EditSliderPanel:LeftBtnClicked()
  local slider = self.widgets.slider
  local value = slider:getValue()
  value = Decimalround(value, 1)
  local changeValue = self:UpdateValueTxt(value, 1)
  changeValue = Decimalround(changeValue, 1)
  slider:setValue(changeValue)
  if self.callBack then
    local data = {}
    self.callBack(data)
  end
end

function EditSliderPanel:RightBtnClicked()
  local slider = self.widgets.slider
  local value = slider:getValue()
  value = Decimalround(value, 1)
  local changeValue = self:UpdateValueTxt(value, 2)
  changeValue = Decimalround(changeValue, 1)
  slider:setValue(changeValue)
  if self.callBack then
    local data = {}
    self.callBack(data)
  end
end

function EditSliderPanel:SliderValueChanged()
  local slider = self.widgets.slider
  local value = slider:getValue()
  value = Decimalround(value, 1)
  local changeValue = self:UpdateValueTxt(value, 0)
  changeValue = Decimalround(changeValue, 1)
  slider:setValue(changeValue)
  if self.callBack then
    local data = {}
    self.callBack(data)
  end
end

function Decimalround(val, decimal)
  if val then
    return math.floor(val * 10 ^ decimal + 0.5) / 10 ^ decimal
  else
    return 1
  end
end
