local SocialRoomSimpleModel = Class("SocialRoomSimpleModel", ClassList.UIBaseModel)

function SocialRoomSimpleModel:Create(param)
  return ClassList.SocialRoomSimpleModel.new(param)
end

local function CheckTable(tab)
  local bTable = type(tab) == "table"
  return bTable
end

function SocialRoomSimpleModel:Init(param)
  self.super:Init(param)
  self.constrastNumCache = {room = 0, world = 0}
end

function SocialRoomSimpleModel:Refresh()
end

function SocialRoomSimpleModel:GetPlayerCnt()
  local cur = 1
  if ClientCurGame and ClientCurGame.getNumPlayerBriefInfo then
    cur = ClientCurGame:getNumPlayerBriefInfo() + 1
  end
  return cur
end

function SocialRoomSimpleModel:GetWholeWorldPlayerNum()
  local roomNum = self:GetPlayerCnt()
  local worldNum = self.constrastNumCache.world
  worldNum = worldNum + (roomNum - self.constrastNumCache.room)
  return math.max(worldNum, roomNum)
end

function SocialRoomSimpleModel:SetWholeWorldPlayerNum(number)
  self.constrastNumCache = {
    room = self:GetPlayerCnt(),
    world = number
  }
  SurviveGame_AddCacheData("SocialWorldPlayerNum", self.constrastNumCache.world)
end

function SocialRoomSimpleModel:ReqWholeWorldPlayerNum(checkInterval)
  self._preReqPlayerNumTime = self._preReqPlayerNumTime or 0
  if checkInterval and os.time() - self._preReqPlayerNumTime < 30 then
    return
  end
  self._preReqPlayerNumTime = os.time()
  GetInst("SocialHallDataMgr"):ReqWorldPlayerNum()
end
