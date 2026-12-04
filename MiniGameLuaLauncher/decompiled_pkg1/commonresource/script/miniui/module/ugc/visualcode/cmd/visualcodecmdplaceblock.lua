local VisualCodeCmdPlaceBlock = ClassEx("VisualCodeCmdPlaceBlock", ClassList.VisualCodeCmdBase)

function VisualCodeCmdPlaceBlock:Init(param)
  if not param.id or not param.dragInfo then
    print("VisualCodeCmdPickUpBlock.param:Error")
  end
  self._cmdData.dragInfo = param.dragInfo
  self._cmdData.id = param.id
end

function VisualCodeCmdPlaceBlock:Execute()
  self.super.Execute(self)
  local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(self._cmdData.id)
  if luaNode then
    local param = {
      luaBlock = luaNode,
      dragInfo = self._cmdData.dragInfo
    }
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.PLACE_BLOCK, param)
    luaNode:GetUiNode():release()
  end
end

function VisualCodeCmdPlaceBlock:Revoke()
  local cmd = ClassList.VisualCodeCmdPickUpBlock.new(self._cmdData)
  cmd:Execute()
end
