local StoreFromCommentAutoGen = Class("StoreFromCommentAutoGen", ClassList.MiniUICommonNodeClass)
local StoreFromCommentCtrl, StoreFromCommentModel, StoreFromCommentView = GetInst("MiniUIManager"):GetMVC("StoreFromCommentAutoGen")

function StoreFromCommentAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("StoreFromCommentAutoGen", {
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

function StoreFromCommentAutoGen:onShow()
  self.ctrl:Refresh()
end

function StoreFromCommentAutoGen:onHide()
  self.ctrl:Reset()
end

function StoreFromCommentAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function StoreFromCommentCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.storeLabels, UIEventType_ClickItem, function(obj, context)
    if self.StoreLabelsClickItem then
      self:StoreLabelsClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.storeLabels, "GList.itemRenderer", function(comp, idx, obj)
    if self.StoreLabelsItemRenderer then
      self:StoreLabelsItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.addbutton, UIEventType_Click, function(obj, context)
    if self.AddbuttonClick then
      self:AddbuttonClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.storesStorelist, UIEventType_ClickItem, function(obj, context)
    if self.StoresStorelistClickItem then
      self:StoresStorelistClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.storesStorelist, "GList.itemRenderer", function(comp, idx, obj)
    if self.StoresStorelistItemRenderer then
      self:StoresStorelistItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.storesAddButton, UIEventType_Click, function(obj, context)
    if self.StoresAddButtonClick then
      self:StoresAddButtonClick(obj, context)
    end
  end)
end

function StoreFromCommentView:GetHandleNodes()
  self.widgets = {}
  self.widgets.storeLabels = self.root:getChild("m2_storeLabels")
  self.widgets.addbutton = self.root:getChild("m2_Addbutton")
  self.widgets.storesStorelist = self.root:getChildByPath("m2_stores.storelist")
  self.widgets.storesAddButton = self.root:getChildByPath("m2_stores.AddButton")
  self.widgets.stores = self.root:getChild("m2_stores")
end
