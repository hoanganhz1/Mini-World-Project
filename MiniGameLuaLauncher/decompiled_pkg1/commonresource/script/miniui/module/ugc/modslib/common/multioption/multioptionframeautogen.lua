local MultiOptionFrameAutoGen = ClassEx("MultiOptionFrameAutoGen", ClassList.MiniUICommonNodeClass)
local MultiOptionFrameCtrl, MultiOptionFrameModel, MultiOptionFrameView = GetInst("MiniUIManager"):GetMVC("MultiOptionFrameAutoGen")

function MultiOptionFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MultiOptionFrameAutoGen", {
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

function MultiOptionFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function MultiOptionFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function MultiOptionFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MultiOptionFrameAutoGen:onAccelKey_Escape()
  self.ctrl:CloseBtnClicked()
end

function MultiOptionFrameCtrl:RegisterUIEvents()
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
  self.view.widgets.okBtn:addEventListener(UIEventType_Click, function(context)
    if self.OkBtnClicked then
      self:OkBtnClicked()
    end
  end)
end

function MultiOptionFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mask = self.root:getChild("mask")
  self.widgets.main = self.root:getChild("main")
  local main = self.widgets.main
  self.widgets.titleNode = main:getChild("titleNode")
  self.widgets.title = self.widgets.titleNode:getChild("title")
  self.widgets.closeBtn = self.widgets.titleNode:getChild("closeBtn")
  self.widgets.desc = main:getChild("desc")
  self.widgets.list = main:getChild("list")
  self.widgets.okBtn = main:getChild("okBtn")
end
