local ContainerSensorValueCtrl = Class("ContainerSensorValueCtrl", ClassList.UIBaseCtrl)

function ContainerSensorValueCtrl:Create(param)
  return ClassList.ContainerSensorValueCtrl.new(param)
end

function ContainerSensorValueCtrl:Init(param)
  self.uiName = "ContainerSensorValue"
  self.define.sensortype = {
    light = 1,
    heigt = 2,
    speed = 3
  }
  self.define.config = {
    [self.define.sensortype.light] = {
      defaultValue = 8,
      maxVal = 15,
      minVal = 0,
      step = 1
    },
    [self.define.sensortype.heigt] = {
      defaultValue = 15,
      maxVal = 255,
      minVal = 0,
      step = 1
    },
    [self.define.sensortype.speed] = {
      defaultValue = 50,
      maxVal = 256,
      minVal = 0,
      step = 1
    }
  }
end

function ContainerSensorValueCtrl:Start()
end

function ContainerSensorValueCtrl:Refresh()
  if self.model:GetIncomingParam().getDefault then
    return
  end
  self.sensortype = 1
  if self.model:GetIncomingParam() then
    self.sensortype = self.model:GetIncomingParam().blockid - 1168
  end
  local s1 = 12316 + self.sensortype
  local s2 = 12319 + self.sensortype
  local s3 = 12322 + self.sensortype
  self.view.framename:SetText(GetS(s1))
  self.view.txtValueTitle:SetText(GetS(s2))
  self.view.switchTitle:SetText(GetS(s3))
  self.view.framedesc:SetText("")
  local config = self.define.config[self.sensortype]
  if config then
    self.view.barValue:SetMinValue(config.minVal or 0)
    self.view.barValue:SetMaxValue(config.maxVal or 15)
    self.view.barValue:SetValueStep(config.step or 1)
  end
  if self.sensortype == self.define.sensortype.speed then
    self.view.framedesc:SetText(GetS(12328))
  end
  if OpenContainer and OpenContainer.getSensorValue and OpenContainer.getIsSensorRever then
    local curvalue = OpenContainer:getSensorValue()
    local currever = OpenContainer:getIsSensorRever()
    self.view.barValue:SetValue(curvalue)
    self.view.switchstate = currever
    self:SingleSliderTemplateBarOnValueChanged()
    self:uiswitchRefresh(currever)
  end
end

function ContainerSensorValueCtrl:uiswitchRefresh(rever)
  local point = getglobal("ContainerSensorValueConFrameSReverPoint")
  if rever == true then
    point:SetPoint("right", "ContainerSensorValueConFrameSRever", "right", 0, 0)
    getglobal("ContainerSensorValueConFrameSReverName"):SetText(GetS(12327))
  else
    point:SetPoint("left", "ContainerSensorValueConFrameSRever", "left", 0, 0)
    getglobal("ContainerSensorValueConFrameSReverName"):SetText(GetS(12326))
  end
end

function ContainerSensorValueCtrl:uibarRefresh(value, rever)
  local txtstr
  if rever == true then
    if self.view.barValue:isExchangedBkgWithPro() == false then
      self.view.barValue:ExchangeBkgWithPro()
    end
    txtstr = value .. "~" .. self.view.barValue:GetMaxValue()
  else
    if self.view.barValue:isExchangedBkgWithPro() == true then
      self.view.barValue:ExchangeBkgWithPro()
    end
    txtstr = self.view.barValue:GetMinValue() .. "~" .. value
  end
  self.view.barValue:SetValue(value)
  getglobal("ContainerSensorValueConFrameVSliderVal"):SetText(txtstr)
end

function ContainerSensorValueCtrl:HandleEvent()
end

function ContainerSensorValueCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  if self.model:GetIncomingParam().getDefault then
    return
  end
  if OpenContainer and OpenContainer.setSensorValueAndIsRever then
    local value = self.view.barValue:GetValue()
    OpenContainer:setSensorValueAndIsRever(value, self.view.switchstate)
  end
end

function ContainerSensorValueCtrl:SwitchReverClicked()
  if not self.view.switchstate then
    self.view.switchstate = true
    self:uiswitchRefresh(true)
  else
    self.view.switchstate = false
    self:uiswitchRefresh(false)
  end
  local curvalue = self.view.barValue:GetValue()
  self:uibarRefresh(curvalue, self.view.switchstate)
end

function ContainerSensorValueCtrl:SingleSliderTemplateBtnOnClick(leftOrRight)
  local curvalue = self.view.barValue:GetValue()
  local maxvalue = self.view.barValue:GetMaxValue()
  local minvalue = self.view.barValue:GetMinValue()
  local valueStep = self.view.barValue:GetValueStep()
  local isadd = leftOrRight == 1
  curvalue = isadd and curvalue + valueStep or curvalue - valueStep
  if maxvalue < curvalue or minvalue > curvalue then
    return
  end
  self:uibarRefresh(curvalue, self.view.switchstate)
  self:SingleSliderTemplateBarOnValueChanged()
end

function ContainerSensorValueCtrl:SingleSliderTemplateBarOnValueChanged()
  local value = self.view.barValue:GetValue()
  local ratio = (value - self.view.barValue:GetMinValue()) / (self.view.barValue:GetMaxValue() - self.view.barValue:GetMinValue())
  if 1 < ratio then
    ratio = 1
  end
  if ratio < 0 then
    ratio = 0
  end
  local width = math.floor(328 * ratio)
  width = width <= 0 and 2 or width
  local valPro = getglobal("ContainerSensorValueConFrameVSliderBarPro")
  if valPro ~= nil then
    valPro:ChangeTexUVWidth(width)
    valPro:SetWidth(width)
  end
  self:uibarRefresh(value, self.view.switchstate)
end

local ContainerSensorValueModel = Class("ContainerSensorValueModel", ClassList.UIBaseModel)

function ContainerSensorValueModel:Create(param)
  return ClassList.ContainerSensorValueModel.new(param)
end

function ContainerSensorValueModel:Init()
end

local ContainerSensorValueView = Class("ContainerSensorValueView", ClassList.UIBaseView)

function ContainerSensorValueView:Create(param)
  return ClassList.ContainerSensorValueView.new(param)
end

function ContainerSensorValueView:Init()
  self.framename = getglobal("ContainerSensorValueTiFrameName")
  self.framedesc = getglobal("ContainerSensorValueDesc")
  self.clostBtn = getglobal("ContainerSensorValueTiFrameBkgClose")
  self.txtValueTitle = getglobal("ContainerSensorValueConFrameVTitle")
  self.barValue = getglobal("ContainerSensorValueConFrameVSliderBar")
  self.barValuePro = getglobal("ContainerSensorValueConFrameVSliderBarPro")
  self.switchTitle = getglobal("ContainerSensorValueConFrameSTitle")
  self.switchvalue = getglobal("ContainerSensorValueConFrameSRever")
  self.switchstate = false
  self:GetChild("Desc1", self.switchvalue):Hide()
  self:GetChild("Desc2", self.switchvalue):Hide()
end

function getSensorValueDefaultValue(sensortype)
  if not sensortype then
    return 0
  end
  local ctrl = GetInst("UIManager"):GetCtrl("ContainerSensorValue")
  if ctrl then
    local config = ctrl.define.config[sensortype]
    if config then
      return config.defaultValue or 0
    end
  else
    GetInst("UIManager"):Open("ContainerSensorValue", {getDefault = true})
    ctrl = GetInst("UIManager"):GetCtrl("ContainerSensorValue")
    if ctrl then
      ctrl:CloseBtnClicked()
      local config = ctrl.define.config[sensortype]
      if config then
        return config.defaultValue or 0
      end
    end
  end
  return 0
end
