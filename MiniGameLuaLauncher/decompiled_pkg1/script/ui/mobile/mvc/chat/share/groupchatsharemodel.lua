local GroupChatShareModel = Class("GroupChatShareModel", ClassList.UIBaseModel)

function GroupChatShareModel:Create(param)
  return ClassList.GroupChatShareModel.new(param)
end

function GroupChatShareModel:Init()
  self.data.groupList = {}
end
