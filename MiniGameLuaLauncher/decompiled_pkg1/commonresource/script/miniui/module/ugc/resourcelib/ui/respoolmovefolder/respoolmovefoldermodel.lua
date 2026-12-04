local ResPoolMoveFolderModel = Class("ResPoolMoveFolderModel", ClassList.UIBaseModel)

function ResPoolMoveFolderModel:Create(param)
  return ClassList.ResPoolMoveFolderModel.new(param)
end

function ResPoolMoveFolderModel:Init(param)
  self.super:Init(param)
end

function ResPoolMoveFolderModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
  local incomingParam = self.data.incomingParam
  self.data.fromlib = incomingParam.lib and self:SwapLibType(incomingParam.lib) or SceneEditorResourceDef.showlib.map
  self.data.libChoose = self.data.fromlib
  self.data.classifyID = incomingParam.classifyID
  self.data.hasTwoLib = true
  self.data.secondClassify = nil
  self.data.page = incomingParam.page
  self.data.selectData = incomingParam.selectData
  self.data.libData = nil
  self.dataMgr = GetInst("ResourceLibDataManager")
end

function ResPoolMoveFolderModel:ParseBtnStatus()
  if self.data.hasTwoLib then
    return self.data.libChoose == SceneEditorResourceDef.showlib.map and 2 or 3
  else
    return 1
  end
end

function ResPoolMoveFolderModel:GetLibFolderCfg()
  local mapInfo = {}
  local resInfo = {}
  self.data.folderInfo = {}
  self.data.folderInfo[SceneEditorResourceDef.showlib.map] = mapInfo
  self.data.folderInfo[SceneEditorResourceDef.showlib.res] = resInfo
  local mapFolderLibInfo = self.dataMgr:GetSecondClassifyConfig(self.data.page, self.data.classifyID, 1)
  for _, v in ipairs(mapFolderLibInfo or {}) do
    table.insert(mapInfo, {
      classifyID = v.classifyID,
      classifyString = v.classifyString
    })
  end
  table.insert(mapInfo, {
    classifyID = 1000,
    classifyString = GetS(140022),
    isAdd = true
  })
  local resFolderLibInfo = self.dataMgr:GetSecondClassifyConfig(self.data.page, self.data.classifyID, 2)
  for _, v in ipairs(resFolderLibInfo or {}) do
    table.insert(resInfo, {
      classifyID = v.classifyID,
      classifyString = v.classifyString
    })
  end
  table.insert(resInfo, {
    classifyID = 1000,
    classifyString = GetS(140022),
    isAdd = true
  })
  table.sort(mapInfo, function(a, b)
    return a.classifyID < b.classifyID
  end)
  table.sort(resInfo, function(a, b)
    return a.classifyID < b.classifyID
  end)
end

function ResPoolMoveFolderModel:GetlibFolderData()
  if not self.data.libData then
    self:GetLibFolderCfg()
    self.data.libData = {}
    local data = self.dataMgr:GetALLDataByFirstClassifyID(self.data.classifyID)
    for libType, libData in pairs(data) do
      libType = self:SwapLibType(libType)
      local tmpLib = {}
      self.data.libData[libType] = tmpLib
      for _, val in ipairs(libData) do
        local secondClassify = val.secondClassify
        if not tmpLib[secondClassify] then
          tmpLib[secondClassify] = {}
        end
        table.insert(tmpLib[secondClassify], val)
      end
    end
    self.data.secondClassify = self.data.folderInfo[self.data.libChoose][1].classifyID
    print("GetlibFolderInfo ok!")
  end
end

function ResPoolMoveFolderModel:CreateNewFolder(strName)
  local param = {
    folderName = strName,
    libType = self:UnSwapClassType(self.data.libChoose),
    resType = SceneEditorResourceDef:FirstClassToResType(self.data.classifyID)
  }
  local folderIdx = self.dataMgr:CreateFolderByResTypeLibType(param)
  if -1 < folderIdx then
    local secondClassIfyID = folderIdx - 1
    local tmpFolder = self.data.folderInfo[self.data.libChoose]
    table.insert(tmpFolder, #tmpFolder, {classifyID = secondClassIfyID, classifyString = strName})
    self.data.secondClassify = secondClassIfyID
    return true
  end
end

function ResPoolMoveFolderModel:CheckTargetLibHasRes(targetLib, itemData)
  local libData = self.data.libData[targetLib]
  for _, folderInfo in pairs(libData or {}) do
    for _, tmpData in ipairs(folderInfo) do
      if tmpData.fileName == itemData.fileName then
        return tmpData
      end
    end
  end
end

function ResPoolMoveFolderModel:GetSelectFolderCfg(classifyID)
  for index, value in ipairs(self.data.folderInfo[self.data.libChoose]) do
    if value.classifyID == classifyID then
      return value
    end
  end
end

function ResPoolMoveFolderModel:SwapLibType(type)
  local cfg = {
    [1] = SceneEditorResourceDef.showlib.map,
    [2] = SceneEditorResourceDef.showlib.res
  }
  return cfg[type]
end

function ResPoolMoveFolderModel:UnSwapLibType(strType)
  local cfg = {
    [SceneEditorResourceDef.showlib.map] = 1,
    [SceneEditorResourceDef.showlib.res] = 2
  }
  return cfg[strType]
end

function ResPoolMoveFolderModel:UnSwapClassType(strType)
  local cfg = {
    [SceneEditorResourceDef.showlib.map] = MAP_MODEL_CLASS,
    [SceneEditorResourceDef.showlib.res] = RES_MODEL_CLASS
  }
  return cfg[strType]
end
