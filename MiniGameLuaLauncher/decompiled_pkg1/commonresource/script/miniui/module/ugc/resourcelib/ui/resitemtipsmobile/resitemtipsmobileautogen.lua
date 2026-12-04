local ResItemTipsMobileAutoGen = Class("ResItemTipsMobileAutoGen", ClassList.MiniUICommonNodeClass)
local ResItemTipsMobileCtrl, ResItemTipsMobileModel, ResItemTipsMobileView = GetInst("MiniUIManager"):GetMVC("ResItemTipsMobileAutoGen")

function ResItemTipsMobileAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ResItemTipsMobileAutoGen", {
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

function ResItemTipsMobileAutoGen:onShow()
  self.ctrl:Refresh()
end

function ResItemTipsMobileAutoGen:onHide()
  self.ctrl:Reset()
end

function ResItemTipsMobileAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ResItemTipsMobileCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnEmpty, UIEventType_Click, function(obj, context)
    if self.BtnEmptyClick then
      self:BtnEmptyClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tipsBtnClose, UIEventType_Click, function(obj, context)
    if self.TipsBtnCloseClick then
      self:TipsBtnCloseClick(obj, context)
    end
  end)
end

function ResItemTipsMobileView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btnEmpty = self.root:getChild("btnEmpty")
  self.widgets.tipsBtnClose = self.root:getChildByPath("tips.btnClose")
end
