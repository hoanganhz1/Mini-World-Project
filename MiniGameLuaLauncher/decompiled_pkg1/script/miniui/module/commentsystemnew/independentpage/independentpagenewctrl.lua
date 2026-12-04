local IndependentPageNewCtrl = Class("IndependentPageNewCtrl", ClassList.UIBaseCtrl)

function IndependentPageNewCtrl:Create(param)
  return ClassList.IndependentPageNewCtrl.new(param)
end

function IndependentPageNewCtrl:Init(param)
  self.super:Init(param)
end

function IndependentPageNewCtrl:Start()
  self.super:Start()
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.view.root:addRelation(scence, Size_RelationType)
  self.view.list = self.view.root:getChild("list")
  self.input = self.view.root:getChild("input")
  
  local function callBack(text, mode, need, userCallBack)
    self:CommentCallback(text, mode, need, userCallBack)
  end
  
  GetInst("CommentSystemInterfaceNew"):initCommentInput(self.input, callBack, nil)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root:getChild("backImg"), UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("IndependentPageNewAutoGen")
  end)
  self.view.root:SetFrameStrata(FS_MEDIUM)
end

function IndependentPageNewCtrl:Refresh()
  self.super:Refresh()
  GetInst("CommentSystemInterfaceNew"):SetCurInput(self.input)
  self:MountCommentPage()
end

function IndependentPageNewCtrl:MountCommentPage()
  GetInst("MiniUIManager"):OpenUI("mapComment", "miniui/miniworld/commentSystemNew", "MapCommentNewAutoGen", {
    page = 2,
    ArchiveWorldDesc = self.model:GetArchiveMapDesc()
  })
end

function IndependentPageNewCtrl:HideCommentPage()
  GetInst("MiniUIManager"):CloseUI("MapCommentNewAutoGen")
end

function IndependentPageNewCtrl:Reset()
  self.super:Reset()
  self:HideCommentPage()
end

function IndependentPageNewCtrl:FGUIHandleEvent(eventName)
end

function IndependentPageNewCtrl:CommentCallback(text, mode, need, callback)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapComment")
  if not ctrl then
    return
  end
  ctrl:AddComment(text, mode, callback)
end
