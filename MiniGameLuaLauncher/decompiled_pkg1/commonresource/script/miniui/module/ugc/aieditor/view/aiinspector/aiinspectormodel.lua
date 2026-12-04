local AIInspectorModel = ClassEx("AIInspectorModel")

function AIInspectorModel:Create(param)
  return ClassList.AIInspectorModel.new(param)
end

function AIInspectorModel:Init(param)
  print("AIInspectorModel:init")
  self.incomingParam = param.incomingParam or {}
  self.uuid = 0
  self.necessaryParam = {}
  self.blockCfg = {}
  self.curSelectedIndex = 1
  self.desc = ""
end

function AIInspectorModel:UpdateData(param)
  self.necessaryParam = {}
  local blockCom = param.block
  local blockType = blockCom:GetBlockType()
  self.blockType = blockType
  self.uuid = blockCom:GetUUID()
  local cfg = blockCom:GetCfg()
  self.blockCfg = cfg
  local params = cfg.params
  for i = 1, #params do
    for j = 1, #params[i] do
      local param = params[i][j]
      if param and param.paramid and GetInst("AIBlockCfgMgr"):IsNecessaryParam(param.paramid) then
        local paramInfo = GetInst("VisualCodeDataManager"):GetParamInfo(param.paramid)
        if paramInfo then
          local data = {
            paramid = param.paramid,
            desc = paramInfo.desc,
            value = param.value,
            enumList = {},
            enumIdx = {}
          }
          local paramDef = paramInfo.csv
          local checkType = paramDef.CheckType
          if checkType then
            local startid = checkType * 10000
            for index = 1, 100 do
              startid = startid + 1
              local enumCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockEnum", startid)
              if not enumCsvDef then
                break
              end
              table.insert(data.enumList, enumCsvDef.Name)
              table.insert(data.enumIdx, enumCsvDef.ID)
            end
          end
          table.insert(self.necessaryParam, data)
        end
      end
    end
  end
end

function AIInspectorModel:GetNecessaryParam()
  return self.necessaryParam
end

function AIInspectorModel:GetCfg()
  return self.blockCfg
end

function AIInspectorModel:SetCurSelectedIndex(idx)
  self.curSelectedIndex = idx
end

function AIInspectorModel:GetCurSelectedIndex(idx)
  return self.curSelectedIndex
end

function AIInspectorModel:GetUUID()
  return self.uuid
end
