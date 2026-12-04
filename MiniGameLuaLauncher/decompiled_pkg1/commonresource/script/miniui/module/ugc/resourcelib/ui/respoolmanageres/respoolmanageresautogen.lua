local ResPoolManageResAutoGen = Class("ResPoolManageResAutoGen", ClassList.MiniUICommonNodeClass)
local ResPoolManageResCtrl, ResPoolManageResModel, ResPoolManageResView = GetInst("MiniUIManager"):GetMVC("ResPoolManageResAutoGen")

function ResPoolManageResAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ResPoolManageResAutoGen", {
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

function ResPoolManageResAutoGen:onShow()
  self.ctrl:Refresh()
end

function ResPoolManageResAutoGen:onHide()
  self.ctrl:Reset()
end

function ResPoolManageResAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ResPoolManageResCtrl:RegisterUIEvents()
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailBottomCheckBtn, UIEventType_Click, function(obj, context)
    if self.DetailBottomCheckBtnClick then
      self:DetailBottomCheckBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailBottomBtnOK, UIEventType_Click, function(obj, context)
    if self.DetailBottomBtnOKClick then
      self:DetailBottomBtnOKClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailBottomBtnCancel, UIEventType_Click, function(obj, context)
    if self.DetailBottomBtnCancelClick then
      self:DetailBottomBtnCancelClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailRuleBtn, UIEventType_Click, function(obj, context)
    if self.DetailRuleBtnClick then
      self:DetailRuleBtnClick(obj, context)
    end
  end)
end

function ResPoolManageResView:GetHandleNodes()
  self.widgets = {}
  self.widgets.detailClose = self.root:getChildByPath("detail.close")
  self.widgets.detailList = self.root:getChildByPath("detail.list")
  self.widgets.detailBottomCheckBtn = self.root:getChildByPath("detail.Bottom.checkBtn")
  self.widgets.detailBottomBtnOK = self.root:getChildByPath("detail.Bottom.btnOK")
  self.widgets.detailBottomBtnCancel = self.root:getChildByPath("detail.Bottom.btnCancel")
  self.widgets.detailRuleBtn = self.root:getChildByPath("detail.Bottom.rule")
end
