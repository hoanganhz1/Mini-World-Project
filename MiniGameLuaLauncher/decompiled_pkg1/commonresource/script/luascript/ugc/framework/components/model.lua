local cjson = require("cjson")
local Model = ComponentClass("Model")
Model.displayName = UGCTools.GetS(12556)
Model.propertys = {
  model = {
    type = Mini.Model,
    displayName = UGCTools.GetS(33026),
    sort = 1,
    initSort = 3,
    isNotSave = true,
    Get = function(self)
      return self:GetModel()
    end,
    Set = function(self, value)
      self:SetModel(value)
    end
  },
  materialArray = {
    type = Mini.Array(Mini.Material, Mini.Material()),
    itemType = Mini.Material,
    displayName = UGCTools.GetS(300651),
    sort = 2,
    initSort = 1,
    isNotSave = true,
    maxNum = 20,
    style = ComponentUIStyle.ModelAttrArray,
    itemConfigKey = "material"
  },
  colorArray = {
    type = Mini.Array(Mini.Color, Mini.Color()),
    itemType = Mini.Color,
    displayName = UGCTools.GetS(300653),
    sort = 3,
    initSort = 2,
    isNotSave = true,
    maxNum = 20,
    style = ComponentUIStyle.ModelAttrArray,
    itemConfigKey = "color"
  },
  pureColor = {
    type = Mini.Bool,
    default = false,
    displayName = UGCTools.GetS(300650),
    sort = 4,
    isNotSave = true,
    Get = function(self)
      return self:GetPureColorFlag()
    end,
    Set = function(self, value)
      return self:SetPureColorFlag(value)
    end
  }
}
local ugcMatPath = "Materials/MiniGame/XML/Character_NPR/Character_NPR_UGC.xml"
local ugcEnvTexPath = "sky/env_skylight_01.png"

function Model:Init(defaultData, extraparam)
  self.isLoad = extraparam and extraparam.isLoad
  self.needCacheDiffuseTex = true
  self.callback = nil
  self.isUpdateTask = false
  self.dtime = 0
  self.combineSubMesh = nil
  self.isSingleRun = self:IsSingleRunMode()
  if defaultData then
    self:ArrayAddEvent(defaultData.materialArray, defaultData.colorArray)
  end
end

function Model:OnStart()
  self.callback = nil
  self.needCacheDiffuseTex = true
end

function Model:OnSave()
  local data = {}
  self.callback = nil
  return data
end

function Model:OnLoad(data)
  local actor = self.gameObject:GetActor()
  if actor then
    local kvjson = actor:GetModelKV()
    local data = cjson.decode(kvjson)
    if data then
      self.isLoad = true
      self.isSingleRun = self:IsSingleRunMode()
      data = self:ParseDataOnLoad(data)
      self.colorArray = Mini.Array(Mini.Color, Mini.Color())
      self.colorArray:Clear()
      if data.colorArray then
        for index = 1, #data.colorArray do
          self.colorArray:Insert(Mini.Color(data.colorArray[index].r, data.colorArray[index].g, data.colorArray[index].b, data.colorArray[index].a), index)
        end
      end
      self.materialArray = Mini.Array(Mini.Material, Mini.Material())
      self.materialArray:Clear()
      if data.materialArray then
        if data.colorArray then
          for index = 1, #data.colorArray do
            if data.materialArray[index] then
              self.materialArray:Insert(data.materialArray[index].value, index)
            else
              self.materialArray:Insert(Mini.Material(), index)
            end
          end
        elseif #data.materialArray > 0 then
          for index = 1, #data.materialArray do
            self.materialArray:Insert(data.materialArray[index].value, index)
          end
        end
      end
      self:ArrayAddEvent(self.materialArray, self.colorArray)
      if data.pureColor ~= nil then
        self._pureColor = data.pureColor
      end
      if data.model then
        self:SetModel(data.model)
      end
    else
      self.colorArray = Mini.Array(Mini.Color, Mini.Color())
      self.materialArray = Mini.Array(Mini.Material, Mini.Material())
      self:ArrayAddEvent(self.materialArray, self.colorArray)
      self._pureColor = false
    end
  end
end

function Model:OnDestroy()
  if self.gameObject then
    self.gameObject:RemoveActorBody()
  end
end

function Model:OnEditUpdate(dt)
  if not self.isUpdateTask then
    return
  end
  self.dtime = self.dtime + dt
  if self.dtime <= 60 then
    if self.gameObject then
      local actor = self.gameObject:GetActor()
      if not actor then
        return
      end
      if actor:IsLoadModelFinished() then
        self.isUpdateTask = false
        if self.isLoad then
          self:RefreshModelAttr(actor)
        else
          self:InitModelMaterial(actor, true)
        end
        local isLoad = self.isLoad
        self.isLoad = nil
        self.callback = nil
        self:StopCheck()
        self:SaveModelParam(actor)
        self:PushActorEvent(ObjectEvent.OnModelChange, isLoad)
      end
    end
  else
    self.isUpdateTask = false
    self.isLoad = nil
    self.callback = nil
    self:StopCheck()
  end
end

function Model:StartCheck()
  if self.gameObject then
    if self.gameObject:GetIsEditorMode() then
      UGCGetInst("GameObjectMgr"):AddEditUpdate(self.gameObject, self)
    else
      if self.timeTask then
        self.timeTask:Cancel()
        self.timeTask = nil
      end
      self.timeTask = self:DoPeriodicTask(function()
        self:OnEditUpdate(0.1)
      end, 0.1)
    end
  end
end

function Model:StopCheck()
  if self.gameObject then
    if self.gameObject:GetIsEditorMode() then
      UGCGetInst("GameObjectMgr"):RemoveEditUpdate(self)
    elseif self.timeTask then
      self.timeTask:Cancel()
      self.timeTask = nil
    end
  end
end

function Model:ParseDataOnLoad(data)
  local ret = {}
  for index = 1, #data do
    if data[index].materialArray then
      ret.materialArray = cjson.decode(data[index].materialArray)
    elseif data[index].colorArray then
      ret.colorArray = cjson.decode(data[index].colorArray)
    elseif data[index].pureColor then
      ret.pureColor = data[index].pureColor == "1" and true or false
    elseif data[index].model then
      ret.model = cjson.decode(data[index].model)
      ret.model = ret.model.value
    end
  end
  return ret
end

function Model:ConvertModelParam(param)
  if not param or type(param) ~= "string" or not param then
    return nil
  end
  local strList = utils.split(param, "_")
  if not strList or #strList < 2 then
    return nil
  end
  local modelParam = {}
  if strList[1] == "newModel" then
    local index = strList[2] and tonumber(strList[2]) or 0
    local model = GetInst("CsvConfig"):GetOneLineById("ResModel", index)
    if model then
      if model.ResourceType == 1 then
        local extraData = tonumber(model.File)
        modelParam.type = ModelType_Base
        modelParam.extraData = extraData
      elseif model.ResourceType == 2 then
        modelParam.type = ModelType_Object
        modelParam.modelPath = model.Path .. "/" .. model.File .. "/body.obj"
      elseif model.ResourceType == 3 then
        modelParam.type = ModelType_Normal
        modelParam.modelPath = model.Path .. "/" .. model.File .. "/body.omod"
      end
      modelParam.CombineSubmesh = model.IfCombineSubmesh and model.IfCombineSubmesh ~= 0
    end
  elseif strList[1] == "block" then
    modelParam.type = ModelType_Object
    modelParam.extraData = tonumber(strList[2])
  elseif strList[1] == "mob" then
    modelParam.type = ModelType_Normal
    local realId = tonumber(strList[2])
    local def = MonsterCsv:get(realId)
    if def and def.Model then
      modelParam.modelPath = "entity/" .. def.Model .. "/body.omod"
    else
      return nil
    end
  elseif strList[1] == "item" then
    modelParam.type = ModelType_Normal
    local realId = tonumber(strList[2])
    local def = ItemDefCsv:get(realId)
    if def and def.Model then
      modelParam.modelPath = "itemmods/" .. def.Model .. "/body.omod"
    else
      return nil
    end
  elseif strList[1] == "custom" then
    modelParam.type = ModelType_Custom
    modelParam.modelPath = strList[2]
  elseif strList[1] == "fullycustom" then
    modelParam.type = ModelType_FullyCustom
    modelParam.modelPath = strList[2]
  elseif strList[1] == "UGCObj" then
    modelParam.type = ModelType_UGCObj
    modelParam.modelPath = #param > #strList[1] + 2 and string.sub(param, #strList[1] + 2) or param
  elseif strList[1] == "UGCOmod" then
    modelParam.type = ModelType_UGCOmod
    modelParam.modelPath = #param > #strList[1] + 2 and string.sub(param, #strList[1] + 2) or param
  else
    return nil
  end
  return modelParam
end

function Model:GetModel()
  return self._model
end

function Model:SetModel(value)
  self.combineSubMesh = nil
  if not value or type(value) ~= "string" or self._model and self._model == value then
    if self._model then
      local modelParam = self:ConvertModelParam(self._model)
      if modelParam then
        self.combineSubMesh = modelParam.CombineSubmesh
      end
    end
    if not self.isLoad and self.callback then
      local dataTable = self:GetDataTable()
      self.callback(dataTable.submeshNum, dataTable.valTable)
    end
    return
  end
  if self.updateMatTask then
    self.updateMatTask:Cancel()
    self.updateMatTask = nil
  end
  if self.gameObject then
    local actor = self.gameObject:GetActor()
    if not actor then
      return
    end
    local modelParam = self:ConvertModelParam(value)
    if not modelParam then
      return
    end
    self._model = value
    local isChoose = not self.isLoad
    actor:SetModel(modelParam.type, modelParam.modelPath, modelParam.extraData or -1, isChoose)
    actor:ClearOriMatMainTexs()
    if actor.m_IsInPrefabScene and UGCModeMgr and UGCModeMgr:IsPrefabEditScene() and GetInst("SceneTreeInterface") then
      GetInst("SceneTreeInterface"):AttachToPrefabScene(self.gameObject.id)
    end
    self:UpdateModelAttrWhenChangeModel(actor)
  end
end

function Model:GetMaterial(index)
  if not self.materialArray or index > self.materialArray.Size() then
    return nil
  else
    return self.materialArray[index]
  end
end

function Model:SetMaterial(value, index)
  if not self.gameObject then
    return
  end
  local actor = self.gameObject:GetActor()
  if not actor then
    return
  end
  local modelParam = self:ConvertModelParam(self._model)
  if modelParam and modelParam.type then
    local flag = self:SupportChangeMat(modelParam.type, modelParam.extraData)
    if not flag then
      return
    end
  end
  if self.needCacheDiffuseTex == nil then
    self.needCacheDiffuseTex = true
  end
  if self.needCacheDiffuseTex then
    self:InitModelMaterial(actor)
  end
  local realIndex = -1
  if self.materialArray and self.materialArray.Size() > 1 then
    realIndex = index - 1
  end
  if not value or type(value) ~= "string" then
    actor:SetModelTexture("g_DiffuseTex", nil, realIndex, true)
    actor:SetModelTexture("_matcap_texture", nil, realIndex)
    actor:SetModelMatVector("g_DiffuseTex_ST", Rainbow.Vector4f(1, 1, 0, 0), realIndex)
    if self.materialArray then
      self.materialArray:Replace(index, value, false)
      self:SaveMaterialParam(actor)
    end
    return
  end
  local paramTable = self:ConvertMaterialParam(value)
  if not paramTable then
    return
  end
  if paramTable.diffuseTex then
    actor:SetModelTexture("g_DiffuseTex", paramTable.diffuseTex, realIndex)
  else
    actor:SetModelTexture("g_DiffuseTex", nil, realIndex, true)
  end
  if paramTable.matcapTex then
    actor:SetModelTexture("_matcap_texture", paramTable.matcapTex, realIndex)
  else
    actor:SetModelTexture("_matcap_texture", nil, realIndex)
  end
  if paramTable.metallic then
    actor:SetModelMatFloat("_metalness", paramTable.metallic, realIndex)
  end
  if paramTable.roughness then
    actor:SetModelMatFloat("_roughness", paramTable.roughness, realIndex)
  end
  local uvAttr = {}
  if paramTable.uvTile then
    uvAttr.x = paramTable.uvTile.u or 1
    uvAttr.y = paramTable.uvTile.v or 1
  end
  if paramTable.uvOffset then
    uvAttr.z = paramTable.uvOffset.u or 0
    uvAttr.w = paramTable.uvOffset.v or 0
  end
  if paramTable.autoTile then
    local isBaseShapeCube = false
    if modelParam and modelParam.type == ModelType_Base and modelParam.extraData == 0 then
      isBaseShapeCube = true
    end
    actor:SetModelMatAutoTiling(true, isBaseShapeCube and 1 or 0, realIndex)
  end
  actor:SetModelMatVector("g_DiffuseTex_ST", Rainbow.Vector4f(uvAttr.x, uvAttr.y, uvAttr.z, uvAttr.w), realIndex)
  actor:UpdateAutoTiling()
  if self.materialArray then
    self.materialArray:Replace(index, value, false)
    self:SaveMaterialParam(actor)
  end
end

function Model:UpdateModelAttrWhenChangeModel(actor)
  self.needCacheDiffuseTex = true
  if actor.IsLoadModelFinished then
    if not actor:IsLoadModelFinished() then
      self.isUpdateTask = true
      self.dtime = 0
      self:StartCheck()
    else
      if self.isLoad then
        self:RefreshModelAttr(actor)
      else
        self:InitModelMaterial(actor, true)
      end
      local isLoad = self.isLoad
      self.isLoad = nil
      self.callback = nil
      self.isUpdateTask = false
      self:SaveModelParam(actor)
      self:PushActorEvent(ObjectEvent.OnModelChange, isLoad)
    end
  end
end

function Model:RefreshModelAttr(actor)
  if self:MaterialHasElement() then
    for index = 1, self.materialArray.Size() do
      self:SetMaterial(self.materialArray[index], index)
    end
  else
    self:InitModelMaterial(actor)
  end
  if self:ColorHasElement() then
    for index = 1, self.colorArray.Size() do
      self:SetColor(self.colorArray[index], index)
    end
  end
  self:SetPureColorFlag(self._pureColor, true)
end

function Model:InitModelMaterial(actor, forceCallback)
  if self.isUpdateTask then
    return
  end
  local supportFlag = true
  local modelParam
  if self._model then
    modelParam = self:ConvertModelParam(self._model)
    if modelParam and modelParam.type then
      supportFlag = self:SupportChangeMat(modelParam.type, modelParam.extraData)
    end
  end
  if not supportFlag then
    self:ClearArray()
    if self.callback then
      self.callback(0)
    end
    return
  end
  local submeshNum = self:GetSubmeshNum()
  if self.needCacheDiffuseTex then
    self.needCacheDiffuseTex = false
    actor:SaveOriMatMainTexs()
  end
  actor:SetModelMaterial(ugcMatPath)
  actor:SetModelMatKeyword("ENABLE_MATCAP", true)
  actor:SetModelTexture("_matcap_texture", nil)
  actor:SetModelMatFloat("_FlipY", 1)
  actor:SetModelTexture("_cubemap_texture_ugc", ugcEnvTexPath, -1, false, true)
  actor:SetModelMatFloat("_metalness", 0)
  actor:SetModelMatFloat("_roughness", 1)
  for index = 1, submeshNum do
    actor:SetModelTexture("g_DiffuseTex", nil, index - 1, true)
  end
  actor:SetModelMatFloat("_process_maintex_BW", 0)
  local realNum = submeshNum
  if modelParam and modelParam.CombineSubmesh then
    realNum = 1
    self.combineSubMesh = true
  end
  if not self.isLoad then
    self._pureColor = false
    self:ClearArray()
    for index = 1, realNum do
      local defMat = Mini.Material()
      self.materialArray:Insert(defMat, index)
      local defColor = Mini.Color()
      self.colorArray:Insert(defColor, index)
    end
    self:ArrayAddEvent(self.materialArray, self.colorArray)
  end
  if not self.isSingleRun then
    self:SaveAllParam(actor)
  end
  if forceCallback and self.callback then
    local valTable = {}
    valTable.mats = {}
    valTable.colors = {}
    local defColor = Mini.Color()
    for index = 1, realNum do
      valTable.mats[index] = nil
      valTable.colors[index] = defColor:ToTable()
    end
    valTable.pureColor = false
    if self._pureColor ~= nil then
      valTable.pureColor = self._pureColor
    end
    self.callback(realNum, valTable)
  end
end

function Model:ConvertMaterialParam(param)
  local ops = utils.split(param, "_")
  if ops[1] == "mat" then
    local csvConfig = GetInst("CsvConfig")
    local row = csvConfig:GetOneLineById("ResMaterial", tonumber(ops[2]))
    if row then
      local paramTable = {}
      if row.MainMapPath and #row.MainMapPath > 0 then
        paramTable.diffuseTex = row.MainMapPath .. ".png"
      end
      if row.MatcapMapPath and 0 < #row.MatcapMapPath then
        paramTable.matcapTex = row.MatcapMapPath .. ".png"
      end
      if row.AutoTile then
        paramTable.autoTile = row.AutoTile ~= 0
      end
      if row.Tiling then
        local ops = utils.split(row.Tiling, ",")
        paramTable.uvTile = {
          u = tonumber(ops[1]),
          v = tonumber(ops[2])
        }
      end
      if row.Offset then
        local ops = utils.split(row.Offset, ",")
        paramTable.uvOffset = {
          u = tonumber(ops[1]),
          v = tonumber(ops[2])
        }
      end
      if row.Metallic then
        paramTable.metallic = row.Metallic
      end
      if row.Roughness then
        paramTable.roughness = row.Roughness
      end
      return paramTable
    end
  end
  return nil
end

function Model:GetColor(index)
  if not self.colorArray or index > self.colorArray.Size() then
    return nil
  else
    return self.colorArray[index]
  end
end

function Model:SetColor(value, index)
  if not value or type(value) ~= "table" then
    return
  end
  if self.gameObject then
    local actor = self.gameObject:GetActor()
    if not actor then
      return
    end
    if self.needCacheDiffuseTex then
      self:InitModelMaterial(actor)
      self:SetPureColorFlag(self._pureColor)
    end
    local realIndex = -1
    if self.colorArray and self.colorArray.Size() > 1 then
      realIndex = index - 1
    end
    local r = value.r and tonumber(value.r) / 255 or 1
    local g = value.g and tonumber(value.g) / 255 or 1
    local b = value.b and tonumber(value.b) / 255 or 1
    actor:SetModelMatVector("_main_color", Rainbow.Vector4f(r, g, b, 1), realIndex)
    if self.colorArray then
      if not value.a then
        value.a = 1
      end
      if self:IsParamType(value, Mini.Color) then
        self.colorArray:Replace(index, value, false)
      else
        self.colorArray:Replace(index, Mini.Color(value.r, value.g, value.b, value.a), false)
      end
      self:SaveColorParam(actor)
    end
  end
end

function Model:GetSubmeshNum()
  if self.gameObject then
    local actor = self.gameObject:GetActor()
    if not actor or not actor.GetRealSubmeshNum then
      return -1
    end
    if self.combineSubMesh then
      return 1
    else
      return actor:GetRealSubmeshNum()
    end
  end
  return -1
end

function Model:GetPureColorFlag()
  return self._pureColor
end

function Model:SetPureColorFlag(value, forceSet)
  if self.gameObject and value ~= nil and type(value) == "boolean" and (forceSet or value ~= self._pureColor) then
    local actor = self.gameObject:GetActor()
    if not actor then
      return
    end
    if self.needCacheDiffuseTex then
      self:InitModelMaterial(actor)
    end
    actor:SetModelMatFloat("_process_maintex_BW", value and 1 or 0)
    self._pureColor = value
    self:SavePureColorParam(actor)
  end
end

function Model:MaterialHasElement()
  return self.materialArray and self.materialArray.Size() > 0
end

function Model:ColorHasElement()
  return self.colorArray and self.colorArray.Size() > 0
end

function Model:ArrayAddEvent(matArray, colorArray)
  if matArray then
    matArray:AddEvent(function(event, index, value)
      if event == Mini.Array.EventType.Edit then
        MiniLog("Model------", event, index, value)
        self:SetMaterial(value, index)
      end
    end)
  end
  if colorArray then
    colorArray:AddEvent(function(event, index, value)
      if event == Mini.Array.EventType.Edit then
        MiniLog("Model------", event, index, value)
        self:SetColor(value, index)
      end
    end)
  end
end

function Model:SupportChangeMat(type, extraData)
  if not type then
    return false
  end
  if type and (type == ModelType_FullyCustom or type == ModelType_Custom or type == ModelType_Object and extraData and -1 < extraData) then
    return false
  end
  return true
end

function Model:ClearArray()
  if not self.materialArray then
    self.materialArray = Mini.Array(Mini.Material, Mini.Material())
  end
  self.materialArray:Clear()
  if not self.colorArray then
    self.colorArray = Mini.Array(Mini.Color, Mini.Color())
  end
  self.colorArray:Clear()
end

function Model:GetMaterialParamTable(val)
  if not val then
    return nil
  end
  local matParam = self:ConvertMaterialParam(val)
  if matParam then
    matParam.value = val
    return matParam
  end
  return nil
end

function Model:SaveMaterialParam(actor)
  if self.isSingleRun then
    return
  end
  if not self.materialArray then
    return
  end
  local matTable = {}
  for index = 1, self.materialArray:Size() do
    local tempTable = self:GetMaterialParamTable(self.materialArray[index])
    if tempTable then
      matTable[index] = tempTable
    end
  end
  local content = cjson.encode(matTable)
  actor:SetModelKV("materialArray", content)
end

function Model:SaveColorParam(actor)
  if self.isSingleRun then
    return
  end
  if not self.colorArray then
    return
  end
  local matTable = {}
  for index = 1, self.colorArray:Size() do
    if self.colorArray[index] then
      matTable[index] = self.colorArray[index]:ToTable()
    end
  end
  local content = cjson.encode(matTable)
  actor:SetModelKV("colorArray", content)
end

function Model:SaveModelParam(actor)
  if self.isSingleRun then
    return
  end
  local modelParam = self:ConvertModelParam(self._model)
  if modelParam then
    modelParam.value = self._model
    local content = cjson.encode(modelParam)
    actor:SetModelKV("model", content)
  end
end

function Model:SavePureColorParam(actor)
  if self.isSingleRun then
    return
  end
  actor:SetModelKV("pureColor", self._pureColor and "1" or "0")
end

function Model:SaveAllParam(actor)
  self:SaveMaterialParam(actor)
  self:SaveColorParam(actor)
  self:SaveModelParam(actor)
  self:SavePureColorParam(actor)
end

function Model:GetDataTable()
  local submeshNum = self:GetSubmeshNum()
  local valTable = {}
  valTable.mats = {}
  valTable.colors = {}
  if self.materialArray then
    for index = 1, self.materialArray:Size() do
      valTable.mats[index] = self.materialArray[index]
    end
  end
  if self.colorArray then
    for index = 1, self.colorArray:Size() do
      if self.colorArray[index] then
        valTable.colors[index] = {
          r = self.colorArray[index].r,
          g = self.colorArray[index].g,
          b = self.colorArray[index].b,
          a = self.colorArray[index].a
        }
      end
    end
  end
  valTable.pureColor = self._pureColor or false
  return {submeshNum = submeshNum, valTable = valTable}
end

function Model:SetChangedCallback(callback)
  if not self.gameObject then
    return
  end
  local actor = self.gameObject:GetActor()
  if actor and actor:IsLoadModelFinished() then
    local modelParam, supportFlag = true
    if self._model then
      modelParam = self:ConvertModelParam(self._model)
      if modelParam and modelParam.type then
        supportFlag = self:SupportChangeMat(modelParam.type, modelParam.extraData)
      end
    end
    if not supportFlag then
      if callback then
        callback(0)
      end
      return
    end
    local submeshNum = self:GetSubmeshNum()
    local valTable = {}
    valTable.mats = {}
    valTable.colors = {}
    if self.materialArray then
      for index = 1, self.materialArray:Size() do
        valTable.mats[index] = self.materialArray[index]
      end
    end
    if self.colorArray then
      for index = 1, self.colorArray:Size() do
        if self.colorArray[index] then
          valTable.colors[index] = self.colorArray[index]:ToTable()
        end
      end
    end
    valTable.pureColor = self._pureColor or false
    callback(submeshNum, valTable)
    self.callback = nil
  else
    self.callback = callback
  end
end

function Model:IsSingleRunMode()
  return UGCModeMgr and UGCModeMgr:IsSingleRuning()
end
