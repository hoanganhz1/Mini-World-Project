local CreationTipAutoGen = Class("CreationTipAutoGen", ClassList.MiniUICommonNodeClass)
local CreationTipCtrl, CreationTipModel, CreationTipView = GetInst("MiniUIManager"):GetMVC("CreationTipAutoGen")

function CreationTipAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreationTipAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:LoadControllers()
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function CreationTipAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreationTipAutoGen:onHide()
  self.ctrl:Reset()
end

function CreationTipAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreationTipCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.continue, UIEventType_Click, function(obj, context)
    if self.ContinueClick then
      self:ContinueClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeTouchObj, UIEventType_Click, function(obj, context)
    if self.CloseTouchObjClick then
      self:CloseTouchObjClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.neverAginTouchObj, UIEventType_Click, function(obj, context)
    if self.NeverAginTouchObjClick then
      self:NeverAginTouchObjClick(obj, context)
    end
  end)
end

function CreationTipCtrl:LoadControllers()
  self.controllers = {}
  self.controllers.neverAgain = self.view.root:getController("neverAgain")
  self.view.controllers = self.controllers
end

function CreationTipView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeTouchObj = self.root:getChild("m2_closeTouchObj")
  self.widgets.text = self.root:getChild("m2_text")
  self.widgets.loaderTexture = self.root:getChild("m2_loaderTexture")
  self.widgets.continue = self.root:getChild("m2_continue")
  self.widgets.mapName = self.root:getChild("m2_mapName")
  self.widgets.neverAginTouchObj = self.root:getChild("m2_neverAginTouchObj")
end
