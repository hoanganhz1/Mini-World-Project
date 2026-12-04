local WorkSpaceDialogsModel = Class("WorkSpaceDialogsModel", ClassList.UIBaseModel)

function WorkSpaceDialogsModel:Create(param)
  return ClassList.WorkSpaceDialogsModel.new(param)
end

function WorkSpaceDialogsModel:Init(param)
end

function WorkSpaceDialogsModel:GetType()
  return self.data.incomingParam and self.data.incomingParam.type or WORKSPACE_DIALOGS_TYPE.CONFIRM_JOIN
end
