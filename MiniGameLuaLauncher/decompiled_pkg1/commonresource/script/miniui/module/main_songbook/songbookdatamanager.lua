local songBookDataManager = Class("songBookDataManager")
songBookDataManager.SONG_ICON_MAP = {
  [125] = {name = "\228\186\140\232\131\161", controller = 2},
  [126] = {name = "\229\143\164\231\173\157", controller = 4},
  [111] = {name = "\229\148\162\229\145\144", controller = 0},
  [127] = {name = "\231\144\181\231\144\182", controller = 5},
  [124] = {name = "\231\172\155\229\173\144", controller = 3},
  [116] = {name = "\233\188\147", controller = 1}
}
songBookDataManager.MID_PATH = "sounds/PlayMusical/"
local instance

function songBookDataManager:GetInst()
  if instance == nil then
    instance = ClassList.songBookDataManager.instance()
  end
  return instance
end

function songBookDataManager:Init()
  self.scoreCnfs = {}
  self:initConf()
  self.selectData = nil
  local path = self.MID_PATH .. self.scoreCnfs[1].Location .. ".mid"
  self:setCurData({
    name = self.scoreCnfs[1].Name,
    path = path
  })
end

function songBookDataManager:initConf()
  local size = DefMgr:getScoreTableSize()
  for i = 1, size do
    local scoreDef = DefMgr:getScoreDefByIndex(i - 1)
    table.insert(self.scoreCnfs, scoreDef)
  end
  table.sort(self.scoreCnfs, function(a, b)
    return a.Id < b.Id
  end)
end

function songBookDataManager:getScoreCnf()
  return self.scoreCnfs
end

function songBookDataManager:setCurData(data)
  self.curSongBookData = data
  g_MusicItemLogical:setMusicMidRes(data.path)
end

function songBookDataManager:getCurData()
  return self.curSongBookData
end

function songBookDataManager:setSelectData(data)
  self.selectData = data
end

function songBookDataManager:getSelectData()
  return self.selectData
end

function songBookDataManager:checkSystemIsOpen()
  return true
end
