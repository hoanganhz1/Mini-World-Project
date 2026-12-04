local raceThemeMainView = Class("raceThemeMainView", ClassList.UIBaseView)

function raceThemeMainView:Create(param)
  return ClassList.raceThemeMainView.new(param)
end

function raceThemeMainView:Init(param)
  self.super:Init(param)
  self.categoryId = -1
  self.tabBtnData = nil
  self.raceData = nil
  self.curPage = 1
  self.tabBtnIndex = 1
  self.RaceTypeEnum = {
    all = 0,
    map = 8,
    source = 7
  }
  self.RaceStatusEnum = {
    noBegin = 6,
    contribute = 1,
    judge = 2,
    racing = 3,
    over = 4
  }
  self.TimeUnitEnum = {
    day = 0,
    hour = 1,
    min = 2
  }
end

function raceThemeMainView:InitView()
  self.raceTypeName = {
    "\229\133\168\233\131\168",
    "\229\156\176\229\155\190",
    "\232\181\132\230\186\144"
  }
  self.noticeTexts = {
    {
      status = 6,
      txt = "\229\141\179\229\176\134\229\188\128\229\144\175\239\188\140{n}\229\144\142\229\188\128\229\167\139\230\138\149\231\168\191"
    },
    {
      status = 1,
      txt = "\230\173\163\229\156\168\232\191\155\232\161\140\239\188\140\230\142\165\229\143\151\230\138\149\231\168\191"
    },
    {
      status = 2,
      txt = "\229\133\165\229\155\180\232\175\132\229\174\161\228\184\173\239\188\140\228\189\156\229\147\129\233\148\129\229\174\154"
    },
    {status = 3, txt = "\229\134\179\232\181\155\228\184\173"},
    {status = 4, txt = "\229\183\178\231\187\147\230\157\159"}
  }
  self.stateBtnText = {
    "\228\184\128\233\148\174\233\162\132\231\186\166",
    "\229\183\178\233\162\132\231\186\166",
    "\229\142\187\230\138\149\231\168\191"
  }
  self.timeUnitText = {
    "\229\164\169",
    "\229\176\143\230\151\182",
    "\229\136\134\233\146\159"
  }
  if self.widgets.m_themeList then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.m_themeList, UIEventType_PullDownRelease, function(obj, context)
      self:onPullDownToRefresh()
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.m_themeList, UIEventType_PullUpRelease, function(obj, context)
      self:onPullUpToRefresh()
    end)
  end
end

function raceThemeMainView:refreshTabBtn(IncomingData)
  self.categoryId = 5
  self.tabBtnData = {
    {id = 0, name = "\229\133\168\233\131\168"},
    {id = 8, name = "\229\156\176\229\155\190"},
    {id = 7, name = "\232\181\132\230\186\144"}
  }
  if self.widgets.m_topTabList then
    self.widgets.m_topTabList:setNumItems(#self.tabBtnData)
    for i, value in ipairs(self.tabBtnData) do
      local tabBtn = self.widgets.m_topTabList:getChildAt(i - 1)
      tabBtn:setText(value.name)
      if i == 1 then
        tabBtn:setSelected(true)
      end
      GetInst("MiniUIEventDispatcher"):addEventListener(tabBtn, UIEventType_Click, function(obj, context)
        self:touchTabBtn(i)
      end)
    end
  end
  self:refreshListData(raceData)
end

function raceThemeMainView:refreshListData(raceData)
  self.raceData = {
    raceListData = {
      {
        id = 1,
        name = "\229\156\176\229\155\1901",
        status = 6,
        cover = "\229\156\176\229\155\190imageUrl",
        type = 8,
        applyed = false,
        beforeContributeTime = 1,
        befoerContributeTimeUnit = 0
      },
      {
        id = 2,
        name = "\229\156\176\229\155\1902",
        status = 1,
        cover = "\229\156\176\229\155\190imageUrl",
        type = 8,
        applyed = true,
        beforeContributeTime = 1,
        befoerContributeTimeUnit = 0
      },
      {
        id = 3,
        name = "\229\156\176\229\155\1903",
        status = 2,
        cover = "\229\156\176\229\155\190imageUrl",
        type = 8,
        applyed = true,
        beforeContributeTime = 1,
        befoerContributeTimeUnit = 0
      },
      {
        id = 4,
        name = "\229\156\176\229\155\1904",
        status = 3,
        cover = "\229\156\176\229\155\190imageUrl",
        type = 8,
        applyed = true,
        beforeContributeTime = 1,
        befoerContributeTimeUnit = 0
      },
      {
        id = 5,
        name = "\229\156\176\229\155\1905",
        status = 4,
        cover = "\229\156\176\229\155\190imageUrl",
        type = 8,
        applyed = true,
        beforeContributeTime = 1,
        befoerContributeTimeUnit = 0
      },
      {
        id = 6,
        name = "\232\181\132\230\186\1441",
        status = 6,
        cover = "\232\181\132\230\186\144imageUrl",
        type = 7,
        applyed = false,
        beforeContributeTime = 30,
        befoerContributeTimeUnit = 1
      },
      {
        id = 7,
        name = "\232\181\132\230\186\1442",
        status = 1,
        cover = "\232\181\132\230\186\144imageUrl",
        type = 7,
        applyed = true,
        beforeContributeTime = 1,
        befoerContributeTimeUnit = 0
      },
      {
        id = 8,
        name = "\232\181\132\230\186\1443",
        status = 2,
        cover = "\232\181\132\230\186\144imageUrl",
        type = 7,
        applyed = true,
        beforeContributeTime = 1,
        befoerContributeTimeUnit = 0
      },
      {
        id = 9,
        name = "\232\181\132\230\186\1444",
        status = 3,
        cover = "\232\181\132\230\186\144imageUrl",
        type = 7,
        applyed = true,
        beforeContributeTime = 1,
        befoerContributeTimeUnit = 0
      },
      {
        id = 10,
        name = "\232\181\132\230\186\1445",
        status = 4,
        cover = "\232\181\132\230\186\144imageUrl",
        type = 7,
        applyed = false,
        beforeContributeTime = 1,
        befoerContributeTimeUnit = 0
      }
    }
  }
  if self.widgets.m_themeList then
    self:touchTabBtn(1)
  end
end

function raceThemeMainView:touchTabBtn(tabIndex)
  self:tabListBtnSelect()
  self.curPage = 1
  self.tabBtnIndex = tabIndex
  local showData
  if tabIndex == 1 then
    showData = self.raceData.raceListData
  else
    showData = {}
    for i, val in ipairs(self.raceData.raceListData) do
      if val.type == self.tabBtnData[tabIndex].id then
        table.insert(showData, val)
      end
    end
  end
  if showData and 0 < #showData then
    self.widgets.m_themeList:setNumItems(#showData)
    for i, val in ipairs(showData) do
      self:showItemViewByData(i, val)
    end
  end
end

function raceThemeMainView:gainData()
  local function callback(ret)
    if ret then
      if ret.code == ErrorCode.OK then
        if ret.data and ret.data.eventVOList then
          local showData = ret.data.eventVOList
          
          self.widgets.m_themeList:setNumItems(#showData)
          for i, val in ipairs(showData) do
            self:showItemViewByData(i, val)
          end
        end
      else
        ShowGameTips(ret.msg)
      end
    end
  end
  
  GetInst("RaceSystemServer"):GetEvent(self.categoryId, nil, self.tabBtnData[self.tabBtnIndex].id, self.curPage, 20, callback)
end

function raceThemeMainView:showItemViewByData(i, val)
  local raceId = val.id
  local imageUrl = val.cover
  local raceType = val.type
  local raceState = val.status
  local title = val.name
  local isHaveBook = val.applyed
  local time = val.beforeContributeTime
  local unit = val.befoerContributeTimeUnit
  local item = self.widgets.m_themeList:getChildAt(i - 1)
  local imageBg = item:getChild("imageLoader")
  if imageBg then
    imageBg:setIcon("ui://RaceSystem/img_bd_black50")
  end
  local typeTxt = item:getChild("typeTxt")
  if typeTxt then
    local txt = ""
    for index, value in ipairs(self.tabBtnData) do
      if raceType == value.id then
        txt = value.name
        break
      end
    end
    typeTxt:setText(txt)
  end
  local themeTitleTxt = item:getChild("themeTitleTxt")
  if themeTitleTxt then
    themeTitleTxt:setText(title)
  end
  for t = 1, 5 do
    local stateSign = item:getChild("stateSign" .. t)
    if stateSign then
      stateSign:setVisible(raceState == self.noticeTexts[t].status)
    end
  end
  local noticeTxt = item:getChild("noticeTxt")
  if noticeTxt then
    local txt = ""
    for i, value in ipairs(self.noticeTexts) do
      if raceState == value.status then
        txt = value.txt
        break
      end
    end
    if time and raceState == self.RaceStatusEnum.noBegin then
      local replace = tostring(time) .. self.timeUnitText[unit + 1]
      txt = string.gsub(txt, "{n}", replace)
    end
    noticeTxt:setText(txt)
  end
  local isClickBtn = false
  local stateBtn = item:getChild("stateBtn")
  if stateBtn then
    stateBtn:setVisible(true)
    local txt = ""
    if raceState == self.RaceStatusEnum.noBegin then
      txt = self.stateBtnText[1]
      if isHaveBook then
        txt = self.stateBtnText[2]
        stateBtn:setTouchable(false)
        stateBtn:setGrayed(true)
      end
    elseif raceState == self.RaceStatusEnum.contribute then
      txt = self.stateBtnText[3]
    else
      stateBtn:setVisible(false)
    end
    stateBtn:setTitle(txt)
    if stateBtn.click_cb_key then
      GetInst("MiniUIEventDispatcher"):removeEventListener(stateBtn, stateBtn.click_cb_key)
      stateBtn.click_cb_key = nil
    end
    stateBtn.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(stateBtn, UIEventType_Click, function(obj, context)
      isClickBtn = true
      if raceState == self.RaceStatusEnum.noBegin then
        local function callback(ret)
          if ret then
            if ret.code == ErrorCode.OK then
              stateBtn:setTouchable(false)
              
              stateBtn:setGrayed(true)
              stateBtn:setTitle(self.stateBtnText[2])
            else
              ShowGameTips(ret.msg)
            end
          end
        end
      elseif raceState == self.RaceStatusEnum.contribute then
        GetInst("MiniUIManager"):OpenUI("raceContributionMain", "miniui/miniworld/RaceSystem", "raceContributionMainAutoGen", {raceId = raceId, raceType = raceType})
      end
    end)
  end
  if item.click_cb_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.click_cb_key)
    item.click_cb_key = nil
  end
  item.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
    if isClickBtn then
      isClickBtn = false
      return
    end
    GetInst("MiniUIManager"):OpenUI("raceDetailMain", "miniui/miniworld/RaceSystem", "raceDetailMainAutoGen", {raceId = raceId})
  end)
end

function raceThemeMainView:tabListBtnSelect()
  if self.widgets.m_topTabList then
    local nums = self.widgets.m_topTabList:getNumItems()
    for i = 1, nums do
      local btn = self.widgets.m_topTabList:getChildAt(i - 1)
      if btn:isSelected() then
        btn:setTitleFontSize(24)
        btn:setTitleColor({
          r = 76,
          g = 76,
          b = 76
        })
      else
        btn:setTitleFontSize(22)
        btn:setTitleColor({
          r = 191,
          g = 228,
          b = 227
        })
      end
    end
  end
end

function raceThemeMainView:onPullDownToRefresh()
end

function raceThemeMainView:onPullUpToRefresh()
end
