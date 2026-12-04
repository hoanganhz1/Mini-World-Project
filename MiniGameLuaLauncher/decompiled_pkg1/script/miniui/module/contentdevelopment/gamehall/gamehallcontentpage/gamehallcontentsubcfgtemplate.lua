local GameHallContentSubCfgTemplate = ClassEx("GameHallContentSubCfgTemplate")

function GameHallContentSubCfgTemplate:Init(param)
end

function GameHallContentSubCfgTemplate:InitCfg(param)
  local toolInterface = GetInst("GameHallToolInterface")
  self.title = toolInterface:TransTextToStringdef(param.name)
  self.cardAdapter = ClassList[param.card.cardAdapterClassName].new(self)
  self.pagePackageName = param.pagePackageName
  self.pageUIName = param.pageUIName
  self.pageClass = param.pageUIName .. "AutoGen"
  self.defaultItemUrl = param.card.defaultItemUrl
  self.cardUseState = param.card.useState
  self.cardStyle = param.card.style
  self.subTitles = param.thirdTabs or {}
  self.banners, self.bannerTurnSeq = GetInst("GameHallBannerManager"):GetBanners(param.bannerGroupId)
  self.RptCompID = param.RptCompID
  self.RptCardID = param.RptCardID
  self.fillRow = param.fillRow
  self.pullDownRefresh = param.pullDownRefresh or false
  self.pullUpRefresh = param.pullUpRefresh or false
  self.closeScrollBottomRefresh = param.closeScrollBottomRefresh or false
  self.cfg_frame = param.cfg_frame
  self.cfg_token = param.cfg_token
  self.doNotCacheLastShow = param.doNotCacheLastShow
  self.onlyOnePage = param.onlyOnePage
  self.spreadCfg = nil
  if param.supportSpreadCfg then
    self:_InitSpreadCfg(param.spreadCfg)
  end
  local temp = {}
  if (param.parent_RptCardID or "") ~= "" then
    table.insert(temp, param.parent_RptCardID)
  end
  if (self.RptCardID or "") ~= "" and self.RptCardID ~= temp[#temp] then
    table.insert(temp, self.RptCardID)
  end
  local pre_card_id = table.concat(temp, "#")
  for index, subTitle in ipairs(self.subTitles) do
    subTitle.RptTraceId = pre_card_id
    if subTitle.RptCardID and subTitle.RptCardID ~= self.RptCardID then
      if pre_card_id ~= "" then
        subTitle.RptTraceId = pre_card_id .. "#" .. subTitle.RptCardID
      else
        subTitle.RptTraceId = subTitle.RptCardID
      end
    end
  end
end

function GameHallContentSubCfgTemplate:_InitSpreadCfg(spreadCfg)
  local temp = spreadCfg or {}
  local check = {
    groupId = 0,
    startIdx = 1,
    istSeq = 0,
    pageCap = 1,
    pageAdLmt = 1
  }
  for key, min in pairs(check) do
    local v = tonumber(temp[key])
    if not v or min > v then
      return
    end
    temp[key] = v
  end
  if temp.pageCap <= temp.pageAdLmt then
    return
  end
  self.spreadCfg = temp
end

function GameHallContentSubCfgTemplate:SyncRequest(curPageCnt, subCfg)
  threadpool:wait(1)
end

function GameHallContentSubCfgTemplate:OnClickCall(clickType, token)
  ShowGameTipsWithoutFilter(string.format("%s:%s", tostring(clickType), tostring(token)))
end

function GameHallContentSubCfgTemplate:_TranMapCardCfg(cardId)
  local ret = {}
  ret.useState = {}
  ret.useState.wire = false
  local card = GetInst("GameHallDataManager"):GetMapCardCfg(cardId)
  if card then
    if card.style == 1 then
      ret.cardAdapterClassName = "CompContentHorItemAdapter"
      ret.defaultItemUrl = "ui://GameHall/CompContentHorItem"
    else
      ret.cardAdapterClassName = "CompContentHorItemAdapter"
      ret.defaultItemUrl = "ui://GameHall/CompContentVerItem"
    end
    for key, value in pairs(card.useState) do
      ret.useState[key] = 1 == value
    end
    ret.style = card.style
  else
    ret.cardAdapterClassName = "CompContentHorItemAdapter"
    ret.defaultItemUrl = "ui://GameHall/CompContentVerItem"
    setmetatable(ret.useState, {
      __index = function()
        return true
      end
    })
    ret.style = 1
  end
  return ret
end

function GameHallContentSubCfgTemplate:_TranTopicCardCfg(cardId)
  local ret = {}
  ret.cardAdapterClassName = "CompContentTopicItemAdapter"
  ret.defaultItemUrl = "ui://GameHall/CompContentTopicItem"
  ret.useState = {}
  local card = GetInst("GameHallDataManager"):GetTopicCardCfg(cardId)
  if card then
    for key, value in pairs(card.useState) do
      ret.useState[key] = 1 == value
    end
    ret.style = card.style
  else
    setmetatable(ret.useState, {
      __index = function()
        return true
      end
    })
    ret.style = 0
  end
  return ret
end

function GameHallContentSubCfgTemplate:_TranRoomCardCfg(cardId)
  local ret = {}
  ret.cardAdapterClassName = "CompContentRoomItemAdapter"
  ret.defaultItemUrl = "ui://GameHall/CompContentRoomItem"
  ret.useState = {}
  setmetatable(ret.useState, {
    __index = function()
      return true
    end
  })
  local card = GetInst("GameHallDataManager"):GetRoomCardCfg(cardId)
  if card then
    for key, value in pairs(card.useState) do
      ret.useState[key] = 1 == value
    end
  end
  return ret
end

function GameHallContentSubCfgTemplate:GetCfgToken()
  return self.cfg_token
end

function GameHallContentSubCfgTemplate:PackSpread(spread, subCfg)
  if spread then
    subCfg = subCfg or {}
    local rptInfo = {
      cid = spread.id
    }
    rptInfo.RptCardID = subCfg.RptCardID
    rptInfo.RptTraceId = subCfg.RptTraceId
    local token = {spread = spread, rptInfo = rptInfo}
    return {
      showType = 1,
      data = spread,
      rptInfo = rptInfo,
      token = token
    }
  end
  return nil
end

function GameHallContentSubCfgTemplate:GetSpread(curItemIdx, insertedCache, preSpreadIdx, subCfg)
  if not self.spreadCfg then
  else
    curItemIdx = tonumber(curItemIdx)
    insertedCache = insertedCache or {}
    if not curItemIdx or curItemIdx < 1 then
    else
      local curPage = math.ceil(curItemIdx / self.spreadCfg.pageCap)
      insertedCache[curPage] = insertedCache[curPage] or {}
      insertedCache[curPage].cnt = insertedCache[curPage].cnt or 0
      insertedCache[curPage].has = insertedCache[curPage].has or {}
      if curItemIdx < self.spreadCfg.startIdx then
      else
        if insertedCache[curPage].cnt >= self.spreadCfg.pageAdLmt then
          return
        end
        if (curItemIdx - self.spreadCfg.startIdx) % (self.spreadCfg.istSeq + 1) ~= 0 then
        else
          local spread, spreadIdx = GetInst("GameHallSpreadManager"):GetNextSpread(self.spreadCfg.groupId, preSpreadIdx)
          if spread and not insertedCache[curPage].has[spread.id] then
            local data = self:PackSpread(spread, subCfg)
            if data then
              insertedCache[curPage].has[spread.id] = true
              insertedCache[curPage].cnt = insertedCache[curPage].cnt + 1
              GetInst("GameHallSpreadManager"):SaveSpreadShowTime(spread.id)
              return data, insertedCache, spreadIdx
            end
          else
          end
        end
      end
    end
  end
  return nil
end

function GameHallContentSubCfgTemplate:GetBanners()
  return self.banners, tonumber(self.bannerTurnSeq) or 0
end
