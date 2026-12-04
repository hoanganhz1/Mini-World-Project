local lettersFramePageAutoGen = Class("lettersFramePageAutoGen", ClassList.MiniUICommonNodeClass)
local lettersFramePageCtrl, lettersFramePageModel, lettersFramePageView = GetInst("MiniUIManager"):GetMVC("lettersFramePageAutoGen")

function lettersFramePageAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("lettersFramePageAutoGen", {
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

function lettersFramePageAutoGen:onShow()
  self.ctrl:Refresh()
end

function lettersFramePageAutoGen:onHide()
  self.ctrl:Reset()
end

function lettersFramePageAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function lettersFramePageCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_Save, UIEventType_Click, function(obj, context)
    if self.Btn_SaveClick then
      self:Btn_SaveClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_Close, UIEventType_Click, function(obj, context)
    if self.Btn_CloseClick then
      self:Btn_CloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_HideAuthorName, UIEventType_Click, function(obj, context)
    if self.Btn_HideAuthorNameClick then
      self:Btn_HideAuthorNameClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rlb_Context, UIEventType_Click, function(obj, context)
    if self.rlb_ContextClick then
      self:rlb_ContextClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rlb_Tittle, UIEventType_LostFocus, function(obj, context)
    if self.TittleLostFocus then
      self:TittleLostFocus(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rlb_Context, UIEventType_LostFocus, function(obj, context)
    if self.ContextLostFocus then
      self:ContextLostFocus(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rlb_Tittle, UIEventType_GainFocus, function(obj, context)
    if self.TittleGainFocus then
      self:TittleGainFocus(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rlb_Context, UIEventType_GainFocus, function(obj, context)
    if self.ContextGainFocus then
      self:ContextGainFocus(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_MaskBtn, UIEventType_Click, function(obj, context)
    if self.Btn_MaskButtonClick then
      self:Btn_MaskButtonClick(obj, context)
    end
  end)
end

function lettersFramePageView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_Save = self.root:getChild("btn_Save")
  self.widgets.btn_Close = self.root:getChild("btn_Close")
  self.widgets.rlb_AuthorName = self.root:getChild("m2_rlb_AuthorName")
  self.widgets.rlb_Tittle = self.root:getChild("m2_rlb_Tittle")
  self.widgets.rlb_Context = self.root:getChild("m2_rlb_Context")
  self.widgets.btn_HideAuthorName = self.root:getChild("btn_HideAuthorName")
  self.widgets.btn_MaskBtn = self.root:getChild("btn_MaskButton")
end
