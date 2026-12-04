local NewMiniWorksDetailsAutoGen = Class("NewMiniWorksDetailsAutoGen", ClassList.MiniUICommonNodeClass)
local NewMiniWorksDetailsCtrl, NewMiniWorksDetailsModel, NewMiniWorksDetailsView = GetInst("MiniUIManager"):GetMVC("NewMiniWorksDetailsAutoGen")

function NewMiniWorksDetailsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NewMiniWorksDetailsAutoGen", {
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

function NewMiniWorksDetailsAutoGen:onShow()
  self.ctrl:Refresh()
end

function NewMiniWorksDetailsAutoGen:onHide()
  self.ctrl:Reset()
end

function NewMiniWorksDetailsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function NewMiniWorksDetailsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.returnBtn, UIEventType_Click, function(obj, context)
    if self.ReturnBtnClick then
      self:ReturnBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.choiceBtn, UIEventType_Click, function(obj, context)
    if self.ChoiceBtnClick then
      self:ChoiceBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.featuredBtn, UIEventType_Click, function(obj, context)
    if self.FeaturedBtnClick then
      self:FeaturedBtnClick(obj, context)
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

function NewMiniWorksDetailsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.returnBtn = self.root:getChild("btn_return")
  self.widgets.mapList = self.root:getChild("maplist")
  self.widgets.tabList = self.root:getChild("tablist")
end
