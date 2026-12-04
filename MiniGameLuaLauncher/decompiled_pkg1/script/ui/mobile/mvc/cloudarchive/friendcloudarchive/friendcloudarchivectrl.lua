local FriendCloudArchiveCtrl = Class("FriendCloudArchiveCtrl", ClassList.UIBaseCtrl)

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function FriendCloudArchiveCtrl:Create(param)
  return ClassList.FriendCloudArchiveCtrl.new(param)
end

function FriendCloudArchiveCtrl:Init(param)
  self.CloudArchiveService = GetInst("CloudArchiveService")
end

function FriendCloudArchiveCtrl:Start()
end

function FriendCloudArchiveCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  self.friendUin = param.friendUin
  self.friendNickname = param.friendNickname
  if param.frameLevel then
    self.view:SetFrameLevel(param.frameLevel)
  end
  self:ReloadFriendArchiveList()
  self:SetTitle()
end

function FriendCloudArchiveCtrl:Reset()
end

function FriendCloudArchiveCtrl:CloseBtn_OnClick()
  self:Close()
end

function FriendCloudArchiveCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("FriendCloudArchiveAutoGen")
end

function FriendCloudArchiveCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtn_OnClick then
      self:CloseBtn_OnClick(obj, context)
    end
  end)
  self:AddListRenderEvent()
end

function FriendCloudArchiveCtrl:AddListRenderEvent()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  DebugCloudArchiveLog("AddListRenderEvent")
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.cloudArchiveList, "GList.itemRenderer", self.CloudArchiveListItemRenderer, self)
end

function FriendCloudArchiveCtrl:CloudArchiveListItemRenderer(comp, idx, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  idx = idx + 1
  print("CloudArchiveListItemRenderer", idx)
  DebugCloudArchiveLog("CloudArchiveListItemRenderer", idx)
  self.view:UpdateCell(itemObj, idx, self.archiveListData, handler(self, self.JoinBtnClick))
  local roomDesc = self.archiveListData[idx]
  if type(roomDesc.thumbnail) == "string" and not string.find(roomDesc.thumbnail, "/.png") then
    local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(roomDesc.thumbnail)
    if getFileExt(thumbnail_) == "png" then
      thumbnail_ = thumbnail_ .. "_"
    end
    local gName = ns_advert.func.trimUrlFile(roomDesc.thumbnail)
    DebugCloudArchiveLog("trying to download map thumbnail, url = ", roomDesc.thumbnail)
    DownloadThumbnail({
      roomDesc.thumbnail
    }, thumbnail_, nil, nil, nil, {itemObj = itemObj, idx = idx}, function(retCode, imgPath, callbackData)
      if retCode == 0 then
        self.view:UpdateCellMapImage(itemObj, idx, self.archiveListData, imgPath)
      else
        self.view:UpdateCellMapImage(itemObj, idx, self.archiveListData, "ui/snap_empty.png")
      end
      DebugCloudArchiveLog("download map thumbnail finish", imgPath)
    end)
  else
    self.view:UpdateCellMapImage(itemObj, idx, self.archiveListData, "ui/snap_empty.png")
  end
end

function FriendCloudArchiveCtrl:AddItemBtnEvent(idx, itemObj)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChild("JoinBtn"), UIEventType_Click, function(obj, context)
    self:OnJoinBtnClick(obj, context)
  end)
end

function FriendCloudArchiveCtrl:ReloadFriendArchiveList()
  if self.friendUin == nil or string.len(self.friendUin) < 10 then
    DebugCloudArchiveLog("ReloadFriendArchiveList, friendUin is wrong, value =", self.friendUin)
    return
  end
  self.view:ShowEmptyTips(false)
  self.CloudArchiveService:GetPlayerCloudArchiveList(self.friendUin, function(dataTable)
    if not GetInst("MiniUIManager"):IsShown("FriendCloudArchive") then
      return
    end
    if type(dataTable) == "table" and 0 < #dataTable then
      DebugCloudArchiveLog("GetPlayerCloudArchiveList dataTable", dataTable)
      self.archiveListData = {}
      for index, info in ipairs(dataTable) do
        if info.auth and info.auth.af == 1 and info.stat == 1 then
          table.insert(self.archiveListData, info)
        end
      end
      local archiveNum = #self.archiveListData
      self.view:SetArchiveNum(archiveNum)
      if 0 < archiveNum then
        self.view:ShowEmptyTips(false)
      else
        self.view:ShowEmptyTips(true)
        DebugCloudArchiveToast("\232\175\165\231\142\169\229\174\182\230\191\128\230\180\187/\229\188\128\230\157\131\233\153\144\231\154\132\228\186\145\229\173\152\230\161\163\228\184\186\231\169\186")
      end
      standReportEvent("31", "Cloud_Join_Popup", "", "view", {
        standby1 = #self.archiveListData,
        standby3 = uin
      })
    else
      DebugCloudArchiveLog("GetPlayerCloudArchiveList, archiveList is empty ")
      DebugCloudArchiveToast("\232\175\165\231\142\169\229\174\182\228\186\145\229\173\152\230\161\163\228\184\186\231\169\186")
      self.view:ShowEmptyTips(true)
    end
  end, true)
end

function FriendCloudArchiveCtrl:RefreshArchiveListByCallbackData(dataTable)
  local archiveNum = #dataTable
  self.view:SetArchiveNum(archiveNum)
end

function FriendCloudArchiveCtrl:SetTitle()
  local name = string.gsub(self.friendNickname, "\n", "")
  self.view:SetTitle(string.format(GetS(55182), name))
end

function FriendCloudArchiveCtrl:FindRoomIndexOfFriendArchiveList(worldid)
  if not self.archiveListData or #self.archiveListData <= 0 then
    return 0
  end
  for index, value in ipairs(self.archiveListData) do
    if tonumber(value.wid) == tonumber(worldid) then
      return index
    end
  end
  return 0
end

function FriendCloudArchiveCtrl:JoinBtnClick(idx, cellData)
  DebugCloudArchiveLog("JoinBtnClick", idx, cellData.room_name)
  local password = ""
  local roomIndex = self:FindRoomIndexOfFriendArchiveList(cellData.wid)
  standReportEvent("31", "Cloud_Join_Popup", "JoinButton", "click", {
    cid = cellData.wid,
    slot = idx,
    standby3 = self.friendUin
  })
  InsertStandReportGameJoinParamArg({
    sceneid = 31,
    cardid = "Cloud_Join_Popup",
    compid = "JoinButton"
  })
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(1204), 3)
    local reportData = {
      standby1 = 2,
      standby2 = ErrorCode.FAILED
    }
    if not isAbroadEvn() then
      FriendMgr:ReportFriendStandData("FRIEND_FRIEND_CONTENT", "Card", "click", reportData)
    end
    return
  end
  if 0 < roomIndex then
    SetEnterMainMenuBy("Friends")
    self.CloudArchiveService:EnterCloudArchiveGame(cellData, roomIndex, nil, function(isSuccess)
      if isSuccess then
        self:CloseBtn_OnClick()
      end
    end)
  else
    DebugCloudArchiveLog("Join Fail, can't find archive index ")
    DebugCloudArchiveToast("\232\191\155\229\133\165\229\164\177\232\180\165\239\188\140\230\137\190\228\184\141\229\136\176\232\175\165\228\186\145\229\173\152\230\161\163\229\186\143\229\143\183")
  end
end
