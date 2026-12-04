local MiniWorksTopicListModel = Class("MiniWorksTopicListModel", ClassList.UIBaseModel)

function MiniWorksTopicListModel:Create(param)
  return ClassList.MiniWorksTopicListModel.new(param)
end

function MiniWorksTopicListModel:Init(param)
  self.data = {}
end

function MiniWorksTopicListModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function MiniWorksTopicListModel:GetIncomingParam()
  return self.data.incomingParam
end
