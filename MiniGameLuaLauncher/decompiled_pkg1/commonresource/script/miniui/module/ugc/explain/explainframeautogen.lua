local ExplainFrameAutoGen = ClassEx("ExplainFrameAutoGen", ClassList.MiniUICommonNodeClass)
local ExplainFrameCtrl, ExplainFrameModel, ExplainFrameView = GetInst("MiniUIManager"):GetMVC("ExplainFrameAutoGen")

function ExplainFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ExplainFrameAutoGen", {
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

function ExplainFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function ExplainFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function ExplainFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ExplainFrameAutoGen:onAccelKey_Escape()
  self.ctrl:CloseBtnClicked()
end

function ExplainFrameCtrl:RegisterUIEvents()
  self.view.widgets.closeBtn:addEventListener(UIEventType_Click, function(context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
end

function ExplainFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mask = self.root:getChild("mask")
  self.widgets.main = self.root:getChild("main")
  local main = self.widgets.main
  self.widgets.titleNode = main:getChild("titleNode")
  self.widgets.title = self.widgets.titleNode:getChild("title")
  self.widgets.closeBtn = self.widgets.titleNode:getChild("btn")
  self.widgets.titleNode = main:getChild("titleNode")
  self.widgets.contentNode = main:getChild("contentNode")
  self.widgets.content = self.widgets.contentNode:getChild("txt")
end
