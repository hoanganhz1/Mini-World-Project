local MakeCommentModel = Class("MakeCommentModel", ClassList.UIBaseModel)

function MakeCommentModel:Create(param)
  return ClassList.MakeCommentModel.new(param)
end

function MakeCommentModel:Init(param)
  self.super:Init(param)
  self.mapName = ""
  self.isAuthor = false
end

function MakeCommentModel:ResetData()
  if ArchiveWorldDesc then
    self.mapName = ArchiveWorldDesc.worldname
  end
  if ArchiveWorldDesc and AccountManager and AccountManager:getUin() == ArchiveWorldDesc.realowneruin then
    self.isAuthor = true
  end
end

function MakeCommentModel:GetMapName()
  return self.mapName
end

function MakeCommentModel:IsTheAuthor()
  return self.isAuthor
end
