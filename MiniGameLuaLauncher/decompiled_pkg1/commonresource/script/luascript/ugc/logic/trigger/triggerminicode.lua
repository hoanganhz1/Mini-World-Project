if not class then
  return
end
class.define("TriggerMiniCode", {
  constructor = function(self)
  end,
  compareCourseAnswer = function(self, codeObjId, workspaceId, answerId, methodId, modeId)
    return GameVM.MiniCode:compareCourseAnswer(codeObjId, workspaceId, answerId, methodId, modeId, false)
  end,
  compareCourseAnswerWithEventBlock = function(self, codeObjId, workspaceId, answerId, methodId, modeId)
    return GameVM.MiniCode:compareCourseAnswer(codeObjId, workspaceId, answerId, methodId, modeId, true)
  end,
  getSimilarityUgcVC = function(self, areaid, pos3, AreaSimilarityEnum)
    return GameVM.MiniCode:getSimilarityUgcVC(areaid, pos3, AreaSimilarityEnum)
  end,
  getAreaBlockTypes = function(self, areaid)
    local tabRet = GameVM.MiniCode:getAreaBlockNumInfo(areaid, -1)
    if tabRet and type(tabRet) == "table" then
      return tabRet.blockTypeGroupId
    end
    return nil
  end,
  getAreaBlockTotalNum = function(self, areaid)
    local tabRet = GameVM.MiniCode:getAreaBlockNumInfo(areaid, -1)
    if tabRet and type(tabRet) == "table" then
      return tabRet.totalBlockNum or 0
    end
    return 0
  end,
  getAreaSpecBlockNum = function(self, areaid, blockType)
    local tabRet = GameVM.MiniCode:getAreaBlockNumInfo(areaid, blockType)
    if tabRet and type(tabRet) == "table" then
      return tabRet.totalBlockNum or 0
    end
    return 0
  end,
  emptyAction = function(self)
  end,
  emptyConditon = function(self)
    return false
  end
}, class.Base)
