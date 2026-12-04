local CloudServerCopyModel = Class("CloudServerCopyModel", ClassList.UIBaseModel)

function CloudServerCopyModel:Create(param)
  return ClassList.CloudServerCopyModel.new(param)
end

function CloudServerCopyModel:Init()
  self.data.copyList = {
    {
      name = "\231\142\169\229\174\182\231\154\132\228\187\139\231\187\1411",
      uin = "112233",
      icon = "ui/roleicons/1.png",
      type = "\231\148\159\229\173\152"
    }
  }
  self.data.selectIndex = 1
end

function CloudServerCopyModel:SetSelectIndex(index)
  self.data.selectIndex = index
end

function CloudServerCopyModel:GetSelectIndex()
  return self.data.selectIndex
end

function CloudServerCopyModel:GetCopyData()
  return self.data.copyList
end

function CloudServerCopyModel:SetArchiveData(data, currRoomId)
  if data == nil then
    return
  end
  self.data.copyList = {}
  for k, v in pairs(data) do
    local roomData = {
      label = v.label or 1,
      room_name = GetCSRoomNameShow(v),
      thumbnail = v.thumbnail or nil,
      zip_path = v.thumb_path or nil,
      key = v._k_ or ""
    }
    local _, _, uin, roomid = string.find(roomData.key, "(%d+)_(%d+)")
    roomid = tonumber(roomid)
    if roomid and currRoomId and roomid ~= currRoomId then
      table.insert(self.data.copyList, roomData)
    end
  end
end

function CloudServerCopyModel:GetArchiveData()
  return self.data.copyList
end

function CloudServerCopyModel:GetSelectRoomId()
  local index = self.data.selectIndex
  if self.data.copyList == nil or self.data.copyList[index] == nil then
    print("\232\142\183\229\143\150\230\136\191\233\151\180\230\149\176\230\141\174\229\164\177\232\180\165")
  end
  local key = self.data.copyList[index].key
  local _, _, uin, roomid = string.find(key, "(%d+)_(%d+)")
  return roomid
end
