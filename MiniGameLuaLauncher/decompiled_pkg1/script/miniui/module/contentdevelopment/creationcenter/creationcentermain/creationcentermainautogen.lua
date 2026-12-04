local CreationCenterMainAutoGen = Class("CreationCenterMainAutoGen", ClassList.MiniUICommonNodeClass)
local CreationCenterMainCtrl, CreationCenterMainModel, CreationCenterMainView = GetInst("MiniUIManager"):GetMVC("CreationCenterMainAutoGen")

function CreationCenterMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreationCenterMainAutoGen", {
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

function CreationCenterMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreationCenterMainAutoGen:onHide()
  self.ctrl:Reset()
end

function CreationCenterMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreationCenterMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tablist, UIEventType_ClickItem, function(obj, context)
    if self.TablistClickItem then
      self:TablistClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tablist, "GList.itemRenderer", function(comp, idx, obj)
    if self.TablistItemRenderer then
      self:TablistItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.beanBtn, UIEventType_Click, function(obj, context)
    if self.BeanBtnClick then
      self:BeanBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.coinBtn, UIEventType_Click, function(obj, context)
    if self.CoinBtnClick then
      self:CoinBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.returnBtn, UIEventType_Click, function(obj, context)
    if self.ReturnBtnClick then
      self:ReturnBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.communityBtn, UIEventType_Click, function(obj, context)
    if self.CommunityBtnClick then
      self:CommunityBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.collegeBtn, UIEventType_Click, function(obj, context)
    if self.CollegeBtnClick then
      self:CollegeBtnClick(obj, context)
    end
  end)
end

function CreationCenterMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.shopController = self.root:getController("m2_shopController")
  self.widgets.tablist = self.root:getChild("tablist")
  self.widgets.beanNumLbl = self.root:getChild("m2_beanNumLbl")
  self.widgets.beanBtn = self.root:getChild("m2_beanBtn")
  self.widgets.coinNumLbl = self.root:getChild("m2_coinNumLbl")
  self.widgets.coinBtn = self.root:getChild("m2_coinBtn")
  self.widgets.returnBtn = self.root:getChild("m2_returnBtn")
  self.widgets.communityBtn = self.root:getChild("m2_communityBtn")
  self.widgets.collegeBtn = self.root:getChild("m2_collegeBtn")
end
