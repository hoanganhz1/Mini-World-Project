local module_resView = Class("module_resView", ClassList.UIBaseView)

function module_resView:Create(param)
  return ClassList.module_resView.new(param)
end

function module_resView:Init(param)
  self.super:Init(param)
  self.effectindex = nil
  if param.define.effectindex then
    self.effectindex = param.define.effectindex
  end
end

function DelayStopEffect(index)
  local uiclass = GetInst("MiniUIManager"):GetUI("module_resAutoGen")
  if uiclass then
    uiclass.ctrl.view:StopEffect(index)
  end
end

function module_resView:StopEffect(idx, event)
  local maxIdx = self.widgets.item_list:getNumItems()
  if idx < 0 or idx >= maxIdx then
    MiniLog("Event idx err!!!", idx, maxIdx)
    return
  end
  local item = self.widgets.item_list:getChildAt(idx)
  if not item then
    MiniLog("Event get item err!!!", idx, maxIdx)
    return
  end
  local effect = item:getChild("effect")
  effect:setVisible(false)
end

local function GetPkgReportState(pkginfo)
  local st = 0
  if pkginfo.curState == PKG_ST_LOADED then
    st = 1
  elseif pkginfo.isPause then
    if pkginfo.tempStop then
      st = 4
    else
      st = 2
    end
  elseif pkginfo.curState == PKG_ST_DOWNLOADING then
    st = 3
  end
  return st
end

function module_resView:InitView()
  self.tbItemEvent = {}
  local txt_title = self.root:getChildByPath("frame3.title.title")
  txt_title:setText(GetS(55270))
  local errTxtTip = self.root:getChild("txt_tip")
  errTxtTip:setText(GetS(55383))
  local netState = GetClientInfo():getNetworkState()
  self:OnNetChange(netState)
  self.widgets.item_list = tolua.cast(self.widgets.item_list, "miniui.GList")
  local itemCount = ModuleResMgr:GetPkgInfoCount()
  self.widgets.item_list:setNumItems(itemCount)
  if self.effectindex then
    threadpool:work(function()
      local index = self.effectindex
      threadpool:wait(3.5)
      DelayStopEffect(index)
    end)
  end
  local rptInfo = {
    standby10 = {},
    cid = tostring(G_GetFromMapid())
  }
  local standby10 = {}
  for i = 0, itemCount - 1 do
    local pkginfo = ModuleResMgr:GetPkgInfoByIndex(i)
    standby10[pkginfo.keyp] = GetPkgReportState(pkginfo)
  end
  rptInfo.standby10 = table2json(standby10)
  standReportEvent("9946", "RESOURCE_DOWNLOAD_POPUP", "-", "view", rptInfo)
  MiniLog("[moduleres] InitView ", "report view event", rptInfo.standby10)
  ModuleResMgr:SaveLoadFiles()
end

function module_resView:UpdateProgress(item, pkginfo)
  local txtSpeed = item:getChild("txt_speed")
  local progress = tolua.cast(item:getChild("progress"), "miniui.GProgressBar")
  progress:setVisible(pkginfo.curState ~= PKG_ST_LOADED)
  local txtProgress = progress:getChild("title_number")
  local strProp = string.format("%0.1f%%", pkginfo.progress * 100)
  txtProgress:setText(strProp)
  local strSpeed = ""
  if pkginfo.speed == 0 then
    strSpeed = GetS(509)
  elseif pkginfo.speed > 800 then
    strSpeed = string.format("%0.1fMB/s", pkginfo.speed / 1024)
  else
    strSpeed = string.format("%0.1fKB/s", pkginfo.speed)
  end
  txtSpeed:setVisible(pkginfo.curState == PKG_ST_DOWNLOADING)
  txtSpeed:setText(strSpeed)
  progress:setValue(pkginfo.progress * 1000)
end

function module_resView:UpdateDownloadState(item, pkginfo)
  local btnStart = item:getChild("btn_start")
  local btnPause = item:getChild("btn_pause")
  local btnDownload = item:getChild("btn_download")
  local imgFinish = item:getChild("img_finish")
  local btnCancel = item:getChild("btn_cancel")
  local btnRefresh = item:getChild("btn_refresh")
  local canPauseDownload = ModuleResMgr:CanPause(pkginfo.index)
  local showCancel = not canPauseDownload and pkginfo.curState == PKG_ST_DOWNLOADING
  btnCancel:setVisible(showCancel)
  imgFinish:setVisible(pkginfo.curState == PKG_ST_LOADED)
  local isPause = pkginfo.isPause
  btnStart:setVisible(not showCancel and isPause)
  btnPause:setVisible(not showCancel and not isPause and pkginfo.curState == PKG_ST_DOWNLOADING)
  btnDownload:setVisible(not isPause and pkginfo.curState == PKG_ST_NEED_DOWNLOAD)
  btnRefresh:setVisible(not showCancel and not isPause and (pkginfo.curState == PKG_ST_INIT or pkginfo.curState == PKG_ST_LOCAL_FILE or pkginfo.curState == PKG_ST_YIELD))
  MiniLog("UpdateDownloadState ", isPause, pkginfo.curState, ModuleResMgr:HasDownloading())
end

function module_resView:OnItemBtnClick(obj, context, idx, item)
  local pkginfo_old = ModuleResMgr:GetPkgInfoByIndex(idx)
  standReportEvent("9946", "RESOURCE_DOWNLOAD_POPUP", pkginfo_old.keyp, "click", {
    cid = tostring(G_GetFromMapid())
  })
  MiniLog("[moduleres] OnItemBtnClick ", "report click event")
  ModuleResMgr:SwitchPkgState(idx)
  local pkginfo = ModuleResMgr:GetPkgInfoByIndex(idx)
  self:UpdateDownloadState(item, pkginfo)
  self:UpdateProgress(item, pkginfo)
end

function module_resView:OnBtnCancelClick(obj, context, idx, item)
  local msg = GetS(55455)
  MessageBox(74, msg, function(btnpos)
    if btnpos == "left" then
      self:OnItemBtnClick(obj, context, idx, item)
    end
  end, nil, false, false, true)
end

function module_resView:InitListItem(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local txtTitle = item:getChild("txt_title")
  local txtDesc = item:getChild("txt_desc")
  local txtSize = item:getChild("txt_size")
  local icon = item:getChild("icon")
  local btnStart = item:getChild("btn_start")
  local btnPause = item:getChild("btn_pause")
  local btnDownload = item:getChild("btn_download")
  local imgFinish = item:getChild("img_finish")
  local btnCancel = item:getChild("btn_cancel")
  local btnRefresh = item:getChild("btn_refresh")
  local effect = item:getChild("effect")
  effect:setVisible(self.effectindex == idx)
  local progress = tolua.cast(item:getChild("progress"), "miniui.GProgressBar")
  progress:setMax(1000)
  local pkginfo = ModuleResMgr:GetPkgInfoByIndex(idx)
  if not self.tbItemEvent[item] then
    GetInst("MiniUIEventDispatcher"):addEventListener(btnStart, UIEventType_Click, function(obj, context)
      self:OnItemBtnClick(obj, context, idx, item)
    end, true)
    GetInst("MiniUIEventDispatcher"):addEventListener(btnPause, UIEventType_Click, function(obj, context)
      self:OnItemBtnClick(obj, context, idx, item)
    end, true)
    GetInst("MiniUIEventDispatcher"):addEventListener(btnDownload, UIEventType_Click, function(obj, context)
      self:OnItemBtnClick(obj, context, idx, item)
    end, true)
    GetInst("MiniUIEventDispatcher"):addEventListener(btnCancel, UIEventType_Click, function(obj, context)
      self:OnBtnCancelClick(obj, context, idx, item)
    end, true)
    GetInst("MiniUIEventDispatcher"):addEventListener(btnRefresh, UIEventType_Click, function(obj, context)
      self:OnItemBtnClick(obj, context, idx, item)
    end, true)
    self.tbItemEvent[item] = true
  end
  MiniLog("alasja module_resView:InitListItem", idx, pkginfo, pkginfo.fileName)
  if pkginfo then
    txtTitle:setText(GetS(pkginfo.titleStrId))
    txtDesc:setText(GetS(pkginfo.descStrId))
    local sizeT = string.format("%.1fM", pkginfo.fileSize / 1048576)
    txtSize:setText(sizeT)
    self:UpdateDownloadState(item, pkginfo)
    self:UpdateProgress(item, pkginfo)
    icon:setURL("ui://" .. pkginfo.iconp)
  end
end

function module_resView:OnPkgDownloadFailed(item, idx)
  ShowGameTips(GetS(55380))
  self:OnPkgStateChange(item, idx)
end

function module_resView:OnPkgFileSizeChange(item, idx)
  local pkginfo = ModuleResMgr:GetPkgInfoByIndex(idx)
  MiniLog("[moduleres] OnPkgFileSizeChange ", idx, pkginfo.keyp, pkginfo.fileSize)
  local txtSize = item:getChild("txt_size")
  local sizeT = string.format("%.1fM", pkginfo.fileSize / 1048576)
  txtSize:setText(sizeT)
end

function module_resView:OnPkgProgressChange(item, idx)
  local pkginfo = ModuleResMgr:GetPkgInfoByIndex(idx)
  self:UpdateProgress(item, pkginfo)
end

function module_resView:OnPkgStateChange(item, idx)
  local pkginfo = ModuleResMgr:GetPkgInfoByIndex(idx)
  self:UpdateDownloadState(item, pkginfo)
  self:UpdateProgress(item, pkginfo)
end

function module_resView:OnNetChange(netState)
  local errTip = self.root:getChild("txt_tip")
  local errIcon = self.root:getChild("icon")
  errTip:setVisible(netState == 0)
  errIcon:setVisible(netState == 0)
end

function module_resView:OnPkgEvent(event, val)
  if event == "netstate" then
    self:OnNetChange(val)
    return
  end
  local idx = val
  local maxIdx = self.widgets.item_list:getNumItems()
  if idx < 0 or idx >= maxIdx then
    MiniLog("Event idx err!!!", idx, maxIdx)
    return
  end
  local item = self.widgets.item_list:getChildAt(idx)
  if not item then
    MiniLog("Event get item err!!!", idx, maxIdx)
    return
  end
  if event == "progress" then
    self:OnPkgProgressChange(item, idx)
  elseif event == "state" then
    self:OnPkgStateChange(item, idx)
  elseif event == "download_failed" then
    self:OnPkgDownloadFailed(item, idx)
  elseif event == "file_size_change" then
    self:OnPkgFileSizeChange(item, idx)
  end
end

function OnModuleResPkgEvent(event, val)
  local uiclass = GetInst("MiniUIManager"):GetUI("module_resAutoGen")
  if uiclass then
    uiclass.ctrl.view:OnPkgEvent(event, val)
  end
  if MiniLobbyFrameDownloadAnim then
    local downloading = ModuleResMgr:HasDownloading()
    MiniLobbyFrameDownloadAnim(ModuleResMgr:HasDownloading())
  end
  if event == "state" then
    local rptInfo = {
      cid = tostring(G_GetFromMapid())
    }
    local pkginfo = ModuleResMgr:GetPkgInfoByIndex(val)
    rptInfo.standby1 = GetPkgReportState(pkginfo)
    standReportEvent("9946", "RESOURCE_DOWNLOAD_POPUP", pkginfo.keyp, "active", rptInfo)
    MiniLog("[moduleres] OnModuleResPkgEvent ", "report active event1", pkginfo.keyp, rptInfo.standby1)
  elseif event == "download_failed" then
    local rptInfo = {
      cid = tostring(G_GetFromMapid())
    }
    local pkginfo = ModuleResMgr:GetPkgInfoByIndex(val)
    rptInfo.standby1 = GetPkgReportState(pkginfo)
    rptInfo.standby2 = "download_failed"
    standReportEvent("9946", "RESOURCE_DOWNLOAD_POPUP", pkginfo.keyp, "active", rptInfo)
    MiniLog("[moduleres] OnModuleResPkgEvent ", "report active event2", pkginfo.keyp, rptInfo.standby1, rptInfo.standby2)
  end
end
