local GuideSkipDialogCtrl = Class("GuideSkipDialogCtrl", ClassList.MiniUICommonNodeClass)
F12_RELOAD("GuideSkipDialogCtrl")

local function _DebugGuideLog(...)
  DebugGuideLog("GuideSkipDialogCtrl", ...)
end

function GuideSkipDialogCtrl:init(_param)
  self.param = _param
  if not self.param then
    error("[GuideSkipDialogCtrl:init]param is nil")
    return
  end
  _DebugGuideLog("onLoad-begin")
  if not self.rootNode then
    return
  end
  if _param.viewName then
    self.view = ClassList[_param.viewName]:new()
  else
    self.view = ClassList.GuideSkipDialogView:new()
  end
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:init(_param)
  self:onScreenAdapt()
end

function GuideSkipDialogCtrl:onScreenAdapt()
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  if not root then
    GetInst("MiniUISceneMgr"):loadScene("MiniUICommonScene")
    root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(root, Size_RelationType)
  self.rootNode:SetFrameStrata(FS_HIGH)
  self.rootNode:SetFrameLevel(2100)
end

function GuideSkipDialogCtrl:doConfirm()
  if self.param and self.param.confirm and self.param.confirm.callback then
    self.param.confirm.callback()
  end
  if not self.param.keep then
    GetInst("MiniUIManager"):CloseUI("GuideSkipDialogCtrl")
  end
end

function GuideSkipDialogCtrl:doCancel()
  if self.param and self.param.cancel and self.param.cancel.callback then
    self.param.cancel.callback()
  end
  if not self.param.keep then
    GetInst("MiniUIManager"):CloseUI("GuideSkipDialogCtrl")
  end
end
