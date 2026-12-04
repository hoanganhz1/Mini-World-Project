local activity_douluo_togetherAutoGen = Class("activity_douluo_togetherAutoGen", ClassList.MiniUICommonNodeClass)
local activity_douluo_togetherCtrl, activity_douluo_togetherModel, activity_douluo_togetherView = GetInst("MiniUIManager"):GetMVC("activity_douluo_togetherAutoGen")

function activity_douluo_togetherAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_douluo_togetherAutoGen", {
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

function activity_douluo_togetherAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_douluo_togetherAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_douluo_togetherAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_douluo_togetherCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameClosebtn, UIEventType_Click, function(obj, context)
    if self.FrameClosebtnClick then
      self:FrameClosebtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.confirmBtn, UIEventType_Click, function(obj, context)
    if self.ConfirmBtnClick then
      self:ConfirmBtnClick(obj, context)
    end
  end)
end

function activity_douluo_togetherView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameClosebtn = self.root:getChildByPath("frame.closebtn")
  self.widgets.confirmBtn = self.root:getChild("confirmBtn")
  self.widgets.priceLoader = self.root:getChild("m1_priceLoader")
  self.widgets.count = self.root:getChild("m1_count")
end
