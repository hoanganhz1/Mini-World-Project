local CreateServer_noticeView = Class("CreateServer_noticeView", ClassList.UIBaseView)

function CreateServer_noticeView:Create(param)
  return ClassList.CreateServer_noticeView.new(param)
end

function CreateServer_noticeView:Init(param)
  self.super:Init(param)
end

function CreateServer_noticeView:InitView()
  self.widgets.input_notice = self.root:getChild("input_notice")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function CreateServer_noticeView:GetNotice()
  return self.widgets.input_notice:getText()
end

function CreateServer_noticeView:ClearNotice()
  self.widgets.input_notice:setText("")
end

function CreateServer_noticeView:SetNotice(val)
  self.widgets.input_notice:setText(val)
end

function CreateServer_noticeView:GetNoticeOnce()
  return self.widgets.check:isSelected()
end
