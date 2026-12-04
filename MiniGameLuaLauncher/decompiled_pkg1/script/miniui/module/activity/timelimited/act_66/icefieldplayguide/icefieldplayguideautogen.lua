local IceFieldPlayGuideAutoGen = Class("IceFieldPlayGuideAutoGen", ClassList.MiniUICommonNodeClass)
local IceFieldPlayGuideCtrl, IceFieldPlayGuideModel, IceFieldPlayGuideView = GetInst("MiniUIManager"):GetMVC("IceFieldPlayGuideAutoGen")

function IceFieldPlayGuideAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("IceFieldPlayGuideAutoGen", {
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

function IceFieldPlayGuideAutoGen:onShow()
  self.ctrl:Refresh()
end

function IceFieldPlayGuideAutoGen:onHide()
  self.ctrl:Reset()
end

function IceFieldPlayGuideAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function IceFieldPlayGuideCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bgMask, UIEventType_Click, cc.handler(self, self.OnClickBgMask))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnLeft, UIEventType_Click, cc.handler(self, self.OnClickLeft))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnRight, UIEventType_Click, cc.handler(self, self.OnClickRight))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.imageList, UIEventType_ClickItem, cc.handler(self, self.OnItemClick))
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.imageList, "GList.itemRenderer", function(comp, idx, obj)
    self:ListItemRenderer(obj, idx)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.imageList, UIEventType_Scroll, cc.handler(self, self.OnImageListScroll))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fullScreenVideoPlayer, UIEventType_Click, cc.handler(self, self.OnVideoClick))
end

function IceFieldPlayGuideView:GetHandleNodes()
  self.widgets = {}
  self.widgets.click = self.root:getChild("m1_click")
  self.widgets.bgMask = self.root:getChild("bgMask")
  self.widgets.lblTitle = self.root:getChild("lblTitle")
  self.widgets.lblDesc = self.root:getChild("lblDesc")
  self.widgets.btnLeft = self.root:getChild("btnLeft")
  self.widgets.btnRight = self.root:getChild("btnRight")
  self.widgets.mapImageGather = self.root:getChild("mapImageGather")
  self.widgets.imageList = self.widgets.mapImageGather:getChild("list")
  self.widgets.lblTips = self.root:getChild("lblTips")
  self.widgets.fullScreenVideoPlayer = self.root:getChild("fullScreenVideoPlayer")
end
