local CreateCloudArchiveV2AutoGen = Class("CreateCloudArchiveV2AutoGen", ClassList.MiniUICommonNodeClass)
local CreateCloudArchiveV2Ctrl, CreateCloudArchiveV2Model, CreateCloudArchiveV2View = GetInst("MiniUIManager"):GetMVC("CreateCloudArchiveV2AutoGen")

function CreateCloudArchiveV2AutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateCloudArchiveV2AutoGen", {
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
  self.enableEscapeClose = true
end

function CreateCloudArchiveV2AutoGen:onShow()
  self.ctrl:Refresh()
end

function CreateCloudArchiveV2AutoGen:onHide()
  if self.ctrl then
    self.ctrl:Reset()
  end
end

function CreateCloudArchiveV2AutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateCloudArchiveV2View:GetHandleNodes()
  DebugCloudArchiveLog("CreateCloudArchiveV2View:GetHandleNodes")
  self.widgets = {}
  self.widgets.titleFrame = self.root:getChild("titleFrame")
  self.widgets.titleLine = self.widgets.titleFrame:getChild("title")
  self.widgets.CloseBtn = self.widgets.titleLine:getChild("btn")
  self.widgets.lbl_title = self.widgets.titleLine:getChild("title")
  self.widgets.content = self.root:getChild("content")
  self.widgets.btn_Tips = self.root:getChild("btn_Tips")
  self.widgets.btn_OK = self.root:getChild("btn_OK")
  self.widgets.lbl_OKBtn = self.widgets.btn_OK:getChild("title")
  local NameEditBkg = self.widgets.content:getChild("NameEditBkg")
  self.widgets.name = NameEditBkg:getChild("input")
  local DescEditBkg = self.widgets.content:getChild("DescEditBkg")
  self.widgets.edit_desc = DescEditBkg:getChild("input")
  self.widgets.descLine = self.widgets.content:getChild("lbl_DescLine")
  self.widgets.list_BoxLeftPlayersAmountBtn = self.widgets.content:getChild("list_BoxLeftPlayersAmountBtn")
  self.widgets.list_BoxLeftPlayableTick = self.widgets.content:getChild("list_BoxLeftPlayableTick")
  self.widgets.list_BoxLeftDestroyTick = self.widgets.content:getChild("list_BoxLeftDestroyTick")
  self.widgets.UnactiveBtn = self.widgets.content:getChild("UnactiveBtn")
  self.widgets.passwordInput = self.widgets.content:getChild("passwordInput")
  self.widgets.edit_passwordInput = self.widgets.passwordInput:getChild("input")
  self.widgets.btn_passwordMask = self.widgets.passwordInput:getChild("btn_passwordMask")
  self.widgets.btn_AgreementTick = self.root:getChild("btn_AgreementTick")
  self.widgets.rlb_Agreement = self.root:getChild("rlb_Agreement")
end

function CreateCloudArchiveV2Ctrl:RegisterUIEvents()
  DebugCloudArchiveLog("CreateCloudArchiveV2Ctrl:RegisterUIEvents")
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  local widgets = self.view.widgets
  MiniUIEventDispatcher:addEventListener(widgets.CloseBtn, UIEventType_Click, cc.handler(self, self.CloseBtnClicked))
  MiniUIEventDispatcher:addEventListener(widgets.btn_OK, UIEventType_Click, cc.handler(self, self.OKBtnOnClick))
  MiniUIEventDispatcher:addEventListener(widgets.btn_Tips, UIEventType_Click, cc.handler(self, self.OpenHelpPanel))
  MiniUIEventDispatcher:addEventListener(widgets.list_BoxLeftPlayersAmountBtn, UIEventType_ClickItem, cc.handler(self, self.MaxPlayerBtnOnClick))
  MiniUIEventDispatcher:addEventListener(widgets.list_BoxLeftPlayableTick, UIEventType_ClickItem, cc.handler(self, self.TickCheckBtnOnClick))
  MiniUIEventDispatcher:addEventListener(widgets.list_BoxLeftDestroyTick, UIEventType_ClickItem, cc.handler(self, self.TickCircleBtnOnClick))
  MiniUIEventDispatcher:addEventListener(widgets.UnactiveBtn, UIEventType_Click, cc.handler(self, self.PassWordCheckBtnOnClick))
  MiniUIComponents:setCallbackWithCaller(widgets.list_BoxLeftPlayersAmountBtn, "GList.itemRenderer", self.UpdateMaxPlayerItem, self)
  MiniUIComponents:setCallbackWithCaller(widgets.list_BoxLeftPlayableTick, "GList.itemRenderer", self.UpdatePlayAbleItem, self)
  MiniUIComponents:setCallbackWithCaller(widgets.list_BoxLeftDestroyTick, "GList.itemRenderer", self.UpdateDestroyAbleItem, self)
  MiniUIEventDispatcher:addEventListener(widgets.edit_desc, UIEventType_LostFocus, cc.handler(self, self.DescEdit_OnFocusLost))
  MiniUIEventDispatcher:addEventListener(widgets.btn_passwordMask, UIEventType_Click, cc.handler(self, self.PassWordCoderBtn_OnClick))
  MiniUIEventDispatcher:addEventListener(widgets.rlb_Agreement, UIEventType_ClickLink, cc.handler(self, self.Rich_Agreement_OnClick))
end
