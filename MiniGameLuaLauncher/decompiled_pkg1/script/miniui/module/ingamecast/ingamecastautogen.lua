local InGameCastAutoGen = Class("InGameCastAutoGen", ClassList.MiniUICommonNodeClass)
local InGameCastCtrl, InGameCastModel, InGameCastView = GetInst("MiniUIManager"):GetMVC("InGameCastAutoGen")

function InGameCastAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("InGameCastAutoGen", {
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

function InGameCastAutoGen:onShow()
  self.ctrl:Refresh()
end

function InGameCastAutoGen:onHide()
  self.ctrl:Reset()
end

function InGameCastAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function InGameCastCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.casterSubNodes.buttonDetail, UIEventType_Click, function(obj, context)
    if self.OnCasterClick then
      self:OnCasterClick(obj, context)
    end
  end)
end

function InGameCastView:GetHandleNodes()
  self.root:SetFrameLevel(10)
  self.widgets = {}
  self.widgets.caster = self.root:getChildByPath("caster")
  self.widgets.casterCtl = self.widgets.caster:getController("moveCtrl")
  self.widgets.casterSubNodes = {
    loaderBack = self.widgets.caster:getChildByPath("loaderBack"),
    loaderHead = self.widgets.caster:getChildByPath("loaderHead"),
    loaderHeadBox = self.widgets.caster:getChildByPath("loaderHeadBox"),
    name = self.widgets.caster:getChildByPath("name"),
    content = self.widgets.caster:getChildByPath("content"),
    loaderAni = self.widgets.caster:getChildByPath("loaderAni"),
    buttonDetail = self.widgets.caster:getChildByPath("buttonDetail")
  }
end
