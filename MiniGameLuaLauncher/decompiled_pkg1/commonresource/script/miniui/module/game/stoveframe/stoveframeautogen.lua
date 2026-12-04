local StoveFrameAutoGen = Class("StoveFrameAutoGen", ClassList.MiniUICommonNodeClass)
local StoveFrameCtrl, StoveFrameModel, StoveFrameView = GetInst("MiniUIManager"):GetMVC("StoveFrameAutoGen")

function StoveFrameAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("StoveFrameAutoGen", {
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

function StoveFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function StoveFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function StoveFrameAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function StoveFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_mask, UIEventType_Click, function(obj, context)
    if self.Btn_maskClick then
      self:Btn_maskClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.gp_HeadBtn_close, UIEventType_Click, function(obj, context)
    if self.Gp_HeadBtn_closeClick then
      self:Gp_HeadBtn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_Creat, UIEventType_Click, function(obj, context)
    if self.Btn_CreatClick then
      self:Btn_CreatClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.upframeList_UpList, UIEventType_ClickItem, function(obj, context)
    if self.UpframeList_UpListClickItem then
      self:UpframeList_UpListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.upframeList_UpList, "GList.itemRenderer", function(comp, idx, obj)
    if self.UpframeList_UpListItemRenderer then
      self:UpframeList_UpListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.numLess, UIEventType_Click, function(obj, context)
    if self.NumLessClick then
      self:NumLessClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.numMax, UIEventType_Click, function(obj, context)
    if self.NumMaxClick then
      self:NumMaxClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.numMore, UIEventType_Click, function(obj, context)
    if self.NumMoreClick then
      self:NumMoreClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.potItem, UIEventType_Click, function(obj, context)
    if self.PotItemClick then
      self:PotItemClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.furnace, UIEventType_Click, function(obj, context)
    if self.FurnaceClick then
      self:FurnaceClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.craftList, UIEventType_ClickItem, function(obj, context)
    if self.CraftListClickItem then
      self:CraftListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.craftList, "GList.itemRenderer", function(comp, idx, obj)
    if self.CraftListItemRenderer then
      self:CraftListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.leftfurnaceList, UIEventType_ClickItem, function(obj, context)
    if self.LeftfurnaceListClickItem then
      self:LeftfurnaceListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.leftfurnaceList, "GList.itemRenderer", function(comp, idx, obj)
    if self.LeftfurnaceListItemRenderer then
      self:LeftfurnaceListItemRenderer(comp, idx, obj)
    end
  end)
end

function StoveFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.c1 = self.root:getController("m2_c1")
  self.widgets.btctrl = self.root:getController("m2_btctrl")
  self.widgets.btn_mask = self.root:getChild("btn_mask")
  self.widgets.gp_HeadBtn_close = self.root:getChildByPath("gp_Head.btn_close")
  self.widgets.title = self.root:getChildByPath("gp_Head.m2_title")
  self.widgets.btn_Creat = self.root:getChild("btn_Creat")
  self.widgets.upframeList_UpList = self.root:getChildByPath("m1_upframe.m1_list_UpList")
  self.widgets.upframe = self.root:getChild("m1_upframe")
  self.widgets.numLess = self.root:getChildByPath("m1_Num.m1_less")
  self.widgets.numMax = self.root:getChildByPath("m1_Num.m1_max")
  self.widgets.numMore = self.root:getChildByPath("m1_Num.m1_more")
  self.widgets.numInputtext = self.root:getChildByPath("m1_Num.m1_inputtext")
  self.widgets.num = self.root:getChild("m1_Num")
  self.widgets.potItem = self.root:getChildByPath("Pot.m1_item")
  self.widgets.furnace = self.root:getChildByPath("Pot.m2_Furnace")
  self.widgets.craftTitle = self.root:getChildByPath("m1_craft.m1_title")
  self.widgets.craftList = self.root:getChildByPath("m1_craft.list")
  self.widgets.craft = self.root:getChild("m1_craft")
  self.widgets.leftfurnaceTitle = self.root:getChildByPath("m1_leftfurnace.m1_title")
  self.widgets.leftfurnaceList = self.root:getChildByPath("m1_leftfurnace.m1_List")
  self.widgets.leftfurnace = self.root:getChild("m1_leftfurnace")
end
