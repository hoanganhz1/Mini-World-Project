local SkinDiscountTipsAutoGen = Class("SkinDiscountTipsAutoGen", ClassList.MiniUICommonNodeClass)
local SkinDiscountTipsCtrl, SkinDiscountTipsModel, SkinDiscountTipsView = GetInst("MiniUIManager"):GetMVC("SkinDiscountTipsAutoGen")

function SkinDiscountTipsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SkinDiscountTipsAutoGen", {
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

function SkinDiscountTipsAutoGen:onShow()
  self.ctrl:Refresh()
end

function SkinDiscountTipsAutoGen:onHide()
  self.ctrl:Reset()
end

function SkinDiscountTipsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SkinDiscountTipsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bg_tips, UIEventType_Click, function(obj, context)
    if self.Bg_tipsClick then
      self:Bg_tipsClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn, UIEventType_Click, function(obj, context)
    if self.BtnClick then
      self:BtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
end

function SkinDiscountTipsView:GetHandleNodes()
  self.root:SetFrameLevel(5011)
  self.widgets = {}
  self.widgets.bg_tips = self.root:getChild("bg_tips")
  self.widgets.title = self.root:getChild("m2_title")
  self.widgets.btn = self.root:getChild("m2_btn")
  self.widgets.bg_tips = self.root:getChild("bg_tips")
  self.widgets.closeBtn = self.root:getChild("closeBtn")
end
