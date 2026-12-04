local CreatorInterestsAutoGen = Class("CreatorInterestsAutoGen", ClassList.MiniUICommonNodeClass)
local CreatorInterestsCtrl, CreatorInterestsModel, CreatorInterestsView = GetInst("MiniUIManager"):GetMVC("CreatorInterestsAutoGen")

function CreatorInterestsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreatorInterestsAutoGen", {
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

function CreatorInterestsAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreatorInterestsAutoGen:onHide()
  self.ctrl:Reset()
end

function CreatorInterestsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreatorInterestsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.returnBtn, UIEventType_Click, function(obj, context)
    if self.ReturnBtnClick then
      self:ReturnBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.toplist, UIEventType_ClickItem, function(obj, context)
    if self.ToplistClickItem then
      self:ToplistClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.toplist, "GList.itemRenderer", function(comp, idx, obj)
    if self.ToplistItemRenderer then
      self:ToplistItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_reward, UIEventType_ClickItem, function(obj, context)
    if self.List_rewardClickItem then
      self:List_rewardClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_reward, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_rewardItemRenderer then
      self:List_rewardItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_create, UIEventType_ClickItem, function(obj, context)
    if self.List_createClickItem then
      self:List_createClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_create, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_createItemRenderer then
      self:List_createItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_btnTab1, UIEventType_Click, function(obj, context)
    if self.M_btnTab1Click then
      self:M_btnTab1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_btnTab0, UIEventType_Click, function(obj, context)
    if self.M_btnTab0Click then
      self:M_btnTab0Click(obj, context)
    end
  end)
end

function CreatorInterestsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.returnBtn = self.root:getChild("m2_returnBtn")
  self.widgets.toplist = self.root:getChild("m2_toplist")
  self.widgets.list_reward = self.root:getChild("list_reward")
  self.widgets.list_create = self.root:getChild("list_create")
  self.widgets.m_btnTab1 = self.root:getChild("m_btnTab1")
  self.widgets.m_btnTab0 = self.root:getChild("m_btnTab0")
end
