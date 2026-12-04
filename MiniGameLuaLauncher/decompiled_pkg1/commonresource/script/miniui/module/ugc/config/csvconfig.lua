local CsvConfig = Class("CsvConfig")
local instance

function CsvConfig:GetInst()
  if instance == nil then
    instance = ClassList.CsvConfig.instance()
  end
  return instance
end

function CsvConfig:Init()
  self.define = {}
  self.define.valtype = {
    Number = 1,
    String = 2,
    Boolean = 3
  }
  self.data = {}
  self.m_loaddata = {}
end

function CsvConfig:ClearOneCsvTab(tabname)
  if not self.data[tabname] then
    return
  end
  self.data[tabname] = nil
  self.m_loaddata[tabname] = nil
end

function CsvConfig:LoadAllCsv()
  self:LoadCodeBlockParam()
  self:LoadCodeBlockEnum()
  self:LoadCodeBlockConfig()
  self:LoadDevUIAnimation()
  self:LoadAIAbilityConfig()
  self:LoadSceneTreeComponentConfig()
  self:LoadMaterialConfig()
  self:LoadUgcPrefabConfig()
  self:LoadUgcModelConfig()
end

function CsvConfig:LoadCodeBlockParam()
  local colvaltype = {
    ID = 1,
    Name = 2,
    UseInput = 2,
    UseLibrary = 2,
    UseBlock = 2,
    UseVariable = 2,
    UseEnum = 2,
    UseTranParam = 2,
    UseObject = 2,
    CheckType = 1
  }
  if not self.m_loaddata.CodeBlockParam then
    self:LoadCsv("CodeBlockParam", colvaltype, table.num_pairs(colvaltype))
    self.m_loaddata.CodeBlockParam = true
  end
end

function CsvConfig:LoadCodeBlockEnum()
  local colvaltype = {
    ID = 1,
    Name = 2,
    Type = 1
  }
  if not self.m_loaddata.CodeBlockEnum then
    self:LoadCsv("CodeBlockEnum", colvaltype, table.num_pairs(colvaltype))
    self.m_loaddata.CodeBlockEnum = true
  end
end

function CsvConfig:LoadDevUIAnimation()
  local colvaltype = {
    ID = 1,
    Name = 2,
    Decs = 1,
    Type = 1,
    Open = 1
  }
  if not self.m_loaddata.DevUIAnimation then
    self:LoadCsv("DevUIAnimation", colvaltype, table.num_pairs(colvaltype))
    self.m_loaddata.DevUIAnimation = true
  end
end

function CsvConfig:LoadCodeBlockConfig()
  local colvaltype = {
    ID = 1,
    Name = 2,
    Type = 1,
    Sort = 1,
    BlockType = 1,
    SimpleDisplay = 1,
    Desc = 2,
    Icon = 2,
    SceneFilter = 2,
    TranParam = 2,
    LeftRightSign = 1,
    ReturnValue = 1,
    ParamType1 = 2,
    ParamDefault1 = 2,
    ParamType2 = 2,
    ParamDefault2 = 2,
    ParamType3 = 2,
    ParamDefault3 = 2,
    ParamType4 = 2,
    ParamDefault4 = 2,
    ParamType5 = 2,
    ParamDefault5 = 2,
    Display = 1,
    Notes = 1,
    HeightPx = 1,
    NotesDetailSwitch = 1
  }
  if not self.m_loaddata.CodeBlockConfig then
    self:LoadCsv("CodeBlockConfig", colvaltype, table.num_pairs(colvaltype))
    self.m_loaddata.CodeBlockConfig = true
  end
end

function CsvConfig:LoadAIAbilityConfig()
  local colvaltype = {
    ID = 1,
    Name = 2,
    Type = 1,
    Sort = 1,
    BlockType = 1,
    SimpleDisplay = 1,
    Desc = 2,
    Icon = 2,
    SceneFilter = 2,
    TranParam = 2,
    LeftRightSign = 1,
    ReturnValue = 1,
    ParamType1 = 2,
    ParamDefault1 = 2,
    ParamType2 = 2,
    ParamDefault2 = 2,
    ParamType3 = 2,
    ParamDefault3 = 2,
    ParamType4 = 2,
    ParamDefault4 = 2,
    ParamType5 = 2,
    ParamDefault5 = 2,
    ParamType6 = 2,
    ParamDefault6 = 2,
    Display = 1,
    Notes = 1,
    HeightPx = 1,
    GenerateType = 1
  }
  if not self.m_loaddata.AIAbilityConfig then
    self:LoadCsv("AIAbilityConfig", colvaltype, table.num_pairs(colvaltype))
    self.m_loaddata.AIAbilityConfig = true
  end
end

function CsvConfig:LoadSceneTreeComponentConfig()
  local colvaltype = {
    ID = 1,
    NameId = 1,
    Note = 2,
    Icon = 2,
    Filter = 2,
    FirstType = 1,
    SecondType = 1,
    ScriptPath = 2,
    Source = 1,
    SortId = 1
  }
  if not self.m_loaddata.ComponentConfig then
    self:LoadCsv("ComponentConfig", colvaltype, table.num_pairs(colvaltype))
    self.m_loaddata.ComponentConfig = true
  end
end

function CsvConfig:LoadMaterialConfig()
  local colvaltype = {
    ID = 1,
    Name = 2,
    Note = 2,
    Icon = 2,
    MainMapPath = 2,
    MatcapMapPath = 2,
    MaterialType = 1,
    AutoTile = 1,
    Tiling = 2,
    Offset = 2,
    Color = 2,
    Emission = 2,
    Metallic = 1,
    Roughness = 1,
    Transparency = 1
  }
  if not self.m_loaddata.ResMaterial then
    self:LoadCsv("ResMaterial", colvaltype, table.num_pairs(colvaltype))
    self.m_loaddata.ResMaterial = true
  end
end

function CsvConfig:LoadUgcPrefabConfig()
  local colvaltype = {
    ID = 1,
    NameId = 1,
    Note = 2,
    Icon = 2,
    Type = 1,
    ResourceName = 2,
    SortId = 1
  }
  if not self.m_loaddata.ResPrefab then
    self:LoadCsv("ResPrefab", colvaltype, table.num_pairs(colvaltype))
    self.m_loaddata.ResPrefab = true
  end
end

function CsvConfig:LoadUgcModelConfig()
  local colvaltype = {
    ID = 1,
    Note = 2,
    Path = 2,
    File = 2,
    ResourceType = 1,
    Name = 2,
    Icon = 2,
    Type = 1,
    SubType = 1,
    IfCombineSubmesh = 1
  }
  if not self.m_loaddata.ResModel then
    self:LoadCsv("ResModel", colvaltype, table.num_pairs(colvaltype))
    self.m_loaddata.ResModel = true
  end
end

function CsvConfig:LoadCsv(name, colvaltype, colsize)
  if not name or type(colvaltype) ~= "table" then
    return
  end
  local loader = GetInst("LuaCsvLoader")
  if not loader then
    return
  end
  local ret = loader:LoadCsv(name)
  if not ret then
    print("enter here LoadBlocklyCsv name = ", name)
    return
  end
  local linenum = loader:GetLineNum()
  if linenum < 2 then
    return
  end
  linenum = linenum - 1
  self.data[name] = {
    linenum = linenum - 1,
    col = {},
    row = {},
    hash = {}
  }
  local linedata = loader:GetOneLine(1, colsize)
  if not linedata then
    return
  end
  local cols = string.split(linedata.sLine, "|*|")
  local coltab = self.data[name].col
  for index, value in ipairs(cols) do
    if value ~= "" then
      coltab[value] = index
    end
  end
  local rowtab = self.data[name].row
  local rowhash = self.data[name].hash
  local tmptab, coltype
  for i = 2, linenum do
    linedata = loader:GetOneLine(i, colsize)
    if linedata then
      tmptab = string.split(linedata.sLine, "|*|")
      if i == 2 then
        colsize = math.min(colsize, #tmptab)
      end
      for j = 1, colsize do
        coltype = colvaltype[cols[j]]
        if coltype ~= self.define.valtype.String then
          tmptab[j] = self:ConvertData(tmptab[j], coltype)
        end
      end
      table.insert(rowtab, tmptab)
      if tmptab[1] then
        rowhash[tmptab[1]] = tmptab
      end
    end
  end
  if linedata then
    linedata:Clear()
  end
end

function CsvConfig:ConvertData(origin, valtype)
  if not origin or not valtype then
    return origin
  end
  if valtype == self.define.valtype.Number then
    if origin == "" then
      return 0
    end
    return tonumber(origin)
  elseif valtype == self.define.valtype.Boolean then
    return tonumber(origin) ~= 0
  end
  return origin
end

function CsvConfig:GetLineNum(tabname)
  if not tabname then
    return 0
  end
  local tab = self.data[tabname]
  if not tab then
    return 0
  end
  return tab.linenum or 0
end

function CsvConfig:GetValue(tabname, row, col)
  if not (tabname and row) or not col then
    return ""
  end
  local tab = self.data[tabname]
  if not tab or row > tab.linenum then
    return ""
  end
  local coltab = tab.col or {}
  local colidx = coltab[col]
  if not colidx then
    return ""
  end
  return tab.row[colidx] or ""
end

function CsvConfig:GetValues(tabname, row, cols)
  local ret = {}
  if not (tabname and row) or not cols then
    return ret
  end
  local tab = self.data[tabname]
  if not tab or row > tab.linenum then
    return ret
  end
  local coltab = tab.col or {}
  local colidx
  for i = 1, #cols do
    colidx = coltab[cols[i]]
    if colidx then
      ret[cols[i]] = tab.row[colidx] or ""
    else
      ret[cols[i]] = ""
    end
  end
  return ret
end

function CsvConfig:GetOneLineValues(tabname, row)
  local ret = {}
  if not tabname or not row then
    return ret
  end
  local tab = self.data[tabname]
  if not tab then
    return ret
  end
  local rowtab = tab.row[row]
  if not rowtab then
    return ret
  end
  local coltab = tab.col or {}
  for k, v in pairs(coltab) do
    ret[k] = rowtab[v] or ""
  end
  return ret
end

function CsvConfig:GetOneLineById(tabname, id)
  local ret = {}
  if not tabname or not id then
    return
  end
  local tab = self.data[tabname]
  if not tab and not self.m_loaddata[tabname] then
    if tabname == "CodeBlockParam" then
      self:LoadCodeBlockParam()
    elseif tabname == "CodeBlockEnum" then
      self:LoadCodeBlockEnum()
    elseif tabname == "CodeBlockConfig" then
      self:LoadCodeBlockConfig()
    elseif tabname == "DevUIAnimation" then
      self:LoadDevUIAnimation()
    elseif tabname == "AIAbilityConfig" then
      self:LoadAIAbilityConfig()
    elseif tabname == "ComponentConfig" then
      self:LoadSceneTreeComponentConfig()
    elseif tabname == "ResMaterial" then
      self:LoadMaterialConfig()
    elseif tabname == "ResPrefab" then
      self:LoadUgcPrefabConfig()
    elseif tabname == "ResModel" then
      self:LoadUgcModelConfig()
    end
    tab = self.data[tabname]
  end
  if not tab then
    return
  end
  local rowtab = tab.hash[id]
  if not rowtab then
    return
  end
  local coltab = tab.col or {}
  if 1 < #coltab and rowtab[coltab[1]] then
    return rowtab
  end
  for k, v in pairs(coltab) do
    ret[k] = rowtab[v]
  end
  if 1 < #ret then
    rowtab = ret
  end
  return ret
end
