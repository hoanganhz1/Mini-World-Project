local CompContentTopicItemAdapter = ClassEx("CompContentTopicItemAdapter", ClassList.CompContenItemAdapterBase)

function CompContentTopicItemAdapter:Init(delegate)
  self.def_empty_png = "ui/mobile/texture0/bigtex/img_map_graychart.png"
  self.delegate = delegate
  self.topicState = {
    NEW_LOW_ACTIVE = 0,
    REVIEW_FAIL = 4,
    REVIEWING_HIGH_ACTIVE = 9,
    REVIEW_SUCCESS = 10
  }
end

function CompContentTopicItemAdapter:Destory()
  self.delegate = nil
end

function CompContentTopicItemAdapter:ParseNode(node, token, cardStyle)
  local mappingTab = {
    controllers = {"ShowType"},
    widgets = {
      {
        "loader_texture",
        "miniui.GLoader"
      },
      "bg_for_touch",
      "mark_map_cnt",
      "mark_down_cnt",
      {
        "topic_status",
        "miniui.GLabel"
      },
      "topic_status_group",
      "mark_label",
      {
        "title",
        "miniui.GLabel"
      },
      {
        "title_a",
        "miniui.GLabel"
      }
    }
  }
  local parseInfo = GetInst("GameHallToolInterface"):ParseNode(node, mappingTab)
  self:RegisterEvtAndToken(node, parseInfo, token)
  return parseInfo
end

function CompContentTopicItemAdapter:RegisterEvtAndToken(node, parseInfo, token)
  if parseInfo.widgets.bg_for_touch then
    self:ReAddEventListener(parseInfo.widgets.bg_for_touch, UIEventType_Click, function(obj, context)
      self:OnClickBg(obj, context, token, node)
    end)
  end
  if parseInfo.widgets.loader_texture then
    self:ReAddEventListener(parseInfo.widgets.loader_texture, UIEventType_Click, function(obj, context)
      self:OnClickTextureLoader(obj, context, token, node)
    end)
  end
end

function CompContentTopicItemAdapter:Render(data, node, cardUseState)
  local parseInfo = self:ParseNode(node, data.token)
  local viewOids = {}
  local pgcnt = parseInfo.controllers.ShowType:getPageCount() - 1
  parseInfo.controllers.ShowType:setSelectedIndex(math.min(data.showType or 0, pgcnt))
  if 0 == data.showType then
    viewOids = self:RenderContent(parseInfo.widgets, data.data, cardUseState)
  else
    viewOids = self:RenderTopicMap(parseInfo.widgets, data.data, cardUseState)
  end
  return self:GetTk(node), viewOids
end

function CompContentTopicItemAdapter:CheckUseEnable(value)
  if nil == value then
    return true
  elseif true == value then
    return true
  elseif 1 == value then
    return true
  end
  return false
end

function CompContentTopicItemAdapter:RenderTopicMap(widgetTab, data, cardUseState)
  widgetTab.loader_texture:setURL(self.def_empty_png)
  if data.imgInfo and data.imgInfo.path then
    if data.imgInfo.localType then
      node:setURL(data.imgInfo.path)
    else
      self:RenderTextureLoader(widgetTab.loader_texture, data.imgInfo.path)
    end
  end
  widgetTab.title:setText(GetInst("GameHallToolInterface"):CutStringByWord(data.title, 20))
  widgetTab.title_a:setText("#" .. GetInst("GameHallToolInterface"):CutStringByWord(data.topicTitle, 10) .. "#")
  widgetTab.topic_status:setVisible(false)
  widgetTab.topic_status_group:setVisible(false)
  if data.topicState == self.topicState.NEW_LOW_ACTIVE or data.topicState == self.topicState.REVIEWING_HIGH_ACTIVE then
    widgetTab.topic_status:setVisible(true)
    widgetTab.topic_status_group:setVisible(true)
    widgetTab.topic_status:setText(GetS(25255))
  elseif data.topicState == self.topicState.REVIEW_FAIL then
    widgetTab.topic_status:setVisible(true)
    widgetTab.topic_status_group:setVisible(true)
    widgetTab.topic_status:setText(GetS(25256))
  end
  GetInst("GameHallToolInterface"):ShowKindLabel(widgetTab.mark_label, data.label, true)
  widgetTab.mark_down_cnt:setVisible(false)
  if data.totalDownloadCount then
    local playedStr = GetInst("GameHallToolInterface"):FormatNumByW(data.totalDownloadCount)
    self:RenderTitleMaker(widgetTab.mark_down_cnt, {title = playedStr}, true)
  end
  return {"MapCard"}
end

function CompContentTopicItemAdapter:RenderContent(widgetTab, data, cardUseState)
  cardUseState = cardUseState or {}
  self:RenderTextureLoader(widgetTab.loader_texture, data.thumb_url)
  local str
  widgetTab.mark_map_cnt:setVisible(false)
  widgetTab.mark_down_cnt:setVisible(false)
  if data.map_count then
    str = GetInst("GameHallToolInterface"):FormatNumByW(data.map_count)
    self:RenderTitleMaker(widgetTab.mark_map_cnt, {title = str}, self:CheckUseEnable(cardUseState.mapCount))
  end
  if data.download_count then
    str = GetInst("GameHallToolInterface"):FormatNumByW(data.download_count)
    self:RenderTitleMaker(widgetTab.mark_down_cnt, {title = str}, self:CheckUseEnable(cardUseState.downCount))
  end
  if self:CheckUseEnable(cardUseState.name) then
    widgetTab.title:setText("#" .. GetInst("GameHallToolInterface"):CutStringByWord(data.content, 18) .. "#")
  else
    widgetTab.title:setText("")
  end
  return {"TopicCard"}
end

function CompContentTopicItemAdapter:RenderIconMaker(node, data, enable)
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

function CompContentTopicItemAdapter:RenderTitleMaker(node, data, enable)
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

function CompContentTopicItemAdapter:RenderTextureLoader(node, url)
  if tolua.isnull(node) then
    return
  end
  node:setURL(self.def_empty_png)
  if "string" == type(url) and 0 < #url then
    GetInst("GameHallToolInterface"):DownloadPng(node, url)
  end
end

function CompContentTopicItemAdapter:OnClickBg(obj, context, token, node)
  if self.delegate and "function" == type(self.delegate.OnClickCall) then
    self.delegate.OnClickCall(self.delegate, "OnClickBg", token)
  end
end

function CompContentTopicItemAdapter:OnClickTextureLoader(obj, context, token, node)
  if self.delegate and "function" == type(self.delegate.OnClickCall) then
    self.delegate.OnClickCall(self.delegate, "OnClickTextureLoader", token)
  end
end
