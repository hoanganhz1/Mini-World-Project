if not class then
  return
end
return class.define("MiniCode", {
  vec3ToString = function(self, vec3)
    return tostring(vec3.x) .. "," .. tostring(vec3.y) .. "," .. tostring(vec3.z)
  end,
  getSimilarityUgcVC = function(self, areaid, pos3, AreaSimilarityEnum)
    local ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    if ret == ErrorCode.OK then
      local newPosBeg = {}
      local newPosEnd = {}
      if posBeg.x < posEnd.x then
        newPosBeg.x = posBeg.x
        newPosEnd.x = posEnd.x
      else
        newPosBeg.x = posEnd.x
        newPosEnd.x = posBeg.x
      end
      if posBeg.y < posEnd.y then
        newPosBeg.y = posBeg.y
        newPosEnd.y = posEnd.y
      else
        newPosBeg.y = posEnd.y
        newPosEnd.y = posBeg.y
      end
      if posBeg.z < posEnd.z then
        newPosBeg.z = posBeg.z
        newPosEnd.z = posEnd.z
      else
        newPosBeg.z = posEnd.z
        newPosEnd.z = posBeg.z
      end
      local totalBlockNum = 0
      local simimarNum = 0
      local x, y, z
      for x = newPosBeg.x, newPosEnd.x do
        for y = newPosBeg.y, newPosEnd.y do
          for z = newPosBeg.z, newPosEnd.z do
            totalBlockNum = totalBlockNum + 1
            local pos1 = {
              x = x,
              y = y,
              z = z
            }
            local blockId1 = GameVM.Trigger.Block:getBlockByPos(pos1)
            local pos2 = {
              x = pos3.x + x - posBeg.x,
              y = pos3.y + y - posBeg.y,
              z = pos3.z + z - posBeg.z
            }
            local blockId2 = GameVM.Trigger.Block:getBlockByPos(pos2)
            local isBlock1Blank = false
            local isBlock2Blank = false
            if blockId1 == 4095 or blockId1 == 0 then
              isBlock1Blank = true
            else
              isBlock1Blank = false
            end
            if blockId2 == 4095 or blockId2 == 0 then
              isBlock2Blank = true
            else
              isBlock2Blank = false
            end
            if isBlock1Blank and isBlock2Blank then
              simimarNum = simimarNum + 1
            elseif AreaSimilarityEnum == 1 then
              if blockId1 == blockId2 then
                simimarNum = simimarNum + 1
              end
            elseif not isBlock1Blank and not isBlock2Blank then
              simimarNum = simimarNum + 1
            end
          end
        end
      end
      if totalBlockNum == 0 then
        return 0
      else
        return math.floor(100 * simimarNum / totalBlockNum)
      end
    end
    return 0
  end,
  _blockTypeGroupForTemp = function(self, objs)
    objs = objs or {}
    local SSVarPool = SSMgrResource and SSMgrResource:GetVarPoolIns()
    local ssvar = SSVarPool and SSVarPool:NewVar(SSClassVar.VARTYPE.BLOCKTYPEGROUP, objs)
    if ssvar then
      local groupid = ssvar:GetValue()
      return ErrorCode.OK, groupid
    end
    return ErrorCode.FAILED
  end,
  _swapPos = function(self, pos1, pos2, field)
    local nTemp = pos1[field]
    pos1[field] = pos2[field]
    pos2[field] = nTemp
  end,
  _getAreaBlockInfo = function(self, areaid, nBlockIdForNum)
    local ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    if ret ~= ErrorCode.OK then
      return nil
    end
    if posBeg.x > posEnd.x then
      self:_swapPos(posBeg, posEnd, "x")
    end
    if posBeg.y > posEnd.y then
      self:_swapPos(posBeg, posEnd, "y")
    end
    if posBeg.z > posEnd.z then
      self:_swapPos(posBeg, posEnd, "z")
    end
    local totalNum = 0
    local tTypeIdTab = {}
    for i = posBeg.x, posEnd.x do
      for j = posBeg.y, posEnd.y do
        for k = posBeg.z, posEnd.z do
          local pos = {
            x = i,
            y = j,
            z = k
          }
          local getBlockid = GameVM.Trigger.Block:getBlockByPos(pos)
          if getBlockid and getBlockid ~= 0 and getBlockid ~= 4095 then
            if nBlockIdForNum < 0 or getBlockid == nBlockIdForNum then
              totalNum = totalNum + 1
            end
            tTypeIdTab[getBlockid] = 1
          end
        end
      end
    end
    local arrTypeId = {}
    for key, value in pairs(tTypeIdTab) do
      table.insert(arrTypeId, key)
    end
    return totalNum, arrTypeId
  end,
  getAreaBlockNumInfo = function(self, areaid, nBlockIdForNum)
    if nBlockIdForNum == nil then
      nBlockIdForNum = -1
    end
    local blockTypeGroupId
    local total, arrTypeId = self:_getAreaBlockInfo(areaid, nBlockIdForNum)
    if total and arrTypeId then
      local ret, groupid = self:_blockTypeGroupForTemp(arrTypeId)
      if ret == ErrorCode.OK then
        blockTypeGroupId = groupid
      end
    end
    return {totalBlockNum = total, blockTypeGroupId = blockTypeGroupId}
  end,
  setViewDistance = function(self, dis)
    if dis == 1 or dis == 2 or dis == 3 or dis == 5 or dis == 8 then
      local oldDis = GetIWorldConfig():getGameData("view_distance")
      local oldViewMode = CurMainPlayer:getViewMode()
      GetIWorldConfig():setGameData("view_distance", dis)
      GetClientGameManagerPtr():appalyGameSetData(oldDis ~= dis)
      CurMainPlayer:setViewMode(oldViewMode)
      GetIWorldConfig():setGameData("view_distance", oldDis)
    end
  end,
  checkBlockRegion = function(self, x1, y1, z1, x2, y2, z2, blockId)
    if x2 < x1 then
      x1, x2 = x2, x1
    end
    if y2 < y1 then
      y1, y2 = y2, y1
    end
    if z2 < z1 then
      z1, z2 = z2, z1
    end
    for i = x1, x2 do
      for j = y1, y2 do
        for k = z1, z2 do
          local ret = MCodeMgr:checkBlock(i, j, k, blockId)
          if ret then
            print("checkBlockRegion true")
            return 1
          end
        end
      end
    end
    return 0
  end,
  interfaceInteraction = function(self, _type)
    minicodeFullScreenUIEvent(1)
    if _type == 1 then
      GongNengFramePluginLibBtn_OnClick()
      return ErrorCode.OK
    elseif _type == 2 then
      GongNengFrameModelLibBtn_OnClick()
      return ErrorCode.OK
    elseif _type == 3 then
      GongNengFrameRuleSetGNBtn_OnClick()
      return ErrorCode.OK
    elseif _type == 4 then
      threadpool:work(function()
        GongNengFrameDeveloperStoreBtn_OnClick()
      end)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  showRedArrowForGuide = function(self, _show)
    if not getglobal("ToolShortcut2PointArrowForEdu") then
      return ErrorCode.FAILED
    end
    if _show then
      getglobal("ToolShortcut2PointArrowForEdu"):Show()
    else
      getglobal("ToolShortcut2PointArrowForEdu"):Hide()
    end
    return ErrorCode.OK
  end,
  compareCourseAnswer = function(self, codeObjId, workspaceId, answerId, methodId, modeId, matchEvent)
    return GetInst("CodeWorkCompare"):MatchAnswer(codeObjId, workspaceId, answerId, methodId, modeId, matchEvent)
  end,
  setCourseTargetsVisible = function(self, visible)
    if MCCourseHandler then
      MCCourseHandler:setTargetsVisible(visible)
    end
  end,
  courseHandleJudgment = function(self, data)
    if MCCourseHandler then
      MCCourseHandler:handleJudgment(data)
    end
  end,
  isInCourse = function(self)
    if MCCourseHandler then
      return MCCourseHandler:isInCourse()
    end
    return false
  end
}, class.ServiceBase)
