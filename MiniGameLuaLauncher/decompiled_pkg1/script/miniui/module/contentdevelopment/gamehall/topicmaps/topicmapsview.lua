local TopicMapsView = Class("TopicMapsView", ClassList.UIBaseView)

function TopicMapsView:Create(param)
  return ClassList.TopicMapsView.new(param)
end

function TopicMapsView:Init(param)
  self.super:Init(param)
  self.root:SetFrameLevel(2002)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function TopicMapsView:InitView()
  self.widgets.mapList:setVirtual()
  self.widgets.loaderTextureDot:setURL("ui/mobile/texture0/bigtex/img_texturedots.png")
  local offset = (UIFrameMgr:GetScreenEdge() or 0) - 13
  if 0 < offset then
    self.widgets.bgLeft:setWidth(self.widgets.bgLeft:getInitSize().width + offset)
  end
end

function TopicMapsView:ShowNoMapUI()
  self.widgets.noMapUI:setVisible(true)
end

function TopicMapsView:HideNoMapUI()
  self.widgets.noMapUI:setVisible(false)
end

function TopicMapsView:Refresh(topic, exInfo)
  local tool = GetInst("GameHallToolInterface")
  self.widgets.loaderTexture:setURL("ui/mobile/texture0/bigtex/img_map_graychart.png")
  if topic.thumb_url and "" ~= topic.thumb_url then
    tool:DownloadPng(self.widgets.loaderTexture, topic.thumb_url)
  end
  tool:CutStringByWord(topic.content, 9)
  self.widgets.topicName:setText(string.format("#%s#", topic.content))
  self.widgets.downCnt:setText(string.format("%s", tool:FormatNumByW(topic.download_count)))
  self.widgets.mapCnt:setText(string.format("(%s)", tool:FormatNumByW(topic.map_count)))
  self.widgets.hotBtn:setText(GetS(28931))
  self.widgets.lastBtn:setText(GetS(25242))
  self.widgets.desc:setVisible(false)
  self.widgets.toDetailTxt:setVisible(false)
  self.widgets.toDetail:setVisible(false)
  if exInfo then
    self.widgets.desc:setVisible(true)
    self.widgets.desc:setText(exInfo.detailText or "")
    if exInfo.jumpUrlSwitch and exInfo.jumpUrl ~= "" then
      self.widgets.toDetail:setVisible(true)
      self.widgets.toDetailTxt:setVisible(true)
      self.widgets.toDetailTxt:setText(string.format("%s>>", GetS(4756) or ""))
    end
  end
end

function TopicMapsView:SetAttend(value)
  local ctrl = self.widgets.attendBtn:getController("attend")
  if ctrl then
    ctrl:setSelectedIndex(value and 1 or 0)
  end
end

function TopicMapsView:SetMapType(value, changed)
  self.widgets.hotBtn:setSelected(value == 0)
  self.widgets.lastBtn:setSelected(value ~= 0)
  if changed then
    self:HideNoMapUI()
  end
end

function TopicMapsView:RenderListItem(itemIdx, itemObj, mapInfo, isHandCfgMap)
  local mappingTab = {
    widgets = {
      {
        "loader_texture",
        "miniui.GLoader"
      },
      "bg_for_touch",
      "mark_label",
      "author_name",
      "title",
      "down_cnt",
      "tagGroup",
      {
        "btn_execute",
        "miniui.GButton"
      },
      {
        "title",
        "miniui.GTextField"
      },
      "mark_cloud"
    }
  }
  local tool = GetInst("GameHallToolInterface")
  local widgetTab = tool:ParseNode(itemObj, mappingTab).widgets
  local thumbType, thumbPath = GetMapThumbnailPath(mapInfo)
  if thumbType == 0 then
    widgetTab.loader_texture:setURL(thumbPath or "ui/snap_empty.png")
  elseif thumbPath then
    widgetTab.loader_texture:setURL("ui/snap_empty.png")
    if thumbPath then
      tool:DownloadPng(widgetTab.loader_texture, thumbPath)
    end
  end
  if isHandCfgMap then
    widgetTab.tagGroup:setVisible(true)
  else
    widgetTab.tagGroup:setVisible(false)
  end
  GetInst("GameHallToolInterface"):ShowKindLabel(widgetTab.mark_label, mapInfo.label, true)
  local nameStr = mapInfo.author_name
  if not nameStr or nameStr == "" then
    nameStr = "******"
  end
  widgetTab.author_name:setText(tool:CutStringByWord(nameStr, 7))
  widgetTab.mark_cloud:setVisible(GetInst("RoomService"):CheckMapSupportQuickupRent(mapInfo.owid))
  if not widgetTab.mark_cloud:isVisible() then
    local txtField = widgetTab.title
    if widgetTab.title.getTextField then
      txtField = widgetTab.title:getTextField()
    end
    if txtField and txtField.setSingleLine then
      txtField:setSingleLine(false)
    end
    widgetTab.title:setText(tool:CutStringByWord(mapInfo.name or "", 20))
  else
    local txtField = widgetTab.title
    if widgetTab.title.getTextField then
      txtField = widgetTab.title:getTextField()
    end
    if txtField and txtField.setSingleLine then
      txtField:setSingleLine(true)
    end
    widgetTab.title:setText(tool:CutStringByWord(mapInfo.name or "", 9.5))
  end
  widgetTab.down_cnt:setText(tool:FormatNumByW(mapInfo.download_count))
  return widgetTab
end

function TopicMapsView:RenderIconMaker(node, data, enable)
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

function TopicMapsView:TryLockFooter()
  local c1 = self.widgets.mapListFooter:getController("c1")
  if c1:getSelectedIndex() == 0 then
    c1:setSelectedIndex(1)
    self.widgets.mapList:getScrollPane():lockFooter(self.widgets.mapListFooter:getSourceSize().height)
    return true
  end
  return false
end

function TopicMapsView:FreeLockFooter()
  local c1 = self.widgets.mapListFooter:getController("c1")
  c1:setSelectedIndex(0)
  self.widgets.mapList:getScrollPane():lockFooter(0)
end
