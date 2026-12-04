local boat_festival_rankingAutoGen = Class("boat_festival_rankingAutoGen", ClassList.MiniUICommonNodeClass)
local boat_festival_rankingCtrl, boat_festival_rankingModel, boat_festival_rankingView = GetInst("MiniUIManager"):GetMVC("boat_festival_rankingAutoGen")

function boat_festival_rankingAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("boat_festival_rankingAutoGen", {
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

function boat_festival_rankingAutoGen:onShow()
  self.ctrl:Refresh()
end

function boat_festival_rankingAutoGen:onHide()
  self.ctrl:Reset()
end

function boat_festival_rankingAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function boat_festival_rankingCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_type1, UIEventType_Click, function(obj, context)
    if self.Btn_type1Click then
      self:Btn_type1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_type2, UIEventType_Click, function(obj, context)
    if self.Btn_type2Click then
      self:Btn_type2Click(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_ranking, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_rankingItemRenderer then
      self:List_rankingItemRenderer(comp, idx, obj)
    end
  end)
end

function boat_festival_rankingView:GetHandleNodes()
  self.widgets = {}
  self.widgets.Loader_img = self.root:getChild("Loader_img")
  self.widgets.loader_avatar = self.root:getChild("loader_avatar")
  self.widgets.loader_bg = self.root:getChild("loader_bg")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_type1 = self.root:getChild("btn_type1")
  self.widgets.btn_type2 = self.root:getChild("btn_type2")
  self.widgets.list_ranking = self.root:getChild("List_ranking")
  self.widgets.self_ranking = self.root:getChild("self_ranking")
  self.widgets.rankKey = self.root:getChild("title_03")
  self.controller_c1 = self.root:getController("c1")
end
