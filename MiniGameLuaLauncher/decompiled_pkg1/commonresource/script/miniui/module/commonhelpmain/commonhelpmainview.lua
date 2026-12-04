local commonHelpMainView = Class("commonHelpMainView", ClassList.UIBaseView)

function commonHelpMainView:Create(param)
  return ClassList.commonHelpMainView.new(param)
end

function commonHelpMainView:Init(param)
  self.super:Init(param)
end

function commonHelpMainView:InitView(param)
  local lbl_title = self.root:getChild("lbl_title")
  if param.title then
    lbl_title:setText(param.title or "")
  end
  local lbl_desc = self.root:getChildByPath("helpDesc.lbl_desc")
  if param.desc then
    lbl_desc:setText(param.desc or "")
  end
  if param.frameStrata and param.frameLevel then
    self.root:SetFrameStrata(param.frameStrata)
    self.root:SetFrameLevel(param.frameLevel)
  end
end

return commonHelpMainView
