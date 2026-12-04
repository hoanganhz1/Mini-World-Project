local WorkSpaceSetModel = Class("WorkSpaceSetModel", ClassList.UIBaseModel)

function WorkSpaceSetModel:Create(param)
  return ClassList.WorkSpaceSetModel.new(param)
end

function WorkSpaceSetModel:Init(param)
  self.data.desc_max = 50
  self.data.notice_max = 200
  self.data.info = {
    name = GetS(60015),
    uin = 123456,
    avatar = "",
    desc = GetS(60057),
    notice = GetS(60058),
    switch = 0
  }
end

function WorkSpaceSetModel:SetIncomingParam(param)
  param = param or {}
  self.super.SetIncomingParam(self, param)
end

function WorkSpaceSetModel:GetWorkSpaceId()
  return self.data.incomingParam.workSpaceId or 0
end

function WorkSpaceSetModel:GetWorkSpaceInfo()
  local data = GetInst("WorkSpaceDataManager"):GetWorkSpaceInfo(self:GetWorkSpaceId())
  return data
end

function WorkSpaceSetModel:SetDescEditMaxChar(max)
  self.data.desc_max = max
end

function WorkSpaceSetModel:GetDescEditMaxChar()
  return self.data.desc_max
end

function WorkSpaceSetModel:SetNoticeEditMaxChar(max)
  self.data.notice_max = max
end

function WorkSpaceSetModel:GetNoticeEditMaxChar()
  return self.data.notice_max
end

function WorkSpaceSetModel:SetInfo(name, uin, avatar, desc, notice, switch)
  self.data.info.name = name
  self.data.info.uin = uin
  self.data.info.avatar = avatar
  self.data.info.desc = desc
  self.data.info.notice = notice
  self.data.info.switch = switch
end

function WorkSpaceSetModel:GetInfo()
  return self.data.info
end
