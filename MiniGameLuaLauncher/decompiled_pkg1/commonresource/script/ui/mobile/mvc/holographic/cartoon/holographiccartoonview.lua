local HolographicCartoonView = Class("HolographicCartoonView", ClassList.UIBaseView)

function HolographicCartoonView:Create(param)
  return ClassList.HolographicCartoonView.new(param)
end

function HolographicCartoonView:Init()
  self.leftImg = self:GetChild("CartoonLeftImg", self.root)
  self.centerImg = self:GetChild("CartoonCenterImg", self.root)
  self.rightImg = self:GetChild("CartoonRightImg", self.root)
  self.tipMask = self:GetChild("CartoonCenterTipMask", self.root)
  self.tip = self:GetChild("CartoonCenterTip", self.root)
  self.page = self:GetChild("CartoonCenterPage", self.root)
  self.tipMask:Show()
  self.leftImg:SetBlendAlpha(0.5)
  self.rightImg:SetBlendAlpha(0.5)
  self.Images = {
    self.leftImg,
    self.centerImg,
    self.rightImg
  }
end

function HolographicCartoonView:RefreshView()
  local ntotal = #self.define.images
  for index, imageFrame in ipairs(self.Images) do
    local n = (self.define.currentImageIndex + index - 1) % ntotal
    if n == 0 then
      n = ntotal
    end
    imageFrame:SetTexture(self.define.images[n].path)
  end
  local n = self.define.currentImageIndex % ntotal + 1
  self.tip:SetText(self.define.images[n].stip)
  self.page:SetText(n .. "/" .. ntotal)
end
