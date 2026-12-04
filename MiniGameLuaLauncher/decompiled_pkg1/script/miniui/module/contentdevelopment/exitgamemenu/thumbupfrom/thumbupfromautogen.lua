local thumbupFromAutoGen = Class("thumbupFromAutoGen", ClassList.MiniUICommonNodeClass)
local thumbupFromCtrl, thumbupFromModel, thumbupFromView = GetInst("MiniUIManager"):GetMVC("thumbupFromAutoGen")

function thumbupFromAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("thumbupFromAutoGen", {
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

function thumbupFromAutoGen:onShow()
  self.ctrl:Refresh()
end

function thumbupFromAutoGen:onHide()
  self.ctrl:Reset()
end

function thumbupFromAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function thumbupFromCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.close, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.like, UIEventType_Click, function(obj, context)
    if self.LikeClick then
      self:LikeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.nlike, UIEventType_Click, function(obj, context)
    if self.NlikeClick then
      self:NlikeClick(obj, context)
    end
  end)
end

function thumbupFromView:GetHandleNodes()
  self.widgets = {}
  self.widgets.type = self.root:getChild("n0"):getController("m1_type")
  self.widgets.close = self.root:getChildByPath("n0.n0.m2_close")
  self.widgets.percent = self.root:getChildByPath("n0.n4"):getController("m1_Percent")
  self.widgets.greentext = self.root:getChildByPath("n0.n4.m2_greentext")
  self.widgets.thumbupCount = self.root:getChildByPath("n0.n4.m2_thumbupCount")
  self.widgets.redtext = self.root:getChildByPath("n0.n4.m2_redtext")
  self.widgets.orangetext = self.root:getChildByPath("n0.n4.m2_orangetext")
  self.widgets.yellowtext = self.root:getChildByPath("n0.n4.m2_yellowtext")
  self.widgets.like = self.root:getChildByPath("n0.m2_like")
  self.widgets.nlike = self.root:getChildByPath("n0.m2_nlike")
end
