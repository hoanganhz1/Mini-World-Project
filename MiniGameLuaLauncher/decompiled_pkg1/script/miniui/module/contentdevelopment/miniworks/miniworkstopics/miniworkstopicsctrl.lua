local MiniWorksTopicsCtrl = Class("MiniWorksTopicsCtrl", ClassList.UIBaseCtrl)

function MiniWorksTopicsCtrl:Create(param)
  return ClassList.MiniWorksTopicsCtrl.new(param)
end

function MiniWorksTopicsCtrl:Init(param)
end

function MiniWorksTopicsCtrl:ReportEventCallback(itemIdx, item_id, mapOwid, eventName)
  standReportEvent("3", item_id, "DownloadMap", eventName, {
    cid = tostring(mapOwid),
    slot = tostring(itemIdx)
  })
end

function MiniWorksTopicsCtrl:Start()
  self.model:SetMapData(mapservice.mapInfoCache)
  local mapOwids = self.model:GetMapOwids()
  ShowLoadLoopFrame(true, "MiniWorksTopicsCtrl-Start-1")
  GetInst("NewMiniWorksService"):RequireMapDetails(table.clone(mapOwids), nil, function(rtOwids)
    pcall(function()
      ShowLoadLoopFrame(false, "MiniWorksTopicsCtrl-Start-2")
      self.model:SetMapOwids(rtOwids)
      local config = self.model:GetPageConfig()
      self.itemId = config.item_id
      self.topicId = config.id
      self.view:InitUI(config, rtOwids)
      if self.itemId then
        standReportEvent("3", self.itemId, "BackButton", "view")
      end
    end)
  end)
end

function MiniWorksTopicsCtrl:OnGetDownLoadEvent(eventName, param)
  local event = param
  print("MiniWorksTopicsView:RefreshBtnStatus")
  self.view:RefreshBtnStatus(event.body.worldchange.owid, event.body.worldchange.fromowid, function(itemIdx, item_id, mapOwid, eventName)
    self:ReportEventCallback(itemIdx, item_id, mapOwid, eventName)
  end)
end

function MiniWorksTopicsCtrl:Refresh()
  local enventMgr = GetInst("eventMgr")
  enventMgr:register(EnumGameEvent.GameEvent_MapDownLoad, self.OnGetDownLoadEvent, self)
end

function MiniWorksTopicsCtrl:Reset()
  local enventMgr = GetInst("eventMgr")
  enventMgr:unRegister(EnumGameEvent.GameEvent_MapDownLoad, self.OnGetDownLoadEvent, self)
end

function MiniWorksTopicsCtrl:MapListItemRenderer(comp, index, obj)
  local itemIdx = index
  if itemIdx == 0 then
    return
  end
  local mapOwid = self.model:GetMapOwidByIdx(itemIdx)
  local mapData = self.model:GetMapData(mapOwid)
  local mapDescInfo = self.model:GetMapDescInfo(mapOwid)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  self:AddItemBtnsEvent(itemIdx, itemObj, mapData)
  self.view:RenderListItem(itemIdx, itemObj, mapData, mapDescInfo, function(itemIdx, item_id, mapOwid, eventName)
    self:ReportEventCallback(itemIdx, item_id, mapOwid, eventName)
  end)
  if self.itemId and self.topicId then
    standReportEvent("3", self.itemId, "MapCard", "view", {
      cid = tostring(mapOwid),
      standby1 = tostring(self.topicId)
    })
  end
end

function MiniWorksTopicsCtrl:ReturnBtnClick()
  if self.itemId then
    standReportEvent("3", self.itemId, "BackButton", "click")
  end
  GetInst("MiniUIManager"):CloseUI("MiniWorksTopicsAutoGen")
  EnterMainMenuInfo.MiWorkTopicIndex1 = nil
  EnterMainMenuInfo.MiWorkTopicIndex2 = nil
end

function MiniWorksTopicsCtrl:OnMapImageBtnClick(obj, context)
  local customData = utils.split(obj:getParent():getCustomData(), "|")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    ShowMiniWorksMapDetailByMapID(owidnum)
    if customData[2] and customData[4] then
      standReportEvent("3", customData[2], "MapCard", "click", {
        cid = customData[1],
        standby1 = customData[4]
      })
    end
  end
end

function MiniWorksTopicsCtrl:OnStartDownloadBtnClick(obj, context)
  local btnGroup = obj:getParent()
  local customData = utils.split(btnGroup:getParent():getCustomData(), "|")
  if customData[1] then
    if customData[2] and customData[3] then
      standReportEvent("3", customData[2], "DownloadMap", "click", {
        cid = customData[1],
        slot = customData[3]
      })
    end
    local owidnum = tonumber(customData[1])
    if GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_DOWNLOAD, owidnum) then
      btnGroup:getController("btn_controller"):setSelectedIndex(1)
      if customData[2] and customData[3] then
        standReportEvent("3", customData[2], "DownloadMap", "map_download", {
          cid = customData[1],
          slot = customData[3]
        })
      end
    elseif customData[2] and customData[3] then
      standReportEvent("3", customData[2], "DownloadMap", "map_download_failed", {
        cid = customData[1],
        slot = customData[3]
      })
    end
  end
end

function MiniWorksTopicsCtrl:OnDownloadingBtnClick(obj, context)
  local btnGroup = obj:getParent()
  local customData = utils.split(btnGroup:getParent():getCustomData(), "|")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    btnGroup:getController("btn_controller"):setSelectedIndex(2)
    GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_PAUSE_DOWNLOAD, owidnum)
    if customData[2] and customData[3] then
      standReportEvent("3", customData[2], "DownloadMap", "map_pause", {
        cid = customData[1],
        slot = customData[3]
      })
    end
  end
end

function MiniWorksTopicsCtrl:OnPauseingBtnClick(obj, context)
  local btnGroup = obj:getParent()
  local customData = utils.split(btnGroup:getParent():getCustomData(), "|")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    btnGroup:getController("btn_controller"):setSelectedIndex(1)
    GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_CONTINUE_DOWNLOAD, owidnum)
    if customData[2] and customData[3] then
      standReportEvent("3", customData[2], "DownloadMap", "map_continue", {
        cid = customData[1],
        slot = customData[3]
      })
    end
  end
end

function MiniWorksTopicsCtrl:OnEntryGameBtn(obj, context)
  local customData = utils.split(obj:getParent():getParent():getCustomData(), "|")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_ENTERWORLD, owidnum, {
      cardId = customData[2]
    })
    GetInst("MiniUIManager"):CloseUI("MiniWorksTopicsAutoGen")
  end
end

function MiniWorksTopicsCtrl:AddItemBtnsEvent(itemIdx, itemObj, mapData)
  itemObj:setCustomData(mapData.owid .. "|" .. self.itemId .. "|" .. itemIdx .. "|" .. self.topicId)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChild("map_img"), UIEventType_Click, function(obj, context)
    self:OnMapImageBtnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChildByPath("btn_group.button1"), UIEventType_Click, function(obj, context)
    self:OnStartDownloadBtnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChildByPath("btn_group.button2"), UIEventType_Click, function(obj, context)
    self:OnDownloadingBtnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChildByPath("btn_group.button3"), UIEventType_Click, function(obj, context)
    self:OnPauseingBtnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChildByPath("btn_group.button4"), UIEventType_Click, function(obj, context)
    self:OnEntryGameBtn(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChildByPath("btn_group.button5"), UIEventType_Click, function(obj, context)
    self:OnDownloadingBtnClick(obj, context)
  end)
end
