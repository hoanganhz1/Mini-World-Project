local NewMiniWorksTopicsCtrl = Class("NewMiniWorksTopicsCtrl", ClassList.UIBaseCtrl)

function NewMiniWorksTopicsCtrl:Create(param)
  return ClassList.NewMiniWorksTopicsCtrl.new(param)
end

function NewMiniWorksTopicsCtrl:Init(param)
end

function NewMiniWorksTopicsCtrl:ReportEventCallback(itemIdx, item_id, mapOwid, eventName)
end

function NewMiniWorksTopicsCtrl:Start()
  self.model:SetMapData(mapservice.mapInfoCache)
  local mapOwids = self.model:GetMapOwids()
  ShowLoadLoopFrame(true, "NewMiniWorksTopicsCtrl-Start-1")
  GetInst("NewMiniWorksService"):RequireMapDetails(table.clone(mapOwids), nil, function(rtOwids)
    pcall(function()
      ShowLoadLoopFrame(false, "NewMiniWorksTopicsCtrl-Start-2")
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
  local rootNode = self.view.root
  local viewPage = self.view
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    if rootNode and not tolua.isnull(rootNode) and rootNode:isVisible() then
      local ge = GameEventQue:getCurEvent()
      viewPage:RefreshBtnStatus(ge.body.worldchange.owid, ge.body.worldchange.fromowid)
    end
  end)
end

function NewMiniWorksTopicsCtrl:MapListItemRenderer(comp, index, obj)
  local itemIdx = index + 1
  local mapOwid = self.model:GetMapOwidByIdx(itemIdx)
  local mapData = self.model:GetMapData(mapOwid)
  local mapDescInfo = self.model:GetMapDescInfo(mapOwid)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  if not mapOwid then
    return
  end
  self:AddItemBtnsEvent(itemIdx, itemObj, mapData)
  self.view:RenderListItem(itemIdx, itemObj, mapData, mapDescInfo)
  if self.itemId and self.topicId then
    standReportEvent("3", self.itemId, "MapCard", "view", {
      cid = tostring(mapOwid),
      standby1 = tostring(self.topicId)
    })
  end
end

function NewMiniWorksTopicsCtrl:ReturnBtnClick()
  if self.itemId then
    standReportEvent("3", self.itemId, "BackButton", "click")
  end
  GetInst("MiniUIManager"):CloseUI("NewMiniWorksTopicsAutoGen")
  EnterMainMenuInfo.MiWorkTopicIndex1 = nil
  EnterMainMenuInfo.MiWorkTopicIndex2 = nil
end

function NewMiniWorksTopicsCtrl:OnMapImageBtnClick(obj, context)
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

function NewMiniWorksTopicsCtrl:OnDownloadBtnClick(obj, context)
  local downState = obj:getController("downState"):getSelectedIndex()
  if downState == 0 then
    local mapTem = obj:getParent()
    self.view:InitDownloadBt(mapTem)
    self:OnStartDownloadBtnClick(obj, context)
  elseif downState == 1 then
    self:OnDownloadingBtnClick(obj, context)
  elseif downState == 2 then
    self:OnPauseingBtnClick(obj, context)
  elseif downState == 3 then
    self:OnEntryGameBtn(obj, context)
  end
end

function NewMiniWorksTopicsCtrl:OnStartDownloadBtnClick(obj, context)
  local customData = utils.split(obj:getParent():getCustomData(), "|")
  local downState = obj:getController("downState")
  if customData[1] then
    if customData[2] and customData[3] then
      standReportEvent("3", customData[2], "DownloadMap", "click", {
        cid = customData[1],
        slot = customData[3]
      })
    end
    local owidnum = tonumber(customData[1])
    if GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_DOWNLOAD, owidnum) then
      downState:setSelectedIndex(1)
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

function NewMiniWorksTopicsCtrl:OnDownloadingBtnClick(obj, context)
  local customData = utils.split(obj:getParent():getCustomData(), "|")
  local downState = obj:getController("downState")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    downState:setSelectedIndex(2)
    GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_PAUSE_DOWNLOAD, owidnum)
    if customData[2] and customData[3] then
      standReportEvent("3", customData[2], "DownloadMap", "map_pause", {
        cid = customData[1],
        slot = customData[3]
      })
    end
  end
end

function NewMiniWorksTopicsCtrl:OnPauseingBtnClick(obj, context)
  local downState = obj:getController("downState")
  local customData = utils.split(obj:getParent():getCustomData(), "|")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    downState:setSelectedIndex(1)
    GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_CONTINUE_DOWNLOAD, owidnum)
    if customData[2] and customData[3] then
      standReportEvent("3", customData[2], "DownloadMap", "map_continue", {
        cid = customData[1],
        slot = customData[3]
      })
    end
  end
end

function NewMiniWorksTopicsCtrl:OnEntryGameBtn(obj, context)
  local customData = utils.split(obj:getParent():getCustomData(), "|")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_ENTERWORLD, owidnum, {
      cardId = customData[2]
    })
    GetInst("MiniUIManager"):CloseUI("NewMiniWorksTopicsAutoGen")
  end
end

function NewMiniWorksTopicsCtrl:AddItemBtnsEvent(itemIdx, itemObj, mapData)
  itemObj:setCustomData(mapData.owid .. "|" .. self.itemId .. "|" .. itemIdx .. "|" .. self.topicId)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChild("map_img"), UIEventType_Click, function(obj, context)
    self:OnMapImageBtnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChild("btn_download"), UIEventType_Click, function(obj, context)
    self:OnDownloadBtnClick(obj, context)
  end)
end
