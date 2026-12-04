local MapCommentMainPageAutoGen = Class("MapCommentMainPageAutoGen", ClassList.MiniUICommonNodeClass)
local MapCommentMainPageCtrl, MapCommentMainPageModel, MapCommentMainPageView = GetInst("MiniUIManager"):GetMVC("MapCommentMainPageAutoGen")

function MapCommentMainPageAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MapCommentMainPageAutoGen", {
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

function MapCommentMainPageAutoGen:onShow()
  self.ctrl:Refresh()
end

function MapCommentMainPageAutoGen:onHide()
  self.ctrl:Reset()
end

function MapCommentMainPageAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MapCommentMainPageCtrl:RegisterUIEvents()
end

function MapCommentMainPageView:GetHandleNodes()
  self.widgets = {}
end
