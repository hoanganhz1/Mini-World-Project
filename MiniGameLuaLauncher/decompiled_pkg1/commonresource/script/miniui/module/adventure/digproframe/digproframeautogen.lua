local digproFrameAutoGen = ClassEx("digproFrameAutoGen", ClassList.MiniUICommonNodeClass)
local digproFrameCtrl, digproFrameModel, digproFrameView = GetInst("MiniUIManager"):GetMVC("digproFrameAutoGen")

function digproFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("digproFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.ctrl.view.root:SetFrameLevel(0)
  self.firstInit = 0
end

function digproFrameCtrl:onShow()
  self:InitView()
end

function digproFrameAutoGen:onHide()
end

function digproFrameAutoGen:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function digproFrameCtrl:RegisterUIEvents()
end

function digproFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.digproFrame = self.root:getChild("mainFrame")
  self.widgets.pic_white = self.widgets.digproFrame:getChild("pic_white")
  self.widgets.loader_item = self.widgets.digproFrame:getChild("loader_item")
  self.widgets.tex_expo = self.widgets.digproFrame:getChild("tex_expo")
  self.widgets.mainFrameCtrl = self.root:getController("c1")
end
