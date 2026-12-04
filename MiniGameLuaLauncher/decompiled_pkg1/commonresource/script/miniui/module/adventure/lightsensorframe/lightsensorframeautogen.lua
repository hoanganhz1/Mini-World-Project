local lightSensorFrameAutoGen = Class("lightSensorFrameAutoGen", ClassList.MiniUICommonNodeClass)
local lightSensorFrameCtrl, lightSensorFrameModel, lightSensorFrameView = GetInst("MiniUIManager"):GetMVC("lightSensorFrameAutoGen")
local MaxVal = 15
local MinVal = 0

function lightSensorFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("lightSensorFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl.sensortype = param.blockid - 1168
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
    self.ctrl:initVal()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function lightSensorFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function lightSensorFrameAutoGen:onHide()
  self.ctrl:saveData2Container()
  self.ctrl:Reset()
end

function lightSensorFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function lightSensorFrameCtrl:initVal()
  self.view.widgets.mainPage_text_speed_help:setVisible(false)
  if self.sensortype == 1 then
    MaxVal = 15
    MinVal = 0
    self.view.widgets.mainPage_slider_pos:setMax(15)
    self.view.widgets.mainPage_slider_rev:setMax(15)
  elseif self.sensortype == 2 then
    MaxVal = 255
    MinVal = 0
    self.view.widgets.mainPage_slider_pos:setMax(255)
    self.view.widgets.mainPage_slider_rev:setMax(255)
  elseif self.sensortype == 3 then
    MaxVal = 256
    MinVal = 0
    self.view.widgets.mainPage_text_speed_help:setVisible(true)
    self.view.widgets.mainPage_text_speed_help:setText(GetS(12328))
    self.view.widgets.mainPage_slider_pos:setMax(256)
    self.view.widgets.mainPage_slider_rev:setMax(256)
  end
  local s1 = 12316 + self.sensortype
  local s2 = 12319 + self.sensortype
  local s3 = 12322 + self.sensortype
  self.view.widgets.mainPage_down_title:setText(GetS(s3))
  self.view.widgets.mainPage_up_title:setText(GetS(s2))
  self.view.widgets.topTitle_title:setText(GetS(s1))
  self.view.widgets.mainPage_slider_pos:setMin(0)
  self.view.widgets.mainPage_slider_rev:setMin(0)
  if OpenContainer and OpenContainer.getSensorValue and OpenContainer.getIsSensorRever then
    local curvalue = OpenContainer:getSensorValue()
    local currever = OpenContainer:getIsSensorRever()
    if currever == false then
      self.view.widgets.mainPage_slider_pos:setVisible(true)
      self.view.widgets.mainPage_slider_rev:setVisible(false)
      self.view.widgets.mainPage_slider_pos:setValue(curvalue)
      local numMin = self.view.widgets.mainPage_slider_pos:getMin()
      self.view.widgets.mainPage_btn_switch_btn_text:setText(GetS(12326))
      self.view.widgets.btnController:setSelectedIndex(0)
      self.view.widgets.mainPagerightTitle:setText(tostring(math.floor(numMin)) .. "~" .. tostring(math.floor(curvalue)))
    else
      self.view.widgets.mainPage_slider_rev:setVisible(true)
      self.view.widgets.mainPage_slider_pos:setVisible(false)
      curvalue = self.view.widgets.mainPage_slider_rev:getMax() - curvalue
      self.view.widgets.mainPage_slider_rev:setValue(curvalue)
      local numMax = self.view.widgets.mainPage_slider_rev:getMax()
      self.view.widgets.mainPage_btn_switch_btn_text:setText(GetS(12327))
      self.view.widgets.btnController:setSelectedIndex(1)
      self.view.widgets.mainPagerightTitle:setText(tostring(math.floor(numMax - curvalue)) .. "~" .. tostring(math.floor(numMax)))
    end
  end
end

function lightSensorFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.topTitle_Btn_close, UIEventType_Click, function(obj, context)
    self:saveData2Container()
    GetInst("MiniUIManager"):CloseUI("lightSensorFrameAutoGen")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_btn_right_arrow, UIEventType_Click, function(obj, context)
    self:arrowBtnClick(obj, context, false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_btn_left_arrow, UIEventType_Click, function(obj, context)
    self:arrowBtnClick(obj, context, true)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_slider_posgrip, UIEventType_TouchMove, function(obj, context)
    self:OnTouchMove(obj, context, true)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_slider_revgrip, UIEventType_TouchMove, function(obj, context)
    self:OnTouchMove(obj, context, false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_slider_posgrip, UIEventType_TouchEnd, function(obj, context)
    self:OnTouchEnd(obj, context, true)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_slider_revgrip, UIEventType_TouchEnd, function(obj, context)
    self:OnTouchEnd(obj, context, false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mainPage_btn_switch, UIEventType_Click, function(obj, context)
    self:switchBtnClick(obj, context)
  end)
end

function lightSensorFrameCtrl:saveData2Container()
  if self.model:GetIncomingParam().getDefault then
    return
  end
  if OpenContainer and OpenContainer.setSensorValueAndIsRever then
    local value = 8
    local state = false
    if self.view.widgets.mainPage_slider_pos:isVisible() == true then
      value = self.view.widgets.mainPage_slider_pos:getValue()
      state = false
    else
      value = self.view.widgets.mainPage_slider_rev:getValue()
      value = self.view.widgets.mainPage_slider_rev:getMax() - value
      state = true
    end
    OpenContainer:setSensorValueAndIsRever(value, state)
  end
end

function lightSensorFrameCtrl:arrowBtnClick(obj, context, isLeft)
  local numMin = 0
  local numVal = 0
  local numMax = 0
  if isLeft == true then
    if self.view.widgets.mainPage_slider_pos:isVisible() == true then
      numMin = self.view.widgets.mainPage_slider_pos:getMin()
      numVal = self.view.widgets.mainPage_slider_pos:getValue()
      if math.floor(numVal) > MinVal then
        numVal = numVal - 1
      end
      self.view.widgets.mainPage_slider_pos:setValue(math.floor(numVal))
      self.view.widgets.mainPagerightTitle:setText(tostring(math.floor(numMin)) .. "~" .. tostring(math.floor(numVal)))
    else
      numMax = self.view.widgets.mainPage_slider_rev:getMax()
      numVal = self.view.widgets.mainPage_slider_rev:getValue()
      if math.floor(numVal) < MaxVal then
        numVal = numVal + 1
      end
      self.view.widgets.mainPage_slider_rev:setValue(math.floor(numVal))
      self.view.widgets.mainPagerightTitle:setText(tostring(math.floor(numMax - math.floor(numVal))) .. "~" .. tostring(math.floor(numMax)))
    end
  elseif self.view.widgets.mainPage_slider_pos:isVisible() == true then
    numMin = self.view.widgets.mainPage_slider_pos:getMin()
    numVal = self.view.widgets.mainPage_slider_pos:getValue()
    if math.floor(numVal) < MaxVal then
      numVal = numVal + 1
    end
    self.view.widgets.mainPage_slider_pos:setValue(math.floor(numVal))
    self.view.widgets.mainPagerightTitle:setText(tostring(math.floor(numMin)) .. "~" .. tostring(math.floor(numVal)))
  else
    numMax = self.view.widgets.mainPage_slider_rev:getMax()
    numVal = self.view.widgets.mainPage_slider_rev:getValue()
    if math.floor(numVal) > MinVal then
      numVal = numVal - 1
    end
    self.view.widgets.mainPage_slider_rev:setValue(math.floor(numVal))
    self.view.widgets.mainPagerightTitle:setText(tostring(math.floor(numMax - math.floor(numVal))) .. "~" .. tostring(math.floor(numMax)))
  end
end

function lightSensorFrameCtrl:OnTouchMove(obj, context, isPos)
  local numMin = 0
  local numVal = 0
  local numMax = 0
  if isPos == true then
    numMin = self.view.widgets.mainPage_slider_pos:getMin()
    numVal = self.view.widgets.mainPage_slider_pos:getValue()
    self.view.widgets.mainPage_slider_pos:setValue(math.floor(numVal))
    self.view.widgets.mainPagerightTitle:setText(tostring(math.floor(numMin)) .. "~" .. tostring(math.floor(numVal)))
  else
    numMax = self.view.widgets.mainPage_slider_rev:getMax()
    numVal = self.view.widgets.mainPage_slider_rev:getValue()
    self.view.widgets.mainPage_slider_rev:setValue(math.floor(numVal))
    self.view.widgets.mainPagerightTitle:setText(tostring(math.floor(numMax - math.floor(numVal))) .. "~" .. tostring(math.floor(numMax)))
  end
end

function lightSensorFrameCtrl:switchBtnClick(obj, context)
  if self.view.widgets.mainPage_slider_pos:isVisible() == false then
    self.view.widgets.btnController:setSelectedIndex(0)
    self.view.widgets.mainPage_btn_switch_btn_text:setText(GetS(12326))
    self.view.widgets.mainPage_slider_pos:setVisible(true)
    self.view.widgets.mainPage_slider_rev:setVisible(false)
    self.view.widgets.mainPage_slider_pos:setValue(MaxVal - self.view.widgets.mainPage_slider_rev:getValue())
    self:OnTouchEnd(obj, context, true)
  else
    self.view.widgets.btnController:setSelectedIndex(1)
    self.view.widgets.mainPage_btn_switch_btn_text:setText(GetS(12327))
    self.view.widgets.mainPage_slider_pos:setVisible(false)
    self.view.widgets.mainPage_slider_rev:setVisible(true)
    self.view.widgets.mainPage_slider_rev:setValue(MaxVal - self.view.widgets.mainPage_slider_pos:getValue())
    self:OnTouchEnd(obj, context, false)
  end
end

function lightSensorFrameCtrl:OnTouchEnd(obj, context, isPos)
  local numMin = 0
  local numVal = 0
  local numMax = 0
  if isPos == true then
    numMin = self.view.widgets.mainPage_slider_pos:getMin()
    numVal = self.view.widgets.mainPage_slider_pos:getValue()
    self.view.widgets.mainPage_slider_pos:setValue(math.floor(numVal))
    self.view.widgets.mainPagerightTitle:setText(tostring(math.floor(numMin)) .. "~" .. tostring(math.floor(numVal)))
  else
    numMax = self.view.widgets.mainPage_slider_rev:getMax()
    numVal = self.view.widgets.mainPage_slider_rev:getValue()
    self.view.widgets.mainPage_slider_rev:setValue(math.floor(numVal))
    self.view.widgets.mainPagerightTitle:setText(tostring(math.floor(numMax - math.floor(numVal))) .. "~" .. tostring(math.floor(numMax)))
  end
end

function lightSensorFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.topTitle_Btn_close = self.root:getChildByPath("topTitle.btn_close")
  self.widgets.mainPage_btn_left_arrow = self.root:getChildByPath("mainPage.btn_left_arrow")
  self.widgets.mainPage_btn_right_arrow = self.root:getChildByPath("mainPage.btn_right_arrow")
  self.widgets.mainPage_btn_switch = self.root:getChildByPath("mainPage.btn_switch")
  self.widgets.mainPage_slider_pos = self.root:getChildByPath("mainPage.slider_pos")
  self.widgets.mainPage_slider_rev = self.root:getChildByPath("mainPage.slider_rev")
  self.widgets.mainPage_slider_posgrip = self.widgets.mainPage_slider_pos:getChild("grip")
  self.widgets.mainPage_slider_revgrip = self.widgets.mainPage_slider_rev:getChild("grip")
  self.widgets.mainPage = self.root:getChild("mainPage")
  self.widgets.mainPagerightTitle = self.widgets.mainPage:getChild("right_title")
  self.widgets.mainPage_btn_switch_btn_craft = self.widgets.mainPage_btn_switch:getChild("btn_craft")
  self.widgets.mainPage_btn_switch_btn_text = self.widgets.mainPage_btn_switch:getChild("btn_text")
  self.widgets.btnController = self.widgets.mainPage_btn_switch:getController("button")
  self.widgets.mainPage_slider_pos:setMouseWheelEnabled(false)
  self.widgets.mainPage_slider_rev:setMouseWheelEnabled(false)
  self.widgets.mainPage_down_title = self.root:getChildByPath("mainPage.down_title")
  self.widgets.mainPage_up_title = self.root:getChildByPath("mainPage.up_title")
  self.widgets.topTitle_title = self.root:getChildByPath("topTitle.title")
  self.widgets.mainPage_text_speed_help = self.root:getChildByPath("mainPage.text_speed_help")
end
