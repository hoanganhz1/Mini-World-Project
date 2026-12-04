local main_shareAutoGen = Class("main_shareAutoGen", ClassList.MiniUICommonNodeClass)
local main_shareCtrl, main_shareModel, main_shareView = GetInst("MiniUIManager"):GetMVC("main_shareAutoGen")

function main_shareAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_shareAutoGen", {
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

function main_shareAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_shareAutoGen:onHide()
  self.ctrl:Reset()
end

function main_shareAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_shareCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttondown, UIEventType_Click, function(obj, context)
    if self.ButtondownClick then
      self:ButtondownClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonfxWx, UIEventType_Click, function(obj, context)
    if self.ButtonfxWxClick then
      self:ButtonfxWxClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonfxQQ, UIEventType_Click, function(obj, context)
    if self.ButtonfxQQClick then
      self:ButtonfxQQClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonfxDt, UIEventType_Click, function(obj, context)
    if self.ButtonfxDtClick then
      self:ButtonfxDtClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonclose, UIEventType_Click, function(obj, context)
    if self.ButtoncloseClick then
      self:ButtoncloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonfxFriend, UIEventType_Click, function(obj, context)
    if self.ButtonfxFriendClick then
      self:ButtonfxFriendClick(obj, context)
    end
  end)
end

function main_shareView:GetHandleNodes()
  self.widgets = {}
  self.widgets.back = self.root:getChildByPath("m2_Back")
  self.widgets.buttondown = self.root:getChildByPath("m2_buttondown")
  self.widgets.buttonfxWx = self.root:getChildByPath("m2_buttonfxWx")
  self.widgets.buttonfxQQ = self.root:getChildByPath("m2_buttonfxQQ")
  self.widgets.buttonfxDt = self.root:getChildByPath("m2_buttonfxDt")
  self.widgets.buttonclose = self.root:getChildByPath("m2_buttonclose")
  self.widgets.buttonfxFriend = self.root:getChildByPath("m2_buttonfxFriend")
end

return main_shareAutoGen
