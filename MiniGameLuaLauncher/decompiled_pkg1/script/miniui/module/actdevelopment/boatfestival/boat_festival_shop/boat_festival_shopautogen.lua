local boat_festival_shopAutoGen = Class("boat_festival_shopAutoGen", ClassList.MiniUICommonNodeClass)
local boat_festival_shopCtrl, boat_festival_shopModel, boat_festival_shopView = GetInst("MiniUIManager"):GetMVC("boat_festival_shopAutoGen")

function boat_festival_shopAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("boat_festival_shopAutoGen", {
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

function boat_festival_shopAutoGen:onShow()
  self.ctrl:Refresh()
end

function boat_festival_shopAutoGen:onHide()
  self.ctrl:Reset()
end

function boat_festival_shopAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function boat_festival_shopCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListItemRenderer then
      self:ListItemRenderer(comp, idx, obj)
    end
  end)
end

function boat_festival_shopView:GetHandleNodes()
  self.widgets = {}
  self.widgets.loader_bg = self.root:getChild("loader_bg")
  self.widgets.loader_bg02 = self.root:getChild("loader_bg02")
  self.widgets.loader_role = self.root:getChild("loader_role")
  self.widgets.loader_bg01 = self.root:getChild("loader_bg01")
  self.widgets.coinNum = self.root:getChild("m1_coinNum")
  self.widgets.title_time = self.root:getChild("title_time")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.list = self.root:getChild("list")
end
