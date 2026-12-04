local TransferMainAutoGen = Class("TransferMainAutoGen", ClassList.MiniUICommonNodeClass)
local TransferMainCtrl, TransferMainModel, TransferMainView = GetInst("MiniUIManager"):GetMVC("TransferMainAutoGen")

function TransferMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TransferMainAutoGen", {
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

function TransferMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function TransferMainAutoGen:onHide()
  self.ctrl:Reset()
end

function TransferMainAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:UnRegisterUIEvents()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TransferMainCtrl:RegisterUIEvents()
  self.closeHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
  self.itemRendererHandle = GetInst("MiniUIComponents"):setCallback(self.view.widgets.listTransferInfo, "GList.itemRenderer", function(comp, idx, obj)
    if self.TransferItemRenderer then
      self:TransferItemRenderer(comp, idx, obj)
    end
  end)
  self.itemClickHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listTransferInfo, UIEventType_ClickItem, function(obj, context)
    if self.TransferInfoItemClick then
      self:TransferInfoItemClick(obj, context)
    end
  end)
  self.nameReturn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ilbName, UIEventType_KeyReturn, function(obj, context)
    if self.InputTitleReturn then
      self:InputTitleReturn(obj, context)
    end
  end)
  self.nameChange = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ilbName, UIEventType_TextChange, function(obj, context)
    if self.InputTitleChange then
      self:InputTitleChange(obj, context)
    end
  end)
  self.nameLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ilbName, UIEventType_LostFocus, function(obj, context)
    if self.InputTitleLostFocus then
      self:InputTitleLostFocus(obj, context)
    end
  end)
  self.TipsContentReturn = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ilbTipsContent, UIEventType_KeyReturn, function(obj, context)
    if self.InputTipsContentReturn then
      self:InputTipsContentReturn(obj, context)
    end
  end)
  self.TipsContentChange = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ilbTipsContent, UIEventType_TextChange, function(obj, context)
    if self.InputTipsContentChange then
      self:InputTipsContentChange(obj, context)
    end
  end)
  self.TipsContentLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ilbTipsContent, UIEventType_LostFocus, function(obj, context)
    if self.InputTipsContentLostFocus then
      self:InputTipsContentLostFocus(obj, context)
    end
  end)
  self.detailBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnSwitchType, UIEventType_Click, function(obj, context)
    if self.DetailBtnClick then
      self:DetailBtnClick(obj, context)
    end
  end)
  self.ActiveSwitchHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnActiveSwitch, UIEventType_Click, function(obj, context)
    if self.ActiveSwitchClick then
      self:ActiveSwitchClick(obj, context)
    end
  end)
  self.BtnConfirmHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnConfirm, UIEventType_Click, function(obj, context)
    if self.ConfirmClick then
      self:ConfirmClick(obj, context)
    end
  end)
  self.itemRuleRenderHandle = GetInst("MiniUIComponents"):setCallback(self.view.widgets.listTransferRule, "GList.itemRenderer", function(comp, idx, obj)
    if self.ItemTransferRuleRenderer then
      self:ItemTransferRuleRenderer(comp, idx, obj)
    end
  end)
  self.itemRuleProviderHandle = GetInst("MiniUIComponents"):setCallback(self.view.widgets.listTransferRule, "GList.itemProvider", function(comp, idx, obj)
    if self.ItemTransferRuleProvider then
      return self:ItemTransferRuleProvider(comp, idx)
    end
  end)
  self.itemRuleClickHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.listTransferRule, UIEventType_ClickItem, function(obj, context)
    if self.ItemTransferRuleClick then
      self:ItemTransferRuleClick(obj, context)
    end
  end)
  if GetClientInfo():isPC() then
    self.tipsRollOverHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rlbTips, UIEventType_RollOver, function(obj, context)
      if self.RichTipsRollOver then
        self:RichTipsRollOver()
      end
    end)
    self.tipsRollOutHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rlbTips, UIEventType_RollOut, function(obj, context)
      if self.RichTipsRollOut then
        self:RichTipsRollOut()
      end
    end)
    self.activeRollOverHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rlbActive, UIEventType_RollOver, function(obj, context)
      if self.RichActiveRollOver then
        self:RichActiveRollOver()
      end
    end)
    self.activeRollOutHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rlbActive, UIEventType_RollOut, function(obj, context)
      if self.RichActiveRollOut then
        self:RichActiveRollOut()
      end
    end)
  end
end

function TransferMainCtrl:UnRegisterUIEvents()
  if self.closeHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnClose, self.closeHandle)
    self.closeHandle = nil
  end
  if self.itemRendererHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.listTransferInfo, self.itemRendererHandle)
    self.itemRendererHandle = nil
  end
  if self.itemClickHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.listTransferInfo, self.itemClickHandle)
    self.itemClickHandle = nil
  end
  if self.nameReturn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.ilbName, self.nameReturn)
    self.nameReturn = nil
  end
  if self.nameChange then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.ilbName, self.nameChange)
    self.nameChange = nil
  end
  if self.nameLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.ilbName, self.nameLostFocus)
    self.nameLostFocus = nil
  end
  if self.TipsContentReturn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.ilbTipsContent, self.TipsContentReturn)
    self.TipsContentReturn = nil
  end
  if self.TipsContentChange then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.ilbTipsContent, self.TipsContentChange)
    self.TipsContentChange = nil
  end
  if self.TipsContentLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.ilbTipsContent, self.TipsContentLostFocus)
    self.TipsContentLostFocus = nil
  end
  if self.detailBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnSwitchType, self.detailBtnClick)
    self.detailBtnClick = nil
  end
  if self.ActiveSwitchHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnActiveSwitch, self.ActiveSwitchHandle)
    self.ActiveSwitchHandle = nil
  end
  if self.BtnConfirmHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnConfirm, self.BtnConfirmHandle)
    self.BtnConfirmHandle = nil
  end
  if self.itemRuleRenderHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.listTransferRule, self.itemRuleRenderHandle)
    self.itemRuleRenderHandle = nil
  end
  if self.itemRuleProviderHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.listTransferRule, self.itemRuleProviderHandle)
    self.itemRuleProviderHandle = nil
  end
  if self.itemRuleClickHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.listTransferRule, self.itemRuleClickHandle)
    self.itemRuleClickHandle = nil
  end
  if GetClientInfo():isPC() then
    if self.tipsRollOverHandle then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.rlbTips, self.tipsRollOverHandle)
      self.tipsRollOverHandle = nil
    end
    if self.tipsRollOutHandle then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.rlbTips, self.tipsRollOutHandle)
      self.tipsRollOutHandle = nil
    end
    if self.activeRollOverHandle then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.rlbActive, self.activeRollOverHandle)
      self.activeRollOverHandle = nil
    end
    if self.activeRollOutHandle then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.rlbActive, self.activeRollOutHandle)
      self.activeRollOutHandle = nil
    end
  end
end

function TransferMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.lblTitle = self.root:getChildByPath("main.title.title")
  self.widgets.btnClose = self.root:getChildByPath("main.title.btn")
  self.widgets.listTransferInfo = self.root:getChildByPath("main.list")
  self.widgets.ilbName = self.root:getChildByPath("main.detail.ilbName")
  self.widgets.ilbTipsContent = self.root:getChildByPath("main.detail.ilbTipsContent")
  self.widgets.btnActiveSwitch = self.root:getChildByPath("main.detail.btnActiveSwitch")
  self.widgets.btnSwitchType = self.root:getChildByPath("main.detail.btnSwitchType")
  self.widgets.rlbTips = self.root:getChildByPath("main.detail.rlbTips")
  self.widgets.rlbActive = self.root:getChildByPath("main.detail.rlbActive")
  self.widgets.detail = self.root:getChildByPath("main.detail")
  self.widgets.listTransferRule = self.root:getChildByPath("main.detail.list")
  self.widgets.btnConfirm = self.root:getChildByPath("main.confirm")
end
