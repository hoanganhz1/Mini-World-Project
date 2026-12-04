local reward_about_expireAutoGen = Class("reward_about_expireAutoGen", ClassList.MiniUICommonNodeClass)
local reward_about_expireCtrl, reward_about_expireModel, reward_about_expireView = GetInst("MiniUIManager"):GetMVC("reward_about_expireAutoGen")

function reward_about_expireAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("reward_about_expireAutoGen", {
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

function reward_about_expireAutoGen:onShow()
  self.ctrl:Refresh()
end

function reward_about_expireAutoGen:onHide()
  self.ctrl:Reset()
end

function reward_about_expireAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function reward_about_expireCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n2, UIEventType_ClickItem, function(obj, context)
    if self.N2ClickItem then
      self:N2ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.n2, "GList.itemRenderer", function(comp, idx, obj)
    if self.N2ItemRenderer then
      self:N2ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnNotice, UIEventType_Click, function(obj, context)
    if self.BtnNoticeClick then
      self:BtnNoticeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnSure, UIEventType_Click, function(obj, context)
    if self.BtnSureClick then
      self:BtnSureClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnCancel, UIEventType_Click, function(obj, context)
    if self.BtnCancelClick then
      self:BtnCancelClick(obj, context)
    end
  end)
end

function reward_about_expireView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n2 = self.root:getChild("n2")
  self.widgets.checkCtrl = self.root:getChild("n3"):getController("m1_CheckCtrl")
  self.widgets.btnNotice = self.root:getChild("m1_btnNotice")
  self.widgets.btnSure = self.root:getChild("m1_btnSure")
  self.widgets.btnCancel = self.root:getChild("m1_btnCancel")
end
