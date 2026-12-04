local main_magicForgeActivityAutoGen = Class("main_magicForgeActivityAutoGen", ClassList.MiniUICommonNodeClass)
local main_magicForgeActivityCtrl, main_magicForgeActivityModel, main_magicForgeActivityView = GetInst("MiniUIManager"):GetMVC("main_magicForgeActivityAutoGen")

function main_magicForgeActivityAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_magicForgeActivityAutoGen", {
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

function main_magicForgeActivityAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_magicForgeActivityAutoGen:onHide()
  self.ctrl:Reset()
end

function main_magicForgeActivityAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_magicForgeActivityCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_dzjs, UIEventType_Click, function(obj, context)
    if self.Btn_dzjsClick then
      self:Btn_dzjsClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_lqjl, UIEventType_Click, function(obj, context)
    if self.Btn_lqjlClick then
      self:Btn_lqjlClick()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_kqdz, UIEventType_Click, function(obj, context)
    if self.Btn_kqdzClick then
      self:Btn_kqdzClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_dh, UIEventType_Click, function(obj, context)
    if self.Btn_dhClick then
      self:Btn_dhClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_help, UIEventType_Click, function(obj, context)
    if self.Btn_helpClick then
      self:Btn_helpClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tab6, UIEventType_Click, function(obj, context)
    if self.Btn_tab6Click then
      self:Btn_tab6Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tab5, UIEventType_Click, function(obj, context)
    if self.Btn_tab5Click then
      self:Btn_tab5Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tab4, UIEventType_Click, function(obj, context)
    if self.Btn_tab4Click then
      self:Btn_tab4Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tab3, UIEventType_Click, function(obj, context)
    if self.Btn_tab3Click then
      self:Btn_tab3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tab2, UIEventType_Click, function(obj, context)
    if self.Btn_tab2Click then
      self:Btn_tab2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tab1, UIEventType_Click, function(obj, context)
    if self.Btn_tab1Click then
      self:Btn_tab1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tab0, UIEventType_Click, function(obj, context)
    if self.Btn_tab0Click then
      self:Btn_tab0Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_jlyl, UIEventType_Click, function(obj, context)
    if self.Btn_jlylClick then
      self:Btn_jlylClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_hdgl, UIEventType_Click, function(obj, context)
    if self.Btn_hdglClick then
      self:Btn_hdglClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_dz_pt, UIEventType_Click, function(obj, context)
    if self.Btn_dz_ptClick then
      self:Btn_dz_ptClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_dz_xj, UIEventType_Click, function(obj, context)
    if self.Btn_dz_xjClick then
      self:Btn_dz_xjClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_shop, UIEventType_Click, function(obj, context)
    if self.Btn_shopClick then
      self:Btn_shopClick(obj, context)
    end
  end)
end

function main_magicForgeActivityView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_dzjs = self.root:getChild("btn_dzjs")
  self.widgets.zp = self.root:getChild("m2_zp")
  self.widgets.btn_lqjl = self.root:getChild("btn_lqjl")
  self.widgets.btn_kqdz = self.root:getChild("btn_kqdz")
  self.widgets.btn_dh = self.root:getChild("btn_dh")
  self.widgets.btn_help = self.root:getChild("btn_help")
  self.widgets.btn_tab6 = self.root:getChild("btn_tab6")
  self.widgets.btn_tab5 = self.root:getChild("btn_tab5")
  self.widgets.btn_tab4 = self.root:getChild("btn_tab4")
  self.widgets.btn_tab3 = self.root:getChild("btn_tab3")
  self.widgets.btn_tab2 = self.root:getChild("btn_tab2")
  self.widgets.btn_tab1 = self.root:getChild("btn_tab1")
  self.widgets.btn_tab0 = self.root:getChild("btn_tab0")
  self.widgets.btn_jlyl = self.root:getChild("btn_jlyl")
  self.widgets.btn_hdgl = self.root:getChild("btn_hdgl")
  self.widgets.btn_dz_pt = self.root:getChild("btn_dz_pt")
  self.widgets.btn_dz_xj = self.root:getChild("btn_dz_xj")
  self.widgets.btn_shop = self.root:getChild("btn_shop")
  self.widgets.loader_model = self.root:getChild("loader_model")
  self.widgets.loader_icon = self.root:getChild("loader_icon")
  self.widgets.item_num = self.root:getChild("item_num")
  self.widgets.title_jhcg = self.root:getChild("title_jhcg")
  self.widgets.title_amount_dh = self.root:getChild("title_amount_dh")
  self.widgets.title_amount_coin = self.root:getChild("title_amount_coin")
  self.widgets.title = self.root:getChild("title")
end
