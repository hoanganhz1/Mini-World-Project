local boat_festival_taskAutoGen = Class("boat_festival_taskAutoGen", ClassList.MiniUICommonNodeClass)
local boat_festival_taskCtrl, boat_festival_taskModel, boat_festival_taskView = GetInst("MiniUIManager"):GetMVC("boat_festival_taskAutoGen")

function boat_festival_taskAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("boat_festival_taskAutoGen", {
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

function boat_festival_taskAutoGen:onShow()
  self.ctrl:Refresh()
end

function boat_festival_taskAutoGen:onHide()
  self.ctrl:Reset()
end

function boat_festival_taskAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function boat_festival_taskCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_task, UIEventType_ClickItem, function(obj, context)
    if self.List_taskClickItem then
      self:List_taskClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_task, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_taskItemRenderer then
      self:List_taskItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_get_guie, UIEventType_Click, function(obj, context)
    if self.btn_get_guieClick then
      self:btn_get_guieClick(obj, context)
    end
  end)
end

function boat_festival_taskView:GetHandleNodes()
  self.widgets = {}
  self.widgets.list_task = self.root:getChild("list_task")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.guide = self.root:getChild("guide")
  self.widgets.item_task_guie = self.root:getChild("n58")
  self.widgets.btn_get_guie = self.root:getChildByPath("n58.btn_get")
end
