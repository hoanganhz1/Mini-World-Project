local ExplainFrameView = ClassEx("ExplainFrameView", ClassList.UIBaseView)

function ExplainFrameView:Create(param)
  return ClassList.ExplainFrameView.new(param)
end

function ExplainFrameView:Init()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2700)
end

function ExplainFrameView:Update(param)
  if not param then
    return
  end
  self.widgets.title:setText(param.titleStr or "")
  self.widgets.content:setText(param.contentStr or "")
  if param.frameLevel then
    self.root:SetFrameLevel(param.frameLevel)
  end
end
