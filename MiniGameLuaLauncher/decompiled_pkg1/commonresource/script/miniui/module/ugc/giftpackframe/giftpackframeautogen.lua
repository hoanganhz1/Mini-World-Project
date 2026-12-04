local GiftPackFrameAutoGen = ClassEx("GiftPackFrameAutoGen", ClassList.MiniUICommonNodeClass)
local GiftPackFrameCtrl, GiftPackFrameModel, GiftPackFrameView = GetInst("MiniUIManager"):GetMVC("GiftPackFrameAutoGen")

function GiftPackFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("GiftPackFrameAutoGen", {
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

function GiftPackFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function GiftPackFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function GiftPackFrameAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:UnRegisterUIEvents()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function GiftPackFrameCtrl:RegisterUIEvents()
  self.view:addEventListener(self.view.widgets.giftPackFrameItemList, UIEventType_ClickItem, "GiftPackFrameItemListClickItem")
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.giftPackFrameItemList, "GList.itemRenderer", function(comp, idx, obj)
    if self.GiftPackFrameItemListItemRenderer then
      self:GiftPackFrameItemListItemRenderer(comp, idx, obj)
    end
  end)
  self.view:addEventListener(self.view.widgets.giftPackFrameCloseBtn, UIEventType_Click, "GiftPackFrameCloseBtnClick")
  self.view:addEventListener(self.view.widgets.giftPackFrameOpenBtn, UIEventType_Click, "GiftPackFrameOpenBtnClick")
  self.view:addEventListener(self.view.widgets.giftPackFrameOpenAllBtn, UIEventType_Click, "GiftPackFrameOpenAllBtnClick")
end

function GiftPackFrameCtrl:UnRegisterUIEvents()
  self.view:clearEventListener()
  GetInst("MiniUIComponents"):clearCallback(self.view.widgets.giftPackFrameItemList, "GList.itemRenderer")
end

function GiftPackFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.giftPackFrameItemList = self.root:getChild("GiftPackFrameItemList")
  self.widgets.giftPackFrameCloseBtn = self.root:getChild("GiftPackFrameCloseBtn")
  self.widgets.giftPackFrameOpenBtn = self.root:getChild("GiftPackFrameOpenBtn")
  self.widgets.giftPackFrameOpenAllBtn = self.root:getChild("GiftPackFrameOpenAllBtn")
end
