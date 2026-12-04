local CloudServerBackupsUploadModel = Class("CloudServerBackupsUploadModel", ClassList.UIBaseModel)

function CloudServerBackupsUploadModel:Create(param)
  return ClassList.CloudServerBackupsUploadModel.new(param)
end

function CloudServerBackupsUploadModel:Init()
  self.data.BackupsInfo = {}
end

function CloudServerBackupsUploadModel:UpdateBackupsInfo()
  local num = AccountManager:getMyWorldList():getNumWorld()
  self.data.BackupsInfo = {}
  for i = 1, ARCHIVE_MAX do
    if i <= num then
      local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
      if worldInfo and CanShowArchive(worldInfo) then
        table.insert(self.data.BackupsInfo, {index = i, info = worldInfo})
      end
    end
  end
  print("CloudServerBackupsUploadModel:UpdateBackupsInfo", self.data.BackupsInfo)
end

function CloudServerBackupsUploadModel:GetBackupsInfo()
  return self.data.BackupsInfo
end

function CloudServerBackupsUploadModel:GetBackupsNum()
  return #self.data.BackupsInfo
end
