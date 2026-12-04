local AIDescTipModel = Class("AIDescTipModel", ClassList.UIBaseModel)

function AIDescTipModel:Create(param)
  return ClassList.AIDescTipModel.new(param)
end

function AIDescTipModel:Init(param)
  self.super:Init(param)
end

function AIDescTipModel:SetIncomingParam(param)
  param = param or {}
  self.data.blockId = param.blockId
  self.data.showStr = ""
  local luaBlock = GetInst("AIEditorFactory"):GetLuaNode(self.data.blockId)
  if luaBlock then
    local def
    local blockDefId = luaBlock.cfg.ID
    local blockType = luaBlock:GetBlockType()
    local showParam = ""
    local cfg = luaBlock.cfg
    self.data.blockTmpCfg = UgcDeepCopy(luaBlock.cfg)
    def = GetInst("AIDataAdapter"):GetBlockDef(blockDefId, luaBlock:GetMenuType())
    if def and def.TranParam then
      local params = def.TranParam
      if type(params) == "string" then
        params = string.split(def.TranParam, "|")
      end
      for idx, value in ipairs(params or {}) do
        if value ~= "" then
          local def = GetInst("AIDataAdapter"):GetBlockDef(tonumber(value))
          if def and def.defName then
            showParam = showParam .. def.defName .. (idx == #params and "\227\128\130" or "\227\128\129")
          end
        end
      end
      if showParam ~= "" then
        showParam = GetS(13056) .. ": #c2680ec" .. showParam .. "#n"
      end
    end
    self.data.blockTmpCfg.blockName = def and def.defName
    self.data.showStr = self.data.showStr .. showParam
    if def and def.Notes and type(def.Notes) == "number" then
      local notes = "\n" .. GetS(305101) .. ": " .. GetS(def.Notes)
      self.data.showStr = self.data.showStr .. notes
    end
    if (blockType == AIDefine.AIBlockType.Value or blockType == AIDefine.AIBlockType.Variable or blockType == AIDefine.AIBlockType.MapVar) and cfg.output and cfg.output > 0 then
      local paramCsvDef = GetInst("AIDataAdapter"):GetCheckTypeName(cfg.output)
      if paramCsvDef then
        local outPut = "\n" .. GetS(300264) .. ": " .. paramCsvDef.Name
        self.data.showStr = self.data.showStr .. outPut
      end
    end
    self.data.blockTmpCfg.id = 0
    if self.data.blockTmpCfg.params then
      for i = 1, #self.data.blockTmpCfg.params do
        local paramNodes = {}
        for j = 1, #self.data.blockTmpCfg.params[i] do
          self.data.blockTmpCfg.params[i][j].id = 0
          self.data.blockTmpCfg.params[i][j].childParentId = 0
        end
      end
    end
    self.data.blockTmpCfg.children = {}
    self.data.showStr = GenerateUBBStr(self.data.showStr)
  end
end
