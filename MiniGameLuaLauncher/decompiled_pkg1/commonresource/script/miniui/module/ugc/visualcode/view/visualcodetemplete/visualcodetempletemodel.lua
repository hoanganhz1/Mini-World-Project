local VisualCodeTempleteModel = ClassEx("VisualCodeTempleteModel")

function VisualCodeTempleteModel:Create(param)
  return ClassList.VisualCodeTempleteModel.new(param)
end

function VisualCodeTempleteModel:Init(param)
  self.CurtempType = VisualCodeDef.TemplateType.OFFICIAL
end

function VisualCodeTempleteModel:InitData()
  local tmpCfg = UGCGetInst("UGCRemoteConfig"):GetConfigByKey("blockTemplete")
  self.data = {}
  if not UGCGetInst("UGCRemoteConfig"):GetIsOpenBlockTemplete() then
    return
  end
  if tmpCfg then
    if UGCGetInst("UGCRemoteConfig"):GetIsCanUseCreateTemplete() then
      for index, value in ipairs(tmpCfg) do
        local cfg = UgcDeepCopy(value)
        table.insert(self.data, cfg)
      end
    else
      local nowVersion = GetClientInfo():clientVersion()
      for index, value in ipairs(tmpCfg) do
        if value.open == 1 and nowVersion >= GetClientInfo():clientVersionFromStr(value.version) and self:CheckActor(value.actor) then
          local cfg = UgcDeepCopy(value)
          table.insert(self.data, cfg)
        end
      end
    end
  end
end

function VisualCodeTempleteModel:CheckActor(filter)
  if filter then
    if filter == "999" then
      return true
    end
    local nums = string.split(filter, ",")
    local actorType = GetInst("VisualCodeUIHelper").actorType
    if nums and actorType ~= nil then
      for key, value in pairs(nums) do
        if actorType == tonumber(value) then
          return true
        end
      end
    end
  end
  return false
end

function VisualCodeTempleteModel:GetList()
  if self.CurtempType == VisualCodeDef.TemplateType.OFFICIAL then
    return self.data
  else
    return GetInst("VisualCodeService"):GetUploadList()
  end
end

function VisualCodeTempleteModel:SetCurTemplateType(value)
  self.CurtempType = value or VisualCodeDef.TemplateType.OFFICIAL
end

function VisualCodeTempleteModel:GetCurTemplateType()
  return self.CurtempType
end
