local MiniWorksTopicsAutoGen = Class("MiniWorksTopicsAutoGen", ClassList.MiniUICommonNodeClass)
local MiniWorksTopicsCtrl, MiniWorksTopicsModel, MiniWorksTopicsView = GetInst("MiniUIManager"):GetMVC("MiniWorksTopicsAutoGen")

function MiniWorksTopicsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MiniWorksTopicsAutoGen", {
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

function MiniWorksTopicsAutoGen:onShow()
  self.ctrl:Refresh()
end

function MiniWorksTopicsAutoGen:onHide()
  self.ctrl:Reset()
end

function MiniWorksTopicsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MiniWorksTopicsCtrl:RegisterUIEvents()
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

function MiniWorksTopicsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.returnBtn = self.root:getChildByPath("frame.m2_returnBtn")
  self.widgets.mapList = self.root:getChild("m2_mapList")
end
