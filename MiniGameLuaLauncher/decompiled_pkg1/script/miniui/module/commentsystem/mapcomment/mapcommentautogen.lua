local MapCommentAutoGen = Class("MapCommentAutoGen", ClassList.MiniUICommonNodeClass)
local MapCommentCtrl, MapCommentModel, MapCommentView = GetInst("MiniUIManager"):GetMVC("MapCommentAutoGen")

function MapCommentAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MapCommentAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    print("my_debug22222222222:", param)
    print("my_debug3333333333", self.ctrl.model.data)
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function MapCommentAutoGen:onShow()
  self.ctrl:Refresh()
end

function MapCommentAutoGen:onHide()
  self.ctrl:Reset()
end

function MapCommentAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MapCommentCtrl:RegisterUIEvents()
end

function MapCommentView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n0 = self.root:getChild("n0")
  self.widgets.n1 = self.root:getChild("n1")
end
