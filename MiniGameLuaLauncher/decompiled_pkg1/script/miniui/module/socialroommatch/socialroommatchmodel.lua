local SocialRoomMatchModel = Class("SocialRoomMatchModel", ClassList.UIBaseModel)

function SocialRoomMatchModel:Create(param)
  return ClassList.SocialRoomMatchModel.new(param)
end

function SocialRoomMatchModel:Init(param)
  self.super:Init(param)
  self.curRandomMapId = 0
  self.animSequence = {}
  self.allMapinfo = {}
end

function SocialRoomMatchModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
  self.incommingParam = deep_copy_table(param)
end

function SocialRoomMatchModel:GetOriginalIncomingParam()
  return self.incommingParam
end

function SocialRoomMatchModel:SetAnimSequence(array)
  self.animSequence = array
end

function SocialRoomMatchModel:GetAnimSequence()
  return self.animSequence
end

function SocialRoomMatchModel:SetCurRandomMapID(mapId)
  self.curRandomMapId = mapId
end

function SocialRoomMatchModel:GetCurRandomMapID()
  return self.curRandomMapId
end

function SocialRoomMatchModel:SetAllMapInfo(mapInfo)
  self.allMapinfo = mapInfo
end

function SocialRoomMatchModel:GetAllMapInfo()
  return self.allMapinfo
end

function SocialRoomMatchModel:GetMapInfoByMapID(mapId)
  mapId = mapId or self.curRandomMapId
  if mapId then
    for k, v in pairs(self.allMapinfo) do
      if tostring(v.owid) == tostring(mapId) then
        return v
      end
    end
  end
  return
end
