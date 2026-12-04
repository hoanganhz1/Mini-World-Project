local OptionFrameAutoGen = ClassEx("OptionFrameAutoGen", ClassList.MiniUICommonNodeClass)
local OptionFrameCtrl, OptionFrameModel, OptionFrameView = GetInst("MiniUIManager"):GetMVC("OptionFrameAutoGen")

function OptionFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("OptionFrameAutoGen", {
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

function OptionFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function OptionFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function OptionFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function OptionFrameAutoGen:onAccelKey_Escape()
  self.ctrl:CloseBtnClicked()
end

function OptionFrameCtrl:RegisterUIEvents()
  self.view.widgets.closeBtn:addEventListener(UIEventType_Click, function(context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.view.ListItemRenderer then
      self.view:ListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.list:addEventListener(UIEventType_ClickItem, function(context)
    if self.OptionBtnClicked then
      self:OptionBtnClicked(context)
    end
  end)
  self.view.widgets.list:addEventListener(UIEventType_RightClickItem, function(context)
    if self.OptionBtnClicked then
      self:OptionBtnClicked(context)
    end
  end)
end

function OptionFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mask = self.root:getChild("mask")
  self.widgets.main = self.root:getChild("main")
  local main = self.widgets.main
  self.mainController = main:getController("c1")
  self.widgets.titleNode = main:getChild("titleNode")
  self.widgets.title = self.widgets.titleNode:getChild("title")
  self.widgets.closeBtn = self.widgets.titleNode:getChild("closeBtn")
  self.widgets.desc = main:getChild("desc")
  self.widgets.list = main:getChild("list")
end
