local TreasureMainMapCtrl = Class("TreasureMainMapCtrl", ClassList.UIBaseCtrl)

function TreasureMainMapCtrl:Create(param)
  return ClassList.TreasureMainMapCtrl.new(param)
end

function TreasureMainMapCtrl:Init(param)
  self.super:Init(param)
end

function TreasureMainMapCtrl:Start()
  self.super:Start()
  self.rootNode = self.view.root
  if not self.rootNode then
    return
  end
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.rootNode:addRelation(scence, Center_Center_RelationType)
  self.rootNode:SetFrameStrata(FS_MEDIUM)
  self.rootNode:SetFrameLevel(2000)
  self.close = self.rootNode:getChild("close")
  GetInst("MiniUIEventDispatcher"):addEventListener(self.close, UIEventType_Click, function()
    GetInst("MiniUIManager"):CloseUI("TreasureMainMapAutoGen")
  end)
end

function TreasureMainMapCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  if param then
    self.view:SetMapImage(param.x, param.z)
  end
end

function TreasureMainMapCtrl:Reset()
  self.super:Reset()
  if CurMainPlayer then
    CurMainPlayer:applyEquips(EQUIP_WEAPON)
    CurMainPlayer:switchCurrentItem()
  end
end

function TreasureMainMapCtrl:FGUIHandleEvent(eventName)
end
