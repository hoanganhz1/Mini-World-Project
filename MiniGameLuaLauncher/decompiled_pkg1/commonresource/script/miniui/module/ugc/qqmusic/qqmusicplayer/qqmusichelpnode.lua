local QQMusicHelpNode = Class("QQMusicHelpNode")

function QQMusicHelpNode:Init(param)
  if param then
    self.parent = param.parent
    self.rootNode = param.rootNode
    self.model = param.model
  end
end

function QQMusicHelpNode:InitUI()
  if not self._messagebox and self.rootNode then
    self._messagebox = Window:create()
    self._messagebox:retain()
    self._messagebox:setContentPane(self.rootNode)
    self.rootNode:setPosition(0, 0)
    self._messagebox:center()
    self._messagebox:SetFrameStrata(FS_HIGH)
    local pane = self._messagebox:getContentPane()
    local _button_close = pane:getChild("buttonClose")
    GetInst("MiniUIEventDispatcher"):addEventListener(_button_close, UIEventType_Click, function(obj, content)
      self:HideMessageBox()
    end)
  end
end

function QQMusicHelpNode:ShowHelp()
  if self._messagebox then
    local pane = self._messagebox:getContentPane()
    local mask = pane:getChild("mask")
    local rootSize = GRoot:getInstance():getSize()
    if mask then
      mask:setSize(rootSize.width, rootSize.height)
    end
    GRoot:getInstance():showPopup(self._messagebox)
  end
end

function QQMusicHelpNode:HideMessageBox()
  if self._messagebox then
    GRoot:getInstance():hidePopup(self._messagebox)
  end
end

function QQMusicHelpNode:OnRemove()
  if self._messagebox then
    self._messagebox:release()
    self._messagebox = nil
  end
end
