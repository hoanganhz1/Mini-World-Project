local TeamupMainAutoGen = Class("TeamupMainAutoGen", ClassList.MiniUICommonNodeClass)
local TeamupMainCtrl, TeamupMainModel, TeamupMainView = GetInst("MiniUIManager"):GetMVC("TeamupMainAutoGen")

function TeamupMainAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TeamupMainAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 1
end

function TeamupMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function TeamupMainAutoGen:onHide()
  self.ctrl:Reset()
end

function TeamupMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TeamupMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.reportFrameBtn_Report, UIEventType_Click, function(obj, context)
    if self.ReportFrameBtn_ReportClick then
      self:ReportFrameBtn_ReportClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_Chat, UIEventType_Click, function(obj, context)
    if self.Btn_ChatClick then
      self:Btn_ChatClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_SpeakerSwitch, UIEventType_Click, function(obj, context)
    if self.Btn_SpeakerSwitchClick then
      self:Btn_SpeakerSwitchClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_MicSwitch, UIEventType_Click, function(obj, context)
    if self.Btn_MicSwitchClick then
      self:Btn_MicSwitchClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_CallPartner, UIEventType_Click, function(obj, context)
    if self.Btn_CallPartnerClick then
      self:Btn_CallPartnerClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.messagesList_chat, UIEventType_ClickItem, function(obj, context)
    if self.MessagesList_chatClickItem then
      self:MessagesList_chatClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.messagesList_chat, "GList.itemRenderer", function(comp, idx, obj)
    if self.MessagesList_chatItemRenderer then
      self:MessagesList_chatItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_setting, UIEventType_Click, function(obj, context)
    if self.Btn_settingClick then
      self:Btn_settingClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_more, UIEventType_Click, function(obj, context)
    if self.Btn_moreClick then
      self:Btn_moreClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_min, UIEventType_Click, function(obj, context)
    if self.Btn_minClick then
      self:Btn_minClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_reward, UIEventType_Click, function(obj, context)
    if self.Btn_rewardClick then
      self:Btn_rewardClick(obj, context)
    end
  end)
  for i = 1, self.define.playerMax do
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btns_rotateview[i], UIEventType_TouchBegin, function(obj, context)
      if self.modelviewTouchBegin then
        self:modelviewTouchBegin(obj, context, i)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btns_rotateview[i], UIEventType_TouchMove, function(obj, context)
      if self.modelviewTouchMove then
        self:modelviewTouchMove(obj, context, i)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btns_rotateview[i], UIEventType_Click, function(obj, context)
      if self.Usermode_rotateviewClick then
        self:Usermode_rotateviewClick(obj, context, i)
      end
    end)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_GuideStep1, UIEventType_Click, function(obj, context)
    if self.GuideStepClick then
      self:GuideStepClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btncall_GuideStep, UIEventType_Click, function(obj, context)
    if self.Btn_CallPartnerClick then
      self:Btn_CallPartnerClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnmin_GuideStep, UIEventType_Click, function(obj, context)
    if self.Btn_minClick then
      self:Btn_minClick(obj, context)
    end
  end)
end

function TeamupMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.reportFrameBtn_Report = self.root:getChildByPath("reportFrame.btn_Report")
  self.widgets.btn_Chat = self.root:getChild("btn_Chat")
  self.widgets.btn_SpeakerSwitch = self.root:getChild("btn_SpeakerSwitch")
  self.widgets.btn_MicSwitch = self.root:getChild("btn_MicSwitch")
  self.widgets.btn_CallPartner = self.root:getChild("btn_CallPartner")
  self.widgets.messagesList_chat = self.root:getChildByPath("Messages.list_chat")
  self.widgets.btn_setting = self.root:getChild("btn_setting")
  self.widgets.btn_more = self.root:getChild("btn_more")
  self.widgets.btn_min = self.root:getChild("btn_min")
  self.widgets.btn_reward = self.root:getChild("btn_reward")
  self.widgets.btns_rotateview = {}
  self.widgets.modelViewUIs = {}
  for i = 1, self.define.playerMax do
    self.widgets.modelViewUIs[i] = self.root:getChildByPath("usermode" .. i .. ".ld_rolemode")
    self.widgets.btns_rotateview[i] = self.root:getChildByPath("usermode" .. i .. ".btn_rotateview")
  end
  self.widgets.btn_GuideStep1 = self.root:getChild("GuideStep1")
  self.widgets.btn_GuideStep5 = self.root:getChild("GuideStep5")
  self.widgets.btn_GuideStep6 = self.root:getChild("GuideStep6")
  self.widgets.btncall_Root = self.root:getChildByPath("GuideStep5.root")
  self.widgets.btncall_GuideStep = self.root:getChildByPath("GuideStep5.root.btn_call")
  self.widgets.btnmin_Root = self.root:getChildByPath("GuideStep6.root")
  self.widgets.btnmin_GuideStep = self.root:getChildByPath("GuideStep6.root.btn_min")
end
