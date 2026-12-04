local SingleEditorFrameModel = ClassEx("SingleEditorFrameModel", ClassList.UIBaseModel)

function SingleEditorFrameModel:Create(param)
  return ClassList.SingleEditorFrameModel.new(param)
end

function SingleEditorFrameModel:Init(param)
  self.data.availableBTList = nil
  self.data.bindedBtData = nil
  self.data.moreOptType = nil
end

function SingleEditorFrameModel:ClearBindedBTData()
  self.data.bindedBtData = nil
end

function SingleEditorFrameModel:SetBindedBTData(btData)
  if type(btData) ~= "table" or type(btData.uuid) ~= "string" then
    return
  end
  self.data.bindedBtData = btData
end

function SingleEditorFrameModel:GetBindedBTData()
  return self.data.bindedBtData
end

function SingleEditorFrameModel:ClearAvailableBTList()
  self.data.availableBTList = nil
end

function SingleEditorFrameModel:SetAvailableBTList(list)
  if type(list) ~= "table" then
    return
  end
  self.data.availableBTList = list
end

function SingleEditorFrameModel:GetAvailableBTList()
  return self.data.availableBTList
end

function SingleEditorFrameModel:SetMoreOptType(optType)
  self.data.moreOptType = optType
end

function SingleEditorFrameModel:GetMoreOptType()
  return self.data.moreOptType
end

function SingleEditorFrameModel:GetAvailableListMoreOptCfg(ix)
  local opts = {
    {
      name = GetS(9400004)
    },
    {
      name = GetS(9400005)
    },
    {
      name = GetS(9400006)
    }
  }
  local aidata = self.data.availableBTList[ix]
  if aidata and aidata.Class == AIDefine.ProjectClass.Official then
    opts[3] = {
      name = GetS(9400039)
    }
    if string.find(aidata:GetProjectDir(), "customai_offical") then
      return {}
    end
  end
  return opts
end

function SingleEditorFrameModel:GetBindedMoreOptCfg()
  return {
    {
      name = GetS(9400004)
    },
    {
      name = GetS(9400012)
    },
    {
      name = GetS(9400013)
    }
  }
end

function SingleEditorFrameModel:GetCurOWID()
  local UGCMgr = UGCGetInst("UGCMgr")
  if not UGCMgr or type(UGCMgr.GetCurOwid) ~= "function" then
    return nil
  end
  return UGCMgr:GetCurOwid() or ""
end

function SingleEditorFrameModel:GetGameActorID()
  if not CurrentEditDef then
    return nil
  end
  return CurrentEditDef.ID
end

function SingleEditorFrameModel:GetGameModUid()
  if not CurrentEditDef or not CurrentEditDef.gamemod then
    return nil
  end
  if type(CurrentEditDef.gamemod.GetUUID) ~= "function" then
    return nil
  end
  return CurrentEditDef.gamemod:GetUUID()
end

function SingleEditorFrameModel:ObtainBindedBTData()
  local AILibDBManager = GetInst("AILibDBManager")
  if not AILibDBManager or type(AILibDBManager.GetActorBindedProjectUUID) ~= "function" then
    return
  end
  local actorId = self:GetGameActorID()
  if not actorId then
    return
  end
  local bindedBtUUID = AILibDBManager:GetActorBindedProjectUUID(actorId)
  if type(bindedBtUUID) ~= "string" or #bindedBtUUID == 0 then
    local monsterDef = MonsterCsv:get(actorId)
    if monsterDef and monsterDef.AIConfig then
      bindedBtUUID = monsterDef.AIConfig
    end
  end
  if type(bindedBtUUID) ~= "string" then
    return
  end
  local AIProjectManager = GetInst("AIProjectManager")
  if not AIProjectManager or type(AIProjectManager.GetProjectByUUID) ~= "function" then
    return
  end
  local AIEditorUIHelper = GetInst("AIEditorUIHelper")
  if not AIEditorUIHelper or type(AIEditorUIHelper.GetCurLib) ~= "function" then
    return
  end
  local fromOwid = UGCGetInst("UGCMgr"):GetCurOwid() or ""
  local libPath = "data/w" .. fromOwid .. "/CustomAI"
  local bindedBtData = AIProjectManager:GetProjectByUUID(libPath, bindedBtUUID)
  if type(bindedBtData) ~= "table" or type(bindedBtData.uuid) ~= "string" then
    self:ClearBindedBTData()
    return
  end
  self:SetBindedBTData(bindedBtData)
end

function SingleEditorFrameModel:GetGameModFilePath()
  if not CurrentEditDef or type(CurrentEditDef.EnglishName) ~= "string" then
    return nil
  end
  if not CurrentEditDef.gamemod then
    return AIDefine.ActorGameModNotCreate
  end
  local uuid = self:GetGameModUid()
  if not uuid then
    return nil
  end
  local curOwid = self:GetCurOWID()
  if type(curOwid) ~= "number" then
    return nil
  end
  if uuid == ModMgr:getMapDefaultModUUID() then
    return "data/w" .. curOwid .. "mods/mapdefault_0.1_" .. uuid .. "/behavior/actor/" .. CurrentEditDef.EnglishName .. ".json"
  end
  return "data/w" .. curOwid .. "/modpkg/user_1_" .. uuid .. "/behavior/actor/" .. CurrentEditDef.EnglishName .. ".json"
end

function SingleEditorFrameModel:UnBindBTTree()
  local AILibDBManager = GetInst("AILibDBManager")
  if not AILibDBManager or type(AILibDBManager.UnBindActor) ~= "function" then
    return false
  end
  local actorId = self:GetGameActorID()
  if not actorId then
    return false
  end
  local bindedBTData = self:GetBindedBTData()
  if not bindedBTData or type(bindedBTData.uuid) ~= "string" then
    return false
  end
  return AILibDBManager:UnBindActor(bindedBTData.uuid, actorId)
end

function SingleEditorFrameModel:IsBTDuplicateName(uuid, newName)
  if type(uuid) ~= "string" or type(newName) ~= "string" then
    return false
  end
  local availableBTList = self:GetAvailableBTList()
  if type(availableBTList) ~= "table" or #availableBTList == 0 then
    return false
  end
  for index, btTreeData in ipairs(availableBTList) do
    if type(btTreeData.uuid) == "string" and btTreeData.uuid ~= uuid and type(btTreeData.Name) == "string" and btTreeData.Name == newName then
      return true
    end
  end
  return false
end
