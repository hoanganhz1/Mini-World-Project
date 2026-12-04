local TaskHelpAutoGen = Class("TaskHelpAutoGen", ClassList.MiniUICommonNodeClass)
local TaskHelpCtrl, TaskHelpModel, TaskHelpView = GetInst("MiniUIManager"):GetMVC("TaskHelpAutoGen")

function TaskHelpAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TaskHelpAutoGen", {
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

function TaskHelpAutoGen:onShow()
  self.ctrl:Refresh()
end

function TaskHelpAutoGen:onHide()
  self.ctrl:Reset()
end

function TaskHelpAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TaskHelpCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n48, UIEventType_ClickItem, function(obj, context)
    if self.N48ClickItem then
      self:N48ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.n48, "GList.itemRenderer", function(comp, idx, obj)
    if self.N48ItemRenderer then
      self:N48ItemRenderer(comp, idx, obj)
    end
  end)
end

function TaskHelpView:GetHandleNodes()
  self.widgets = {}
  self.widgets.modController = self.root:getController("m2_modController")
  self.widgets.closeBtn = self.root:getChildByPath("frame.m2_closeBtn")
  self.widgets.n48 = self.root:getChild("n48")
end
