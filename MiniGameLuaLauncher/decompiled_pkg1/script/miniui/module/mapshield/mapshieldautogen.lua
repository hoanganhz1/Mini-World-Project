local MapShieldAutoGen = Class("MapShieldAutoGen", ClassList.MiniUICommonNodeClass)
local MapShieldCtrl, MapShieldModel, MapShieldView = GetInst("MiniUIManager"):GetMVC("MapShieldAutoGen")

function MapShieldAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MapShieldAutoGen", {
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

function MapShieldAutoGen:onShow()
  self.ctrl:Refresh()
end

function MapShieldAutoGen:onHide()
  if self.ctrl then
    self.ctrl:Reset()
  end
end

function MapShieldAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MapShieldCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.authorBtn, UIEventType_Click, function(obj, context)
    if self.AuthorBtn_OnClick then
      self:AuthorBtn_OnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.similarBtn, UIEventType_Click, function(obj, context)
    if self.SimilarBtn_OnClick then
      self:SimilarBtn_OnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.notInterestBtn, UIEventType_Click, function(obj, context)
    if self.NotInterestBtn_OnClick then
      self:NotInterestBtn_OnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bgCloseBtn, UIEventType_Click, function(obj, context)
    if self.BgBtn_OnClick then
      self:BgBtn_OnClick(obj, context)
    end
  end)
end

function MapShieldView:GetHandleNodes()
  self.widgets = {}
  self.widgets.authorBtn = self.root:getChild("n4")
  self.widgets.similarBtn = self.root:getChild("n5")
  self.widgets.notInterestBtn = self.root:getChild("n6")
  self.widgets.bgCloseBtn = self.root:getChild("n7")
end
