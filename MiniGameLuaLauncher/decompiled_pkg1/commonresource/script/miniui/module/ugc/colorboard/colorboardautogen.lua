local ColorBoardAutoGen = Class("ColorBoardAutoGen", ClassList.MiniUICommonNodeClass)
local ColorBoardCtrl, ColorBoardModel, ColorBoardView = GetInst("MiniUIManager"):GetMVC("ColorBoardAutoGen")

function ColorBoardAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ColorBoardAutoGen", {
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

function ColorBoardAutoGen:onShow()
  self.ctrl:Refresh()
end

function ColorBoardAutoGen:onHide()
  self.ctrl:Reset()
end

function ColorBoardAutoGen:onRemove()
  self.ctrl:RemoveUIEvents()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ColorBoardCtrl:RegisterUIEvents()
  self.view.widgets.backBtn:addEventListener(UIEventType_Click, function(context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
  self.view.widgets.colorBtn:addEventListener(UIEventType_Click, function(context)
    if self.ColorBtnClicked then
      self:ColorBtnClicked()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.colorList, "GList.itemRenderer", function(comp, idx, obj)
    if self.view.ColorListItemRenderer then
      self.view:ColorListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.colorList:addEventListener(UIEventType_ClickItem, function(context)
    if self.ColorListClickItem then
      self:ColorListClickItem(context)
    end
  end)
  self.view.widgets.colorList:addEventListener(UIEventType_RightClickItem, function(context)
    if self.ColorListClickItem then
      self:ColorListClickItem(context)
    end
  end)
  self.view.widgets.colorTouchBtn:addEventListener(UIEventType_Click, function(context)
    if self.ColorTouchBtnClicked then
      self:ColorTouchBtnClicked(context)
    end
  end)
  self.view.widgets.colorTouchBtn:addEventListener(UIEventType_TouchBegin, function(context)
    if self.ColorTouchBtnTouchBegin then
      self:ColorTouchBtnTouchBegin(context)
    end
  end)
  self.view.widgets.colorTouchBtn:addEventListener(UIEventType_TouchMove, function(context)
    if self.ColorTouchBtnTouchMove then
      self:ColorTouchBtnTouchMove(context)
    end
  end)
  self.view.widgets.colorTouchBtn:addEventListener(UIEventType_TouchEnd, function(context)
    if self.ColorTouchBtnTouchEnd then
      self:ColorTouchBtnTouchEnd(context)
    end
  end)
  self.view.widgets.slider:addEventListener(UIEventType_Changed, function(context)
    if self.OnSliderChanged then
      self:OnSliderChanged(context)
    end
  end)
  self.view.widgets.addBtn:addEventListener(UIEventType_Click, function(context)
    if self.AddBtnClicked then
      self:AddBtnClicked()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.collectList, "GList.itemRenderer", function(comp, idx, obj)
    if self.view.CollectListItemRenderer then
      self.view:CollectListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.collectList:addEventListener(UIEventType_ClickItem, function(context)
    if self.CollectListClickItem then
      self:CollectListClickItem(context)
    end
  end)
  self.view.widgets.collectList:addEventListener(UIEventType_RightClickItem, function(context)
    if self.CollectListClickItem then
      self:CollectListClickItem(context)
    end
  end)
  self.view.widgets.rbgUpBtn:addEventListener(UIEventType_Click, function(context)
    if self.RGBUpBtnClicked then
      self:RGBUpBtnClicked()
    end
  end)
  self.view.widgets.rbgDownBtn:addEventListener(UIEventType_Click, function(context)
    if self.RGBDownBtnClicked then
      self:RGBDownBtnClicked()
    end
  end)
  self.view.widgets.rInput:addEventListener(UIEventType_LostFocus, function(context)
    if self.OnRGBInputEdited then
      self:OnRGBInputEdited("R")
    end
  end)
  self.view.widgets.gInput:addEventListener(UIEventType_LostFocus, function(context)
    if self.OnRGBInputEdited then
      self:OnRGBInputEdited("G")
    end
  end)
  self.view.widgets.bInput:addEventListener(UIEventType_LostFocus, function(context)
    if self.OnRGBInputEdited then
      self:OnRGBInputEdited("B")
    end
  end)
  self.view.widgets.hexInput:addEventListener(UIEventType_LostFocus, function(context)
    if self.OnHEXInputEdited then
      self:OnHEXInputEdited()
    end
  end)
end

function ColorBoardCtrl:RemoveUIEvents()
end

function ColorBoardView:GetHandleNodes()
  self.widgets = {}
  self.widgets.board = self.root:getChild("board")
  self.widgets.topNode = self.widgets.board:getChild("topNode")
  self.widgets.backBtn = self.widgets.topNode:getChild("backBtn")
  self.widgets.titleText = self.widgets.topNode:getChild("title")
  self.widgets.colorBtn = self.widgets.topNode:getChild("colorBtn")
  self.widgets.contentNode = self.widgets.board:getChild("contentNode")
  self.contentController = self.widgets.contentNode:getController("c1")
  self.widgets.colorList = self.widgets.contentNode:getChild("colorList")
  self.widgets.paletteNode = self.widgets.contentNode:getChild("paletteNode")
  self.widgets.colorTouchBtn = self.widgets.paletteNode:getChild("colorTouchBtn")
  self.widgets.slider = self.widgets.paletteNode:getChild("slider")
  self.widgets.slider:setMouseWheelEnabled(false)
  self.widgets.sliderGrip = self.widgets.slider:getChild("grip")
  self.widgets.rbgNode = self.widgets.contentNode:getChild("rbgNode")
  self.rbgNodeController = self.widgets.rbgNode:getController("c1")
  self.widgets.rbgUpBtn = self.widgets.rbgNode:getChild("upBtn")
  self.widgets.rbgDownBtn = self.widgets.rbgNode:getChild("downBtn")
  self.widgets.rgbInputNode = self.widgets.rbgNode:getChild("rgbInputNode")
  self.widgets.rInputNode = self.widgets.rgbInputNode:getChild("rInputNode")
  self.widgets.rInput = self.widgets.rInputNode:getChild("input")
  self.widgets.gInputNode = self.widgets.rgbInputNode:getChild("gInputNode")
  self.widgets.gInput = self.widgets.gInputNode:getChild("input")
  self.widgets.bInputNode = self.widgets.rgbInputNode:getChild("bInputNode")
  self.widgets.bInput = self.widgets.bInputNode:getChild("input")
  self.widgets.hexInputNode = self.widgets.rbgNode:getChild("hexInputNode")
  self.widgets.hexInput = self.widgets.hexInputNode:getChild("input")
  self.widgets.collectNode = self.widgets.contentNode:getChild("collectNode")
  self.widgets.addBtn = self.widgets.collectNode:getChild("addBtn")
  self.widgets.collectList = self.widgets.collectNode:getChild("collectList")
  local textureLoader = GColorTextureLoader:create()
  textureLoader:setTextureTargetColor()
  textureLoader:setScale(self.define.colorTextureSize / 256, self.define.colorTextureSize / 256)
  self.widgets.colorTouchBtn:addChild(textureLoader)
  self.widgets.colorTextureLoader = textureLoader
  local colorPoint = GLoader:create()
  colorPoint:setIcon("ui://ugc_colorboard/img_white_ring")
  self.widgets.colorTouchBtn:addChild(colorPoint)
  colorPoint:setSize(40, 40)
  self.widgets.colorPoint = colorPoint
end
