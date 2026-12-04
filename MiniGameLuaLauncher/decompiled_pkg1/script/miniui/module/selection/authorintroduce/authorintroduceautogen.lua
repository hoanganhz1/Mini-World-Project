local authorIntroduceAutoGen = Class("authorIntroduceAutoGen", ClassList.MiniUICommonNodeClass)
local authorIntroduceCtrl, authorIntroduceModel, authorIntroduceView = GetInst("MiniUIManager"):GetMVC("authorIntroduceAutoGen")

function authorIntroduceAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("authorIntroduceAutoGen", {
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

function authorIntroduceAutoGen:onShow()
  self.ctrl:Refresh()
end

function authorIntroduceAutoGen:onHide()
  self.ctrl:Reset()
end

function authorIntroduceAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function authorIntroduceCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnVIew, UIEventType_Click, function(obj, context)
    if self.BtnVIewClick then
      self:BtnVIewClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
end

function authorIntroduceView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btnVIew = self.root:getChild("btnVIew")
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.txtAuthor = self.root:getChild("txtAuthor")
  self.widgets.txtMiniuin = self.root:getChild("txtMiniuin")
  self.widgets.txtIntroduce = self.root:getChild("txtIntroduce")
  self.widgets.imgBg = self.root:getChild("n11")
  self.widgets.imgIcon = self.widgets.imgBg:getChildByPath("m2_Ico")
  self.widgets.imgIconFrame = self.widgets.imgBg:getChildByPath("m2_IcoFrame")
end
