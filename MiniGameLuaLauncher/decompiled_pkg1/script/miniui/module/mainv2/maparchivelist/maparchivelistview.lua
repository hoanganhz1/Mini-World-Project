local MapArchiveListView = Class("MapArchiveListView", ClassList.UIBaseView)

function MapArchiveListView:Create(param)
  return ClassList.MapArchiveListView.new(param)
end

function MapArchiveListView:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.ctrlListShow = self.root:getController("maplistshow")
  self.topTagsList = {}
  self.widgets = {}
  self.imgUrlHead = "ui://mainv2maparchivelist/image/"
  self.guideTarget = {
    CreateWorldType1 = getglobal("CreateWorldFrameModeBtn1"),
    CreateWorldType2 = getglobal("CreateWorldFrameModeBtn2"),
    StartGame = getglobal("CreateWorldFrameStartBtn")
  }
  self.cellComponentList = {}
end

function MapArchiveListView:AddCellComponent(index, name, component)
  if not self.cellComponentList[index] then
    self.cellComponentList[index] = {}
  end
  if self.cellComponentList[index][name] == nil then
    self.cellComponentList[index][name] = component
  else
    DebugMapArchiveLog("MapArchiveListView:AddCellComponent component exist", name)
  end
end

function MapArchiveListView:GetCellComponent(index, name)
  return self.cellComponentList[index] and self.cellComponentList[index][name]
end

function MapArchiveListView:Start()
end

function MapArchiveListView:SetDefine(define)
  self.define = define
end

function MapArchiveListView:StartReport()
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "-", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "MyMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "DownloadMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "HistoryMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "CollectionMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "CreateMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "MoreMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "Close", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "Upload", "view")
end

function MapArchiveListView:GetIsPopularBtnShow()
  return self.bPopularBtnCanShow
end

function MapArchiveListView:SetPopularBtnShow(bShow)
  self.bPopularBtnCanShow = bShow
end

function MapArchiveListView:updateCellSelect()
end

function MapArchiveListView:SaveCurSelectedCellStatus(worldid)
end

function MapArchiveListView:UpdateCellMapImage(item, idx, dataList, imgPath)
  if not tolua.isnull(item) then
    local mapImg = item:getChild("MapImage")
    mapImg:setIcon(imgPath)
  end
end

function MapArchiveListView:SetArchiveNum(num)
  self.widgets.MapList:setNumItems(num)
end

function MapArchiveListView:SetTitle(titleName)
  self.widgets.title:setText(titleName)
end

function MapArchiveListView:TitleFrameSelectBtnDisplayState()
end

function MapArchiveListView:SubTapSelectedState()
end

function MapArchiveListView:RefreshArchiveList(num)
  DebugMapArchiveLog("====MapArchiveListView:RefreshArchiveList====")
  self:SetArchiveNum(num)
  self.ctrlListShow:setSelectedIndex(0)
end

function MapArchiveListView:RefreshNoArchiveList(filterType)
  DebugMapArchiveLog("====MapArchiveListView:RefreshNoArchiveList====")
  self.ctrlListShow:setSelectedIndex(1)
  if filterType == self.define.SUB_TAB_CLASSIFY.DOWNLOAD then
    self.widgets.txt_empty:setText(GetS(55448))
  else
    self.widgets.txt_empty:setText(GetS(111203))
  end
end

function MapArchiveListView:CleanStatusContentReport()
end

function MapArchiveListView:InitTopTags(cellList)
  local cellNum = #cellList
  self.widgets.TopTagsList:setNumItems(cellNum)
  for i = 1, cellNum do
    local itemBtn = tolua.cast(self.topTagsList[i], "miniui.GButton")
    if itemBtn then
      local mapImg = itemBtn:getChild("icon")
      if mapImg then
        mapImg:setText(cellList[i].iconUrl)
      end
    end
  end
end

function MapArchiveListView:UpdateTopTag(item, idx, dataList, clickFn)
  local cellData = dataList[idx]
  if not cellData then
    DebugMapArchiveLog("UpdateCell fail, data is null")
    return
  end
  local mapName = item:getChild("title")
  local icon = item:getChild("icon")
  local icon2 = item:getChild("icon2")
  mapName:setText(GetS(cellData.stringid))
  local iconUrl = "icon_all_h"
  local iconUrl_2 = "icon_all_o"
  if idx == 1 then
    iconUrl = "icon_all_h"
    iconUrl_2 = "icon_all_o"
  elseif idx == 2 then
    iconUrl = "icon_mine_h"
    iconUrl_2 = "icon_mine_o"
  elseif idx == 3 then
    iconUrl = "icon_download_h"
    iconUrl_2 = "icon_download_o"
  end
  icon:setURL(self.imgUrlHead .. iconUrl)
  icon2:setURL(self.imgUrlHead .. iconUrl_2)
  self.topTagsList[idx] = item
end

function MapArchiveListView:SelectTopTag(index)
  DebugMapArchiveLog("MapArchiveListView:SelectTopTag", index)
  for idx, value in ipairs(self.topTagsList) do
    local itemBtn = tolua.cast(self.topTagsList[idx], "miniui.GButton")
    if index == idx then
      itemBtn:setSelected(true)
    else
      itemBtn:setSelected(false)
    end
  end
end

function MapArchiveListView:UpdateMapCell(index, item, cellData)
  if not cellData then
    DebugMapArchiveLog("UpdateMapCell fail, data is null")
    return
  end
  local img = item:getChild("MapImage")
  img:setURL(cellData.imgPath)
  local mapSizeTxt = item:getChild("MapSize")
  mapSizeTxt:setText(cellData.mapSizeTxt)
  local mapKindIcon = item:getChild("MapKindIcon")
  local mapKindName = item:getChild("MapKindName")
  mapKindIcon:setURL(cellData.mapKindIconUrl)
  mapKindName:setText(cellData.mapKindNameText)
  local selectBG = item:getChild("SelectBg")
  local selectedIndex = GetInst("lobbyDataManager"):GetCurSelectedArchiveIndex()
  selectBG:setVisible(cellData.selectBGVisible)
  if index and index == 1 then
    self.guideTarget.MyFirstWorld = item
  end
  local TagBg = item:getChild("TagBg")
  local TagName = item:getChild("TagName")
  if cellData.tagIsShow and cellData.tagStatusText and cellData.tagTextUV then
    TagBg:setURL("ui://common/common0/" .. cellData.tagTextUV)
    TagName:setText(cellData.tagStatusText)
    TagBg:setVisible(true)
    TagName:setVisible(true)
  else
    TagBg:setVisible(false)
    TagName:setVisible(false)
  end
  local DownloadIcon = item:getChild("DownloadIcon")
  local DownloadBg = item:getChild("DownloadBg")
  DownloadIcon:setVisible(cellData.downloadIconShow)
  DownloadBg:setVisible(cellData.downloadIconShow)
  local ProgressBar = item:getChild("ProgressBar")
  if ProgressBar and cellData.progressData then
    if cellData.progressData.showProgressBar then
      ProgressBar:setVisible(true)
      ProgressBar:setValue(1 * cellData.progressData.progressValue)
    else
      ProgressBar:setVisible(false)
    end
  else
    ProgressBar:setVisible(false)
  end
  local ScrollTextView = item:getChild("ScrollTextView")
  local ScrollTextCell = ScrollTextView:getChildAt(0)
  local ScrollText = ScrollTextCell:getChild("Text")
  local ScrollTextControl = self:GetCellComponent(index, "ScrollTextControl")
  ScrollTextControl = ScrollTextControl or ClassList.ScrollTextControl.new()
  ScrollTextControl:SetListViewNode(ScrollTextView)
  ScrollTextControl:SetCellNode(ScrollTextCell)
  ScrollTextControl:SetTextNode(ScrollText)
  ScrollTextControl:SetMaxLength(230 - index)
  ScrollTextControl:SetScrollSpeed(1)
  ScrollTextControl:SetScrollEnable(true)
  ScrollTextControl:SetMaxWordNum(12)
  ScrollTextControl:SetString(cellData.nameText)
  ScrollTextControl.cellindex = index
  self:AddCellComponent(index, "ScrollTextControl", ScrollTextControl)
end

function MapArchiveListView:UpdateCellSelect(index, totalNum, cellList)
  DebugMapArchiveLog("UpdateCellSelect", index)
  local useVirtual = false
  if useVirtual then
    if self.lastSelectIndex then
      local lastSelectLuaIndex = self.widgets.MapList:itemIndexToChildIndex(self.lastSelectIndex - 1)
      local amount = self.widgets.MapList:numChildren()
      if 0 <= lastSelectLuaIndex and lastSelectLuaIndex < amount then
        local cell = self.widgets.MapList:getChildAt(lastSelectLuaIndex)
        local selectBG = cell:getChild("SelectBg")
        selectBG:setVisible(false)
      end
    end
    local childIndex = self.widgets.MapList:itemIndexToChildIndex(index - 1)
    local cell = self.widgets.MapList:getChildAt(childIndex)
    local selectBG = cell:getChild("SelectBg")
    selectBG:setVisible(true)
    self.lastSelectIndex = index
  else
    for i = 1, totalNum do
      local cell = cellList[i]
      if cell then
        local selectBG = cell:getChild("SelectBg")
        if selectBG then
          if i == index then
            selectBG:setVisible(true)
          else
            selectBG:setVisible(false)
          end
        end
      end
    end
  end
end

function MapArchiveListView:SetTouchMaskEnable(enableTouch)
  self.widgets.touchMask:setTouchable(enableTouch)
end

function MapArchiveListView:getGuideTargetNode(guideId, params)
  if guideId == EGuideId.Archive_Focus_MyMap_Exit_V2 or guideId == EGuideId.Archive_Focus_MyMap_V2 then
    return self.guideTarget.MyFirstWorld
  elseif guideId == EGuideId.Archive_Focus_CreateMap_Exit_V2 or guideId == EGuideId.Archive_Focus_CreateMap_V2 then
    return self.guideTarget.CreateWorld
  elseif guideId == EGuideId.Archive_Focus_CreateType_V2 then
    return self.guideTarget.CreateWorldType1
  elseif guideId == EGuideId.Archive_Focus_StartGame_V2 then
    return self.guideTarget.StartGame
  elseif guideId == EGuideId.Archive_Focus_DownloadMap_V2 then
    return self.guideTarget.MyFirstWorld
  end
  return nil
end

function MapArchiveListView:UpdateCellProgress(index, itemData, progressData, cellList)
  local cell = cellList[index]
  if cell then
    local ProgressBar = cell:getChild("ProgressBar")
    if ProgressBar then
      if progressData.showProgressBar then
        ProgressBar:setVisible(true)
        ProgressBar:setValue(1 * progressData.progressValue)
      else
        ProgressBar:setVisible(false)
      end
    end
  end
end

function MapArchiveListView:ReFreshUploadAndDownloadProgress(owid)
  local worldInfo = AccountManager:findWorldDesc(owid)
  if worldInfo ~= nil then
    local isDownLoad = GetInst("lobbyDataManager"):IsDownLoadMapArchive(worldInfo)
    local isMyMapArchive = GetInst("lobbyDataManager"):IsMyOwnMapArchive(worldInfo)
    do return end
    local showProgressBar = false
    local progressValue = 0
    local upLoadBtn = self:GetChild("UploadBtn", self.introduceTab)
    local loadDownloadBkg = self:GetChild("ProgressBarBkg", self.PauseDownLoadBtn)
    local loadDownloadBar = self:GetChild("UploadProgressTex", self.PauseDownLoadBtn)
    if worldInfo.openpushtype == 6 then
      loadDownloadBkg = self:GetChild("ProgressBarBkg", self.ResumDownLoadBtn)
      loadDownloadBar = self:GetChild("UploadProgressTex", self.ResumDownLoadBtn)
    end
    if isMyMapArchive then
      if worldInfo.openpushtype == 1 then
        progressValue = 1 * worldInfo.openpushprocess
        showProgressBar = true
      elseif worldInfo.openpushtype == 2 then
        progressValue = 0.68 * worldInfo.openpushprocess
        showProgressBar = true
      elseif worldInfo.open == 0 then
        if worldInfo.openpushtype == 0 or worldInfo.openpushtype == 3 then
          showProgressBar = false
        end
      elseif 0 <= worldInfo.open and (worldInfo.open == 2 or worldInfo.openpushtype == 0 or worldInfo.openpushtype == 3) then
        showProgressBar = false
      end
    end
    DebugMapArchiveLog("showProgressBar", showProgressBar)
    DebugMapArchiveLog("progressValue", progressValue)
  else
  end
end

function MapArchiveListView:SetScrollTextRun(index)
  for idx, value in ipairs(self.cellComponentList) do
    if self.cellComponentList[idx] and self.cellComponentList[idx].ScrollTextControl then
      if idx == index then
        self.cellComponentList[idx].ScrollTextControl:SetScrollEnable(true)
      else
        self.cellComponentList[idx].ScrollTextControl:SetScrollEnable(false)
      end
    end
  end
end
