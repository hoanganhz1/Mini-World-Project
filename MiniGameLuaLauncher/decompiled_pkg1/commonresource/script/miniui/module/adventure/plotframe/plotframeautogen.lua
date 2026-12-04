local plotFrameAutoGen = Class("plotFrameAutoGen", ClassList.MiniUICommonNodeClass)
local plotFrameCtrl, plotFrameModel, plotFrameView = GetInst("MiniUIManager"):GetMVC("plotFrameAutoGen")

function newUpdatePlotFrame(title, content)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/adventure"
  })
  GetInst("MiniUIManager"):OpenUI("plotFrame", "miniui/miniworld/adventure", "plotFrameAutoGen", {Title = title, Content = content})
end

function plotFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("plotFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl.title = param.Title or ""
    self.ctrl.content = param.Content or ""
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
    self.ctrl:initView()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function plotFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function plotFrameCtrl:initView()
  if self.title == "" or self.content == "" then
    return
  end
  self.view.widgets.text_title:setText(GenerateUBBStr(GetS(self.title)))
  self.view.widgets.text_up:setText(GenerateUBBStr(GetS(self.content)))
end

function plotFrameAutoGen:onHide()
  self.ctrl:onClose()
  self.ctrl:Reset()
end

function plotFrameCtrl:onClose()
  GetInst("MiniUIManager"):CloseUI("plotFrameAutoGen")
end

function plotFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function plotFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    self:onClose()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close_big, UIEventType_Click, function(obj, context)
    self:onClose()
  end)
end

function plotFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_close_big = self.root:getChild("btn_close_big")
  self.widgets.text_title = self.root:getChild("text_title")
  self.widgets.text_up = self.root:getChild("text_up")
end
