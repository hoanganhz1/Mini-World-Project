local ScriptDeveloperResourceLibModel = Class("ScriptDeveloperResourceLibModel", ClassList.UIBaseModel)

function ScriptDeveloperResourceLibModel:Create(param)
  print("ScriptDeveloperResourceLibModel | Create")
  return ClassList.ScriptDeveloperResourceLibModel.new(param)
end

function ScriptDeveloperResourceLibModel:Init()
  print("ScriptDeveloperResourceLibModel | Init")
end

function ScriptDeveloperResourceLibModel:Refresh()
  print("ScriptDeveloperResourceLibModel | Refresh")
  self.data.curLibraryType = 0
  self.data.curClassIndex = 0
  self.data.lastClassIndex = -1
  self.data.curCellIndex = 0
  self.data.lastCellIndex = -1
end

function ScriptDeveloperResourceLibModel:SetLibraryData(libraryData)
  if libraryData then
    self.data.Library = libraryData
  end
end

function ScriptDeveloperResourceLibModel:GetLibraryNameByType()
  return GetS(self.data.Library.TitleStrId) or ""
end

function ScriptDeveloperResourceLibModel:GetCurLibraryClass()
  return self.data.Library.Class[self.data.curClassIndex].defList
end

function ScriptDeveloperResourceLibModel:GetCurCell()
  return self.data.Library.Class[self.data.curClassIndex].defList[self.data.curCellIndex]
end

function ScriptDeveloperResourceLibModel:GetCellByIndex(cellIndex)
  return self.data.Library.Class[self.data.curClassIndex].defList[cellIndex]
end

function ScriptDeveloperResourceLibModel:GetCurClassCellCount()
  return #self.data.Library.Class[self.data.curClassIndex].defList
end

function ScriptDeveloperResourceLibModel:GetCurLibraryType()
  return self.data.curLibraryType
end

function ScriptDeveloperResourceLibModel:SetCurLibraryType(nLibType)
  self.data.curLibraryType = nLibType
end

function ScriptDeveloperResourceLibModel:GetCurClassIndex()
  return self.data.curClassIndex
end

function ScriptDeveloperResourceLibModel:SetCurClassIndex(nClassIndex)
  self.data.curClassIndex = nClassIndex
end

function ScriptDeveloperResourceLibModel:GetLastClassIndex()
  return self.data.lastClassIndex
end

function ScriptDeveloperResourceLibModel:SetLastClassIndex(nClassIndex)
  self.data.lastClassIndex = nClassIndex
end

function ScriptDeveloperResourceLibModel:GetCurCellIndex()
  return self.data.curCellIndex
end

function ScriptDeveloperResourceLibModel:SetCurCellIndex(nCellIndex)
  self.data.curCellIndex = nCellIndex
end

function ScriptDeveloperResourceLibModel:GetLastCellIndex()
  return self.data.lastCellIndex
end

function ScriptDeveloperResourceLibModel:SetLastCellIndex(nCellIndex)
  self.data.lastCellIndex = nCellIndex
end

function ScriptDeveloperResourceLibModel:GetPlayMode(nCellIndex)
  local defStruct = self:GetCellByIndex(nCellIndex)
  if defStruct and defStruct.ObjDef and defStruct.ObjDef.PlayMode then
    return defStruct.ObjDef.PlayMode
  end
  return nil
end

function ScriptDeveloperResourceLibModel:GetSoundPathByIndex(nCellIndex)
  local defStruct = self:GetCellByIndex(nCellIndex)
  if defStruct and defStruct.ObjDef and defStruct.ObjDef.SoundPath then
    local soundpath = defStruct.ObjDef.SoundPath
    soundpath = string.gsub(soundpath, "%.", "/")
    return "sounds/" .. soundpath .. ".ogg"
  end
  return nil
end

function ScriptDeveloperResourceLibModel:GetEffectNameByIndex(nCellIndex)
  local defStruct = self:GetCellByIndex(nCellIndex)
  if defStruct and defStruct.ObjDef and defStruct.ObjDef.EffectName then
    return defStruct.ObjDef.EffectName
  end
  return nil
end

function ScriptDeveloperResourceLibModel:GetCurCellID()
  local ID, level
  if self.data.curCellIndex and self.data.curCellIndex > 0 then
    local defStruct = self:GetCurCell()
    if defStruct and defStruct.ObjDef and defStruct.ObjDef.ID then
      ID = defStruct.ObjDef.ID
      if self.data.curLibraryType == self.define.LibraryTypeDef.Enchant then
        level = defStruct.Level
      elseif self.data.curLibraryType == self.define.LibraryTypeDef.GeneralBuff then
        if DefMgr and DefMgr.isCustomStatus and not DefMgr:isCustomStatus(ID) then
          level = defStruct.Level
          local str = tostring(ID)
          str = string.sub(str, 1, #str - 3)
          ID = tonumber(str)
        end
        level = defStruct.Level
      end
    end
  end
  return ID, level
end

function ScriptDeveloperResourceLibModel:GetCellInfoByIndex(cellIndex)
  local info = {
    ID = 0,
    Name = "",
    Desc = ""
  }
  local defStruct = self:GetCellByIndex(cellIndex)
  if defStruct and defStruct.ObjDef and defStruct.ObjDef.ID then
    local objname = defStruct.Name or ""
    local objDef = defStruct.ObjDef
    local ID = objDef.ID or 0
    if objDef and (objDef.gamemod or objDef.ModDescInfo) then
      local PluginAllocate = SSMgrResource:GetPluginAllocate()
      if PluginAllocate then
        local curLibraryType = self:GetCurLibraryType()
        local typename = self.define.TypeName[curLibraryType] or ""
        if typename and typename ~= "" then
          local modpackedid = objDef.gamemod and objDef.gamemod:getUUID() or objDef.ModDescInfo.uuid
          ID = typename == "status" and ScriptSupportFunc:Buff2Csvid(ID) or ID
          if modpackedid ~= "" then
            local gamemod
            if ModMgr and ModMgr.getModByUUID then
              gamemod = ModMgr:getModByUUID(modpackedid)
            end
            if gamemod and gamemod:isExportMod() then
              if self.define.isEditModPacket and objDef.CopyID and 0 < objDef.CopyID then
                ID = PluginAllocate:TransfomCurrent2Origin(modpackedid, typename, ID, true)
              end
              objname = objname .. "-#cFFFFFF" .. gamemod:getName()
            end
          end
        end
      end
    end
    info.ID = ID
    info.Name = objname
    info.Desc = objDef.Desc or ""
    if self.data.curLibraryType == self.define.LibraryTypeDef.Enchant then
      info.Desc = objDef.AttrDesc or ""
    end
  end
  return info
end
