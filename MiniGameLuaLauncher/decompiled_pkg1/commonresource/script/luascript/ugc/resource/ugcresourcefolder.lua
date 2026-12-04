local UGCResourceFolder = UGCClass("UGCResourceFolder")

function UGCResourceFolder:Init(resType, nameList)
  self.SerializeMembers = {"nameList"}
  self.resType = resType
  self.nameList = deep_copy_table(nameList)
end

function UGCResourceFolder:InitFromTable(json)
  if not (json and json.nameList) or #json.nameList == 0 then
    self.nameList = nil
    return
  end
  self.nameList = deep_copy_table(json.nameList)
end

function UGCResourceFolder:Update(folderNameList)
  self.nameList = deep_copy_table(folderNameList)
end

function UGCResourceFolder:GetFolderList()
  return self.nameList or {}
end

function UGCResourceFolder:AddNewFolder(name)
  table.insert(self.nameList, name)
end

function UGCResourceFolder:RemoveFolderByIndex(idx)
  table.remove(self.nameList, idx + 1)
end

function UGCResourceFolder:ModifyFolderName(idx, newName)
  self.nameList[idx + 1] = newName
end

function UGCResourceFolder:GetNameByIdx(idx)
  return self.nameList[idx + 1] or ""
end
