local ComponentsMgr = UGCClass("ComponentsMgr")
local instance

function ComponentsMgr:GetInst()
  if not instance then
    instance = UGCClassList.ComponentsMgr.instance()
  end
  return instance
end

function ComponentsMgr:Init()
end

function ComponentsMgr:OnInit()
  self:LoadComponentCfg()
  self.ScriptInfo = {}
  self.enums = {}
  CmpEnum = self.enums
  ComponentClassListDev = {}
  local scriptEnvMgr = UGCGetInst("ScriptEnvMgr")
  local flag = false
  if ComponentClassList then
    for key, value in pairs(ComponentClassList) do
      local info = {
        name = key,
        def = value,
        displayName = value.displayName or key
      }
      if self.componentCfg[key] == nil then
        info.sourceType = ComponentSourceType.ScriptPrivate
      else
        info.sourceType = ComponentSourceType.Script
      end
      info.sourceType = ComponentSourceType.Script
      if value.propertys then
        info.propertys = self:ChangeAllParamToDef(value.propertys)
        if info.propertys then
          local spTab = {}
          for cName, property in pairs(info.propertys) do
            table.insert(spTab, {
              name = cName,
              sort = property.initSort or 10000,
              property = property,
              type = ParamHelper.ParamTypeToEnum(property.type)
            })
          end
          table.sort(spTab, function(a, b)
            return a.sort < b.sort
          end)
          value._sortPropertyKeys_ = spTab
          info.sortPropertys = spTab
        end
      end
      info.fnArgs = value.fnArgs
      local enums = {}
      flag = false
      for pkey, v in pairs(value) do
        local t = ParamHelper.ParamTypeToEnum(v)
        if t == ScriptParamType.Enum then
          enums[pkey] = UgcDeepCopyEx(v)
          flag = true
        end
      end
      if flag then
        self.enums[key] = enums
        scriptEnvMgr:AddEnum(key, enums)
      end
      self.ScriptInfo[key] = info
    end
  end
end

function ComponentsMgr:OnClear()
end

function ComponentsMgr:ReLoadCmp()
  if GetClientInfo():isPC() and GetClientInfo():getApiId() == 999 then
    local list = {}
    for key, value in pairs(ComponentClassList) do
      local path = value.___classPath___
      if path then
        table.insert(list, path)
        package.loaded[path] = nil
      end
    end
    ComponentClassList = {}
    for i = 1, #list do
      require(list[i])
    end
    package.loaded["luascript/ugc/framework/actions/ActionLine.lua"] = nil
    require("luascript/ugc/framework/actions/ActionLine.lua")
    package.loaded["luascript/ugc/framework/actions/ActionCircle.lua"] = nil
    require("luascript/ugc/framework/actions/ActionCircle.lua")
    package.loaded["luascript/ugc/framework/actions/ActionPendulum.lua"] = nil
    require("luascript/ugc/framework/actions/ActionPendulum.lua")
    package.loaded["luascript/ugc/framework/actions/ActionScale.lua"] = nil
    require("luascript/ugc/framework/actions/ActionScale.lua")
  end
end

function ComponentsMgr:GetComponentCfg()
  return self.componentCfg
end

function ComponentsMgr:LoadComponentCfg()
  local configs = {}
  local csvConfig = GetInst("CsvConfig")
  local lineSize = csvConfig:GetLineNum("ComponentConfig")
  for i = 1, lineSize do
    local row = csvConfig:GetOneLineValues("ComponentConfig", i)
    local cfg = {}
    configs[row.ScriptPath] = cfg
    cfg.Filter = {}
    if row.Filter and row.Filter ~= "" then
      local filter = string.split(row.Filter, ",")
      for n = 1, #filter do
        cfg.Filter[tonumber(filter[n])] = true
      end
    end
    cfg.Source = row.Source
  end
  self.componentCfg = configs
end

function ComponentsMgr:OnDestroy()
  self.ScriptInfo = {}
  self.componentCfg = {}
  self.enums = nil
  CmpEnum = nil
  ComponentClassListDev = {}
  instance = nil
end

function ComponentsMgr:LoadScriptDef(name, path, sourceType)
  if self.ScriptInfo[name] then
    return
  end
  local scriptEnvMgr = UGCGetInst("ScriptEnvMgr")
  local tb = scriptEnvMgr:LoadComponent(name, path)
  if tb then
    if type(tb.propertys) ~= "table" then
      tb.propertys = nil
    end
    if type(tb.fnArgs) ~= "table" then
      tb.fnArgs = nil
    end
    local def = ComponentClass(name, tb, true)
    if not def then
      return
    end
    local info = {
      name = name,
      def = def,
      sourceType = sourceType,
      displayName = def.displayName or name
    }
    if def.propertys then
      info.propertys = self:ChangeAllParamToDef(def.propertys)
    end
    info.fnArgs = def.fnArgs
    local enums = {}
    local flag = false
    for pkey, v in pairs(tb) do
      local t = ParamHelper.ParamTypeToEnum(v)
      if t == ScriptParamType.Enum then
        enums[pkey] = UgcDeepCopyEx(v)
        flag = true
      end
    end
    if flag then
      self.enums[name] = enums
      scriptEnvMgr:AddEnum(name, enums)
    end
    self.ScriptInfo[name] = info
  end
end

function ComponentsMgr:RemoveScriptDef(name)
  if name and self.ScriptInfo[name] then
    self.ScriptInfo[name] = nil
    ComponentClassListDev[name] = nil
    self.enums[name] = nil
    UGCGetInst("ScriptEnvMgr"):RemoveEnum(name)
  end
end

function ComponentsMgr:ChangeAllParamToDef(propertys)
  if not propertys then
    return
  end
  local newPropertys = {}
  for key, value in pairs(propertys) do
    newPropertys[key] = self:ChangeParamToDef(value)
  end
  return newPropertys
end

function ComponentsMgr:CheckIsDef(value)
  if rawget(value, "ToTable") ~= nil then
    return true
  end
  return false
end

local mustDefAllType = {
  [ScriptParamType.CheckList] = true,
  [ScriptParamType.GroupView] = true,
  [ScriptParamType.Enum] = true,
  [ScriptParamType.Array] = true
}

function ComponentsMgr:ChangeParamToDef(propertyValue)
  if not propertyValue then
    return
  end
  local vparamType = type(propertyValue)
  local property = {}
  if vparamType == "table" then
    if propertyValue.type then
      local paramType = ParamHelper.ParamTypeToEnum(propertyValue.type)
      if paramType then
        if paramType == ScriptParamType.Enum then
          if self:CheckIsDef(propertyValue.type) then
            return nil
          end
          property.type = UgcDeepCopyEx(propertyValue.type)
        else
          if paramType == ScriptParamType.Array then
            local itemType = ParamHelper.ParamTypeToEnum(propertyValue.itemType)
            if not itemType then
              return nil
            end
            property.itemType = ParamHelper.ParamEnumToType(itemType)
          end
          property.type = ParamHelper.ParamEnumToType(paramType)
        end
        if paramType == ScriptParamType.CheckList then
          if type(propertyValue.checkListDef) == "table" then
            local kv = {}
            local flag = false
            for key, value in pairs(propertyValue.checkListDef) do
              if type(value) == "table" then
                if value.default == nil then
                  kv[key] = true
                else
                  kv[key] = value.default
                end
                flag = true
              end
            end
            if flag then
              property.default = property.type(kv)
            else
              return nil
            end
          else
            return nil
          end
        elseif paramType ~= ScriptParamType.GroupView then
          if propertyValue.default ~= nil and ParamHelper.IsValueOfType(ParamHelper.ParamTypeToEnum(propertyValue.type), propertyValue.default, propertyValue.type) then
            property.default = self:CopyParamValue(propertyValue.default, property.type, property.itemType)
          end
          if property.default == nil then
            if paramType == ScriptParamType.Enum then
              if property.type.GetDefault then
                property.default = property.type:GetDefault()
              end
            elseif paramType == ScriptParamType.Array then
              property.default = Mini.Array(property.itemType)
            else
              local defType = ParamHelper.ParamEnumToType(paramType)
              if defType.CreateDefault then
                property.default = defType:CreateDefault()
              else
                property.default = defType()
              end
            end
          end
        end
        for key, value in pairs(propertyValue) do
          if key ~= "default" and key ~= "type" then
            property[key] = value
          end
        end
        return property
      end
    else
      local paramType = ParamHelper.ParamTypeToEnum(propertyValue)
      if paramType then
        if mustDefAllType[paramType] then
          return
        end
        local defType = ParamHelper.ParamEnumToType(paramType)
        if self:CheckIsDef(propertyValue) then
          property.type = defType
          if defType.CreateDefault then
            property.default = defType:CreateDefault()
          else
            property.default = defType()
          end
        else
          property.type = defType
          property.default = propertyValue
        end
        return property
      end
    end
    return nil
  elseif vparamType == "number" then
    property.type = Mini.Number
    property.default = propertyValue
  elseif vparamType == "string" then
    property.type = Mini.String
    property.default = propertyValue
  elseif vparamType == "boolean" then
    property.type = Mini.Bool
    property.default = propertyValue
  end
  return property
end

function ComponentsMgr:CopyParamValue(value, valueType, itemType)
  if value == nil then
    return nil
  end
  if valueType == Mini.Array then
    if itemType ~= nil then
      local array = Mini.Array(itemType)
      if value.Size then
        for i = 1, value:Size() do
          array:Insert(self:CopyParamValue(value[i], itemType))
        end
      end
      return array
    else
      return nil
    end
  elseif valueType == Mini.Action then
    return Mini.Action.UnSerialize(Mini.Action.Serialize(value))
  else
    return UgcDeepCopyEx(value)
  end
end

function ComponentsMgr:GetAllComponentInfo()
  return self.ScriptInfo
end

function ComponentsMgr:GetAllComponentInfoToDev()
  local list = {}
  if self.ScriptInfo then
    for key, value in pairs(self.ScriptInfo) do
      if value.sourceType ~= ComponentSourceType.ScriptPrivate then
        local tb = {}
        tb.propertys = {}
        if value.sortPropertys then
          local pro, name
          for i = 1, #value.sortPropertys do
            name = value.sortPropertys[i].name
            pro = value.sortPropertys[i].property
            if not pro.isPrivate then
              local proDef = {}
              proDef.type = ParamHelper.ParamTypeToEnum(pro.type)
              if proDef.type == ScriptParamType.Enum then
                proDef.enumDef = pro.type:ToTable()
              elseif proDef.type == ScriptParamType.Array then
                proDef.itemType = ParamHelper.ParamTypeToEnum(pro.itemType)
              end
              if pro.default ~= nil and proDef.type ~= ScriptParamType.Group then
                if type(pro.default) == "table" and pro.default.ToTable then
                  proDef.default = pro.default:ToTable()
                else
                  proDef.default = proDef.default
                end
              end
              for k, v in pairs(pro) do
                if proDef[k] == nil then
                  proDef[k] = v
                end
              end
              proDef.Get = nil
              proDef.Set = nil
              tb.propertys[name] = proDef
            end
          end
        end
        tb.displayName = value.displayName or key
        list[key] = tb
      end
    end
  end
  return list
end

function ComponentsMgr:GetComponentInfo(name)
  if self.ScriptInfo then
    return self.ScriptInfo[name]
  end
end

function ComponentsMgr:GetComponentInfoAndCopy(name)
  if self.ScriptInfo and self.ScriptInfo[name] then
    return UgcDeepCopyEx(self.ScriptInfo[name])
  end
end
