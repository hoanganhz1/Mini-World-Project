local CameraFrameAutoGen = Class("CameraFrameAutoGen", ClassList.MiniUICommonNodeClass)
local CameraFrameCtrl, CameraFrameModel, CameraFrameView = GetInst("MiniUIManager"):GetMVC("CameraFrameAutoGen")

function CameraFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CameraFrameAutoGen", {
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

function CameraFrameAutoGen:onShow()
  if ClientCurGame and not ClientCurGame:isOperateUI() then
    ClientCurGame:setOperateUI(true)
  end
  self.ctrl:Refresh()
end

function CameraFrameAutoGen:onHide()
  if ClientCurGame and ClientCurGame:isOperateUI() then
    ClientCurGame:setOperateUI(false)
  end
  self.ctrl:Reset()
end

function CameraFrameAutoGen:onRemove()
  if ClientCurGame and ClientCurGame:isOperateUI() then
    ClientCurGame:setOperateUI(false)
  end
  self.ctrl:RemoveUIEvents()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CameraFrameCtrl:RegisterUIEvents()
  self.keyCloseBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
  self.keyAdvanceBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.advanceBtn, UIEventType_Click, function(obj, context)
    if self.AdvanceBtnClicked then
      self:AdvanceBtnClicked()
    end
  end)
  self.keyBackBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.backBtn, UIEventType_Click, function(obj, context)
    if self.BackBtnClicked then
      self:BackBtnClicked()
    end
  end)
  self.keyShowBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.showBtn, UIEventType_Click, function(obj, context)
    if self.ShowBtnClicked then
      self:ShowBtnClicked()
    end
  end)
  self.keyFoldingBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.foldingBtn, UIEventType_Click, function(obj, context)
    if self.FoldingBtnClicked then
      self:FoldingBtnClicked()
    end
  end)
  self.keyTestBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.testBtn, UIEventType_Click, function(obj, context)
    if self.TestBtnClicked then
      self:TestBtnClicked()
    end
  end)
  self.keyResetBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.resetBtn, UIEventType_Click, function(obj, context)
    if self.ResetBtnClicked then
      self:ResetBtnClicked()
    end
  end)
  self.keySliderChanged = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.slider, UIEventType_Changed, function(obj, context)
    self:OnSliderValueChanged(obj, context)
  end)
  self.keyModeLeftBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.modeLeftBtn, UIEventType_Click, function(obj, context)
    if self.ModeLeftBtnClicked then
      self:ModeLeftBtnClicked()
    end
  end)
  self.keyModeRightBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.modeRightBtn, UIEventType_Click, function(obj, context)
    if self.ModeRightBtnClicked then
      self:ModeRightBtnClicked()
    end
  end)
  self.keyLeftBtns = {}
  for i = 1, self.define.maxOptionIndex do
    self.keyLeftBtns[i] = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.leftBtns[i], UIEventType_Click, function(obj, context)
      if self.LeftBtnClicked then
        local index = i
        self:LeftBtnClicked(index)
      end
    end)
  end
  self.keyRightBtns = {}
  for i = 1, self.define.maxOptionIndex do
    self.keyRightBtns[i] = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rightBtns[i], UIEventType_Click, function(obj, context)
      if self.RightBtnClicked then
        local index = i
        self:RightBtnClicked(index)
      end
    end)
  end
end

function CameraFrameCtrl:RemoveUIEvents()
  if self.keyCloseBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.closeBtn, self.keyCloseBtn)
    self.keyCloseBtn = nil
  end
  if self.keyAdvanceBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.advanceBtn, self.keyAdvanceBtn)
    self.keyAdvanceBtn = nil
  end
  if self.keyBackBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.backBtn, self.keyBackBtn)
    self.keyBackBtn = nil
  end
  if self.keyShowBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.showBtn, self.keyShowBtn)
    self.keyShowBtn = nil
  end
  if self.keyFoldingBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.foldingBtn, self.keyFoldingBtn)
    self.keyFoldingBtn = nil
  end
  if self.keyTestBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.testBtn, self.keyTestBtn)
    self.keyTestBtn = nil
  end
  if self.keyResetBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.resetBtn, self.keyResetBtn)
    self.keyResetBtn = nil
  end
  if self.keySliderChanged then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.slider, self.keySliderChanged)
    self.keySliderChanged = nil
  end
  if self.keyModeLeftBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.modeLeftBtn, self.keyModeLeftBtn)
    self.keyModeLeftBtn = nil
  end
  if self.keyModeRightBtn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.modeRightBtn, self.keyModeRightBtn)
    self.keyModeRightBtn = nil
  end
  if #self.keyLeftBtns > 0 then
    for i = 1, self.define.maxOptionIndex do
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.leftBtns[i], self.keyLeftBtns[i])
    end
    self.keyLeftBtns = {}
  end
  if 0 < #self.keyRightBtns then
    for i = 1, self.define.maxOptionIndex do
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.rightBtns[i], self.keyRightBtns[i])
    end
    self.keyRightBtns = {}
  end
end

function CameraFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mainFrame = self.root:getChild("mainFrame")
  self.widgets.backBtn = self.widgets.mainFrame:getChild("backBtn")
  self.widgets.showBtn = self.widgets.mainFrame:getChild("showBtn")
  self.widgets.configFrame = self.widgets.mainFrame:getChild("configFrame")
  self.widgets.controller = self.widgets.configFrame:getController("c1")
  self.widgets.advanceBtn = self.widgets.configFrame:getChild("advanceBtn")
  self.widgets.titleNode = self.widgets.configFrame:getChild("titleNode")
  self.widgets.closeBtn = self.widgets.titleNode:getChild("closeBtn")
  self.widgets.foldingBtn = self.widgets.titleNode:getChild("foldingBtn")
  self.widgets.attributeNode = self.widgets.configFrame:getChild("attributeNode")
  self.widgets.topNode = self.widgets.attributeNode:getChild("topNode")
  self.widgets.optionNode_1 = self.widgets.attributeNode:getChild("optionNode_1")
  self.widgets.optionNode_2 = self.widgets.attributeNode:getChild("optionNode_2")
  self.widgets.advanceNode = self.widgets.configFrame:getChild("advanceNode")
  self.widgets.optionNode_3 = self.widgets.advanceNode:getChild("optionNode_3")
  self.widgets.optionNode_4 = self.widgets.advanceNode:getChild("optionNode_4")
  self.widgets.optionNode_5 = self.widgets.advanceNode:getChild("optionNode_5")
  self.widgets.optionNode_6 = self.widgets.advanceNode:getChild("optionNode_6")
  self.widgets.optionNode_7 = self.widgets.advanceNode:getChild("optionNode_7")
  self.widgets.valueNode = self.widgets.advanceNode:getChild("valueNode")
  self.widgets.slider = self.widgets.valueNode:getChild("slider")
  self.widgets.valueLbl = self.widgets.valueNode:getChild("valueLbl")
  self.widgets.bottomNode = self.widgets.configFrame:getChild("bottomNode")
  self.widgets.testBtn = self.widgets.bottomNode:getChild("testBtn")
  self.widgets.resetBtn = self.widgets.bottomNode:getChild("resetBtn")
  self.widgets.modeLeftBtn = self.widgets.topNode:getChild("leftBtn")
  self.widgets.modeRightBtn = self.widgets.topNode:getChild("rightBtn")
  self.widgets.leftBtns = {}
  for i = 1, self.define.maxOptionIndex do
    self.widgets.leftBtns[i] = self.widgets["optionNode_" .. i]:getChild("leftBtn")
  end
  self.widgets.rightBtns = {}
  for i = 1, self.define.maxOptionIndex do
    self.widgets.rightBtns[i] = self.widgets["optionNode_" .. i]:getChild("rightBtn")
  end
end
