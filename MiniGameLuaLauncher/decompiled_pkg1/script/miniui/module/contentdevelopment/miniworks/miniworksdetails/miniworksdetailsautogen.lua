local MiniWorksDetailsAutoGen = Class("MiniWorksDetailsAutoGen", ClassList.MiniUICommonNodeClass)
local MiniWorksDetailsCtrl, MiniWorksDetailsModel, MiniWorksDetailsView = GetInst("MiniUIManager"):GetMVC("MiniWorksDetailsAutoGen")

function MiniWorksDetailsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MiniWorksDetailsAutoGen", {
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

function MiniWorksDetailsAutoGen:onShow()
  self.ctrl:Refresh()
end

function MiniWorksDetailsAutoGen:onHide()
  self.ctrl:Reset()
end

function MiniWorksDetailsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MiniWorksDetailsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.returnBtn, UIEventType_Click, function(obj, context)
    if self.ReturnBtnClick then
      self:ReturnBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tabList, UIEventType_ClickItem, function(obj, context)
    if self.TabListClickItem then
      self:TabListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tabList, "GList.itemRenderer", function(comp, idx, obj)
    if self.TabListItemRenderer then
      self:TabListItemRenderer(comp, idx, obj)
    end
  end)
end

function MiniWorksDetailsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.returnBtn = self.root:getChildByPath("frame.m2_returnBtn")
  self.widgets.tabList = self.root:getChild("m2_tabList")
end
