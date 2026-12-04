local collectFromAutoGen = Class("collectFromAutoGen", ClassList.MiniUICommonNodeClass)
local collectFromCtrl, collectFromModel, collectFromView = GetInst("MiniUIManager"):GetMVC("collectFromAutoGen")

function collectFromAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("collectFromAutoGen", {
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

function collectFromAutoGen:onShow()
  self.ctrl:Refresh()
end

function collectFromAutoGen:onHide()
  self.ctrl:Reset()
end

function collectFromAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function collectFromCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.close, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.collect, UIEventType_Click, function(obj, context)
    if self.CollectClick then
      self:CollectClick(obj, context)
    end
  end)
end

function collectFromView:GetHandleNodes()
  self.widgets = {}
  self.widgets.close = self.root:getChildByPath("n0.n4.m2_close")
  self.widgets.text = self.root:getChildByPath("n0.m2_text")
  self.widgets.collect = self.root:getChildByPath("n0.m2_collect")
end
