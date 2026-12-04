local music_sharenumView = Class("music_sharenumView", ClassList.UIBaseView)

function music_sharenumView:Create(param)
  return ClassList.music_sharenumView.new(param)
end

function music_sharenumView:Init(param)
  self.root = param.root
  if self.root then
    self.root:SetFrameLevel(5051)
  end
end
