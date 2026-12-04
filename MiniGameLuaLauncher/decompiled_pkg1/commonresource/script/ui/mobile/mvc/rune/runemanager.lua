local RuneManager = Class("RuneManager")
local instance

function RuneManager:GetInst()
  if instance == nil then
    instance = ClassList.RuneManager.instance()
  end
  return instance
end

function RuneManager:Init()
  self.data = {}
  self.define = {}
end

function RuneManager:InitData()
end

function RuneManager:SortRune(list)
  local function _getType(itemid)
    if isRuneAuthenticate(itemid) then
      return 1
    elseif isRuneStoneUnAuth(itemid) then
      return 2
    else
      return 3
    end
  end
  
  table.sort(list, function(index1, index2)
    local itemId1 = ClientBackpack:getGridItem(index1)
    local itemId2 = ClientBackpack:getGridItem(index2)
    local t1 = _getType(itemId1)
    local t2 = _getType(itemId2)
    if t1 ~= t2 then
      return t1 < t2
    end
    local l1 = getRuneStoneLevel(itemId1)
    local l2 = getRuneStoneLevel(itemId2)
    if l1 ~= l2 then
      return l1 < l2
    end
    local c1 = getRuneStoneCategory(itemId1)
    local c2 = getRuneStoneCategory(itemId2)
    return c1 < c2
  end)
end

function RuneManager:PlaySoundEffect(soundID)
  threadpool:work(function()
    if 0 < soundID then
      local soundDef = DefMgr:getSoundDef(tonumber(soundID))
      local soundPath = soundDef and soundDef.SoundPath or ""
      soundPath = string.gsub(soundPath, "%.", "/")
      local fullpath = "sounds/" .. soundPath .. ".ogg"
      if gFunc_isFileExist(fullpath) then
        GetMusicManager():SetMusicPause(true)
        GetMusicManager():PlayTriggerSound2D(fullpath)
      end
    end
    threadpool:wait(1)
    self:StopSoundEffect(soundID)
  end)
end

function RuneManager:StopSoundEffect(soundID)
  if 0 < soundID then
    GetMusicManager():SetMusicPause(false)
    GetMusicManager():PlayTriggerSound2D(nil)
  end
end
