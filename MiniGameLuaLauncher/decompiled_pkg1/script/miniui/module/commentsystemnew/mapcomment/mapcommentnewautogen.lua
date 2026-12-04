local MapCommentNewAutoGen = Class("MapCommentNewAutoGen", ClassList.MiniUICommonNodeClass)
local MapCommentNewCtrl, MapCommentNewModel, MapCommentNewView = GetInst("MiniUIManager"):GetMVC("MapCommentNewAutoGen")

function MapCommentNewAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MapCommentNewAutoGen", {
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

function MapCommentNewAutoGen:onShow()
  self.ctrl:Refresh()
end

function MapCommentNewAutoGen:onHide()
  self.ctrl:Reset()
end

function MapCommentNewAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MapCommentNewCtrl:RegisterUIEvents()
end

function MapCommentNewView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n0 = self.root:getChild("n0")
  self.widgets.n1 = self.root:getChild("n1")
end
