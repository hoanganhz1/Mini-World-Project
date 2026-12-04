local DisplayBoardColorPanelAutoGen = Class("DisplayBoardColorPanelAutoGen", ClassList.MiniUICommonNodeClass)
local DisplayBoardColorPanelCtrl, DisplayBoardColorPanelModel, DisplayBoardColorPanelView = GetInst("MiniUIManager"):GetMVC("DisplayBoardColorPanelAutoGen")

function DisplayBoardColorPanelAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("DisplayBoardColorPanelAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function DisplayBoardColorPanelAutoGen:onShow()
  self.ctrl:Refresh()
end

function DisplayBoardColorPanelAutoGen:onHide()
  self.ctrl:Reset()
end

function DisplayBoardColorPanelAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function DisplayBoardColorPanelCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.planeColorList, UIEventType_ClickItem, function(obj, context)
    if self.PlaneColorListClickItem then
      self:PlaneColorListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.planeColorList, "GList.itemRenderer", function(comp, idx, obj)
    if self.PlaneColorListItemRenderer then
      self:PlaneColorListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.addColor, UIEventType_Click, function(obj, context)
    if self.AddColorClick then
      self:AddColorClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.oldCorlor, UIEventType_Click, function(obj, context)
    if self.OldCorlorClick then
      self:OldCorlorClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.newCorlor, UIEventType_Click, function(obj, context)
    if self.NewCorlorClick then
      self:NewCorlorClick(obj, context)
    end
  end)
end

function DisplayBoardColorPanelView:GetHandleNodes()
  self.widgets = {}
  self.widgets.planeColorList = self.root:getChildByPath("plane.colorList")
  self.widgets.addColor = self.root:getChildByPath("plane.m2_addColor")
  self.widgets.hueSlider = self.root:getChildByPath("plane.m2_hueSlider")
  self.widgets.saturationSlider = self.root:getChildByPath("plane.m2_saturationSlider")
  self.widgets.lightnessSlider = self.root:getChildByPath("plane.m2_lightnessSlider")
  self.widgets.editColorValue = self.root:getChildByPath("plane.m2_editColorValue")
  self.widgets.oldCorlor = self.root:getChildByPath("plane.m2_oldCorlor")
  self.widgets.newCorlor = self.root:getChildByPath("plane.m2_newCorlor")
end
