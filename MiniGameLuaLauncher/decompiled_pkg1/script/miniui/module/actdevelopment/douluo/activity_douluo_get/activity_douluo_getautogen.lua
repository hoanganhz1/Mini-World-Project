local activity_douluo_getAutoGen = Class("activity_douluo_getAutoGen", ClassList.MiniUICommonNodeClass)
local activity_douluo_getCtrl, activity_douluo_getModel, activity_douluo_getView = GetInst("MiniUIManager"):GetMVC("activity_douluo_getAutoGen")

function activity_douluo_getAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_douluo_getAutoGen", {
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

function activity_douluo_getAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_douluo_getAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_douluo_getAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_douluo_getCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_yellow03, UIEventType_Click, function(obj, context)
    if self.Btn_yellow03Click then
      self:Btn_yellow03Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function activity_douluo_getView:GetHandleNodes()
  self.widgets = {}
  self.widgets.priceLoader = self.root:getChild("m1_priceLoader")
  self.widgets.num = self.root:getChild("m1_num")
  self.widgets.btn_yellow03 = self.root:getChild("btn_yellow03")
  self.widgets.name = self.root:getChild("m1_name")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.nextGetTips = self.root:getChild("next_refreshtime")
end
