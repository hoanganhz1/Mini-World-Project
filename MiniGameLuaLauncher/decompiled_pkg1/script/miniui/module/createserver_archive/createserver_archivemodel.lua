local CreateServer_ArchiveModel = Class("CreateServer_ArchiveModel", ClassList.UIBaseModel)

function CreateServer_ArchiveModel:Create(param)
  return ClassList.CreateServer_ArchiveModel.new(param)
end

function CreateServer_ArchiveModel:Init(param)
  self.super:Init(param)
  self.data.archiveList = {}
  self.data.indexToFileId = {}
  self.data.selectIndex = 1
  self.data.room_id = -1
  self.data.download = {
    downloading = false,
    progress = 0,
    download_data = {
      file_id = -1,
      index = -1,
      room_id = -1,
      key = -1
    }
  }
  self.data.archiveCount = 0
end

function CreateServer_ArchiveModel:SetArchiveData(data)
  if data == nil then
    return
  end
  local index = 0
  self.data.archiveList = {}
  local isUse = false
  self.data.archiveCount = 0
  for i = 0, 3 do
    if data[i] ~= nil then
      index = index + 1
      self.data.archiveList[i] = data[i]
      self.data.indexToFileId[index] = data[i].file_id
      if isUse == false and data[i].file_id == 0 then
        self.data.archiveList[i].isUse = true
      else
        self.data.archiveList[i].isUse = false
      end
    end
  end
  self.data.archiveCount = index
end

function CreateServer_ArchiveModel:GetArchiveCount()
  return self.data.archiveCount
end

function CreateServer_ArchiveModel:GetArchiveList()
  return self.data.archiveList
end

function CreateServer_ArchiveModel:GetSelectIndex()
  return self.data.selectIndex
end

function CreateServer_ArchiveModel:SetSelectIndex(index)
  self.data.selectIndex = index
end

function CreateServer_ArchiveModel:GetCurrBackupFileId()
  local selectIndex = self:GetSelectIndex()
  if selectIndex == nil or selectIndex <= 0 then
    return
  end
  local file_id = self.data.indexToFileId[selectIndex]
  return file_id
end

function CreateServer_ArchiveModel:SetCurArchive(data)
  self.data.curArchive = data
end

function CreateServer_ArchiveModel:GetCurrArchiveBackupData()
  local file_id = self:GetCurrBackupFileId()
  local backupData
  for k, v in pairs(self.data.archiveList or {}) do
    if v.file_id == file_id then
      backupData = v
      break
    end
  end
  return backupData
end

function CreateServer_ArchiveModel:SetDownloadMapState(state)
  self.data.download.downloading = state
end

function CreateServer_ArchiveModel:GetDownloadMapState()
  return self.data.download.downloading
end

function CreateServer_ArchiveModel:SetDownloadMapData(data)
  self.data.download.download_data = data
end

function CreateServer_ArchiveModel:GetDownloadMapData()
  return self.data.download.download_data
end

function CreateServer_ArchiveModel:SetDownloadMapProgress(progress)
  self.data.download.progress = progress
end

function CreateServer_ArchiveModel:GetDownloadMapProgress()
  return self.data.download.progress
end
