local UnactiveCloudArchiveCtrl = Class("UnactiveCloudArchiveCtrl", ClassList.UIBaseCtrl)

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function UnactiveCloudArchiveCtrl:Create(param)
  return ClassList.UnactiveCloudArchiveCtrl.new(param)
end

function UnactiveCloudArchiveCtrl:Init(param)
  self.enableEscapeClose = true
  self.CloudArchiveService = GetInst("CloudArchiveService")
end

function UnactiveCloudArchiveCtrl:Start()
end

function UnactiveCloudArchiveCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  self.finishCallback = param and param.unactivefinishCallback
  self:ReloadArchiveList()
  standReportEvent("4", "Cloud_Full_Popup", "", "view", {})
end

function UnactiveCloudArchiveCtrl:Reset()
end

function UnactiveCloudArchiveCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  DebugCloudArchiveLog("UnactiveCloudArchiveCtrl:RegisterUIEvents")
  MiniUIEventDispatcher:addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtn_OnClick then
      self:CloseBtn_OnClick(obj, context)
    end
  end)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.confirmBtn, UIEventType_Click, function(obj, context)
    self:ComfirmBtn_OnClick(obj, context)
  end)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.cloudArchiveList, "GList.itemRenderer", self.CloudArchiveListItemRenderer, self)
end

function UnactiveCloudArchiveCtrl:AddListRenderEvent()
  DebugCloudArchiveLog("AddListRenderEvent")
end

function UnactiveCloudArchiveCtrl:CloseBtn_OnClick()
  self:Close()
end

function UnactiveCloudArchiveCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("UnactiveCloudArchiveAutoGen")
end

function UnactiveCloudArchiveCtrl:ComfirmBtn_OnClick()
  DebugCloudArchiveLog("ComfirmBtn_OnClick")
  standReportEvent("4", "Cloud_Full_Popup", "Confirm", "click", {})
  local worldTable = {}
  for worldid, value in pairs(self.model.mapSelectStatus) do
    DebugCloudArchiveLog(worldid, value)
    if value then
      table.insert(worldTable, worldid)
    end
  end
  if #worldTable == 0 then
    return
  end
  self.CloudArchiveService:UnArchiveMultiArchive(worldTable, function(callbackData)
    local count = 0
    if type(callbackData) ~= "table" or callbackData.ret and callbackData.msg then
    else
      for index, value in pairs(callbackData) do
        if value and value.ret == ErrorCode.OK then
          count = count + 1
        end
      end
    end
    if 0 < count then
      self:RefreshArchiveMapList()
      self:Close()
      if self.finishCallback then
        self.finishCallback()
      end
    else
      DebugCloudArchiveLog("\228\184\128\228\184\170\230\136\191\233\151\180\233\131\189\230\178\161\230\156\137\229\134\187\231\187\147\230\136\144\229\138\159")
    end
  end)
end

function UnactiveCloudArchiveCtrl:CloudArchiveListItemRenderer(comp, idx, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  idx = idx + 1
  DebugCloudArchiveLog("CloudArchiveListItemRenderer", idx)
  self.view:UpdateCell(itemObj, idx, self.archiveListData, handler(self, self.SelectBtnClick))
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

function UnactiveCloudArchiveCtrl:ReloadArchiveList()
  self.CloudArchiveService:GetMyActiveArchiveList(function(dataTable)
    if not GetInst("MiniUIManager"):IsShown("UnactiveCloudArchive") then
      return
    end
    if type(dataTable) == "table" and 0 < #dataTable then
      DebugCloudArchiveLog("GetPlayerCloudArchiveList dataTable", dataTable)
      self.archiveListData = dataTable
      local archiveNum = #dataTable
      self.view:SetArchiveNum(archiveNum)
    else
      DebugCloudArchiveLog("GetPlayerCloudArchiveList, archiveList is empty ")
      DebugCloudArchiveToast("\232\175\165\231\142\169\229\174\182\230\191\128\230\180\187\231\154\132\228\186\145\229\173\152\230\161\163\228\184\186\231\169\186")
    end
  end, true)
end

function UnactiveCloudArchiveCtrl:SelectBtnClick(idx, cellData, isSelected)
  DebugCloudArchiveLog("SelectBtnClick", idx, cellData.wid, isSelected)
  self.model:UpdateMapSelectStatus(cellData.wid, isSelected)
end

function UnactiveCloudArchiveCtrl:RefreshArchiveMapList()
  self.CloudArchiveService:GetMyActiveArchiveList(function(dataTable)
    if getglobal("lobbyMapArchiveList"):IsShown() then
      GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):RefreshArchiveMapList()
    end
  end, true)
end
