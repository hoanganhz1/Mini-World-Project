local main_blueprintAutoGen = Class("main_blueprintAutoGen", ClassList.MiniUICommonNodeClass)
local main_blueprintCtrl, main_blueprintModel, main_blueprintView = GetInst("MiniUIManager"):GetMVC("main_blueprintAutoGen")

function main_blueprintAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_blueprintAutoGen", {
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

function main_blueprintAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_blueprintAutoGen:onHide()
  self.ctrl:Reset()
end

function main_blueprintAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_blueprintCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_top, UIEventType_ClickItem, function(obj, context)
    if self.List_topClickItem then
      self:List_topClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_top, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_topItemRenderer then
      self:List_topItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sheet_item1, UIEventType_Click, function(obj, context)
    self:BlueprintItemOnClick(BLUEPRINT_START_INDEX)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sheet_item2, UIEventType_Click, function(obj, context)
    self:BlueprintItemOnClick(BLUEPRINT_START_INDEX + 1)
  end)
end

function main_blueprintView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.list_top = self.root:getChild("list_top")
  self.widgets.btn_make = self.root:getChild("btn_make")
  self.widgets.text_input = self.root:getChildByPath("ilb_name.ilb_text")
  self.widgets.sheet_item1 = self.root:getChild("sheet_item1")
  self.widgets.sheet_item2 = self.root:getChild("sheet_item2")
end
