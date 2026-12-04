local VisualCodeCmdPickUpBlock = ClassEx("VisualCodeCmdPickUpBlock", ClassList.VisualCodeCmdBase)

function VisualCodeCmdPickUpBlock:Init(param)
  if not param.id or not param.dragInfo then
    print("VisualCodeCmdPickUpBlock.param:Error")
  end
  self._cmdData.id = param.id
  self._cmdData.dragInfo = param.dragInfo
end

function VisualCodeCmdPickUpBlock:Execute()
  self.super.Execute(self)
  local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(self._cmdData.id)
  if luaNode then
    luaNode:PickUp()
    luaNode:GetUiNode():retain()
    luaNode:RemoveFromParent()
  end
end

function VisualCodeCmdPickUpBlock:Revoke()
  local cmd = ClassList.VisualCodeCmdPlaceBlock.new(self._cmdData)
  cmd:Execute()
end
