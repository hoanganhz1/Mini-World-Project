local ComeBackFrameModel = Class("ComeBackFrameModel", ClassList.UIBaseModel)

function ComeBackFrameModel:Create(param)
  return ClassList.ComeBackFrameModel.new(param)
end

function ComeBackFrameModel:Init()
end

function ComeBackFrameModel:Refresh()
  self.data.requestSuccess = false
  self.data.requestRoomIndex = 1
  self.data.requestRoomList = {}
end

function ComeBackFrameModel:SetRequestStatus(status)
  self.data.requestSuccess = status
end

function ComeBackFrameModel:GetRequestStatus()
  return self.data.requestSuccess
end

function ComeBackFrameModel:SetRequestRoomIndex(index)
  self.data.requestRoomIndex = index
end

function ComeBackFrameModel:GetRequestRoomIndex()
  return self.data.requestRoomIndex or 1
end

function ComeBackFrameModel:SetRequestRoomList(list)
  self.data.requestRoomList = list or {}
end

function ComeBackFrameModel:GetRequestRoomList()
  return self.data.requestRoomList
end

function ComeBackFrameModel:GetRequestRoomCount()
  if self.data.requestRoomList then
    return #self.data.requestRoomList
  end
  return 0
end

function ComeBackFrameModel:RequestCommonRoomList()
  if AccountManager:isFreeze() then
    ShowGameTips(GetS(762), 3)
    return
  end
  if AccountManager:loginRoomServer(false) and not AccountManager:requestRoomList(1, 0, "", 0) then
    ShowGameTips(GetS(146), 3)
  end
end
