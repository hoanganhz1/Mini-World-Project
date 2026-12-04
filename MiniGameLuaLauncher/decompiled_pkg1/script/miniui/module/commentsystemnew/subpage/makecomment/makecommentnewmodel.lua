local MakeCommentNewModel = Class("MakeCommentNewModel", ClassList.UIBaseModel)

function MakeCommentNewModel:Create(param)
  return ClassList.MakeCommentNewModel.new(param)
end

function MakeCommentNewModel:Init(param)
  self.super:Init(param)
  self.mapName = ""
  self.isAuthor = false
end

function MakeCommentNewModel:ResetData()
  if ArchiveWorldDesc then
    self.mapName = ArchiveWorldDesc.worldname
  end
  if ArchiveWorldDesc and AccountManager and AccountManager:getUin() == ArchiveWorldDesc.realowneruin then
    self.isAuthor = true
  end
end

function MakeCommentNewModel:GetMapName()
  return self.mapName
end

function MakeCommentNewModel:IsTheAuthor()
  return self.isAuthor
end
