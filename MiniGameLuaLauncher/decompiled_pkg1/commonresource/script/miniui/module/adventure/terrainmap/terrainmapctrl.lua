local TerrainMapCtrl = Class("TerrainMapCtrl", ClassList.UIBaseCtrl)

function TerrainMapCtrl:Create(param)
  return ClassList.TerrainMapCtrl.new(param)
end

function TerrainMapCtrl:Init(param)
  self.super:Init(param)
end

function TerrainMapCtrl:Start()
  self.super:Start()
end

function TerrainMapCtrl:Refresh()
  self.super:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  if param then
    self.view:SetMapImage(param.x, param.z, param.t)
  end
end

function TerrainMapCtrl:Reset()
  self.super:Reset()
end

function TerrainMapCtrl:FGUIHandleEvent(eventName)
end

function TerrainMapCtrl:CloseClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("TerrainMapAutoGen")
end
