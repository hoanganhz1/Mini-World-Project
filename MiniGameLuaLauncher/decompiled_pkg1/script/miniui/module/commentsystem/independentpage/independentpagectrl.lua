local IndependentPageCtrl = Class("IndependentPageCtrl", ClassList.UIBaseCtrl)

function IndependentPageCtrl:Create(param)
  return ClassList.IndependentPageCtrl.new(param)
end

function IndependentPageCtrl:Init(param)
  self.super:Init(param)
end

function IndependentPageCtrl:Start()
  self.super:Start()
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.view.root:addRelation(scence, Size_RelationType)
  self.view.list = self.view.root:getChild("list")
  self.input = self.view.root:getChild("input")
  
  local function callBack(text, mode, need, userCallBack)
    self:CommentCallback(text, mode, need, userCallBack)
  end
  
  GetInst("CommentSystemInterface"):initCommentInput(self.input, callBack, nil)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root:getChild("backImg"), UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("IndependentPageAutoGen")
  end)
  self.view.root:SetFrameStrata(FS_MEDIUM)
end

function IndependentPageCtrl:Refresh()
  self.super:Refresh()
  GetInst("CommentSystemInterface"):SetCurInput(self.input)
  self:MountCommentPage()
end

function IndependentPageCtrl:MountCommentPage()
  GetInst("MiniUIManager"):OpenUI("mapComment", "miniui/miniworld/commentSystem", "MapCommentAutoGen", {
    page = 2,
    ArchiveWorldDesc = self.model:GetArchiveMapDesc()
  })
end

function IndependentPageCtrl:HideCommentPage()
  GetInst("MiniUIManager"):CloseUI("MapCommentAutoGen")
end

function IndependentPageCtrl:Reset()
  self.super:Reset()
  self:HideCommentPage()
end

function IndependentPageCtrl:FGUIHandleEvent(eventName)
end

function IndependentPageCtrl:CommentCallback(text, mode, need, callback)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapComment")
  if not ctrl then
    return
  end
  ctrl:AddComment(text, mode, callback)
end
