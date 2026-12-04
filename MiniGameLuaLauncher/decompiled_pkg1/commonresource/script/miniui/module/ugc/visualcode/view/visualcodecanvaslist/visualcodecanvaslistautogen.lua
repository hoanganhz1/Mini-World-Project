local VisualCodeCanvasListAutoGen = Class("VisualCodeCanvasListAutoGen", ClassList.MiniUICommonNodeClass)
local VisualCodeCanvasListCtrl, VisualCodeCanvasListModel, VisualCodeCanvasListView = GetInst("MiniUIManager"):GetMVC("VisualCodeCanvasListAutoGen")

function VisualCodeCanvasListAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VisualCodeCanvasListAutoGen", {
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

function VisualCodeCanvasListAutoGen:onShow()
  self.ctrl:Refresh()
end

function VisualCodeCanvasListAutoGen:onHide()
  self.ctrl:Reset()
end

function VisualCodeCanvasListAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VisualCodeCanvasListCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.canvasList, UIEventType_ClickItem, function(obj, context)
    if self.CanvasListClickItem then
      self:CanvasListClickItem(obj, context)
    end
  end)
  FuiRegCallBack(self.view.widgets.canvasList, "GList.itemRenderer", function(comp, idx, obj)
    if self.CanvasListItemRenderer then
      self:CanvasListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.backBtn, UIEventType_Click, function(obj, context)
    if self.BackClick then
      self:BackClick(obj, context)
    end
  end)
end

function VisualCodeCanvasListView:GetHandleNodes()
  self.widgets = {}
  self.widgets.canvasList = self.root:getChild("canvasList")
  self.widgets.backBtn = self.root:getChild("backBtn")
end
