local main_songbookCtrl = Class("main_songbookCtrl", ClassList.UIBaseCtrl)
local delayTime = 5

function main_songbookCtrl:Create(param)
  return ClassList.main_songbookCtrl.new(param)
end

function main_songbookCtrl:Init(param)
  self.selectIndex = 1
  self.selectLeftIndex = 1
  self.audioList = {}
  self.makeUseing = false
end

function main_songbookCtrl:Start()
  self.view.widgets.btn0:setVisible(false)
  self.view:setView()
  self:RefreshLeftList()
  self:refreshLeftItemSelect()
  self.view.widgets.tips:setVisible(false)
  self.view.widgets.tips2:setVisible(false)
  self.view.widgets.btn29:setVisible(GetInst("songBookDataManager"):checkSystemIsOpen())
  if GetInst("MusicAdventurePlayer").is_priority_merge then
    self.view.widgets.randomCtrl:setSelectedIndex(1)
  else
    self.view.widgets.randomCtrl:setSelectedIndex(0)
  end
  self:RefreshList()
end

function main_songbookCtrl:Refresh()
  GetInst("ResourceService"):reqPullUploadedResList(true)
end

function main_songbookCtrl:Reset()
end

function main_songbookCtrl:RefreshAudioList()
  self.audioList = GetInst("ResourceDataManager"):GetMidiList()
  local datas = {}
  for i, data in pairs(self.audioList) do
    local code, msg = GetInst("ResourceDataManager"):GetServerCheckResult(data.open_svr, data.open_svr_msg)
    if code == 1 then
      table.insert(datas, data)
    end
  end
  self.audioList = datas
  self:RefreshList()
end

function main_songbookCtrl:RefreshList()
  if self.selectLeftIndex == 1 then
    local scoreCnfs = GetInst("songBookDataManager"):getScoreCnf()
    self.view.widgets.listView:setNumItems(#scoreCnfs)
    table.sort(scoreCnfs, function(a, b)
      return a.Id < b.Id
    end)
    for i = 1, #scoreCnfs do
      local itemObj = self.view.widgets.listView:getChildAt(i - 1)
      self:RenderListItem1(i, scoreCnfs[i], itemObj)
      itemObj:setName(i)
    end
  else
    self.view.widgets.listView:setNumItems(#self.audioList)
    for i = 1, #self.audioList do
      local itemObj = self.view.widgets.listView:getChildAt(i - 1)
      local data = self.audioList[i]
      self:RenderListItem2(data, itemObj)
      itemObj:setName(i)
    end
  end
end

function main_songbookCtrl:RefreshLeftList()
  local strs = {
    [1] = GetS(130002),
    [2] = GetS(130003)
  }
  local nums = self.view.widgets.leftListView:getNumItems()
  for i = 1, nums do
    local itemObj = self.view.widgets.leftListView:getChildAt(i - 1)
    local title = itemObj:getChild("title")
    title:setText(strs[i])
    itemObj:setName(i)
    if i == 2 then
      itemObj:setVisible(GetInst("songBookDataManager"):checkSystemIsOpen())
    end
  end
end

function main_songbookCtrl:RenderLeftListItem(i, itemObj)
  local name = itemObj:getChild("n16")
  local author = itemObj:getChild("n18")
end

function main_songbookCtrl:RenderListItem2(data, itemObj)
  local controller_a = itemObj:getController("\230\142\168\232\141\144\228\185\144\229\153\168")
  local controller_b = itemObj:getController("\230\150\176")
  controller_b:setSelectedIndex(1)
  local controller_c = itemObj:getController("\233\128\137\228\184\173\230\128\129")
  local name = itemObj:getChild("n16")
  local author = itemObj:getChild("n18")
  local time = itemObj:getChild("n19")
  local new = itemObj:getChild("n22")
  author:setText(data.showName or "")
  new:setVisible(false)
  if data.type == CUSTOM_MIDI_TYPE then
    time:setText(self:GetTimeString(tonumber(data.duration)))
  end
  local nameStr = data.name or GetS(4896)
  nameStr = DefMgr:filterString(nameStr)
  name:setText(nameStr)
  local filepath = GetInst("ResourceDataManager"):GetCustomAudioPathById(data.md5)
  local trackID = g_MidiFileInfo:getThemeTrackID(filepath)
  local midinumber = g_MidiFileInfo:getInstrumentCode(filepath, trackID)
  if midinumber < 0 or not GetInst("songBookDataManager").SONG_ICON_MAP[midinumber] then
    controller_a:setSelectedIndex(6)
  else
    controller_a:setSelectedIndex(GetInst("songBookDataManager").SONG_ICON_MAP[midinumber].controller)
  end
  if GetInst("ResourceDataManager"):IsShowMidiNewTag(data.id) then
    new:setVisible(true)
  end
  itemObj.path = data.desc .. "_" .. data.id .. "_" .. data.md5
  itemObj.audioname = nameStr
  itemObj.itemdata = data
end

function main_songbookCtrl:RenderListItem1(index, scoreDef, itemObj)
  local filepath = GetInst("songBookDataManager").MID_PATH .. scoreDef.Location .. ".mid"
  itemObj.path = filepath
  local controller_a = itemObj:getController("\230\142\168\232\141\144\228\185\144\229\153\168")
  local controller_b = itemObj:getController("\230\150\176")
  controller_b:setSelectedIndex(1)
  local controller_c = itemObj:getController("\233\128\137\228\184\173\230\128\129")
  local name = itemObj:getChild("n16")
  local author = itemObj:getChild("n18")
  local time = itemObj:getChild("n19")
  local new = itemObj:getChild("n22")
  local nameStr = DefMgr:filterString(scoreDef.Name)
  name:setText(nameStr)
  author:setText(GetS(130024))
  new:setVisible(false)
  itemObj.audioname = scoreDef.Name
  local controller_s = itemObj:getController("\233\128\137\228\184\173\230\128\129")
  if self.selectIndex == index then
    controller_c:setSelectedIndex(1)
  else
    controller_c:setSelectedIndex(0)
  end
  if g_MidiFileInfo then
    local t = g_MidiFileInfo:getPlayTime(filepath)
    if t then
      time:setText(self:GetTimeString(t))
    else
      time:setText("")
    end
    local trackID = g_MidiFileInfo:getThemeTrackID(filepath)
    local midinumber = g_MidiFileInfo:getInstrumentCode(filepath, trackID)
    if midinumber < 0 or not GetInst("songBookDataManager").SONG_ICON_MAP[midinumber] then
      controller_a:setSelectedIndex(6)
    else
      controller_a:setSelectedIndex(GetInst("songBookDataManager").SONG_ICON_MAP[midinumber].controller)
    end
  else
    time:setText("")
    controller_a:setSelectedIndex(6)
  end
end

function main_songbookCtrl:GetTimeString(time)
  time = time or 0
  time = math.floor(time / 1000)
  local hour, min, sec = 0, 0, 0
  if 0 < time then
    hour = math.floor(time / 3600)
  end
  time = time - hour * 3600
  if 0 < time then
    min = math.floor(time / 60)
  end
  time = time - min * 60
  if 0 < time then
    sec = time
  end
  if 0 < hour then
    return string.format("%02d:%02d:%02d", hour, min, sec)
  else
    return string.format("%02d:%02d", min, sec)
  end
end

function main_songbookCtrl:refreshItemSelect()
  local nums = self.view.widgets.listView:getNumItems()
  for i = 1, nums do
    local itemObj = self.view.widgets.listView:getChildAt(i - 1)
    local controller_s = itemObj:getController("\233\128\137\228\184\173\230\128\129")
    if self.selectIndex == i then
      controller_s:setSelectedIndex(1)
    else
      controller_s:setSelectedIndex(0)
    end
  end
end

function main_songbookCtrl:refreshLeftItemSelect()
  local nums = self.view.widgets.leftListView:getNumItems()
  for i = 1, nums do
    local itemObj = self.view.widgets.leftListView:getChildAt(i - 1)
    local controller_s = itemObj:getController("button")
    if self.selectLeftIndex == i then
      controller_s:setSelectedIndex(1)
    else
      controller_s:setSelectedIndex(0)
    end
  end
end

function main_songbookCtrl:FGUIHandleEvent(eventName)
end

function main_songbookCtrl:CenterListViewlickItem(obj, context)
  print("main_songbookCtrl:CenterListViewlickItem    .....")
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local itemname = item:getName()
  local grid_index = tonumber(itemname)
  self.selectIndex = grid_index
  self:refreshItemSelect()
end

function main_songbookCtrl:LeftListViewlickItem(obj, context)
  print("main_songbookCtrl:LeftListViewlickItem    .....")
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local itemname = item:getName()
  local index = tonumber(itemname)
  self.selectLeftIndex = index
  self:refreshLeftItemSelect()
  self.selectIndex = 1
  self.view.widgets.btn0:setVisible(GetInst("songBookDataManager"):checkSystemIsOpen() and self.selectLeftIndex == 2)
  self:RefreshList()
end

function main_songbookCtrl:FrameCloseBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_songbookAutoGen")
end

function main_songbookCtrl:TipsBtnClick(obj, context)
  self.view.widgets.tips:setVisible(not self.view.widgets.tips:isVisible())
end

function main_songbookCtrl:okBtnClick(obj, context)
  local p = self.model:GetIncomingParam()
  local path
  if self.selectLeftIndex == 1 then
    local scoreDef = DefMgr:getScoreDefByIndex(self.selectIndex - 1)
    path = GetInst("songBookDataManager").MID_PATH .. scoreDef.Location .. ".mid"
    GetInst("songBookDataManager"):setCurData({
      name = scoreDef.Name,
      path = path
    })
    if p and p.callback then
      p.callback()
    end
  else
    local itemObj = self.view.widgets.listView:getChildAt(self.selectIndex - 1)
    if itemObj then
      GetInst("songBookDataManager"):setCurData({
        name = itemObj.audioname,
        path = itemObj.path
      })
      local itemdata = itemObj.itemdata
    end
    if p and p.callback then
      p.callback()
    end
  end
  GetInst("MiniUIManager"):CloseUI("main_songbookAutoGen")
end

function main_songbookCtrl:ResourceCenterClick(obj, context)
  if not ResourceCenterMidiEntryIsOpen() then
    ShowGameTipsWithoutFilter(GetS(120101))
    return
  end
  GetInst("UIManager"):Open("ResourceCenter", {lockMidi = true})
end

function main_songbookCtrl:Btn0Click(obj, context)
  if self.selectLeftIndex == 1 then
    print("")
  else
    local num = self.view.widgets.listView:numChildren()
    if num <= 0 then
      return
    end
    if not self.makeUseing then
      self.makeUseing = true
      GetInst("MiniUIScheduler"):regGloabel(function()
        self.makeUseing = false
      end, delayTime, 0, nil, false)
      local itemObj = self.view.widgets.listView:getChildAt(self.selectIndex - 1)
      local itemdata = itemObj.itemdata
      local ori_uin, ori_id = GetInst("ResourceDataManager"):GetOriginInfo(itemdata.uuid)
      local name = string.format(GetS(130028), itemdata.name or GetS(4896))
      local nameStr = DefMgr:filterString(name)
      local des = string.format(GetS(130029), nameStr, AccountManager:getNickName() or GetS(352))
      local tab = {
        name = name,
        des = des,
        ori_uin = ori_uin,
        ori_id = ori_id,
        yqname = nameStr
      }
      local tabStr = JSON:encode(tab)
      CurMainPlayer:gainItemsUserdata(11910, 1, tabStr)
      local str = string.format(GetS(130027), nameStr)
      ShowGameTipsWithoutFilter(str)
    else
      ShowGameTipsWithoutFilter(string.format(GetS(130031), delayTime))
    end
  end
end

function main_songbookCtrl:randomClick(obj, context)
  GetInst("MusicAdventurePlayer").is_priority_merge = not GetInst("MusicAdventurePlayer").is_priority_merge
  if GetInst("MusicAdventurePlayer").is_priority_merge then
    self.view.widgets.randomCtrl:setSelectedIndex(1)
  else
    self.view.widgets.randomCtrl:setSelectedIndex(0)
  end
end

function main_songbookCtrl:tipsClick(obj, context)
  self.view.widgets.tips2:setVisible(not self.view.widgets.tips2:isVisible())
end
