local VisualCodeCmdAddBlock = ClassEx("VisualCodeCmdAddBlock", ClassList.VisualCodeCmdBase)

function VisualCodeCmdAddBlock:Init(param)
  if not param.cfg or not param.id then
    print("VisualCodeCmdAddBlock.param")
  end
  self._cmdData.cfg = table.clone(param.cfg)
  self._cmdData.id = param.id
  self._cmdData.beforeId = param.beforeId
  self._isFromTemp = param.isFromTemp
end

function VisualCodeCmdAddBlock:Execute()
  self.super.Execute(self)
  local cfg = self._cmdData.cfg
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local workSpaceId = MainWorkspace and MainWorkspace:GetId()
  if not self._isFromTemp then
    cfg = GetInst("VisualCodeDataManager"):ChangeCfgDefBeforeCreate(deep_copy_table(cfg), workSpaceId)
  end
  if not cfg then
    return
  end
  local luaNode = GetInst("VisualCodeCreater"):CreateNode(nil, cfg, self._cmdData.id)
  luaNode:SetKeyVal(VisualCodeDef.blockFlgKey.touchDrag, true)
  luaNode:GetUiNode():retain()
  if self._cmdData.id ~= luaNode:GetId() then
    print("VisualCodeCmdAddBlock id :Error")
  end
  if self._cmdData.cfg.id == nil then
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    local vcBlock = MainWorkspace:GetBlockById(self._cmdData.id)
    if vcBlock then
      self._cmdData.cfg = vcBlock:ToTable()
    end
  end
end

function VisualCodeCmdAddBlock:Revoke()
  local cmd = ClassList.VisualCodeCmdRemoveBlock.new(self._cmdData)
  cmd:Execute()
end
