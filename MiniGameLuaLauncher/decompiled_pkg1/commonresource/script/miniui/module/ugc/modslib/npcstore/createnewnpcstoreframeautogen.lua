local CreateNewNPCStoreFrameAutoGen = ClassEx("CreateNewNPCStoreFrameAutoGen", ClassList.MiniUICommonNodeClass)
local CreateNewNPCStoreFrameCtrl, CreateNewNPCStoreFrameModel, CreateNewNPCStoreFrameView = GetInst("MiniUIManager"):GetMVC("CreateNewNPCStoreFrameAutoGen")

function CreateNewNPCStoreFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateNewNPCStoreFrameAutoGen", {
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

function CreateNewNPCStoreFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreateNewNPCStoreFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function CreateNewNPCStoreFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateNewNPCStoreFrameAutoGen:onAccelKey_Escape()
  self.ctrl:CloseBtnClicked()
end

function CreateNewNPCStoreFrameCtrl:RegisterUIEvents()
  self.view.widgets.closeBtn:addEventListener(UIEventType_Click, function(context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
  self.view.widgets.newBtn:addEventListener(UIEventType_Click, function()
    if self.NewBtnClicked then
      self:NewBtnClicked()
    end
  end)
end

function CreateNewNPCStoreFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mask = self.root:getChild("mask")
  self.widgets.main = self.root:getChild("main")
  local main = self.widgets.main
  self.widgets.titleNode = main:getChild("titleNode")
  self.widgets.title = self.widgets.titleNode:getChild("title")
  self.widgets.closeBtn = self.widgets.titleNode:getChild("btn")
  self.widgets.newBtn = main:getChild("newBtn")
end
