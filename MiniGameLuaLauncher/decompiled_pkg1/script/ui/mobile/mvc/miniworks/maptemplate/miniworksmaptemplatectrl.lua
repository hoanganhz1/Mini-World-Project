local MiniWorksMapTemplateCtrl = Class("MiniWorksMapTemplateCtrl", ClassList.UIBaseCtrl)

function MiniWorksMapTemplateCtrl:Create(param)
  return ClassList.MiniWorksMapTemplateCtrl.new(param)
end

function MiniWorksMapTemplateCtrl:Init(param)
  self.define.buyTypeNameId = {
    3820,
    34407,
    34406
  }
  self.define.curSelectMapOwid = 0
  self.define.downOwidList = {}
  self.define.commendTxt = GetS(34431)
  self.mReqMapTime_r = nil
  self.mNeedCreateMapCount_r = 0
  self.mCreatedMapCount_r = 0
end

function MiniWorksMapTemplateCtrl:Start()
  self.view.root:setUpdateTime(0.05)
end

function MiniWorksMapTemplateCtrl:Refresh()
  if GetInst("MiniUIManager"):IsShown("CreationCenterMain") then
    standReportEvent("5", "MINI_CREATIONCENTER_FRAMEWORK_1", "-", "view")
  else
    standReportEvent("3", "MINI_WORKSHOP_TEMPLATE_1", "-", "view")
  end
  self.define.curSelectMapOwid = 0
  self.define.loadingLock = false
  self.view:InitBuyTypeFrameBtns(self.model:GetBuyType() + 1)
  self:ReqMapTemplateList()
end

function MiniWorksMapTemplateCtrl:Reset()
end

function MiniWorksMapTemplateCtrl:Show()
end

function MiniWorksMapTemplateCtrl:Hide()
  self.model:SetScroll(false)
  if GetInst("UIManager"):GetCtrl("MiniWorksMapTemplate") then
    GetInst("UIManager"):GetCtrl("MiniWorksMapTemplate"):report_map_load_interrupt()
  end
end

function MiniWorksMapTemplateCtrl:GetCurDownFrame(owid)
  if not owid then
    return nil
  end
  local index = self.define.downOwidList[owid]
  if index then
    local name = self:GetItemName(index)
    if HasUIFrame(name) == false then
      return nil
    end
    local downFrame = getglobal(name)
    if downFrame then
      return downFrame
    else
      return nil
    end
  else
    return nil
  end
end

function MiniWorksMapTemplateCtrl:QualityTemplateBtnClicked()
  self:ShowTemplateCommendPanel(true)
  local creationCenterMainCtrl = GetInst("MiniUIManager"):GetCtrl("CreationCenterMain")
  if creationCenterMainCtrl and GetInst("MiniUIManager"):IsShown("CreationCenterMain") then
    self:ShowMaskFrame()
  end
end

function MiniWorksMapTemplateCtrl:ShowTemplateCommendPanel(isShow, param)
  if isShow then
    GetInst("UIManager"):Close("MapTemplateCommend")
    GetInst("UIManager"):Open("MapTemplateCommend", param)
    if isEnableNewCreationCenter and isEnableNewCreationCenter() then
      getglobal("MiniWorksFrameStartCreatingBtn"):Hide()
    end
  else
    GetInst("UIManager"):Close("MapTemplateCommend")
    if isEnableNewCreationCenter and isEnableNewCreationCenter() then
      getglobal("MiniWorksFrameStartCreatingBtn"):Show()
    end
  end
  ShowMiniWorksMainDetail(isShow, self.define.commendTxt, "MiniWorksMapTemplate")
end

function MiniWorksMapTemplateCtrl:FilterBtnClicked()
  local curFilter, curOrder = self.model:GetFilterAndSort()
  ShowArchiveFilterFrame(curFilter, curOrder, mapservice.chosenOrderNames, 3)
end

function MiniWorksMapTemplateCtrl:SortBtnClicked()
  local curFilter, curOrder = self.model:GetFilterAndSort()
  ShowArchiveFilterFrame(curFilter, curOrder, mapservice.chosenOrderNames, 2)
end

function MiniWorksMapTemplateCtrl:UpdateFilterAndSort(filter, order)
  self.model:SetFilterAndSort(filter, order)
  SetRoomTag(nil, self.view:GetFilterTxt(), filter)
  local txt = mapservice.chosenOrderNames[order]
  if txt then
    self.view:UpdateSortTxt(txt)
  end
  self:ReqMapTemplateList()
end

function MiniWorksMapTemplateCtrl:BuyTypeBtnClicked()
  self.view:ShowBuyTypeFrame(true)
end

function MiniWorksMapTemplateCtrl:BuyTypeFrameCloseBtnClicked()
  self.view:ShowBuyTypeFrame(false)
end

function MiniWorksMapTemplateCtrl:BuyTypeFilterBtnClicked()
  local clientId = this:GetClientID()
  self.model:SetBuyType(clientId - 1)
  self.view:UpdateBuyTypeFrameBtns(clientId)
  self.view:ShowBuyTypeFrame(false)
  self:ReqMapTemplateList()
end

function MiniWorksMapTemplateCtrl:DownloadBtnClicked()
  local parentFrame = this:GetParentFrame()
  local clientId = parentFrame:GetClientID() + 1
  local map = self.model:GetMapsDataByIndex(clientId)
  if not map then
    return
  end
  if GetInst("MiniUIManager"):IsShown("CreationCenterMain") then
    local exData = {
      cid = tostring(map.owid)
    }
    standReportEvent("5", "MINI_CREATIONCENTER_FRAMEWORK_1", "Download", "click", exData)
  end
  if HandleGmMapCommands(map) then
    return
  end
  
  local function checkUI(parentFrame, map)
    local num = 0
    local archiveNum = 0
    local uin = AccountManager:getUin()
    if map.author_uin == uin then
      archiveNum = GetCreateArchiveNum()
      num = CreateArchiveMaxNum()
    else
      archiveNum = GetDownArchiveNum()
      num = DownArchiveMaxNum()
    end
    local btnstate = GetMapDownloadBtnState(map)
    if archiveNum >= num and btnstate.buttontype == DOWNBTN_DOWNLOAD then
      if map.author_uin == uin and CanShowNotEnoughArchiveWithOperate(function()
        checkUI(parentFrame)
      end) then
        return
      end
      MessageBox(4, GetS(10))
      return
    end
    if GetInst("MiniUIManager"):IsShown("CreationCenterMain") and btnstate then
      local status = btnstate.isWaiting and 5 or btnstate.buttontype
      local exData = {
        cid = tostring(map.owid)
      }
      if status == DOWNBTN_DOWNLOAD or status == DOWNBTN_CONTINUE_DOWNLOAD then
        local event_code = status == DOWNBTN_DOWNLOAD and "map_download" or "map_continue"
        standReportEvent("5", "MINI_CREATIONCENTER_FRAMEWORK_1", "Download", event_code, exData)
      elseif status == DOWNBTN_ENTERWORLD then
        standReportEvent("5", "MINI_CREATIONCENTER_FRAMEWORK_1", "Enter", "click", exData)
      elseif status == DOWNBTN_PAUSE_DOWNLOAD or status == 5 then
        standReportEvent("5", "MINI_CREATIONCENTER_FRAMEWORK_1", "Download", "map_pause", exData)
      end
    end
    local isStartDownload = MapStatusBtnOnClick(parentFrame:GetName(), map, {fromUiLabel = 7, enter = 1}, nil)
    if not isStartDownload then
      HideNoTransparentLoadLoop()
      self.define.loadingLock = false
      if GetInst("MiniUIManager"):IsShown("CreationCenterMain") then
        local exData = {
          cid = tostring(map.owid)
        }
        standReportEvent("5", "MINI_CREATIONCENTER_FRAMEWORK_1", "Download", "map_download_failed", exData)
      end
    end
  end
  
  if map.owid then
    self.define.downOwidList[map.owid] = clientId
  end
  checkUI(parentFrame, map)
end

function MiniWorksMapTemplateCtrl:UnlockLoadinglock(owid)
  if owid and self.define.curSelectMapOwid == owid then
    self.define.loadingLock = false
  end
end

function MiniWorksMapTemplateCtrl:UseMapTemplate(owid, shareVersion)
  if owid and self.define.curSelectMapOwid == owid then
    HideNoTransparentLoadLoop()
    self.define.loadingLock = false
    local worldid = GetMapOwidByFromOwid(owid, shareVersion)
    GetInst("TempMapInterface"):CheckAndCreateLogic(worldid)
  end
end

function MiniWorksMapTemplateCtrl:FreeUseBtnClicked()
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  local parentFrame = this:GetParentFrame()
  local clientId = parentFrame:GetClientID() + 1
  local map = self.model:GetMapsDataByIndex(clientId)
  if not map or not map.owid then
    return
  end
  if GetInst("MiniUIManager"):IsShown("CreationCenterMain") then
    local exData = {
      cid = tostring(map.owid)
    }
    standReportEvent("5", "MINI_CREATIONCENTER_FRAMEWORK_1", "Use", "click", exData)
  end
  GetInst("TempMapInterface"):statisticsUseTempBegin(3, map.gwid, map.pwid, map.owid)
  ShowNoTransparentLoadLoop()
  self.define.loadingLock = true
  self.define.curSelectMapOwid = map.owid
  local state = GetMapDownloadBtnState(map)
  local status = state.isWaiting and 5 or state.buttontype
  if status == DOWNBTN_ENTERWORLD then
    self:UseMapTemplate(map.owid, map.share_version)
  elseif status == DOWNBTN_PAUSE_DOWNLOAD or status == 5 then
  else
    self:DownloadBtnClicked()
  end
  threadpool:work(function()
    threadpool:wait(5)
    if self.define.loadingLock then
      HideNoTransparentLoadLoop()
      self.define.loadingLock = false
    end
  end)
end

function MiniWorksMapTemplateCtrl:BuyBtnClicked()
end

function MiniWorksMapTemplateCtrl:MapItemClicked()
  if self.model:IsScroll() then
    return
  end
  local clientId = this:GetClientID() + 1
  local map = self.model:GetMapsDataByIndex(clientId)
  if GetInst("MiniUIManager"):IsShown("CreationCenterMain") then
    local exData = {
      cid = tostring(map.owid)
    }
    standReportEvent("5", "MINI_CREATIONCENTER_FRAMEWORK_1", "FrameworkCard", "click", exData)
  end
  ShowMiniWorksMapDetail(map)
end

function MiniWorksMapTemplateCtrl:RefreshBtnClicked()
  self:ReqMapTemplateList()
end

function MiniWorksMapTemplateCtrl:ReqMapTemplateList()
  local function callback(data)
    self.model:SetMapsData(data)
    
    local isShow = true
    if 0 < #data then
      isShow = false
    end
    self.view:ShowNoMapTips(isShow)
    self:InitSlidingItemFrame()
  end
  
  local curFilter, curOrder = self.model:GetFilterAndSort()
  local curBuyType = self.model:GetBuyType()
  GetInst("MiniWorksService"):ReqMapTemplateData(curFilter, curOrder, curBuyType, callback)
end

function MiniWorksMapTemplateCtrl:ResetData()
  self.define.downOwidList = {}
end

function MiniWorksMapTemplateCtrl:GetItemName(idx)
  return "MiniWorksMapBtn" .. idx
end

function MiniWorksMapTemplateCtrl:GetItemSeeAllBtnName()
  return "SeeAllBtnListItem"
end

function MiniWorksMapTemplateCtrl:InitSlidingItemFrame()
  self:ResetData()
  local colCount = 4
  local mapsData = self.model:GetMapsData()
  local dataSize = #mapsData
  local iw, ih, seeh = 258, 230, 47
  local intervalX, intervalY = 5, 7
  local nameItemSeeAll = self:GetItemSeeAllBtnName()
  
  local function funcItemInit(idx, name)
    local listItem = getglobal(name)
    local ix = ((idx - 1) % 4 - 2) * (intervalX + iw) + intervalX / 2
    local iy = math.floor((idx - 1) / 4) * (intervalY + ih)
    if nameItemSeeAll == name then
      listItem:SetPoint("top", listItem:GetParent() .. "Plane", "top", 0, iy)
      listItem:Show()
      return
    end
    listItem:SetPoint("topleft", listItem:GetParent() .. "Plane", "top", ix, iy)
    listItem:Show()
    local data = self.model:GetMapsDataByIndex(idx)
    self.view:UpdateItem(listItem, data)
    self:plusCreatedMapCount()
    if self.mNeedCreateMapCount_r == 0 or self.mCreatedMapCount_r >= self.mNeedCreateMapCount_r then
      self:report_map_load_success()
    end
  end
  
  local val = 0
  local iName = ""
  while true do
    val = val + 1
    iName = self:GetItemName(val)
    if HasUIFrame(iName) == false then
      break
    end
    local item = getglobal(iName)
    item:Hide()
  end
  if HasUIFrame(nameItemSeeAll) then
    getglobal(nameItemSeeAll):Hide()
  end
  local funcTab = {}
  local height = 0
  for i = 1, dataSize do
    table.insert(funcTab, {
      name = self:GetItemName(i),
      tmpname = "MiniWorksMapBtnTemplate",
      parentname = "MiniWorksMapTemplateListView",
      clientid = i - 1,
      idx = i,
      func = funcItemInit
    })
    if i % colCount == 0 or i == dataSize then
      listviewMgr:createListItemsAsync(funcTab)
      funcTab = {}
      height = height + intervalY + ih
    end
  end
  if 20 <= dataSize then
    listviewMgr:createListItemsAsync({
      {
        name = nameItemSeeAll,
        tmpname = "MiniWorkMapTemplateSeeAllBtn",
        parentname = "MiniWorksMapTemplateListView",
        clientid = dataSize,
        idx = dataSize + 1,
        func = funcItemInit
      }
    })
    height = height + intervalY + seeh
  end
  self.view:SetPlaneHeight(math.max(565, height))
  self.view:SetPlanePos(0, 10)
  if self.mNeedCreateMapCount_r == 0 then
    self:report_map_load_success()
  end
end

function MiniWorksMapTemplateCtrl:OnScrollPosition()
  self.model:SetScroll(true)
end

function MiniWorksMapTemplateCtrl:Update()
  local nowTime = AccountManager:getSvrTime()
  self.model:CheckTime(nowTime)
end

function MiniWorksMapTemplateCtrl:SeeAllBtnOnClick()
  local curFilter, curOrder = self.model:GetFilterAndSort()
  local curBuyType = self.model:GetBuyType()
  self:ShowTemplateCommendPanel(true, {
    filterLabel = curFilter,
    filterSort = curOrder,
    filterBuy = curBuyType
  })
  local creationCenterMainCtrl = GetInst("MiniUIManager"):GetCtrl("CreationCenterMain")
  if creationCenterMainCtrl and GetInst("MiniUIManager"):IsShown("CreationCenterMain") then
    self:ShowMaskFrame()
  end
end

function MiniWorksMapTemplateCtrl:setReqMapTime(time)
  self.mReqMapTime_r = time
end

function MiniWorksMapTemplateCtrl:getReqMapTime()
  return self.mReqMapTime_r
end

function MiniWorksMapTemplateCtrl:plusCreatedMapCount()
  self.mCreatedMapCount_r = self.mCreatedMapCount_r + 1
end

function MiniWorksMapTemplateCtrl:report_map_load_start()
  self:setReqMapTime(os.time())
  self.mCreatedMapCount_r = 0
  standReportEvent(GameEnum.eTestReprotTag.eWorks_Template .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_start", "active", {
    standby1 = {
      label = GameEnum.eMiniWorksLable.eTemplate
    }
  })
  ReportEventToAppsFlyer(GameEnum.eTestReprotTag.eWorks_Template .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_start", "active")
end

function MiniWorksMapTemplateCtrl:report_map_load_success()
  local reqMapTime = self:getReqMapTime()
  if reqMapTime then
    local reqMapDuration = os.time() - reqMapTime
    standReportEvent(GameEnum.eTestReprotTag.eWorks_Template .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_success", "active", {
      standby1 = {
        game_load_dur = reqMapDuration,
        map_count = self.mCreatedMapCount_r,
        label = GameEnum.eMiniWorksLable.eTemplate
      }
    })
    ReportEventToAppsFlyer(GameEnum.eTestReprotTag.eWorks_Template .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_success", "active")
    self:setReqMapTime(nil)
    self.mCreatedMapCount_r = 0
  end
end

function MiniWorksMapTemplateCtrl:report_map_load_interrupt()
  local reqMapTime = self:getReqMapTime()
  if reqMapTime then
    local reqMapDuration = os.time() - reqMapTime
    standReportEvent(GameEnum.eTestReprotTag.eWorks_Template .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_interrupt", "active", {
      standby1 = {
        game_load_dur = reqMapDuration,
        map_count = self.mCreatedMapCount_r,
        label = GameEnum.eMiniWorksLable.eTemplate
      }
    })
    self:setReqMapTime(nil)
    self.mCreatedMapCount_r = 0
  end
end

function MiniWorksMapTemplateCtrl:ShowMaskFrame()
  if HasUIFrame("MapTemplateCommend") and getglobal("MapTemplateCommend"):IsShown() then
    getglobal("MapTemplateCommend"):SetFrameLevel(1016)
    if HasUIFrame("MiniWorksMapTemplateMaskFrame") then
      getglobal("MiniWorksMapTemplateMaskFrame"):Show()
    end
  end
end

function MiniWorksMapTemplateCtrl:CloseMaskFrame()
  if HasUIFrame("MiniWorksMapTemplateMaskFrame") then
    getglobal("MiniWorksMapTemplateMaskFrame"):Hide()
  end
  self:ShowTemplateCommendPanel(false)
  getglobal("MapTemplateCommend"):SetFrameLevel(1011)
end

function MiniWorksMapTemplateCtrl:OnShow()
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetLabelId(1)
  end
end
