local SceneShotFrameAutoGen = Class("SceneShotFrameAutoGen", ClassList.MiniUICommonNodeClass)
local SceneShotFrameCtrl, SceneShotFrameModel, SceneShotFrameView = GetInst("MiniUIManager"):GetMVC("SceneShotFrameAutoGen")

function SceneShotFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SceneShotFrameAutoGen", {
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

function SceneShotFrameAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SceneShotFrameCtrl:RegisterUIEvents()
  self.evKeyCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.OnCloseBtnClicked then
      self:OnCloseBtnClicked()
    end
  end)
  self.evKeyShotBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shotBtn, UIEventType_Click, function(obj, context)
    if self.OnShotBtnClicked then
      self:OnShotBtnClicked()
    end
  end)
  self.evKeySwitchBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.switchBtn, UIEventType_Click, function(obj, context)
    if self.OnSwitchBtnClicked then
      self:OnSwitchBtnClicked()
    end
  end)
end

function SceneShotFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.widgets.shotBtn = self.root:getChild("shotBtn")
  self.widgets.switchBtn = self.root:getChild("switchBtn")
end
