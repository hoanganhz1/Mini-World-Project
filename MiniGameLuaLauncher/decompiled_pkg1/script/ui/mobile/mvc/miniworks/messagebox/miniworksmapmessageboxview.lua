local MiniWorksMapMessageBoxView = Class("MiniWorksMapMessageBoxView", ClassList.UIBaseView)

function MiniWorksMapMessageBoxView:Create(param)
  return ClassList.MiniWorksMapMessageBoxView.new(param)
end

function MiniWorksMapMessageBoxView:Init()
  self.m_contentTxt = self:GetChild("Content")
end

function MiniWorksMapMessageBoxView:SetContent(txt)
  local txt = txt or ""
  self.m_contentTxt:clearHistory()
  self.m_contentTxt:SetText(txt, 55, 54, 47)
end
