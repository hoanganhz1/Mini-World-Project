local ResPoolNameFolderAutoGen = Class("ResPoolNameFolderAutoGen", ClassList.MiniUICommonNodeClass)
local ResPoolNameFolderCtrl, ResPoolNameFolderModel, ResPoolNameFolderView = GetInst("MiniUIManager"):GetMVC("ResPoolNameFolderAutoGen")

function ResPoolNameFolderAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ResPoolNameFolderAutoGen", {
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

function ResPoolNameFolderAutoGen:onShow()
  self.ctrl:Refresh()
end

function ResPoolNameFolderAutoGen:onHide()
  self.ctrl:Reset()
end

function ResPoolNameFolderAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ResPoolNameFolderCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameButton_close, UIEventType_Click, function(obj, context)
    if self.FrameButton_closeClick then
      self:FrameButton_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameButton_sure, UIEventType_Click, function(obj, context)
    if self.FrameButton_sureClick then
      self:FrameButton_sureClick(obj, context)
    end
  end)
end

function ResPoolNameFolderView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameButton_close = self.root:getChildByPath("frame.button_close")
  self.widgets.frameButton_sure = self.root:getChildByPath("frame.button_sure")
end
