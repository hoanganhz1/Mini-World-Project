local ChatBubbleAutoGen = Class("ChatBubbleAutoGen", ClassList.MiniUICommonNodeClass)
local ChatBubbleCtrl, ChatBubbleModel, ChatBubbleView = GetInst("MiniUIManager"):GetMVC("ChatBubbleAutoGen")

function ChatBubbleAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ChatBubbleAutoGen", {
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

function ChatBubbleAutoGen:onShow()
  self.ctrl:Refresh()
end

function ChatBubbleAutoGen:onHide()
  self.ctrl:Reset()
end

function ChatBubbleAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ChatBubbleCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_mask, UIEventType_Click, function(obj, context)
    if self.Btn_maskClick then
      self:Btn_maskClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameList, UIEventType_ClickItem, function(obj, context)
    if self.PhraseListClickItem then
      self:PhraseListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.frameList, "GList.itemRenderer", function(comp, idx, obj)
    if self.PhraseListItemRenderer then
      self:PhraseListItemRenderer(comp, idx, obj)
    end
  end)
end

function ChatBubbleView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_mask = self.root:getChild("btn_mask")
  self.widgets.frameList = self.root:getChildByPath("Frame.List")
  self.widgets.frameList = tolua.cast(self.widgets.frameList, "miniui.GList")
  self.widgets.listBg = self.root:getChildByPath("Frame.listBg")
end
