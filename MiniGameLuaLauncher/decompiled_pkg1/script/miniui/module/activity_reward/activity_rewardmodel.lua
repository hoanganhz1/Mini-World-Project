local activity_rewardModel = Class("activity_rewardModel", ClassList.UIBaseModel)

function activity_rewardModel:Create(param)
  return ClassList.activity_rewardModel.new(param)
end

function activity_rewardModel:Init(param)
  local lang = get_game_lang()
  local mapIds = {}
  if lang == gb_enumLang.LANGUAGE_EN then
    mapIds = {
      4648292765958,
      59160077357670,
      18014131830274,
      26131726479744
    }
  elseif lang == gb_enumLang.LANGUAGE_ZHTW then
    mapIds = {
      36602847852337,
      39338683838579,
      1757739375814,
      64597480987656
    }
  elseif lang == gb_enumLang.LANGUAGE_VIE then
    mapIds = {
      46919412543695,
      51652423844078,
      79007006717813,
      49032366084844,
      9497207113227,
      30796120361162,
      82997156429372,
      3638940751110,
      99627268449399,
      54538689276428,
      71812964100161
    }
  elseif lang == gb_enumLang.LANGUAGE_THA then
    mapIds = {
      37173945738430,
      27780864267783,
      69721222632941,
      35743733634567,
      11988269520391,
      67749847167162,
      10897361128935,
      35743733634567,
      62604459103751
    }
  elseif lang == gb_enumLang.LANGUAGE_PTB then
    mapIds = {
      26883201848608,
      6357574371008,
      34493882643233,
      31569079938979,
      24237500740385,
      34936264274721
    }
  elseif lang == gb_enumLang.LANGUAGE_IND then
    mapIds = {
      91741530604333,
      75317551291781,
      4910192562578,
      3849392592523,
      37324364899512
    }
  elseif lang == gb_enumLang.LANGUAGE_MSA then
    mapIds = {
      4648292765958,
      59160077357670,
      18014131830274,
      26131726479744
    }
  elseif lang == gb_enumLang.LANGUAGE_JPN then
    mapIds = {
      19388570333412,
      10631091847692,
      17945459488606,
      65761298139613,
      63673896118751,
      26131726479744
    }
  else
    mapIds = {
      4648292765958,
      59160077357670,
      18014131830274,
      26131726479744
    }
  end
  self.mapIds = activity_home_patDataMgr:GetMapRecommendConf() or mapIds
end

function activity_rewardModel:checkFunc(refreshFunc)
  local function checkFunc(maps, userdata)
    for i, map in ipairs(maps) do
      if not map.download_thumb_md5 or map.download_thumb_md5 == "" then
        table.remove(self.mapIds, map.wid)
      end
    end
    refreshFunc()
  end
  
  ReqMapInfo(self.mapIds, checkFunc)
end

function activity_rewardModel:AddDefaultMap(mapTable)
  local randomTable = deep_copy_table(self.mapIds)
  local getLength = math.min(3, #randomTable)
  for i = 1, getLength do
    math.randomseed(tostring(os.time() + i):reverse():sub(1, 7))
    local index = math.random(1, #randomTable)
    mapTable[i] = randomTable[index]
    table.remove(randomTable, index)
  end
end
