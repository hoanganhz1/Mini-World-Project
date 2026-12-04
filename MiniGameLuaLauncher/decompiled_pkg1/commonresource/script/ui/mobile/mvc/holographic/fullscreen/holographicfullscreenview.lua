local HolographicFullScreenView = Class("HolographicFullScreenView", ClassList.UIBaseView)

function HolographicFullScreenView:Create(param)
  return ClassList.HolographicFullScreenView.new(param)
end

function HolographicFullScreenView:Init()
  self.Img = self:GetChild("Bkg", self.root)
  self.Tip = self:GetChild("Tip", self.root)
end

function HolographicFullScreenView:RefreshView()
  local imgPath = self.define.images[self.define.curent_select_index].path
  local stip = self.define.images[self.define.curent_select_index].stip
  self.Img:SetTexture(imgPath)
  self.Tip:SetText(stip)
end
