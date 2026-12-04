local DeveloperSoundLibModel = Class("DeveloperSoundLibModel", ClassList.UIBaseModel)

function DeveloperSoundLibModel:Create(param)
  return ClassList.DeveloperSoundLibModel.new(param)
end

function DeveloperSoundLibModel:Init()
  print("DeveloperSoundLibModel:Init:")
  self:ReSet()
  self.data = {
    Library = {
      Type = 8,
      TitleStrID = 15350,
      Class = {}
    }
  }
  self.data.loopTickState = false
end

function DeveloperSoundLibModel:ReSet()
  print("DeveloperSoundLibModel:ReSet:")
  self.curLibrary = nil
  self.curLibraryType = 0
  self.curClassIndex = 1
  self.curCellIdx = 0
end

function DeveloperSoundLibModel:SelectLibrary()
  print("DeveloperSoundLibModel:LoadLib:")
  self:ReSet()
  self:LoadDefFromCSV()
  self.curLibraryType = 8
  self.curLibrary = self.data.Library
  return self.curLibrary
end

function DeveloperSoundLibModel:GetCurLibrary()
  return self.curLibrary
end

function DeveloperSoundLibModel:SetClass(tabIndex)
  self.curClassIndex = tabIndex
end

function DeveloperSoundLibModel:GetClass()
  return self.curClassIndex
end

function DeveloperSoundLibModel:SetCustomAudioData(list)
  local curLibrary = self.curLibrary
  local classType = self.define.classTypeCustomAudio
  local path = GetInst("ResourceDataManager"):GetDownloadDir()
  curLibrary.Class[classType].IDList = {}
  curLibrary.Class[classType].defList = {}
  for k, v in ipairs(list) do
    table.insert(curLibrary.Class[classType].IDList, v.uuid)
    local defStruct = {}
    defStruct.ID = v.uuid
    defStruct.uuid = v.uuid
    defStruct.Name = v.name
    defStruct.IconName = "sounds09"
    defStruct.SoundPath = path
    defStruct.TriggerType = 1
    
    function defStruct:SetIconFunc(icon)
      local prePath = "ui/sounds/"
      local iconPath = prePath .. self.IconName .. ".png"
      icon:SetTexture(iconPath, true)
    end
    
    table.insert(curLibrary.Class[classType].defList, defStruct)
  end
end

function DeveloperSoundLibModel:LoadDefFromCSV()
  print("DeveloperSoundLibModel:LoadDefFromCSV:")
  local curLibrary = self.data.Library
  local Type = 8
  local num = DefMgr:getTriggerResourceTypeDefNum() or 0
  for i = 1, num do
    local def = DefMgr:getTriggerResourceTypeDefByIndex(i - 1)
    if def and Type == def.Type and def.Class and 0 < def.Class then
      curLibrary.Class[def.Class] = {}
      curLibrary.Class[def.Class].TabBtnStrID = def.NameId
      curLibrary.Class[def.Class].IDList = {}
      curLibrary.Class[def.Class].defList = {}
    end
  end
  local soundNum = DefMgr:getSoundDefNum()
  if 0 < soundNum then
    for i = 1, soundNum do
      local def = DefMgr:getSoundDefByIndex(i - 1)
      if def and 0 < def.TriggerType and 0 < def.Type and curLibrary.Class[def.Type] then
        local classType = def.Type
        table.insert(curLibrary.Class[classType].IDList, def.ID)
        local defStruct = {}
        defStruct.ID = def.ID
        defStruct.Name = def.Name
        defStruct.IconName = def.IconName
        defStruct.SoundPath = def.SoundPath
        defStruct.TriggerType = def.TriggerType
        
        function defStruct:SetIconFunc(icon)
          local prePath = "ui/sounds/"
          local iconPath = prePath .. self.IconName .. ".png"
          icon:SetTexture(iconPath, true)
        end
        
        table.insert(curLibrary.Class[classType].defList, defStruct)
      end
    end
  end
end

function DeveloperSoundLibModel:SetCurSelectIdx(index)
  self.curCellIdx = index
end

function DeveloperSoundLibModel:GetCurSelectIdx(index)
  return self.curCellIdx
end

function DeveloperSoundLibModel:GetCurSelectID()
  local index = self.curCellIdx
  local curLibrary = self.curLibrary
  if curLibrary and curLibrary.Class then
    local Class = curLibrary.Class[self.curClassIndex]
    if Class then
      if self.curClassIndex == self.define.classTypeCustomAudio then
        index = index - 1
      end
      self.curSelectID = Class.IDList[index]
      print("ID = ", self.curSelectID)
      return self.curSelectID
    end
  end
  return 0
end

function DeveloperSoundLibModel:SetLoopTickState(isloop)
  self.data.loopTickState = isloop
end

function DeveloperSoundLibModel:GetLoopTickState()
  return self.data.loopTickState
end
