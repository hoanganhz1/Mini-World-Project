local CookbookAutoGen = Class("CookbookAutoGen", ClassList.MiniUICommonNodeClass)
local CookbookCtrl, CookbookModel, CookbookView = GetInst("MiniUIManager"):GetMVC("CookbookAutoGen")

function CookbookAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CookbookAutoGen", {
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

function CookbookAutoGen:onShow()
  self.ctrl:Refresh()
end

function CookbookAutoGen:onHide()
  self.ctrl:Reset()
end

function CookbookAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CookbookCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fromGp_HeadBtn_close, UIEventType_Click, function(obj, context)
    if self.FromGp_HeadBtn_closeClick then
      self:FromGp_HeadBtn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fromRightinfoInfoicon, UIEventType_Click, function(obj, context)
    if self.FromRightinfoInfoiconClick then
      self:FromRightinfoInfoiconClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fromRightinfoCompositionItem1, UIEventType_Click, function(obj, context)
    if self.FromRightinfoCompositionItem1Click then
      self:FromRightinfoCompositionItem1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fromRightinfoCompositionItem2, UIEventType_Click, function(obj, context)
    if self.FromRightinfoCompositionItem2Click then
      self:FromRightinfoCompositionItem2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fromRightinfoCompositionItem3, UIEventType_Click, function(obj, context)
    if self.FromRightinfoCompositionItem3Click then
      self:FromRightinfoCompositionItem3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fromRightinfoCompositionItem4, UIEventType_Click, function(obj, context)
    if self.FromRightinfoCompositionItem4Click then
      self:FromRightinfoCompositionItem4Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fromToptab, UIEventType_ClickItem, function(obj, context)
    if self.FromToptabClickItem then
      self:FromToptabClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.fromToptab, "GList.itemRenderer", function(comp, idx, obj)
    if self.FromToptabItemRenderer then
      self:FromToptabItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fromCookbook, UIEventType_ClickItem, function(obj, context)
    if self.FromCookbookClickItem then
      self:FromCookbookClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.fromCookbook, "GList.itemRenderer", function(comp, idx, obj)
    if self.FromCookbookItemRenderer then
      self:FromCookbookItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fromFoodN5, UIEventType_ClickItem, function(obj, context)
    if self.FromFoodN5ClickItem then
      self:FromFoodN5ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.fromFoodN5, "GList.itemRenderer", function(comp, idx, obj)
    if self.FromFoodN5ItemRenderer then
      self:FromFoodN5ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_empty, UIEventType_Click, function(obj, context)
    if self.Btn_emptyClick then
      self:Btn_emptyClick(obj, context)
    end
  end)
end

function CookbookView:GetHandleNodes()
  self.widgets = {}
  self.widgets.fromGp_HeadBtn_close = self.root:getChildByPath("from.gp_Head.btn_close")
  self.widgets.fromRightinfoInfoicon = self.root:getChildByPath("from.rightinfo.infoicon")
  self.widgets.fromRightinfoName = self.root:getChildByPath("from.rightinfo.m1_name")
  self.widgets.fromRightinfoInfo = self.root:getChildByPath("from.rightinfo.m1_info")
  self.widgets.fromRightinfoAttribute = self.root:getChildByPath("from.rightinfo.m1_attribute")
  self.widgets.fromRightinfoAtitle = self.root:getChildByPath("from.rightinfo.m1_atitle")
  self.widgets.fromRightinfoCompositionItem1 = self.root:getChildByPath("from.rightinfo.composition.m1_item1")
  self.widgets.fromRightinfoCompositionItem2 = self.root:getChildByPath("from.rightinfo.composition.m1_item2")
  self.widgets.fromRightinfoCompositionItem3 = self.root:getChildByPath("from.rightinfo.composition.m1_item3")
  self.widgets.fromRightinfoCompositionItem4 = self.root:getChildByPath("from.rightinfo.composition.m1_item4")
  self.widgets.fromToptab = self.root:getChildByPath("from.m1_toptab")
  self.widgets.fromCookbook = self.root:getChildByPath("from.m1_cookbook")
  self.widgets.fromFoodN5 = self.root:getChildByPath("from.food.n5")
  self.widgets.btn_empty = self.root:getChildByPath("from.btn_empty")
end

return CookbookAutoGen
