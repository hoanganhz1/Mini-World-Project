local ExtremityDeathFrameAutoGen = Class("ExtremityDeathFrameAutoGen", ClassList.MiniUICommonNodeClass)
local ExtremityDeathFrameCtrl, ExtremityDeathFrameModel, ExtremityDeathFrameView = GetInst("MiniUIManager"):GetMVC("ExtremityDeathFrameAutoGen")

function ExtremityDeathFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ExtremityDeathFrameAutoGen", {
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

function ExtremityDeathFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function ExtremityDeathFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function ExtremityDeathFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ExtremityDeathFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.extremityDeathFrameBackMainMenuBtn, UIEventType_Click, function(obj, context)
    if self.ExtremityDeathFrameBackMainMenuBtnClick then
      self:ExtremityDeathFrameBackMainMenuBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.extremityDeathFrameRestartBtn, UIEventType_Click, function(obj, context)
    if self.ExtremityDeathFrameRestartBtnClick then
      self:ExtremityDeathFrameRestartBtnClick(obj, context)
    end
  end)
end

function ExtremityDeathFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.extremityDeathFrameDescTitle = self.root:getChild("m2_ExtremityDeathFrameDescTitle")
  self.widgets.extremityDeathFrameDescTips = self.root:getChild("m2_ExtremityDeathFrameDescTips")
  self.widgets.extremityDeathFrameCause = self.root:getChild("m2_ExtremityDeathFrameCause")
  self.widgets.extremityDeathFrameTheScore = self.root:getChild("m2_ExtremityDeathFrameTheScore")
  self.widgets.extremityDeathFrameHighestScore = self.root:getChild("m2_ExtremityDeathFrameHighestScore")
  self.widgets.extremityDeathFrameRemainTime = self.root:getChild("m2_ExtremityDeathFrameRemainTime")
  self.widgets.extremityDeathFrameBackMainMenuBtn = self.root:getChild("m2_ExtremityDeathFrameBackMainMenuBtn")
  self.widgets.extremityDeathFrameRestartBtn = self.root:getChild("m2_ExtremityDeathFrameRestartBtn")
end
