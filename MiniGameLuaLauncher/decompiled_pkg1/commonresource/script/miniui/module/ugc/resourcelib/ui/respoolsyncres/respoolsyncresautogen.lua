local ResPoolSyncResAutoGen = Class("ResPoolSyncResAutoGen", ClassList.MiniUICommonNodeClass)
local ResPoolSyncResCtrl, ResPoolSyncResModel, ResPoolSyncResView = GetInst("MiniUIManager"):GetMVC("ResPoolSyncResAutoGen")

function ResPoolSyncResAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ResPoolSyncResAutoGen", {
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

function ResPoolSyncResAutoGen:onShow()
  self.ctrl:Refresh()
end

function ResPoolSyncResAutoGen:onHide()
  self.ctrl:Reset()
end

function ResPoolSyncResAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ResPoolSyncResCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailClose, UIEventType_Click, function(obj, context)
    if self.DetailCloseClick then
      self:DetailCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.detailList, "GList.itemRenderer", function(comp, idx, obj)
    if self.DetailListItemRenderer then
      self:DetailListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.detailList, "GList.itemProvider", function(comp, index)
    return self:DetailListItemProvider(comp, index)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailBottomBtnOne, UIEventType_Click, function(obj, context)
    if self.DetailBottomBtnOneClick then
      self:DetailBottomBtnOneClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailBottomBtnTwo, UIEventType_Click, function(obj, context)
    if self.DetailBottomBtnTwoClick then
      self:DetailBottomBtnTwoClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailBottomBtnThree, UIEventType_Click, function(obj, context)
    if self.DetailBottomBtnThreeClick then
      self:DetailBottomBtnThreeClick(obj, context)
    end
  end)
end

function ResPoolSyncResView:GetHandleNodes()
  self.widgets = {}
  self.widgets.detailClose = self.root:getChildByPath("detail.close")
  self.widgets.detailList = self.root:getChildByPath("detail.list")
  self.widgets.detailBottomBtnOne = self.root:getChildByPath("detail.bottom.btnOne")
  self.widgets.detailBottomBtnTwo = self.root:getChildByPath("detail.bottom.btnTwo")
  self.widgets.detailBottomBtnThree = self.root:getChildByPath("detail.bottom.btnThree")
end
