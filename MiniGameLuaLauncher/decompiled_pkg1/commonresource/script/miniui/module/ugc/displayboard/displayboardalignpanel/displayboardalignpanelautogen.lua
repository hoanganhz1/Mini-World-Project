local DisplayBoardAlignPanelAutoGen = Class("DisplayBoardAlignPanelAutoGen", ClassList.MiniUICommonNodeClass)
local DisplayBoardAlignPanelCtrl, DisplayBoardAlignPanelModel, DisplayBoardAlignPanelView = GetInst("MiniUIManager"):GetMVC("DisplayBoardAlignPanelAutoGen")

function DisplayBoardAlignPanelAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("DisplayBoardAlignPanelAutoGen", {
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

function DisplayBoardAlignPanelAutoGen:onShow()
  self.ctrl:Refresh()
end

function DisplayBoardAlignPanelAutoGen:onHide()
  self.ctrl:Reset()
end

function DisplayBoardAlignPanelAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function DisplayBoardAlignPanelCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.con1, UIEventType_Click, function(obj, context)
    if self.Con1Click then
      self:Con1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.con2, UIEventType_Click, function(obj, context)
    if self.Con2Click then
      self:Con2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.con3, UIEventType_Click, function(obj, context)
    if self.Con3Click then
      self:Con3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.con4, UIEventType_Click, function(obj, context)
    if self.Con4Click then
      self:Con4Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.con5, UIEventType_Click, function(obj, context)
    if self.Con5Click then
      self:Con5Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.con6, UIEventType_Click, function(obj, context)
    if self.Con6Click then
      self:Con6Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.con7, UIEventType_Click, function(obj, context)
    if self.Con7Click then
      self:Con7Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.con8, UIEventType_Click, function(obj, context)
    if self.Con8Click then
      self:Con8Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.con9, UIEventType_Click, function(obj, context)
    if self.Con9Click then
      self:Con9Click(obj, context)
    end
  end)
end

function DisplayBoardAlignPanelView:GetHandleNodes()
  self.widgets = {}
  self.widgets.con1 = self.root:getChildByPath("con.1")
  self.widgets.con2 = self.root:getChildByPath("con.2")
  self.widgets.con3 = self.root:getChildByPath("con.3")
  self.widgets.con4 = self.root:getChildByPath("con.4")
  self.widgets.con5 = self.root:getChildByPath("con.5")
  self.widgets.con6 = self.root:getChildByPath("con.6")
  self.widgets.con7 = self.root:getChildByPath("con.7")
  self.widgets.con8 = self.root:getChildByPath("con.8")
  self.widgets.con9 = self.root:getChildByPath("con.9")
end
