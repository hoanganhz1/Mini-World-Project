local SkinMainAutoGen = Class("SkinMainAutoGen", ClassList.MiniUICommonNodeClass)
local SkinMainCtrl, SkinMainModel, SkinMainView = GetInst("MiniUIManager"):GetMVC("SkinMainAutoGen")

function SkinMainAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SkinMainAutoGen", {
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

function SkinMainAutoGen:onShow(param)
  if param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.ctrl:Refresh()
end

function SkinMainAutoGen:onHide()
  self.ctrl:Reset()
end

function SkinMainAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SkinMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listview_propType, UIEventType_ClickItem, function(obj, context)
    if self.Panel_propListview_propTypeClickItem then
      self:Panel_propListview_propTypeClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listview_propType, "GList.itemRenderer", function(comp, idx, obj)
    if self.propTypeItemRenderer then
      self:propTypeItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listview_props, UIEventType_ClickItem, function(obj, context)
    if self.ListViewClickItem then
      self:ListViewClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listview_props, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListViewItemRenderer then
      self:ListViewItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.addButton, UIEventType_Click, function(obj, context)
    if self.AddButtonClick then
      self:AddButtonClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tab_skin, UIEventType_Click, function(obj, context)
    if self.TabStashSkinClick then
      self:TabStashSkinClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tab_item, UIEventType_Click, function(obj, context)
    if self.TabStashItemClick then
      self:TabStashItemClick(obj, context)
    end
  end)
end

function SkinMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.listview_propType = self.root:getChildByPath("panel_prop.listview_propType")
  self.widgets.listview_props = self.root:getChildByPath("panel_prop.listview_props.ListView")
  self.widgets.addButton = self.root:getChildByPath("panel_prop.listview_props.AddButton")
  self.widgets.tab_skin = self.root:getChildByPath("panel_prop.tab_skin")
  self.widgets.tab_item = self.root:getChildByPath("panel_prop.tab_item")
end
