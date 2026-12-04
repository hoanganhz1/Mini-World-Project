local DisplayBoardColorPanelView = Class("DisplayBoardColorPanelView", ClassList.UIBaseView)

function DisplayBoardColorPanelView:Create(param)
  return ClassList.DisplayBoardColorPanelView.new(param)
end

function DisplayBoardColorPanelView:Init(param)
end

function DisplayBoardColorPanelView:Start()
  self.define.itemUrl = self.widgets.oldCorlor:getResourceURL()
  self.widgets.colorEditBox = self.widgets.editColorValue:getChild("m_colorValueEdit")
  self.widgets.bg = self.root:getChildByPath("plane")
  self.root:makeFullScreen()
  self.root:SetFrameLevel(10)
  self:appendEvent()
end

function DisplayBoardColorPanelView:followNode(obj)
  obj = tolua.cast(obj, "miniui.GObject")
  if not obj then
    return
  end
  local nodePos = obj:localToGlobal({x = 0, y = 0})
  local height = self.widgets.bg:getHeight()
  if nodePos.x < 640 then
    nodePos.x = 0
    self.widgets.bg:setX(nodePos.x)
  end
end

function DisplayBoardColorPanelView:refreshColorList(colorList)
  self.widgets.planeColorList:removeChildren()
  for index, value in ipairs(colorList or {}) do
    local item = self.widgets.planeColorList:addItemFromPool(self.define.itemUrl)
    if item then
      local icon = item:getChild("icon")
      if icon then
        icon:setColor(value)
      end
      GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
        GetInst("MiniUIManager"):GetCtrl("DisplayBoardColorPanel"):chooseColor(value)
      end)
    end
  end
end

function DisplayBoardColorPanelView:refreshOldColorVal(colorTab)
  if self.widgets.oldCorlor then
    local icon = self.widgets.oldCorlor:getChild("icon")
    if icon then
      icon:setColor(colorTab)
    end
  end
end

function DisplayBoardColorPanelView:refreshNewColorVal(colorTab)
  if self.widgets.newCorlor then
    local icon = self.widgets.newCorlor:getChild("icon")
    if icon then
      icon:setColor(colorTab)
    end
  end
end

function DisplayBoardColorPanelView:refreshCurColorHexVal(colorTab)
  local str = string.format("%02X%02X%02X", colorTab.r, colorTab.g, colorTab.b)
  self.widgets.colorEditBox:setText(str)
end

function DisplayBoardColorPanelView:refreshSliders(hsbTab)
  if self.widgets.hueSlider then
    self.widgets.hueSlider:setValue(hsbTab.h * 100)
  end
  if self.widgets.saturationSlider then
    self.widgets.saturationSlider:setValue(hsbTab.s * 100)
  end
  if self.widgets.lightnessSlider then
    self.widgets.lightnessSlider:setValue(hsbTab.l * 100)
  end
end

function DisplayBoardColorPanelView:appendEvent()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.root, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):GetCtrl("DisplayBoardColorPanel"):close()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.bg, UIEventType_Click, function(obj, context)
    context:stopPropagation()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.hueSlider, UIEventType_Changed, function(obj, context)
    GetInst("MiniUIManager"):GetCtrl("DisplayBoardColorPanel"):changeHsbVal("h", obj:getValue() / 100)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.saturationSlider, UIEventType_Changed, function(obj, context)
    GetInst("MiniUIManager"):GetCtrl("DisplayBoardColorPanel"):changeHsbVal("s", obj:getValue() / 100)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.lightnessSlider, UIEventType_Changed, function(obj, context)
    GetInst("MiniUIManager"):GetCtrl("DisplayBoardColorPanel"):changeHsbVal("l", obj:getValue() / 100)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.colorEditBox, UIEventType_GainFocus, function(obj, context)
    GetInst("MiniUIManager"):GetCtrl("DisplayBoardColorPanel"):OnColorGainFocus(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.colorEditBox, UIEventType_LostFocus, function(obj, context)
    GetInst("MiniUIManager"):GetCtrl("DisplayBoardColorPanel"):OnColorLostFocus(obj, context)
  end)
end
