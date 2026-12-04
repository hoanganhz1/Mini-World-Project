local MiniUIUploadMapTipsView = Class("MiniUIUploadMapTipsView")

function MiniUIUploadMapTipsView:init(_param)
  if not self.rootNode then
    return
  end
  self.btn_useWWAN = self.rootNode:getChildByPath("btn_useWWAN")
  self.btn_laterOnWifi = self.rootNode:getChildByPath("btn_laterOnWifi")
  self.btn_close = self.rootNode:getChildByPath("btn_close")
  self:registerEventCallbacks()
  local MapInfo = _param.MapInfo
  MapInfo = MapInfo or {
    worldId = CurWorld:getOWID()
  }
  local label_content = self.rootNode:getChildByPath("t_content")
  label_content:setText(GetS(55140, string.format("%0.2f", OWorldUtils:getMapSize(MapInfo.worldId) / 1048576)))
  self.rootNode:SetFrameStrata(FS_HIGH)
  self.rootNode:SetFrameLevel(7000)
end

function MiniUIUploadMapTipsView:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_useWWAN, UIEventType_Click, function(obj, context)
    if self.owner.onClick then
      self.owner:onClick("OK")
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_laterOnWifi, UIEventType_Click, function(obj, context)
    if self.owner.onClick then
      self.owner:onClick("Later")
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_close, UIEventType_Click, function(obj, context)
    if self.owner.onClick then
      self.owner:onClick("Cancel")
    end
  end)
end
