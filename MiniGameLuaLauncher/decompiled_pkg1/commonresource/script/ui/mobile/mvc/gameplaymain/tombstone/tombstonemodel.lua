local TombStoneModel = Class("TombStoneModel", ClassList.UIBaseModel)

function TombStoneModel:Create(param)
  return ClassList.TombStoneModel.new(param)
end

function TombStoneModel:Init()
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

function TombStoneModel:getRunAwayReason(run_away_reason_type)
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

function TombStoneModel:GetDeathCommentByCharacter(character)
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

function TombStoneModel:GetEscapeComment()
  math.randomseed(os.time())
  local size = #self.data.runaway_comments
  local idx = math.random(size)
  return self.data.runaway_comments[idx]
end

function TombStoneModel:GetDeathReason(reasonType)
  return self.data.death_reason[reasonType]
end

function TombStoneModel:GetEscapeReason(reasonType)
  math.randomseed(os.time())
  local sz = #self.data.runaway_reason[reasonType]
  local idx = math.random(sz)
  return self.data.runaway_reason[reasonType][idx]
end

function TombStoneModel:GetCharacterStringID(type)
  return self.data.character_stringId[type]
end

function TombStoneModel:GetProfessionStringID(type)
  return self.data.profession_stringId[type]
end

function TombStoneModel:IsRunAway(type)
  if type == self.define.death_or_runaway.death then
    return false
  elseif type == self.define.death_or_runaway.runaway then
    return true
  end
end
