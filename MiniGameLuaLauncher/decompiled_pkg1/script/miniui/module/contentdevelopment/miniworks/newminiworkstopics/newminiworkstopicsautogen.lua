local NewMiniWorksTopicsAutoGen = Class("NewMiniWorksTopicsAutoGen", ClassList.MiniUICommonNodeClass)
local NewMiniWorksTopicsCtrl, NewMiniWorksTopicsModel, NewMiniWorksTopicsView = GetInst("MiniUIManager"):GetMVC("NewMiniWorksTopicsAutoGen")

function NewMiniWorksTopicsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NewMiniWorksTopicsAutoGen", {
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

function NewMiniWorksTopicsAutoGen:onShow()
  self.ctrl:Refresh()
end

function NewMiniWorksTopicsAutoGen:onHide()
  self.ctrl:Reset()
end

function NewMiniWorksTopicsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function NewMiniWorksTopicsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.returnBtn, UIEventType_Click, function(obj, context)
    if self.ReturnBtnClick then
      self:ReturnBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mapList, UIEventType_ClickItem, function(obj, context)
    if self.MapListClickItem then
      self:MapListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mapList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MapListItemRenderer then
      self:MapListItemRenderer(comp, idx, obj)
    end
  end)
end

function NewMiniWorksTopicsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.returnBtn = self.root:getChild("btn_return")
  self.widgets.mapList = self.root:getChild("map_list")
end
