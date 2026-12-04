local ToolObjLibModel = Class("ToolObjLibModel", ClassList.UIBaseModel)

function ToolObjLibModel:Create(param)
  return ClassList.ToolObjLibModel.new(param)
end

function ToolObjLibModel:Init()
  self.data.LibData = {
    {
      nType = 1,
      defList = {}
    },
    {
      nType = 2,
      defList = {}
    },
    {
      nType = 3,
      defList = {}
    },
    {
      nType = 4,
      defList = {}
    }
  }
end

function ToolObjLibModel:ReSet()
end

function ToolObjLibModel:GetLibData()
  return self.data.LibData
end

function ToolObjLibModel:GetLibDataByType(nType)
  print("GetLibDataByType: nType = ", nType)
  for i = 1, #self.data.LibData do
    if self.data.LibData[i].nType == nType then
      print("OK:")
      return self.data.LibData[i]
    end
  end
  return nil
end

function ToolObjLibModel:Load()
  self:LoadArea()
  self:LoadPosition()
  self:LoadActor()
  self:LoadDisplayBoard()
end

function ToolObjLibModel:LoadArea()
  print("LoadArea:")
  local count = TriggerObjLibMgr:getAreaCount()
  self.data.LibData[1].defList = {}
  print("count = ", count)
  for i = 1, count do
    local def = TriggerObjLibMgr:getAreaDataByIndex(i)
    if def then
      print("ok: i = ", i)
      print(def.uuid)
      print(def.name)
      table.insert(self.data.LibData[1].defList, def)
    end
  end
end

function ToolObjLibModel:LoadPosition()
  print("LoadPosition:")
  local count = TriggerObjLibMgr:getPositionCount()
  self.data.LibData[2].defList = {}
  print("count = ", count)
  for i = 1, count do
    local def = TriggerObjLibMgr:getPositionByIndex(i)
    if def then
      print("ok: i = ", i)
      print(def.uuid)
      print(def.name)
      table.insert(self.data.LibData[2].defList, def)
    end
  end
end

function ToolObjLibModel:LoadActor()
  print("LoadActor:")
  local count = LivingToolMgr:getAllLivingToolNumber()
  self.data.LibData[3].defList = {}
  print("count = ", count)
  for i = 1, count do
    local def = LivingToolMgr:getLivingToolByIndex(i - 1)
    if def then
      print("ok: i = ", i)
      print(def.uuid)
      print(def.name)
      table.insert(self.data.LibData[3].defList, def)
    end
  end
end

function ToolObjLibModel:LoadDisplayBoard()
  print("LoadDisplayBoard:")
end

function ToolObjLibModel:GetItemDefByIndex(nType, nItemIndex)
  print("ToolObjLibModel:GetItemDefByIndex: nType = ", nType, ", nItemIndex = ", nItemIndex)
  local LibData = self:GetLibDataByType(nType)
  if LibData then
    for i = 1, #LibData.defList do
      if i == nItemIndex then
        local def = LibData.defList[i]
        return def
      end
    end
  end
  return nil
end

function ToolObjLibModel:DeleteItemByIndex(nType, nItemIndex)
  print("ToolObjLibModel:DeleteItemByIndex: nType = ", nType, ", nItemIndex = ", nItemIndex)
  local def = self:GetItemDefByIndex(nType, nItemIndex)
  if nType == 4 then
    def = TriggerObjLibMgr:GetDisplayBoardByIndex(nItemIndex - 1)
  end
  if def then
    print("deleft successful:")
    if nType == 1 then
      TriggerObjLibMgr:DeleteArea(def.uuid)
      self:LoadArea()
    elseif nType == 2 then
      TriggerObjLibMgr:DeletePosition(def.uuid)
      self:LoadPosition()
    elseif nType == 3 then
      LivingToolMgr:deleteLivingTool(def.uuid)
      self:LoadActor()
    elseif nType == 4 then
      local result = TriggerObjLibMgr:DeleteDisplayBoard(def.uuid)
      if not result then
        ShowGameTips(GetS(14547), 3)
      end
      self:LoadDisplayBoard()
    end
  end
end

function ToolObjLibModel:ModifyNameByIndex(nType, nItemIndex, newName)
  print("ToolObjLibModel:ModifyNameByIndex: nType = ", nType, ", nItemIndex = ", nItemIndex, ", newName = " .. newName)
  local def = self:GetItemDefByIndex(nType, nItemIndex)
  if nType == 4 then
    def = TriggerObjLibMgr:GetDisplayBoardByIndex(nItemIndex - 1)
  end
  if def then
    print("modify successful:")
    if nType == 1 then
      TriggerObjLibMgr:ModifyAreaNameByUUID(def.uuid, newName)
      self:LoadArea()
    elseif nType == 2 then
      TriggerObjLibMgr:ModifyPositionNameByUUID(def.uuid, newName)
      self:LoadPosition()
    elseif nType == 3 then
      LivingToolMgr:setLivingToolName(def.uuid, newName)
      self:LoadActor()
    elseif nType == 4 then
      def.name = newName
      self:LoadDisplayBoard()
    end
  end
end

function ToolObjLibModel:ReplaceItemByIndex(nType, nItemIndex)
  print("ToolObjLibModel:ReplaceItemByIndex: nType = ", nType, ", nItemIndex = ", nItemIndex)
  local def = self:GetItemDefByIndex(nType, nItemIndex)
  if nType == 4 then
    def = TriggerObjLibMgr:GetDisplayBoardByIndex(nItemIndex - 1)
  end
  if def then
    print("modify successful:")
    if nType == 1 then
      TriggerObjLibMgr:AreaReplace(def.uuid)
    elseif nType == 2 then
    elseif nType == 3 then
    elseif nType == 4 and TriggerObjLibMgr and TriggerObjLibMgr.RefreshDisplayBoardByUUid then
      TriggerObjLibMgr:ResetDisplayBoardPos(def.uuid)
      self:LoadDisplayBoard()
    end
  end
end
