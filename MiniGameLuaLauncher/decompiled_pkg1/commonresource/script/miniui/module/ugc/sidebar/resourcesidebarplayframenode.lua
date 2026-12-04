local ResourceSidebarPlayFrameNode = ClassEx("ResourceSidebarPlayFrameNode")

function ResourceSidebarPlayFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
end

function ResourceSidebarPlayFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitMVC()
    self:InitUI()
  end
  if self._childNode and self._childNode.ctrl and self._childNode.ctrl.Refresh then
    self._childNode.ctrl:Refresh()
  end
end

function ResourceSidebarPlayFrameNode:InitMVC()
  local param = {
    root = self.root
  }
  local ctrl = ClassList.GameBaseSettingFrameCtrl.new(param)
  local view = ClassList.GameBaseSettingFrameView.new(param)
  local model = ClassList.GameBaseSettingFrameModel.new(param)
  ctrl.model = model
  ctrl.view = view
  self._childNode = {
    ctrl = ctrl,
    view = view,
    model = model
  }
  ctrl:Start()
end

function ResourceSidebarPlayFrameNode:InitUI()
end

function ResourceSidebarPlayFrameNode:Reset()
  if self._childNode and self._childNode.ctrl and self._childNode.ctrl.Reset then
    self._childNode.ctrl:Reset()
  end
end

function ResourceSidebarPlayFrameNode:OnRemove()
  if self._childNode and self._childNode.ctrl and self._childNode.ctrl.OnRemove then
    self._childNode.ctrl:OnRemove()
  end
end
