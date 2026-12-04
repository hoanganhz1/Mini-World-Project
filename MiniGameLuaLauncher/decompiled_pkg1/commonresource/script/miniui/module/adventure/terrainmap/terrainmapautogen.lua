local TerrainMapAutoGen = Class("TerrainMapAutoGen", ClassList.MiniUICommonNodeClass)
local TerrainMapCtrl, TerrainMapModel, TerrainMapView = GetInst("MiniUIManager"):GetMVC("TerrainMapAutoGen")

function TerrainMapAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TerrainMapAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function TerrainMapAutoGen:onShow()
  self.ctrl:Refresh()
end

function TerrainMapAutoGen:onHide()
  self.ctrl:Reset()
end

function TerrainMapAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TerrainMapCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.close, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
end

function TerrainMapView:GetHandleNodes()
  self.widgets = {}
  self.widgets.letter = self.root:getChild("m1_letter")
  self.widgets.mapImage = self.root:getChild("m1_mapImage")
  self.widgets.mapMark = self.root:getChild("m1_mapMark")
  self.widgets.mapCoordinateTitle = self.root:getChildByPath("m1_mapCoordinate.m1_title")
  self.widgets.mapCoordinate = self.root:getChild("m1_mapCoordinate")
  self.widgets.locationMarkMark = self.root:getChildByPath("m1_locationMark.m1_mark")
  self.widgets.locationMarkLocation = self.root:getChildByPath("m1_locationMark.m1_location")
  self.widgets.locationMarkIconName = self.root:getChildByPath("m1_locationMark.m1_icon.m1_name")
  self.widgets.locationMarkIcon = self.root:getChildByPath("m1_locationMark.m1_icon")
  self.widgets.locationMark = self.root:getChild("m1_locationMark")
  self.widgets.close = self.root:getChild("m1_close")
end
