local activity_douluo_teamAutoGen = Class("activity_douluo_teamAutoGen", ClassList.MiniUICommonNodeClass)
local activity_douluo_teamCtrl, activity_douluo_teamModel, activity_douluo_teamView = GetInst("MiniUIManager"):GetMVC("activity_douluo_teamAutoGen")

function activity_douluo_teamAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_douluo_teamAutoGen", {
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

function activity_douluo_teamAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_douluo_teamAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_douluo_teamAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_douluo_teamCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tab_h01, UIEventType_Click, function(obj, context)
    if self.Btn_tab_h01Click then
      self:Btn_tab_h01Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tab_h02, UIEventType_Click, function(obj, context)
    if self.Btn_tab_h02Click then
      self:Btn_tab_h02Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_friends, UIEventType_ClickItem, function(obj, context)
    if self.List_friendsClickItem then
      self:List_friendsClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_friends, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_friendsItemRenderer then
      self:List_friendsItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_friends, UIEventType_PullDownRelease, function(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_friends, UIEventType_PullUpRelease, function(obj, context)
    self:PullUpFrientListData()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_pull, UIEventType_Click, function(obj, context)
    if self.Btn_pullClick then
      self:Btn_pullClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.comp_mask, UIEventType_Click, function(obj, context)
    if self.Btn_pullClick then
      self:Btn_pullClick(obj, context)
    end
  end)
end

function activity_douluo_teamView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_tab_h01 = self.root:getChild("btn_tab_h01")
  self.widgets.btn_tab_h02 = self.root:getChild("btn_tab_h02")
  self.widgets.list_friends = self.root:getChild("list_friends")
  self.widgets.btn_pull = self.root:getChild("btn_pull")
  self.widgets.comp_mask = self.root:getChild("comp_mask")
  self.widgets.ctrlC1 = self.root:getController("c1")
  self.widgets.image_title = self.root:getChild("image_title")
end
