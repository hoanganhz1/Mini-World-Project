local MiniUIUploadMapAskDlg = Class("MiniUIUploadMapAskDlg", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIUploadMapAskDlg")

function MiniUIUploadMapAskDlg:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.view = ClassList.MiniUIUploadMapAskDlgView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
end

function MiniUIUploadMapAskDlg:init(_param)
  if not self.rootNode then
    return
  end
  self.callback = _param.callback
  self.view:init(_param)
  self.enableEscapeClose = true
end

function MiniUIUploadMapAskDlg:onShow()
end

function MiniUIUploadMapAskDlg:onHide()
end

function MiniUIUploadMapAskDlg:onRemove()
end

function MiniUIUploadMapAskDlg:onClick(_type)
  if GetInst("MiniUIManager"):IsShown("MiniUIUploadMapAskDlg") then
    GetInst("MiniUIManager"):CloseUI("MiniUIUploadMapAskDlg")
  end
  if self.callback then
    self.callback(_type)
  end
end
