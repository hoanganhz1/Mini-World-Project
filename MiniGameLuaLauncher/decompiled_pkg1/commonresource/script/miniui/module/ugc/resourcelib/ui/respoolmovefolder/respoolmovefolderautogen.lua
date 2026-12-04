local ResPoolMoveFolderAutoGen = Class("ResPoolMoveFolderAutoGen", ClassList.MiniUICommonNodeClass)
local ResPoolMoveFolderCtrl, ResPoolMoveFolderModel, ResPoolMoveFolderView = GetInst("MiniUIManager"):GetMVC("ResPoolMoveFolderAutoGen")

function ResPoolMoveFolderAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ResPoolMoveFolderAutoGen", {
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

function ResPoolMoveFolderAutoGen:onShow()
  self.ctrl:Refresh()
end

function ResPoolMoveFolderAutoGen:onHide()
  self.ctrl:Reset()
end

function ResPoolMoveFolderAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ResPoolMoveFolderCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailClose, UIEventType_Click, function(obj, context)
    if self.DetailCloseClick then
      self:DetailCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailBtnCancle, UIEventType_Click, function(obj, context)
    if self.DetailBtnCancleClick then
      self:DetailBtnCancleClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailBtnQuary, UIEventType_Click, function(obj, context)
    if self.DetailBtnQuaryClick then
      self:DetailBtnQuaryClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailLeftList, UIEventType_ClickItem, function(obj, context)
    if self.DetailLeftListClickItem then
      self:DetailLeftListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.detailLeftList, "GList.itemRenderer", function(comp, idx, obj)
    if self.DetailLeftListItemRenderer then
      self:DetailLeftListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailRightList, UIEventType_ClickItem, function(obj, context)
    if self.DetailRightListClickItem then
      self:DetailRightListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.detailRightList, "GList.itemRenderer", function(comp, idx, obj)
    if self.DetailRightListItemRenderer then
      self:DetailRightListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailLibBtnsBtn1, UIEventType_Click, function(obj, context)
    if self.DetailLibBtnsBtn1Click then
      self:DetailLibBtnsBtn1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailLibBtnsBtn2, UIEventType_Click, function(obj, context)
    if self.DetailLibBtnsBtn2Click then
      self:DetailLibBtnsBtn2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailLibBtnsBtn3, UIEventType_Click, function(obj, context)
    if self.DetailLibBtnsBtn1Click then
      self:DetailLibBtnsBtn1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detailLibBtnsBtn4, UIEventType_Click, function(obj, context)
    if self.DetailLibBtnsBtn2Click then
      self:DetailLibBtnsBtn2Click(obj, context)
    end
  end)
end

function ResPoolMoveFolderView:GetHandleNodes()
  self.widgets = {}
  self.widgets.detailClose = self.root:getChildByPath("detail.close")
  self.widgets.detailBtnCancle = self.root:getChildByPath("detail.btnCancle")
  self.widgets.detailBtnQuary = self.root:getChildByPath("detail.btnQuary")
  self.widgets.detailLeftList = self.root:getChildByPath("detail.leftList")
  self.widgets.detailRightList = self.root:getChildByPath("detail.rightList")
  self.widgets.detailRightList:setVirtual()
  self.widgets.detailLibBtnsBtn1 = self.root:getChildByPath("detail.libBtns.btn1")
  self.widgets.detailLibBtnsBtn2 = self.root:getChildByPath("detail.libBtns.btn2")
  self.widgets.detailLibBtnsBtn3 = self.root:getChildByPath("detail.libBtns.btn3")
  self.widgets.detailLibBtnsBtn4 = self.root:getChildByPath("detail.libBtns.btn4")
end
