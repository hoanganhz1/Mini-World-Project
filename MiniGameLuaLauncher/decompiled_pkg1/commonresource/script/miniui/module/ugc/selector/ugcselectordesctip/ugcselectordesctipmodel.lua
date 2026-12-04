local UGCSelectorDescTipModel = Class("UGCSelectorDescTipModel", ClassList.UIBaseModel)

function UGCSelectorDescTipModel:Create(param)
  return ClassList.UGCSelectorDescTipModel.new(param)
end

function UGCSelectorDescTipModel:Init(param)
  self.super:Init(param)
end

function UGCSelectorDescTipModel:SetIncomingParam(param)
  param = param or {}
  self.data.isTrigger = false
  self.data.blockId = param.blockId
  self.data.showStr = ""
  local luaBlock = GetInst("VisualCodeCreater"):GetLuaNode(self.data.blockId)
  if luaBlock then
    local def
    local blockDefId = luaBlock.cfg.ID
    local blockType = luaBlock:GetBlockType()
    local showParam = ""
    if blockType == VSBlockType.TriggerBlock then
      self.data.isTrigger = true
      self.data.blockTmpCfg = GetInst("VisualCodeUIHelper"):TriggerEventCfg()
      showParam = GetS(13057) .. ": " .. GetS(300195)
      self.data.showStr = self.data.showStr .. showParam
    else
      local cfg = luaBlock.cfg
      if cfg.type == VCFieldType.LabelValue or cfg.type == VCFieldType.LabelBoolean then
        local menuType
        if luaBlock.owner then
          menuType = luaBlock.owner:GetMenuType()
        end
        local tmpCfg
        if luaBlock.cfg.name == VCBlockName.EventArg and type(luaBlock.cfg.value) == "number" then
          tmpCfg = GetInst("VCBlockCfgMgr"):GetBlocDataByID(luaBlock.cfg.value)
        end
        tmpCfg = tmpCfg or GetInst("VCFunctionMgr"):FunctionArgCfgToBlockCfg(luaBlock.cfg, luaBlock.value, menuType)
        self.data.blockTmpCfg = UgcDeepCopy(tmpCfg)
        self.data.blockTmpCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(self.data.blockTmpCfg)
      else
        self.data.blockTmpCfg = UgcDeepCopy(luaBlock.cfg)
      end
      def = GetInst("VisualCodeDataManager"):GetBlockDef(blockDefId, luaBlock:GetMenuType())
      if def and def.TranParam then
        local params = def.TranParam
        if type(params) == "string" then
          params = string.split(def.TranParam, "|")
        end
        for idx, value in ipairs(params or {}) do
          if value ~= "" then
            local def = GetInst("VisualCodeDataManager"):GetBlockDef(tonumber(value))
            if def and def.BlockName then
              showParam = showParam .. def.BlockName .. (idx == #params and "\227\128\130" or "\227\128\129")
            end
          end
        end
        if showParam ~= "" then
          showParam = GetS(13056) .. ": #c2680ec" .. showParam .. "#n"
        end
      end
      self.data.blockTmpCfg.blockName = def and def.BlockName
      self.data.showStr = self.data.showStr .. showParam
      local redNotice
      if luaBlock.GetIsHasEmpyParam and luaBlock:GetIsHasEmpyParam() then
        redNotice = GetS(300262)
      end
      local originNotic
      if luaBlock.GetIsInvalidEventBlock and luaBlock:GetIsInvalidEventBlock() then
        originNotic = GetS(300263)
      end
      if redNotice or originNotic then
        local notice = redNotice and originNotic and redNotice .. "\239\188\140" .. originNotic or redNotice or originNotic
        self.data.showStr = self.data.showStr .. "\n" .. GetS(13058) .. ": " .. notice
      end
      if def and def.Notes and type(def.Notes) == "number" then
        local notes = "\n" .. GetS(305101) .. ": " .. GetS(def.Notes)
        self.data.showStr = self.data.showStr .. notes
      end
      if (blockType == VSBlockType.Boolean or blockType == VSBlockType.Variable or blockType == VSBlockType.CustomVar) and cfg.output > 0 then
        local paramCsvDef = GetInst("VisualCodeDataManager"):GetCheckTypeName(cfg.output)
        if paramCsvDef then
          local outPut = "\n" .. GetS(300264) .. ": " .. paramCsvDef.Name
          self.data.showStr = self.data.showStr .. outPut
        end
      end
      if blockType == VSBlockType.Condition or blockType == VSBlockType.ConditionElse then
        local normalCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(def)
        if normalCfg.params then
          self.data.blockTmpCfg.params = normalCfg.params
        else
          self.data.blockTmpCfg.params = {}
        end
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
    self.data.blockTmpCfg.nextBlock = nil
    self.data.showStr = GenerateUBBStr(self.data.showStr)
  end
end
