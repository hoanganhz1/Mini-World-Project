local FeatureEditFrameAutoGen = ClassEx("FeatureEditFrameAutoGen", ClassList.MiniUICommonNodeClass)
local FeatureEditFrameCtrl, FeatureEditFrameModel, FeatureEditFrameView = GetInst("MiniUIManager"):GetMVC("FeatureEditFrameAutoGen")

function FeatureEditFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("FeatureEditFrameAutoGen", {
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

function FeatureEditFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function FeatureEditFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function FeatureEditFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function FeatureEditFrameCtrl:RegisterUIEvents()
  self.view.widgets.closeBtn:addEventListener(UIEventType_Click, function(context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
  self.view.widgets.delBtn:addEventListener(UIEventType_Click, function(context)
    if self.DeleteBtnClicked then
      self:DeleteBtnClicked()
    end
  end)
  self.view.widgets.okBtn:addEventListener(UIEventType_Click, function(context)
    if self.ConfirmBtnClicked then
      self:ConfirmBtnClicked()
    end
  end)
end

function FeatureEditFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mask = self.root:getChild("mask")
  self.widgets.main = self.root:getChild("main")
  local main = self.widgets.main
  self.widgets.titleNode = main:getChild("titleNode")
  self.widgets.title = self.widgets.titleNode:getChild("title")
  self.widgets.closeBtn = self.widgets.titleNode:getChild("btn")
  self.widgets.leftNode = main:getChild("leftNode")
  self.widgets.infoIcon = self.widgets.leftNode:getChild("icon")
  self.widgets.infoName = self.widgets.leftNode:getChild("title")
  self.widgets.infoDesc = self.widgets.leftNode:getChild("desc")
  self.widgets.rightList = main:getChild("rightList")
  self.widgets.okBtn = main:getChild("okBtn")
  self.widgets.delBtn = main:getChild("delBtn")
  self.widgets.emptyFrame = main:getChild("emptyFrame")
  self.widgets.nullTip = self.widgets.emptyFrame:getChild("nullTip")
end
