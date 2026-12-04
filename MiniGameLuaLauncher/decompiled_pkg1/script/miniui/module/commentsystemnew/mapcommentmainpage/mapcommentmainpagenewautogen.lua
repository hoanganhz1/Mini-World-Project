local MapCommentMainPageNewAutoGen = Class("MapCommentMainPageNewAutoGen", ClassList.MiniUICommonNodeClass)
local MapCommentMainPageNewCtrl, MapCommentMainPageNewModel, MapCommentMainPageNewView = GetInst("MiniUIManager"):GetMVC("MapCommentMainPageNewAutoGen")

function MapCommentMainPageNewAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MapCommentMainPageNewAutoGen", {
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

function MapCommentMainPageNewAutoGen:onShow()
  self.ctrl:Refresh()
end

function MapCommentMainPageNewAutoGen:onHide()
  self.ctrl:Reset()
end

function MapCommentMainPageNewAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MapCommentMainPageNewCtrl:RegisterUIEvents()
end

function MapCommentMainPageNewView:GetHandleNodes()
  self.widgets = {}
end
