local TerrainMapView = Class("TerrainMapView", ClassList.UIBaseView)

function TerrainMapView:Create(param)
  return ClassList.TerrainMapView.new(param)
end

function TerrainMapView:Init(param)
  self.terrainMapIcon = {
    [1039] = "ui://adventure/adventure_terrainMap/images/icon_rainforest",
    [1002] = "ui://adventure/adventure_terrainMap/images/icon_rainforest",
    [1013] = "ui://adventure/adventure_terrainMap/images/icon_rainforest",
    [1019] = "ui://adventure/adventure_terrainMap/images/icon_beach",
    [1008] = "ui://adventure/adventure_terrainMap/images/icon_snowMountain",
    [1056] = "ui://adventure/adventure_terrainMap/images/icon_snowMountain",
    [1057] = "ui://adventure/adventure_terrainMap/images/icon_snowMountain",
    [1058] = "ui://adventure/adventure_terrainMap/images/icon_snowMountain",
    [1059] = "ui://adventure/adventure_terrainMap/images/icon_snowMountain",
    [1060] = "ui://adventure/adventure_terrainMap/images/icon_snowMountain",
    [1061] = "ui://adventure/adventure_terrainMap/images/icon_snowMountain",
    [1062] = "ui://adventure/adventure_terrainMap/images/icon_snowMountain",
    [1063] = "ui://adventure/adventure_terrainMap/images/icon_snowMountain",
    [1010] = "ui://adventure/adventure_terrainMap/images/icon_snowMountain",
    [1016] = "ui://adventure/adventure_terrainMap/images/icon_snowMountain"
  }
  self.terrainMapNameIndex = {
    [2] = 39,
    [3] = 2,
    [4] = 8,
    [5] = 19
  }
end

function TerrainMapView:initView()
  self.widgets.letter:setURL("ui/mobile/texture2/bigtex/img_letter_treasure.png")
  self.widgets.mapMark:setURL("ui/mobile/texture2/bigtex/img_map_zz.png")
end

function TerrainMapView:SetMapImage(x, z, terrainID)
  if not (x and z) or not terrainID then
    return
  end
  local bottomx = x - 491
  local bottomz = z - 255
  local texture = PixelMapMgr:GetInstanceLua():GetCurrentPixelMap():GetTextrureDataCustom(bottomx, bottomz, 982, 500)
  if texture then
    local ss = string.format(" %s   (%d , %d) ", GetS(532), x, z)
    self.widgets.mapImage:setTexture(texture)
    self.widgets.mapCoordinateTitle:setText(ss)
    self.widgets.letter:setURL("ui/mobile/texture2/bigtex/img_letter_treasure.png")
    self.widgets.mapMark:setURL("ui/mobile/texture2/bigtex/img_map_zz.png")
    self.widgets.locationMarkIcon:getChild("n1"):setURL(self.terrainMapIcon[terrainID] or "")
    local name = ""
    local index = self.terrainMapNameIndex[G_TerrainID2GroupId(terrainID)]
    if index then
      local def = DefMgr:getBiomeDef(index)
      if def and def.Name then
        name = def.Name
      end
    end
    self.widgets.locationMarkIconName:setText(name)
  end
end
