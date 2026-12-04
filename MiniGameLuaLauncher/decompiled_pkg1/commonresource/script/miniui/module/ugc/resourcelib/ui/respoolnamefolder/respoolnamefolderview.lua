local ResPoolNameFolderView = Class("ResPoolNameFolderView", ClassList.UIBaseView)

function ResPoolNameFolderView:Create(param)
  return ClassList.ResPoolNameFolderView.new(param)
end

function ResPoolNameFolderView:Init(param)
  self.super:Init(param)
end

function ResPoolNameFolderView:InitView()
  self.widgets.eidtor = self.root:getChildByPath("frame.edit")
end

function ResPoolNameFolderView:GetText()
  return self.widgets.eidtor:getText()
end
