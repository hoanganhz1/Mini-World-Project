local SelectorTempFrameAutoGen = ClassEx("SelectorTempFrameAutoGen", ClassList.MiniUICommonNodeClass)
local SelectorTempFrameCtrl, SelectorTempFrameModel, SelectorTempFrameView = GetInst("MiniUIManager"):GetMVC("SelectorTempFrameAutoGen")

function SelectorTempFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SelectorTempFrameAutoGen", {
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
  self.enableEscapeClose = true
end

function SelectorTempFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function SelectorTempFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function SelectorTempFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SelectorTempFrameAutoGen:onAccelKey_Escape()
  self.ctrl:CloseBtnClicked()
end

function SelectorTempFrameCtrl:RegisterUIEvents()
  self.view.widgets.closeBtn:addEventListener(UIEventType_Click, function(context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
  self.view.widgets.okBtn:addEventListener(UIEventType_Click, function(context)
    if self.OKBtnClicked then
      self:OKBtnClicked()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.itemList, "GList.itemRenderer", function(comp, idx, obj)
    if self.view.ListItemRenderer then
      self.view:ListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.itemList:addEventListener(UIEventType_ClickItem, function(context)
    if self.ItemListClickItem then
      self:ItemListClickItem(context)
    end
  end)
  self.view.widgets.itemList:addEventListener(UIEventType_RightClickItem, function(context)
    if self.ItemListClickItem then
      self:ItemListClickItem(context)
    end
  end)
end

function SelectorTempFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mask = self.root:getChild("mask")
  self.widgets.main = self.root:getChild("main")
  local main = self.widgets.main
  self.widgets.titleNode = main:getChild("titleNode")
  self.widgets.titleTxt = self.widgets.titleNode:getChild("title")
  self.widgets.closeBtn = self.widgets.titleNode:getChild("btn")
  self.widgets.itemList = main:getChild("itemList")
  self.widgets.okBtn = main:getChild("okBtn")
end
