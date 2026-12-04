local MapTransitionInGameModel = Class("MapTransitionInGameModel", ClassList.UIBaseModel)

function MapTransitionInGameModel:Create(param)
  return ClassList.MapTransitionInGameModel.new(param)
end

function MapTransitionInGameModel:Init(param)
  self.data.config = {}
  self.data.isTransition = false
  self.data.transitionMapId = nil
  self.data.configID = nil
  self.data.maplist = {}
  self:SetAndGetABSwitchMapId()
  self:InitConfig()
end

function MapTransitionInGameModel:GetConfig()
  return self.data.config
end

function MapTransitionInGameModel:GetIsTransition()
  return self.data.isTransition
end

function MapTransitionInGameModel:SetIsTransition(value)
  self.data.isTransition = value
end

function MapTransitionInGameModel:GetMapList()
  return self.data.maplist
end

function MapTransitionInGameModel:SetAndGetABSwitchMapId()
  if ABTestMgr.IsABHitExpAccount("work_hall_quick_match_01") then
    self.data.configID = 1
  end
  if ABTestMgr.IsABHitExpAccount("work_hall_quick_match_02") then
    self.data.configID = 2
  end
  if ABTestMgr.IsABHitExpAccount("work_hall_quick_match_03") then
    self.data.configID = 3
  end
end

function MapTransitionInGameModel:InitConfig()
  local ret = ns_version.mapswitch
  if ret and self.data.configID and ret.mapswitch and ret.mapswitch[self.data.configID] then
    self.data.config = ret.mapswitch[self.data.configID]
    self:UpdateMaplist()
  end
end

function MapTransitionInGameModel:UpdateMaplist()
  if self.data.config and next(self.data.config) then
    if self.data.config.mappool == 0 then
      self.data.maplist = self.data.config.map_list
    elseif self.data.config.mappool == 1 then
      GetInst("MiniWorksService"):DoMainCommendRandom(1)
      GetInst("MiniWorksService"):ReqMainMaps(1, GetInst("MiniWorksService"):GetMainCommendRandom(1), {justRefresh = false})
      self.data.maplist = GetInst("MiniWorksService"):GetMainCommendRandom(1)
    elseif self.data.config.mappool == 2 then
      local function callBack()
        self.data.maplist = GetInst("RoomService"):GetRoomMaps(1)
      end
      
      if threadpool.running then
        callBack()
      else
        threadpool:work(function()
          callBack()
        end)
      end
    end
  end
end
