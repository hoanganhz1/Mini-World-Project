local CreatorCommentsModel = Class("CreatorCommentsModel", ClassList.UIBaseModel)

function CreatorCommentsModel:Create(param)
  return ClassList.CreatorCommentsModel.new(param)
end

function CreatorCommentsModel:Init(param)
  self.super:Init(param)
  self.ONCE_LOAD_NUM = 20
  self.comentInfoList = {}
  self.offset = 0
end

function CreatorCommentsModel:GetCommentPanelData(callback)
  GetInst("CreatorCommentsService"):ReqCommentListByNum(self.ONCE_LOAD_NUM, self.offset, function(ret, data)
    if callback then
      callback(ret, data)
    end
  end)
end

function CreatorCommentsModel:AppendInfoList(infoList)
  self.offset = self.offset + #infoList
  for _, value in ipairs(infoList) do
    table.insert(self.comentInfoList, value)
  end
  return self.comentInfoList
end

function CreatorCommentsModel:GetInfoByIdx(idx)
  return self.comentInfoList[idx]
end
