local CompContentHorItemAdapter = ClassEx("CompContentHorItemAdapter", ClassList.CompContenItemAdapterBase)

function CompContentHorItemAdapter:Init(delegate)
  self.def_empty_png = "ui/snap_empty.png"
  self.delegate = delegate
end

function CompContentHorItemAdapter:Destory()
  self.delegate = nil
end

function CompContentHorItemAdapter:ParseNode(node, token, cardStyle)
  local mappingTab = {
    controllers = {"ShowType"},
    mapWidgets = {
      {
        "loader_texture",
        "miniui.GLoader"
      },
      "bg_for_touch",
      "mark_tag",
      "mark_label",
      "mark_authorName",
      "mark_played",
      "mark_hot",
      {
        "label_recommend",
        "miniui.GTextField"
      },
      "mark_rank",
      "mark_trend",
      "mark_new",
      "mark_cloud",
      "compFrids",
      {
        "btn_execute",
        "miniui.GButton"
      },
      {
        "title",
        "miniui.GTextField"
      },
      {
        "groupWire",
        "miniui.GGroup"
      }
    },
    spreadWidgets = {
      "bg_for_touch",
      {
        "loader_texture",
        "miniui.GLoader"
      },
      {
        "spreadTitle",
        "miniui.GTextField"
      },
      "spreadTag",
      {
        "spreadTagName",
        "miniui.GTextField"
      }
    }
  }
  local parseInfo = GetInst("GameHallToolInterface"):ParseNode(node, mappingTab)
  self:RegisterEvtAndToken(node, parseInfo, token)
  return parseInfo
end

function CompContentHorItemAdapter:RegisterEvtAndToken(node, parseInfo, token)
  if parseInfo.mapWidgets.bg_for_touch then
    self:ReAddEventListener(parseInfo.mapWidgets.bg_for_touch, UIEventType_Click, function(obj, context)
      self:OnClickBg(obj, context, token, node)
    end)
  end
  if parseInfo.mapWidgets.loader_texture then
    self:ReAddEventListener(parseInfo.mapWidgets.loader_texture, UIEventType_Click, function(obj, context)
      self:OnClickTextureLoader(obj, context, token, node)
    end)
  end
  if parseInfo.mapWidgets.btn_execute then
    self:ReAddEventListener(parseInfo.mapWidgets.btn_execute, UIEventType_Click, function(obj, context)
      self:OnClickBtnExecute(obj, context, token, node)
    end)
  end
end

function CompContentHorItemAdapter:Render(data, node, cardUseState, cardStyle)
  local parseInfo = self:ParseNode(node, data.token)
  local pgcnt = parseInfo.controllers.ShowType:getPageCount() - 1
  parseInfo.controllers.ShowType:setSelectedIndex(math.min(data.showType or 0, pgcnt))
  local viewOids = {}
  xpcall(function()
    if 0 == data.showType then
      viewOids = self:RenderMap(parseInfo.mapWidgets, data.data, cardUseState, cardStyle)
    else
      viewOids = self:RenderSpread(parseInfo.spreadWidgets, data.data)
    end
  end, function(err)
    print(tostring(err))
    print("CompContentHorItemAdapter error\n" .. gDebugTraceback())
    if get_game_env() == 1 and PlatformUtility:isDevBuild() then
      ShowGameTipsWithoutFilter("\229\188\128\229\143\145\231\142\175\229\162\131\230\143\144\231\164\186:\229\143\145\231\148\159\228\186\134\233\148\153\232\175\175 \232\175\183\232\129\148\231\179\187HuangRulin")
    end
  end)
  return self:GetTk(node), viewOids
end

function CompContentHorItemAdapter:_TransMapTagInfo(mapTag)
  local mapTagInfo = {}
  if mapTag == 1 then
    mapTagInfo.idx = 2
    mapTagInfo.title = GetS(3843)
  elseif mapTag == 2 then
    mapTagInfo.idx = 1
    mapTagInfo.title = GetS(1304)
  else
    mapTagInfo.idx = 0
    mapTagInfo.title = ""
  end
  return mapTagInfo
end

function CompContentHorItemAdapter:CheckUseEnable(value)
  if nil == value then
    return true
  elseif true == value then
    return true
  elseif 1 == value then
    return true
  end
  return false
end

function CompContentHorItemAdapter:RenderMap(widgetTab, data, cardUseState, cardStyle)
  local viewOids = {"MapCard", "JoinButton"}
  cardUseState = cardUseState or {}
  self:RenderTextureLoader(widgetTab.loader_texture, data.imgInfo)
  self:RenderIconMaker(widgetTab.mark_tag, self:_TransMapTagInfo(data.mapTag), self:CheckUseEnable(cardUseState.tag))
  GetInst("GameHallToolInterface"):ShowKindLabel(widgetTab.mark_label, data.label, self:CheckUseEnable(cardUseState.kind))
  local nameStr = data.authorName
  if not nameStr or nameStr == "" then
    nameStr = "******"
  end
  self:RenderTitleMaker(widgetTab.mark_authorName, {
    title = GetInst("GameHallToolInterface"):CutStringByWord(nameStr, 7)
  }, self:CheckUseEnable(cardUseState.authorName))
  local playedStr
  widgetTab.mark_played:setVisible(false)
  widgetTab.mark_hot:setVisible(false)
  if data.playingNum and self:CheckUseEnable(cardUseState.playingCount) then
    playedStr = GetS(1000020, GetInst("GameHallToolInterface"):FormatNumByW(data.playingNum))
    self:RenderTitleMaker(widgetTab.mark_played, {title = playedStr}, self:CheckUseEnable(cardUseState.playingCount))
  elseif data.playedNum then
    playedStr = GetS(28927, GetInst("GameHallToolInterface"):FormatNumByW(data.playedNum))
    self:RenderTitleMaker(widgetTab.mark_played, {title = playedStr}, self:CheckUseEnable(cardUseState.playerCount))
  elseif data.hotNum then
    playedStr = GetInst("GameHallToolInterface"):FormatNumByW(data.hotNum)
    self:RenderTitleMaker(widgetTab.mark_hot, {title = playedStr}, self:CheckUseEnable(cardUseState.hotPoint))
  end
  self:RenderRank(widgetTab.mark_rank, data.rank)
  if self:CheckUseEnable(cardUseState.trend) then
    self:RenderTrend(widgetTab.mark_trend, data.trend)
  elseif widgetTab.mark_trend then
    widgetTab.mark_trend:setVisible(false)
  end
  if widgetTab.groupWire then
    widgetTab.groupWire:setVisible(self:CheckUseEnable(cardUseState.wire))
  end
  if widgetTab.mark_new then
    widgetTab.mark_new:setVisible(data.isNew == 1)
  end
  widgetTab.mark_cloud:setVisible(false)
  widgetTab.btn_execute:setTitle(data.btnTitle)
  if self:CheckUseEnable(cardUseState.mapName) then
    if cardStyle == 1 then
      if widgetTab.mark_label:isVisible() or widgetTab.mark_cloud:isVisible() then
        local txtField = widgetTab.title
        if widgetTab.title.getTextField then
          txtField = widgetTab.title:getTextField()
        end
        if txtField and txtField.setSingleLine then
          txtField:setSingleLine(true)
        end
        widgetTab.title:setText(GetInst("GameHallToolInterface"):CutStringByWord(data.title, 9))
      else
        local txtField = widgetTab.title
        if widgetTab.title.getTextField then
          txtField = widgetTab.title:getTextField()
        end
        if txtField and txtField.setSingleLine then
          txtField:setSingleLine(false)
        end
        widgetTab.title:setText(GetInst("GameHallToolInterface"):CutStringByWord(data.title, 17))
      end
    else
      widgetTab.title:setText(GetInst("GameHallToolInterface"):CutStringByWord(data.title, 13))
    end
  else
    widgetTab.title:setText("")
  end
  self:_in_renderRecommendObjs(widgetTab, data)
  return viewOids
end

function CompContentHorItemAdapter:_in_renderRecommendObjs(widgetTab, data)
  self:_in_render_fridComp(widgetTab, nil)
  local recStr, matchFridReason = GetInst("GameHallToolInterface"):TransFridsRecStr(data.recReason, data.firds)
  local ab, showType = GetInst("GameHallToolInterface"):MatchRecFridAbTest()
  if "string" == type(recStr) and "" ~= recStr then
    self:RenderText(widgetTab.label_recommend, {title = ""}, false)
    if ab then
      local isOk, recommendStr = self:_in_render_fridComp(widgetTab, data, recStr, showType)
      if recommendStr then
        self:RenderText(widgetTab.label_recommend, {title = recommendStr}, true)
      end
    end
  else
    self:RenderText(widgetTab.label_recommend, {title = ""}, false)
    if not matchFridReason then
      local recommendStr = GetInst("GameHallToolInterface"):TransNorRecStr(data.recReason)
      if recommendStr then
        self:RenderText(widgetTab.label_recommend, {title = recommendStr}, true)
      end
    end
  end
end

function CompContentHorItemAdapter:_in_render_fridComp(widgetTab, data, str, showType)
  if widgetTab.compFrids then
    widgetTab.compFrids:setVisible(false)
    if "table" ~= type(data) or "table" ~= type(data.firds) then
    elseif #data.firds == 0 then
    elseif showType == 1 then
      widgetTab.compFrids:setVisible(true)
      local moreObjs = widgetTab.compFrids:getChild("more")
      local desc = tolua.cast(widgetTab.compFrids:getChild("desc"), "miniui.GTextField")
      local headsGroup = tolua.cast(widgetTab.compFrids:getChild("headsGroup"), "miniui.GGroup")
      local tempIdx = 1
      local firstPosX = 0
      local headWidth = 0
      local lastPosX = 0
      while true do
        local headObj = widgetTab.compFrids:getChild("head" .. tempIdx)
        if not headObj then
          break
        end
        local fridInfo = data.firds[tempIdx]
        if fridInfo then
          firstPosX = firstPosX == 0 and headObj:getX() or firstPosX
          headWidth = headObj:getWidth()
          lastPosX = headObj:getX()
          headObj:setVisible(true)
          local icon = headObj:getChild("loaderTexture")
          icon:setMaskTexture("ui/mobile/texture0/bigtex/frame_head_mask.png")
          HeadCtrl:SetPlayerHeadIcoByUin(icon, fridInfo.uin, 1)
          HeadCtrl:SetPlayerHeadIcoByUin(icon, fridInfo.uin, fridInfo.headmodel, fridInfo.headskin, fridInfo.HasAvatar)
        else
          headObj:setVisible(false)
        end
        tempIdx = tempIdx + 1
      end
      tempIdx = tempIdx - 1
      moreObjs:setVisible(tempIdx < #data.firds and 0 < tempIdx)
      desc:setText(str)
      local w1 = lastPosX - firstPosX + headWidth + 10
      local w2 = desc:getWidth() + 12
      widgetTab.compFrids:setWidth(math.max(w1, w2))
      return true, nil
    else
      if showType == 2 then
        return true, str
      else
      end
    end
  end
  return false, nil
end

function CompContentHorItemAdapter:RenderSpread(widgetTab, data)
  if data == nil then
    return
  end
  self:RenderTextureLoader(widgetTab.loader_texture, data.imgUrl)
  widgetTab.spreadTitle:setText(data.title or "")
  widgetTab.spreadTag:setVisible(false)
  if "string" == type(data.tagTitle) and data.tagTitle ~= "" then
    widgetTab.spreadTag:setVisible(true)
    widgetTab.spreadTagName:setText(data.tagTitle)
  end
  local viewOids = {
    "BillboardCard"
  }
  return viewOids
end

function CompContentHorItemAdapter:RenderText(textObj, data, enable)
  if tolua.isnull(textObj) then
    return
  end
  if data and "string" == type(data.title) and "" ~= data.title and enable then
    textObj:setVisible(true)
    textObj:setText(data.title)
  else
    textObj:setVisible(false)
  end
end

function CompContentHorItemAdapter:RenderIconMaker(node, data, enable)
  if tolua.isnull(node) then
    return
  end
  if data and "string" == type(data.title) and "" ~= data.title and enable then
    node:setVisible(true)
    local ctrlC1 = node:getController("c1")
    if ctrlC1 then
      local idx = tonumber(data.idx) or 0
      if idx >= ctrlC1:getPageCount() or idx < 0 then
        idx = 0
      end
      if 0 <= idx and idx < ctrlC1:getPageCount() then
        ctrlC1:setSelectedIndex(idx)
      end
    end
    local title = node:getChild("title")
    title:setText(data.title)
  else
    node:setVisible(false)
  end
end

function CompContentHorItemAdapter:RenderTitleMaker(node, data, enable)
  if tolua.isnull(node) then
    return
  end
  if data and "string" == type(data.title) and enable then
    node:setVisible(true)
    local title = node:getChild("title")
    title:setText(data.title)
  else
    node:setVisible(false)
  end
end

function CompContentHorItemAdapter:RenderTextureLoader(node, data)
  if tolua.isnull(node) then
    return
  end
  node:setURL(self.def_empty_png)
  if "table" == type(data) and data.path then
    if data.localType then
      node:setURL(data.path)
    else
      GetInst("GameHallToolInterface"):DownloadPng(node, data.path)
    end
  elseif "string" == type(data) then
    GetInst("GameHallToolInterface"):DownloadPng(node, data)
  end
end

function CompContentHorItemAdapter:RenderRank(node, rank)
  if node then
    if rank then
      node:setVisible(true)
      local ctrlC1 = node:getController("c1")
      if ctrlC1 then
        local idx = tonumber(rank) or 0
        if idx < 0 then
          idx = 0
        elseif idx >= ctrlC1:getPageCount() then
          idx = ctrlC1:getPageCount() - 1
        end
        ctrlC1:setSelectedIndex(idx)
      end
      local title = node:getChild("title")
      title:setText(tostring(rank))
    else
      node:setVisible(false)
    end
  end
end

function CompContentHorItemAdapter:RenderTrend(node, trend)
  if node then
    if trend then
      node:setVisible(true)
      local ctrlC1 = node:getController("c1")
      if ctrlC1 then
        local idx = 0
        trend = trend or 0
        if trend == 0 then
          idx = 2
        elseif 0 < trend then
          idx = 3
        else
          idx = 1
        end
        if idx >= ctrlC1:getPageCount() or idx < 0 then
          idx = 0
        end
        ctrlC1:setSelectedIndex(idx)
      end
      local title = node:getChild("title")
      title:setText(tostring(math.abs(trend)))
    else
      node:setVisible(false)
    end
  end
end

function CompContentHorItemAdapter:OnClickBg(obj, context, token, node)
  if self.delegate and "function" == type(self.delegate.OnClickCall) then
    self.delegate.OnClickCall(self.delegate, "OnClickBg", token)
  end
end

function CompContentHorItemAdapter:OnClickTextureLoader(obj, context, token, node)
  if self.delegate and "function" == type(self.delegate.OnClickCall) then
    self.delegate.OnClickCall(self.delegate, "OnClickTextureLoader", token)
  end
end

function CompContentHorItemAdapter:OnClickBtnExecute(obj, context, token, node)
  if self.delegate and "function" == type(self.delegate.OnClickCall) then
    self.delegate.OnClickCall(self.delegate, "OnClickBtnExecute", token)
  end
end
