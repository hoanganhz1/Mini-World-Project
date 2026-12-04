local AIEditorEntranceModel = Class("AIEditorEntranceModel", ClassList.UIBaseModel)

function AIEditorEntranceModel:Create(param)
  return ClassList.AIEditorEntranceModel.new(param)
end

function AIEditorEntranceModel:Init(param)
  self.super:Init(param)
  self.data.availableBTList = nil
  self.data.bindedBtData = nil
  self.data.moreOptType = nil
end

function AIEditorEntranceModel:ClearBindedBTData()
  self.data.bindedBtData = nil
end

function AIEditorEntranceModel:SetBindedBTData(btData)
  if type(btData) ~= "table" or type(btData.uuid) ~= "string" then
    return
  end
  self.data.bindedBtData = btData
end

function AIEditorEntranceModel:GetBindedBTData()
  return self.data.bindedBtData
end

function AIEditorEntranceModel:ClearAvailableBTList()
  self.data.availableBTList = nil
end

function AIEditorEntranceModel:SetAvailableBTList(list)
  if type(list) ~= "table" then
    return
  end
  self.data.availableBTList = list
end

function AIEditorEntranceModel:GetAvailableBTList()
  return self.data.availableBTList
end

function AIEditorEntranceModel:SetMoreOptType(optType)
  self.data.moreOptType = optType
end

function AIEditorEntranceModel:GetMoreOptType()
  return self.data.moreOptType
end

function AIEditorEntranceModel:GetAvailableListMoreOptCfg()
  return {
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
end

function AIEditorEntranceModel:GetBindedMoreOptCfg()
  local opts = {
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
  return opts
end

function AIEditorEntranceModel:GetCurOWID()
  local UGCMgr = UGCGetInst("UGCMgr")
  if not UGCMgr or type(UGCMgr.GetCurOwid) ~= "function" then
    return nil
  end
  return UGCMgr:GetCurOwid() or ""
end

function AIEditorEntranceModel:GetGameActorID()
  local incomeParam = self:GetIncomingParam()
  if type(incomeParam) ~= "table" then
    return nil
  end
  if not incomeParam.editDef then
    return nil
  end
  return incomeParam.editDef.ID
end

function AIEditorEntranceModel:GetGameModUid()
  local incomeParam = self:GetIncomingParam()
  if type(incomeParam) ~= "table" then
    return nil
  end
  if not incomeParam.editDef or not incomeParam.editDef.gamemod then
    return nil
  end
  if type(incomeParam.editDef.gamemod.GetUUID) ~= "function" then
    return nil
  end
  return incomeParam.editDef.gamemod:GetUUID()
end

function AIEditorEntranceModel:ObtainBindedBTData()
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
    return
  end
  self:SetBindedBTData(bindedBtData)
end

function AIEditorEntranceModel:GetGameModFilePath()
  local incomeParam = self:GetIncomingParam()
  if type(incomeParam) ~= "table" then
    return nil
  end
  if not incomeParam.editDef or type(incomeParam.editDef.EnglishName) ~= "string" then
    return nil
  end
  if not incomeParam.editDef.gamemod then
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
    return "data/w" .. curOwid .. "mods/mapdefault_0.1_" .. uuid .. "/behavior/actor/" .. incomeParam.editDef.EnglishName .. ".json"
  end
  return "data/w" .. curOwid .. "/modpkg/user_1_" .. uuid .. "/behavior/actor/" .. incomeParam.editDef.EnglishName .. ".json"
end

function AIEditorEntranceModel:UnBindBTTree()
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

function AIEditorEntranceModel:IsBTDuplicateName(uuid, newName)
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
