local SpecialEffectFrameAutoGen = ClassEx("SpecialEffectFrameAutoGen", ClassList.MiniUICommonNodeClass)
local SpecialEffectFrameCtrl, SpecialEffectFrameModel, SpecialEffectFrameView = GetInst("MiniUIManager"):GetMVC("SpecialEffectFrameAutoGen")

function SpecialEffectFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SpecialEffectFrameAutoGen", {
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

function SpecialEffectFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function SpecialEffectFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function SpecialEffectFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SpecialEffectFrameCtrl:RegisterUIEvents()
  self.view.widgets.mask:addEventListener(UIEventType_Click, function(context)
    if self.OnMaskBgFrameClicked then
      self:OnMaskBgFrameClicked()
    end
  end)
  self.view.widgets.closeBtn:addEventListener(UIEventType_Click, function(context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tabList, "GList.itemRenderer", function(comp, idx, obj)
    if self.view.TabListItemRenderer then
      self.view:TabListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.tabList:addEventListener(UIEventType_ClickItem, function(context)
    if self.TabListClickItem then
      self:TabListClickItem(context)
    end
  end)
  self.view.widgets.tabList:addEventListener(UIEventType_RightClickItem, function(context)
    if self.TabListClickItem then
      self:TabListClickItem(context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.effectList, "GList.itemRenderer", function(comp, idx, obj)
    if self.view.EffectListItemRenderer then
      self.view:EffectListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.effectList:addEventListener(UIEventType_ClickItem, function(context)
    if self.EffectListClickItem then
      self:EffectListClickItem(context)
    end
  end)
  self.view.widgets.effectList:addEventListener(UIEventType_RightClickItem, function(context)
    if self.EffectListClickItem then
      self:EffectListClickItem(context)
    end
  end)
  self.view.widgets.okBtn:addEventListener(UIEventType_Click, function(context)
    if self.OKBtnClicked then
      self:OKBtnClicked()
    end
  end)
end

function SpecialEffectFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mask = self.root:getChild("mask")
  self.widgets.main = self.root:getChild("main")
  self.widgets.titleNode = self.widgets.main:getChild("titleNode")
  self.widgets.titleTxt = self.widgets.titleNode:getChild("title")
  self.widgets.closeBtn = self.widgets.titleNode:getChild("btn")
  self.widgets.tabList = self.widgets.main:getChild("tabList")
  self.widgets.effectList = self.widgets.main:getChild("effectList")
  self.widgets.stageNode = self.widgets.main:getChild("stageNode")
  self.widgets.loopNode = self.widgets.stageNode:getChild("loopNode")
  self.widgets.showView = self.widgets.stageNode:getChild("showView")
  self.widgets.effectView = self.widgets.stageNode:getChild("effectView")
  self.widgets.okBtn = self.widgets.main:getChild("okBtn")
end
