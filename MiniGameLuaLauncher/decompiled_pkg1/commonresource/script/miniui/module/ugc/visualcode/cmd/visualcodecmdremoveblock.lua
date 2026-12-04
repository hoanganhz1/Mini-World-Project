local VisualCodeCmdRemoveBlock = ClassEx("VisualCodeCmdRemoveBlock", ClassList.VisualCodeCmdBase)

function VisualCodeCmdRemoveBlock:Init(param)
  if not param.cfg or not param.id then
    print("VisualCodeCmdAddBlock.param:Error")
  end
  self._cmdData.cfg = table.clone(param.cfg)
  self._cmdData.id = param.id
  self._cmdData.beforeId = param.beforeId
  self._cmdData.isClearAll = param.isClearAll
end

function VisualCodeCmdRemoveBlock:Execute()
  self.super.Execute(self)
  local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(self._cmdData.id)
  if luaNode then
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLEAR_SELECT_BLOCK, luaNode)
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLICK_EMPTY)
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    local blockType = luaNode:GetBlockType()
    if blockType == VSBlockType.Function then
      self._cmdData.cfg = table.clone(MainWorkspace:GetBlockById(self._cmdData.id):ToTable())
    end
    luaNode:RemoveFromParent()
    luaNode:GetUiNode():release()
    luaNode:RemoveNode()
    MainWorkspace:DeleteBlockById(self._cmdData.id)
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SYNC_BLOCK_RECT)
    if blockType == VSBlockType.Function and not self._cmdData.isClearAll then
      GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.REFRESH_FUNCTION_LIST)
    end
    if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() and (blockType == VSBlockType.Event or blockType == VSBlockType.Function or blockType == VSBlockType.TriggerBlock) then
      self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_ARRANGE_WORKSPACE)
    end
  end
end

function VisualCodeCmdRemoveBlock:Revoke()
  local cmd = ClassList.VisualCodeCmdAddBlock.new(self._cmdData)
  cmd:Execute()
  local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(self._cmdData.id)
  if luaNode then
    local blockType = luaNode:GetBlockType()
    if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
      local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
      if blockType == VSBlockType.Event or blockType == VSBlockType.Function or blockType == VSBlockType.TriggerBlock then
        MainWorkspace:InsertEventTopBlock(self._cmdData.id, self._cmdData.beforeId)
      else
        MainWorkspace:InsertNormalTopBlock(self._cmdData.id, self._cmdData.beforeId)
      end
      self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_ARRANGE_WORKSPACE, {
        id = self._cmdData.id
      })
    end
  end
end
