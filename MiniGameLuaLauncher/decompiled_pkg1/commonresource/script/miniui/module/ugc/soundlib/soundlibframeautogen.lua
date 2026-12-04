local SoundLibFrameAutoGen = ClassEx("SoundLibFrameAutoGen", ClassList.MiniUICommonNodeClass)
local SoundLibFrameCtrl, SoundLibFrameModel, SoundLibFrameView = GetInst("MiniUIManager"):GetMVC("SoundLibFrameAutoGen")

function SoundLibFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SoundLibFrameAutoGen", {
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

function SoundLibFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function SoundLibFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function SoundLibFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SoundLibFrameCtrl:RegisterUIEvents()
  self.view.widgets.mask:addEventListener(UIEventType_Click, function(context)
    if self.OnBgMaskClicked then
      self:OnBgMaskClicked()
    end
  end)
  self.view.widgets.closeBtn:addEventListener(UIEventType_Click, function(context)
    if self.CloseBtnClicked then
      self:CloseBtnClicked()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tabList, "GList.itemRenderer", function(comp, idx, obj)
    if self.view.TabListItemRenderer then
      self.view:TabListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.tabList:addEventListener(UIEventType_ClickItem, function(context)
    if self.TabListClickItem then
      self:TabListClickItem(context)
    end
  end)
  self.view.widgets.tabList:addEventListener(UIEventType_RightClickItem, function(context)
    if self.TabListClickItem then
      self:TabListClickItem(context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.soundList, "GList.itemRenderer", function(comp, idx, obj)
    if self.view.SoundListItemRenderer then
      self.view:SoundListItemRenderer(comp, idx, obj)
    end
  end)
  self.view.widgets.soundList:addEventListener(UIEventType_ClickItem, function(context)
    if self.SoundListClickItem then
      self:SoundListClickItem(context)
    end
  end)
  self.view.widgets.soundList:addEventListener(UIEventType_RightClickItem, function(context)
    if self.SoundListClickItem then
      self:SoundListClickItem(context)
    end
  end)
  self.view.widgets.okBtn:addEventListener(UIEventType_Click, function(context)
    if self.OKBtnClicked then
      self:OKBtnClicked()
    end
  end)
  self.view.widgets.playBtn:addEventListener(UIEventType_Click, function(context)
    if self.PlayBtnClicked then
      self:PlayBtnClicked()
    end
  end)
  self.view.widgets.stopBtn:addEventListener(UIEventType_Click, function(context)
    if self.StopBtnClicked then
      self:StopBtnClicked()
    end
  end)
end

function SoundLibFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mask = self.root:getChild("mask")
  self.widgets.main = self.root:getChild("main")
  self.widgets.titleNode = self.widgets.main:getChild("titleNode")
  self.widgets.titleTxt = self.widgets.titleNode:getChild("title")
  self.widgets.closeBtn = self.widgets.titleNode:getChild("btn")
  self.widgets.tabList = self.widgets.main:getChild("tabList")
  self.widgets.soundList = self.widgets.main:getChild("soundList")
  self.widgets.okBtn = self.widgets.main:getChild("okBtn")
  self.widgets.playBtn = self.widgets.main:getChild("playBtn")
  self.widgets.stopBtn = self.widgets.main:getChild("stopBtn")
  self.widgets.tickBtn = self.widgets.main:getChild("tickBtn")
end
