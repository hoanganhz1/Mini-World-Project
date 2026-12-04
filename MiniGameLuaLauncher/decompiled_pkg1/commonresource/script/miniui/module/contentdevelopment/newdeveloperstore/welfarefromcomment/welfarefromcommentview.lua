local WelfareFromCommentView = Class("WelfareFromCommentView", ClassList.UIBaseView)

function WelfareFromCommentView:Create(param)
  return ClassList.WelfareFromCommentView.new(param)
end

function WelfareFromCommentView:Init(param)
  self.super:Init(param)
  self.pageInfo = {}
  self.screenEdgeOffset = 0
end

function WelfareFromCommentView:InitView()
end

function WelfareFromCommentView:TopButtonRenderer(obj, Name)
  local name = obj:getChild("name")
  name:setText(Name)
end

function WelfareFromCommentView:CreatePage(param)
  GetInst("MiniUIManager"):UniversalCratePage(self.pageInfo, param, nil, self.widgets.backcomponent)
end

function WelfareFromCommentView:closeAllPage()
  GetInst("MiniUIManager"):UniversalCloseAll(self.pageInfo)
end

function WelfareFromCommentView:ShowPage(page, param)
  if GetInst("MiniUIManager"):UniversalShowPage(self.pageInfo, page, param, self.currentPage) then
    self.currentPage = page
  end
end

function WelfareFromCommentView:GetCurrentIndex()
  return self.currentPage
end

function WelfareFromCommentView:GetPageCodeCtrl(page)
  if self.pageInfo and self.pageInfo[page] then
    return self.pageInfo[page].code.ctrl
  end
  return nil
end
