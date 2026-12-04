local main_khbycsAutoGen = Class("main_khbycsAutoGen", ClassList.MiniUICommonNodeClass)
local main_khbycsCtrl, main_khbycsModel, main_khbycsView = GetInst("MiniUIManager"):GetMVC("main_khbycsAutoGen")

function main_khbycsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_khbycsAutoGen", {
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

function main_khbycsAutoGen:onShow()
  self.ctrl:Refresh()
  standReportEvent("9806", "WEALTH_CAME", "WealthPage", "view")
end

function main_khbycsAutoGen:onHide()
  self.ctrl:Reset()
end

function main_khbycsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_khbycsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.openBtn, UIEventType_Click, function(obj, context)
    if self.OpenBtnClick then
      self:OpenBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.goBtn, UIEventType_Click, function(obj, context)
    if self.GoBtnClick then
      self:GoBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.getBtn, UIEventType_Click, function(obj, context)
    if self.GetBtnClick then
      self:GetBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n152, UIEventType_Click, function(obj, context)
    if self.N152Click then
      self:N152Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.award1, UIEventType_Click, function(obj, context)
    if self.Award1Click then
      self:Award1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.award2, UIEventType_Click, function(obj, context)
    if self.Award2Click then
      self:Award2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.award3, UIEventType_Click, function(obj, context)
    if self.Award3Click then
      self:Award3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.award4, UIEventType_Click, function(obj, context)
    if self.Award4Click then
      self:Award4Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.addPowerBtn, UIEventType_Click, function(obj, context)
    if self.AddPowerBtnClick then
      self:AddPowerBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.inviteBtn, UIEventType_Click, function(obj, context)
    if self.InviteBtnClick then
      self:InviteBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tipsBtn, UIEventType_Click, function(obj, context)
    if self.TipsBtnClick then
      self:TipsBtnClick(obj, context)
    end
  end)
end

function main_khbycsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.widgets.openBtn = self.root:getChild("openBtn")
  self.widgets.goBtn = self.root:getChild("goBtn")
  self.widgets.getBtn = self.root:getChild("getBtn")
  self.widgets.n152 = self.root:getChild("n152")
  self.widgets.award1 = self.root:getChild("award1")
  self.widgets.award2 = self.root:getChild("award2")
  self.widgets.award3 = self.root:getChild("award3")
  self.widgets.award4 = self.root:getChild("award4")
  self.widgets.addPowerBtn = self.root:getChild("addPowerBtn")
  self.widgets.inviteBtn = self.root:getChild("inviteBtn")
  self.widgets.tipsBtn = self.root:getChild("tipsBtn")
  self.widgets.modelview = self.root:getChild("m2_modelview")
end
