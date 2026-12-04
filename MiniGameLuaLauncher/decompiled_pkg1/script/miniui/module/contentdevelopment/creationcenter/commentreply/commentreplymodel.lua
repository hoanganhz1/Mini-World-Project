local CommentReplyModel = Class("CommentReplyModel", ClassList.UIBaseModel)

function CommentReplyModel:Create(param)
  return ClassList.CommentReplyModel.new(param)
end

function CommentReplyModel:Init(param)
  self.super:Init(param)
end

function CommentReplyModel:GetInfoData()
  return self.data.incomingParam.InfoData
end

function CommentReplyModel:GetArchiveMapDesc()
  return self.data.incomingParam.ArchiveWorldDesc
end

function CommentReplyModel:GetArchiveWorldId()
  if self.data.incomingParam.ArchiveWorldDesc then
    local owid = self.data.incomingParam.ArchiveWorldDesc.fromowid
    if owid <= 0 then
      owid = self.data.incomingParam.ArchiveWorldDesc.worldid
    end
    return owid
  end
  return 0
end
