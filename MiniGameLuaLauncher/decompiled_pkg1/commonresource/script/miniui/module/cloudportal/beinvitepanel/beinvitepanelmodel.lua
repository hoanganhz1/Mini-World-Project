local BeInvitePanelModel = Class("BeInvitePanelModel", ClassList.UIBaseModel)

function BeInvitePanelModel:Create(param)
  return ClassList.BeInvitePanelModel.new(param)
end

function BeInvitePanelModel:Init(param)
  self.super:Init(param)
end

function BeInvitePanelModel:GetRecvData(status)
  local content = self.data.incomingParam
  if not content then
    return nil
  end
  local result = deep_copy_table(content)
  result.status = status
  return result
end
