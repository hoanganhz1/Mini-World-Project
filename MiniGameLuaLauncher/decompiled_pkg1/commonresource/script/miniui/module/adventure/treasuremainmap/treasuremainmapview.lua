local TreasureMainMapView = Class("TreasureMainMapView", ClassList.UIBaseView)

function TreasureMainMapView:Create(param)
  return ClassList.TreasureMainMapView.new(param)
end

function TreasureMainMapView:Init(param)
  self.super:Init(param)
  self.mapImage = self.root:getChild("mapImg")
  self.text = self.root:getChildByPath("label.n1")
  self.letter = self.root:getChild("letter")
  self.bkg = self.root:getChild("bkg")
end

function TreasureMainMapView:SetMapImage(x, z)
  local bottomx = (x - 30) * 16
  local bottomz = (z - 15) * 16
  local texture = PixelMapMgr:GetInstanceLua():GetCurrentPixelMap():GetTextrureDataCustom(bottomx, bottomz, 976, 496)
  self.mapImage:setTexture(texture)
  local ss = string.format(" %s   (%d , %d) ", GetS(532), x * 16, z * 16)
  self.text:setText(ss)
  self.letter:setURL("ui/mobile/texture2/bigtex/img_letter_treasure.png")
  self.bkg:setURL("ui/mobile/texture2/bigtex/img_map_zz.png")
end
