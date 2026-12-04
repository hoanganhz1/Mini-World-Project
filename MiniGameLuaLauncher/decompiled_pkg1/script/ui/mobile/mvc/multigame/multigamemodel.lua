local model = Class("multiGameModel", ClassList.UIBaseModel)
_G.multiGameMapIndex = 4
_G.multiGameRoomIndex = 5
_G.multiGameRecentIndex = 6
_G.multiGameNewIndex = 2
_G.multiGameRankIndex = 3

function model:Create(param)
  return ClassList.multiGameModel.new(param)
end

function model:CreateTopNameInfo()
  local topNameInfo = {
    {
      {
        showName = GetS(3864),
        standbyName = "AllContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_NEWMAP_1"
      },
      {
        showName = GetS(420),
        standbyName = "FightContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_NEWMAP_1"
      },
      {
        showName = GetS(423),
        standbyName = "ParkourContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_NEWMAP_1"
      },
      {
        showName = GetS(422),
        standbyName = "PuzzleContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_NEWMAP_1"
      },
      {
        showName = GetS(421),
        standbyName = "CircuitContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_NEWMAP_1"
      },
      {
        showName = GetS(3027),
        standbyName = "OtherContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_NEWMAP_1"
      }
    },
    {
      {
        showName = GetS(55775),
        standbyName = "PopurlarContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_LEADERBOARD_1"
      },
      {
        showName = GetS(55776),
        standbyName = "MWGTContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_LEADERBOARD_1"
      }
    },
    {
      {
        showName = GetS(3864),
        standbyName = "AllContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_MAPCON_1"
      },
      {
        showName = GetS(418),
        standbyName = "SurvivalContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_MAPCON_1"
      },
      {
        showName = GetS(419),
        standbyName = "CreationContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_MAPCON_1"
      },
      {
        showName = GetS(420),
        standbyName = "FightContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_MAPCON_1"
      },
      {
        showName = GetS(423),
        standbyName = "ParkourContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_MAPCON_1"
      },
      {
        showName = GetS(422),
        standbyName = "PuzzleContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_MAPCON_1"
      },
      {
        showName = GetS(421),
        standbyName = "CircuitContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_MAPCON_1"
      },
      {
        showName = GetS(3027),
        standbyName = "OtherContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_MAPCON_1"
      }
    },
    {
      {
        showName = GetS(3864),
        standbyName = "AllContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_ROOMCON_1"
      },
      {
        showName = GetS(418),
        standbyName = "SurvivalContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_ROOMCON_1"
      },
      {
        showName = GetS(419),
        standbyName = "CreationContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_ROOMCON_1"
      }
    },
    {
      {
        showName = GetS(6030),
        standbyName = "GamesContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_RECECON_1"
      },
      {
        showName = GetS(21862),
        standbyName = "RoomsContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_RECECON_1"
      },
      {
        showName = GetS(897),
        standbyName = "FavorContent",
        standCardId = "MINI_MUTIPLAYERLOBBY_RECECON_1"
      }
    }
  }
  local btnShowInfo = {
    {
      createRoomBtn = false,
      refreshBtn = true,
      searchBtn = true
    },
    {
      createRoomBtn = false,
      refreshBtn = true,
      searchBtn = true
    },
    {
      createRoomBtn = false,
      refreshBtn = true,
      searchBtn = true
    },
    {
      createRoomBtn = true,
      refreshBtn = true,
      searchBtn = true
    },
    {
      createRoomBtn = false,
      refreshBtn = false,
      searchBtn = true
    }
  }
  local mapReqIndex = {
    1,
    2,
    3,
    4,
    7,
    6,
    5,
    8
  }
  local define = {
    btnShowInfo = btnShowInfo,
    mapReqIndex = mapReqIndex,
    mapsIndex = _G.multiGameMapIndex,
    roomIndex = _G.multiGameRoomIndex,
    recentIndex = _G.multiGameRecentIndex,
    newIndex = _G.multiGameNewIndex,
    rankIndex = _G.multiGameRankIndex,
    topNameInfo = topNameInfo,
    currentSelectIndex = 1
  }
  if multiGameFeatureMgr:GetCanUseFeatureTable() then
    define.mapsIndex = define.mapsIndex - 1
    define.roomIndex = define.roomIndex - 1
    define.recentIndex = define.recentIndex - 1
    define.newIndex = define.newIndex - 1
    define.rankIndex = define.rankIndex - 1
  end
  self.define = define
end

function model:GetCurrentRoomNeedType()
  if self:GetIncomingParam().openIndex == self.define.roomIndex then
    return self.define.currentSelectIndex
  end
  if self:GetIncomingParam().openIndex == self.define.recentIndex then
    return 1
  end
  if self:GetIncomingParam().openIndex == self.define.rankIndex then
    return 1
  end
  if self:GetIncomingParam().openIndex == self.define.newIndex then
    return self:GetCurrentNewMapClass()
  end
  return 1
end

function model:GetCurrentNewMapClass()
  local changeTable = {
    self.define.mapReqIndex[1],
    self.define.mapReqIndex[4],
    self.define.mapReqIndex[5],
    self.define.mapReqIndex[6],
    self.define.mapReqIndex[7],
    self.define.mapReqIndex[8]
  }
  return changeTable[self.define.currentSelectIndex]
end

function model:OnInit()
  if not self.define.topNameInfo then
    self:CreateTopNameInfo()
  end
end

function model:SetCurrentSelectIndex(selectIndex)
  self.define.currentSelectIndex = selectIndex
end

local roomInfo = {
  roomid = 4,
  roomname = "\229\133\176\229\133\176\231\154\132\229\156\176\228\184\139\229\174\164",
  sort_nearby = 0,
  type = 1
}
