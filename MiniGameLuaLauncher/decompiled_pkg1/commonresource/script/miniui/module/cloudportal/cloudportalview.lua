local CloudPortalView = Class("CloudPortalView", ClassList.UIBaseView)

function CloudPortalView:Create(param)
  return ClassList.CloudPortalView.new(param)
end

function CloudPortalView:Init(param)
  self.super:Init(param)
end

function CloudPortalView:UpdateInfo(mapInfo)
  local mapId = mapInfo.mapId or ""
  self.widgets.label1TmplInput:setText(mapId)
  local mapName = mapInfo.mapName or ""
  self.widgets.label2TmplInput:setText(mapName)
  local mapPos = ""
  if type(mapInfo.mapPos) == "table" then
    mapPos = table.concat(mapInfo.mapPos, ",")
  end
  self.widgets.label3TmplInput:setText(mapPos)
end

function CloudPortalView:updateMapId(pText)
  self.widgets.label1TmplInput:setText(pText)
end

function CloudPortalView:updateMapName(pText)
  self.widgets.label2TmplInput:setText(pText)
end
