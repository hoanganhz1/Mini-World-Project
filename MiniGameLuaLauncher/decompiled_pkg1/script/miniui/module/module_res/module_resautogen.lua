local module_resAutoGen = Class("module_resAutoGen", ClassList.MiniUICommonNodeClass)
local module_resCtrl, module_resModel, module_resView = GetInst("MiniUIManager"):GetMVC("module_resAutoGen")

function module_resAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("module_resAutoGen", {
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

function module_resAutoGen:onShow()
  self.ctrl:Refresh()
end

function module_resAutoGen:onHide()
  self.ctrl:Reset()
end

function module_resAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function module_resCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frame3TitleBtn, UIEventType_Click, function(obj, context)
    if self.Frame3TitleBtnClick then
      self:Frame3TitleBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frame3TitleN16, UIEventType_Click, function(obj, context)
    if self.Frame3TitleN16Click then
      self:Frame3TitleN16Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.item_list, UIEventType_ClickItem, function(obj, context)
    if self.Item_listClickItem then
      self:Item_listClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.item_list, "GList.itemRenderer", function(comp, idx, obj)
    if self.Item_listItemRenderer then
      self:Item_listItemRenderer(comp, idx, obj)
    end
  end)
end

function module_resView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frame3TitleBtn = self.root:getChildByPath("frame3.title.btn")
  self.widgets.frame3TitleN16 = self.root:getChildByPath("frame3.title.n16")
  self.widgets.item_list = self.root:getChild("item_list")
end
