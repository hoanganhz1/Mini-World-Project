local GamePlayMainInterface = Class("GamePlayMainInterface")
local instance

function GamePlayMainInterface:GetInst()
  if instance == nil then
    instance = ClassList.GamePlayMainInterface.instance()
  end
  return instance
end

function GamePlayMainInterface:Init()
  self.data = {}
  self.define = {}
  self.define.runaway_reason_type = {
    none_char = "0",
    yong_char = "1",
    huaduo_char = "2",
    love_char = "3",
    help_char = "4",
    lan_char = "5"
  }
  self.define.death_or_runaway = {death = "0", runaway = "1"}
  self.data.character_stringId = {
    ["0"] = 35106,
    ["1"] = 35107,
    ["2"] = 35108,
    ["3"] = 35109,
    ["4"] = 35110,
    ["5"] = 35111
  }
  self.data.profession_stringId = {
    ["0"] = 35101,
    ["1"] = 35097,
    ["2"] = 35098,
    ["3"] = 35096,
    ["4"] = 35099,
    ["5"] = 35100,
    ["6"] = 35102,
    ["7"] = 35103
  }
  self.data.death_comments = {
    common = {
      35076,
      35077,
      35078
    },
    yonggan = {35081},
    shuike = {35082},
    animfriend = {35083},
    likehelper = {35084},
    leguan = {35085}
  }
  self.data.runaway_comments = {
    35091,
    35092,
    35093
  }
  self.data.runaway_reason = {
    ["2"] = {35066, 35067},
    ["1"] = {35071, 35072}
  }
  self.data.death_reason = {
    ["1"] = 35057,
    ["2"] = 35058,
    ["4"] = 35059,
    ["8"] = 35054,
    ["16"] = 35055,
    ["32"] = 35055,
    ["64"] = 35053,
    ["128"] = 35056
  }
end

function GamePlayMainInterface:getRunAwayReason(run_away_reason_type)
  math.randomseed(os.time())
  if run_away_reason_type == self.define.runaway_reason.hugger then
    local size = #self.data.runaway_reason.hunger
    local idx = math.random(size)
    return self.data.runaway_reason.hunger[idx]
  elseif run_away_reason_type == self.define.runaway_reason.fatigue then
    local size = #self.data.runaway_reason.tired
    local idx = math.random(size)
    return self.data.runaway_reason.tired[idx]
  end
  return ""
end

function GamePlayMainInterface:GetDeathCommentByCharacter(character)
  local test = self.data.incomingParam
  math.randomseed(os.time())
  if character == self.define.runaway_reason_type.none_char then
    local size = #self.data.death_comments.common
    local idx = math.random(size)
    return self.data.death_comments.common[idx]
  elseif character == self.define.runaway_reason_type.yong_char then
    local size = #self.data.death_comments.yonggan
    local idx = math.random(size)
    return self.data.death_comments.yonggan[idx]
  elseif character == self.define.runaway_reason_type.huaduo_char then
    local size = #self.data.death_comments.shuike
    local idx = math.random(size)
    return self.data.death_comments.shuike[idx]
  elseif character == self.define.runaway_reason_type.love_char then
    local size = #self.data.death_comments.animfriend
    local idx = math.random(size)
    return self.data.death_comments.animfriend[idx]
  elseif character == self.define.runaway_reason_type.help_char then
    local size = #self.data.death_comments.likehelper
    local idx = math.random(size)
    return self.data.death_comments.likehelper[idx]
  elseif character == self.define.runaway_reason_type.lan_char then
    local size = #self.data.death_comments.leguan
    local idx = math.random(size)
    return self.data.death_comments.leguan[idx]
  end
end

function GamePlayMainInterface:GetEscapeComment()
  math.randomseed(os.time())
  local size = #self.data.runaway_comments
  local idx = math.random(size)
  return self.data.runaway_comments[idx]
end

function GamePlayMainInterface:GetDeathReason(reasonType)
  local strid = self.data.death_reason[reasonType]
  strid = strid or 35059
  return strid
end

function GamePlayMainInterface:GetEscapeReason(reasonType)
  math.randomseed(os.time())
  local sz = #self.data.runaway_reason[reasonType]
  local idx = math.random(sz)
  return self.data.runaway_reason[reasonType][idx]
end

function GamePlayMainInterface:GetCharacterStringID(type)
  return self.data.character_stringId[type]
end

function GamePlayMainInterface:GetProfessionStringID(type)
  return self.data.profession_stringId[type]
end

function GamePlayMainInterface:IsRunAway(type)
  if type == self.define.death_or_runaway.death then
    return false
  elseif type == self.define.death_or_runaway.runaway then
    return true
  end
end

function OpenTombStoneUI(param)
  if not ClientCurGame:isInGame() then
    return
  end
  if param.bid == 1201 or param.bid == 586 or param.bid == 585 then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/adventure",
      "miniui/miniworld/common",
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/c_login"
    })
    GetInst("MiniUIManager"):OpenUI("TombStoneFramePage", "miniui/miniworld/adventure/", "TombStoneFramePageAutoGen", {
      id = param.bid
    })
  end
end

local g_content1 = ""
local g_content2 = ""

function CreateTombStoneContent(origin_str)
  g_content1 = ""
  g_content2 = ""
  
  local function split(szFullString, szSeparator)
    local nFindStartIndex = 1
    local nSplitIndex = 1
    local nSplitArray = {}
    while true do
      local nFindLastIndex = string.find(szFullString, szSeparator, nFindStartIndex)
      if not nFindLastIndex then
        nSplitArray[nSplitIndex] = string.sub(szFullString, nFindStartIndex, string.len(szFullString))
        break
      end
      nSplitArray[nSplitIndex] = string.sub(szFullString, nFindStartIndex, nFindLastIndex - 1)
      nFindStartIndex = nFindLastIndex + string.len(szSeparator)
      nSplitIndex = nSplitIndex + 1
    end
    return nSplitArray
  end
  
  if type(origin_str) == "string" and origin_str == "" then
    return ""
  end
  local splite_vec = split(origin_str, "|")
  local sz = #splite_vec
  if sz ~= MAX_NUM - 1 then
    print("=====TombStoneCtrl:CreateTombStoneContent Occurs Error==============")
    return ""
  end
  local villager_name = splite_vec[VILLAGER_NAME]
  local villager_owner_name = splite_vec[VILLAGER_OWNER_NAME]
  local villager_profession = splite_vec[VILLAGER_PROFESSION]
  local villager_character = splite_vec[VILLAGER_CHARACTER]
  local villager_alivedays = splite_vec[VILLAGER_ALIVE_DAYS]
  local villager_isAwayed = splite_vec[VILLAGER_ISAWAYED]
  local villager_reason = splite_vec[VILLAGER_REASON]
  local s1 = GetInst("GamePlayMainInterface"):GetCharacterStringID(villager_character)
  local s2 = GetInst("GamePlayMainInterface"):GetProfessionStringID(villager_profession)
  local character_str = GetS(s1)
  local profession_str = GetS(s2)
  local reason_str = ""
  local comment_str = ""
  local isrunaway = GetInst("GamePlayMainInterface"):IsRunAway(villager_isAwayed)
  if isrunaway then
    reason_str = GetS(GetInst("GamePlayMainInterface"):GetEscapeReason(villager_reason))
    comment_str = GetS(GetInst("GamePlayMainInterface"):GetEscapeComment())
  else
    reason_str = GetS(GetInst("GamePlayMainInterface"):GetDeathReason(villager_reason))
    comment_str = GetS(GetInst("GamePlayMainInterface"):GetDeathCommentByCharacter(villager_character))
  end
  local content1 = string.gsub(GetS(35051), "@1", character_str)
  content1 = string.gsub(content1, "@2", profession_str)
  content1 = string.gsub(content1, "@3", villager_name)
  content1 = string.gsub(content1, "@4", villager_owner_name)
  content1 = string.gsub(content1, "@5", villager_alivedays)
  content1 = string.gsub(content1, "@6", reason_str)
  content1 = string.gsub(content1, "@7", comment_str)
  local content2 = string.gsub(GetS(35052), "@1", villager_name)
  g_content1 = content1
  g_content2 = content2
  local save_content_str = content1 .. "||" .. content2
  return save_content_str
end

function GetTombStoneContent()
  return g_content1, g_content2
end
