local ArchiveDownloadModel = Class("ArchiveDownloadModel", ClassList.UIBaseModel)

function ArchiveDownloadModel:Create(param)
  return ClassList.ArchiveDownloadModel.new(param)
end

function ArchiveDownloadModel:Init()
end

function ArchiveDownloadModel:SetCurArchiveMap(CurArchiveMap)
  self.data.CurArchiveMap = CurArchiveMap
end

function ArchiveDownloadModel:GetCurArchiveMap()
  return self.data.CurArchiveMap
end
