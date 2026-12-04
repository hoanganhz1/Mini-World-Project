local EditorItemPartModel = ClassEx("EditorItemPartModel", ClassList.UIBaseModel)

function EditorItemPartModel:Create(param)
  return ClassList.EditorItemPartModel.new(param)
end

function EditorItemPartModel:Init()
  self.data.originalPartList = {}
  self.data.curEditData = {}
  self.data.curPartTabIndex = 0
  self.data.curFuncBtnIndex = 1
  self.data.curCoordHandleType = self.define.NONE
end

function EditorItemPartModel:StashOriginalPartList(originalPartList)
  local isEmpty = true
  self.data.originalPartList = originalPartList
  self.data.curEditData = {}
  for i = 1, #self.data.originalPartList do
    self.data.curEditData[i] = {}
    GetInst("ModsLibEditorItemPartMgr"):CopyPartData(self.data.curEditData[i], self.data.originalPartList[i])
    if GetInst("ModsLibEditorItemPartMgr"):IsPartDataValid(self.data.curEditData[i]) then
      isEmpty = false
    end
  end
  if isEmpty then
    local nSlotType = GetInst("ModsLibEditorItemPartMgr"):GetCurSlotType()
    local anchorList = GetInst("CustomEquipTemplateMgr"):GetAnchorListBySlotID(nSlotType)
    if anchorList then
      for i = 1, #self.data.curEditData do
        self.data.curEditData[i].nAnchorID = anchorList[i] or 105
      end
    end
  end
end

function EditorItemPartModel:GetOriginalPartList()
  return self.data.originalPartList
end

function EditorItemPartModel:GetCurEditData()
  return self.data.curEditData
end

function EditorItemPartModel:GetCurPartData()
  return self.data.curEditData[self.data.curPartTabIndex]
end

function EditorItemPartModel:RecoverData(curPartTabIndex)
  GetInst("ModsLibEditorItemPartMgr"):CopyPartData(self.data.curEditData[curPartTabIndex], self.data.originalPartList[curPartTabIndex])
end

function EditorItemPartModel:DeleteCurPart()
  self.data.curEditData[self.data.curPartTabIndex].RelevantID = 0
  self.data.curEditData[self.data.curPartTabIndex].Model = ""
  self.data.curEditData[self.data.curPartTabIndex].MeshType = OMOD_GEN_MESH
  self.data.curEditData[self.data.curPartTabIndex].resClass = 0
  self.data.curEditData[self.data.curPartTabIndex].x = 0
  self.data.curEditData[self.data.curPartTabIndex].y = 0
  self.data.curEditData[self.data.curPartTabIndex].z = 0
  self.data.curEditData[self.data.curPartTabIndex].yaw = 0
  self.data.curEditData[self.data.curPartTabIndex].pitch = 0
  self.data.curEditData[self.data.curPartTabIndex].roll = 0
  self.data.curEditData[self.data.curPartTabIndex].scaleX = 1
  self.data.curEditData[self.data.curPartTabIndex].scaleY = 1
  self.data.curEditData[self.data.curPartTabIndex].scaleZ = 1
end

function EditorItemPartModel:SetModel(RelevantID, modelType, custommodel, resClass)
  if 0 == RelevantID and modelType and custommodel then
    self.data.curEditData[self.data.curPartTabIndex].RelevantID = 0
    self.data.curEditData[self.data.curPartTabIndex].Model = custommodel
    self.data.curEditData[self.data.curPartTabIndex].resClass = resClass
    if modelType == "custommodel" then
      self.data.curEditData[self.data.curPartTabIndex].MeshType = CUSTOM_GEN_MESH
    elseif modelType == "fullycustommodel" then
      self.data.curEditData[self.data.curPartTabIndex].MeshType = FULLY_CUSTOM_GEN_MESH
    elseif modelType == "importcustommodel" then
      self.data.curEditData[self.data.curPartTabIndex].MeshType = IMPORT_MODEL_GEN_MESH
    else
      self.data.curEditData[self.data.curPartTabIndex].MeshType = OMOD_GEN_MESH
    end
  else
    self.data.curEditData[self.data.curPartTabIndex].RelevantID = RelevantID
    self.data.curEditData[self.data.curPartTabIndex].Model = ""
    self.data.curEditData[self.data.curPartTabIndex].MeshType = OMOD_GEN_MESH
    self.data.curEditData[self.data.curPartTabIndex].resClass = 0
  end
end

function EditorItemPartModel:SetAnchor(anchorid)
  self.data.curEditData[self.data.curPartTabIndex].nAnchorID = anchorid
end

local slider_key_map = {
  {
    "x",
    "y",
    "z"
  },
  {
    "yaw",
    "pitch",
    "roll"
  },
  {
    "scaleX",
    "scaleY",
    "scaleZ"
  }
}

function EditorItemPartModel:GetSliderValueByIndex(barIndex)
  local curPartData = self.data.curEditData[self.data.curPartTabIndex]
  local key = slider_key_map[self.data.curFuncBtnIndex][barIndex]
  local value = curPartData[key] or 0
  return value
end

function EditorItemPartModel:SetSliderValueByIndex(barIndex, value)
  local curPartData = self.data.curEditData[self.data.curPartTabIndex]
  local key = slider_key_map[self.data.curFuncBtnIndex][barIndex]
  if self.data.curFuncBtnIndex == 3 then
    value = string.format("%.1f", value)
    value = tonumber(value)
  end
  curPartData[key] = value
end
