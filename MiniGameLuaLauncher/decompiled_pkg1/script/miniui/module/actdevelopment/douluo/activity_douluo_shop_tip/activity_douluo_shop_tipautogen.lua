local activity_douluo_shop_tipAutoGen = Class("activity_douluo_shop_tipAutoGen", ClassList.MiniUICommonNodeClass)
local activity_douluo_shop_tipCtrl, activity_douluo_shop_tipModel, activity_douluo_shop_tipView = GetInst("MiniUIManager"):GetMVC("activity_douluo_shop_tipAutoGen")

function activity_douluo_shop_tipAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_douluo_shop_tipAutoGen", {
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

function activity_douluo_shop_tipAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_douluo_shop_tipAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_douluo_shop_tipAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_douluo_shop_tipCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameClosebtn, UIEventType_Click, function(obj, context)
    if self.FrameClosebtnClick then
      self:FrameClosebtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_go, UIEventType_Click, function(obj, context)
    if self.Btn_goClick then
      self:Btn_goClick(obj, context)
    end
  end)
end

function activity_douluo_shop_tipView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameClosebtn = self.root:getChildByPath("frame.closebtn")
  self.widgets.btn_go = self.root:getChild("btn_go")
end
