local GameTemplatePanelCtrl = Class("GameTemplatePanelCtrl", ClassList.UIBaseCtrl)

function GameTemplatePanelCtrl:Create(param)
  return ClassList.GameTemplatePanelCtrl.new(param)
end

function GameTemplatePanelCtrl:Init(param)
  self.super:Init(param)
end

function GameTemplatePanelCtrl:Start()
  self.super:Start()
  self.view:Start()
  self:RefreshBtnStateScheduler()
end

function GameTemplatePanelCtrl:Refresh()
  self.super:Refresh()
  self:RefreshList()
  standReportEvent("301", "MINI_WORKSHOP_STARTCREATE", "-", "view")
end

function GameTemplatePanelCtrl:Reset()
  self:ResetRuleFramePos(false)
  self.super:Reset()
end

function GameTemplatePanelCtrl:RefreshList()
  local listCount = self.model:GetGameTemplateCount()
  self.view.widgets.templateList:setVirtual()
  self.view.widgets.templateList:setNumItems(listCount)
end

function GameTemplatePanelCtrl:RefreshBtnStateScheduler()
  GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
    local gameTemplatePanel = GetInst("MiniUIManager"):GetUI("GameTemplatePanelAutoGen")
    if not (gameTemplatePanel and gameTemplatePanel.ctrl and gameTemplatePanel.ctrl.view) or not gameTemplatePanel.ctrl.model then
      return
    end
    local templateData = gameTemplatePanel.ctrl.model:GetCurClickMapInfo()
    if not templateData then
      gameTemplatePanel.ctrl.view:RefreshBottomBtnVisible(false, false, false, false)
      return
    end
    if not CSOWorld or not CSOWorld.getDownloadDevTempWorldState then
      return
    end
    local buttontype, progress, isWaiting = CSOWorld:getDownloadDevTempWorldState(templateData, 0, 0, false)
    local isStartGameVisible = false
    local isDownloadVisible = false
    local isDeleteVisible = false
    local isProgressVisible = false
    if buttontype == DOWNBTN_DOWNLOAD then
      isDownloadVisible = false
    elseif buttontype == DOWNBTN_ENTERWORLD then
      isStartGameVisible = true
      if gameTemplatePanel.ctrl:IsSelfUploadOfficialMap() then
        isDeleteVisible = false
      end
    else
      isProgressVisible = true
    end
    gameTemplatePanel.ctrl.view:RefreshBottomBtnVisible(isStartGameVisible, isDownloadVisible, isDeleteVisible, isProgressVisible)
    if isProgressVisible then
      gameTemplatePanel.ctrl.view:UpdateDownloadPregress(progress)
    end
  end, 0.01, -1, 0, false)
end

function GameTemplatePanelCtrl:FGUIHandleEvent(eventName)
end

function GameTemplatePanelCtrl:GetListClickItemIndex(context)
  if not context then
    return -1
  end
  if not context.getData then
    return -1
  end
  local clickViewItem = tolua.cast(context:getData(), "miniui.GComponent")
  if not clickViewItem then
    return -1
  end
  local viewIndex = self.view.widgets.templateList:getChildIndex(clickViewItem)
  if viewIndex < 0 or viewIndex >= self.view.widgets.templateList:getNumItems() then
    return -1
  end
  local index = self.view.widgets.templateList:childIndexToItemIndex(viewIndex)
  return index
end

function GameTemplatePanelCtrl:IsSelfUploadOfficialMap()
  local templateData = self.model:GetCurClickMapInfo()
  if not templateData then
    return false
  end
  if not templateData.owid then
    return false
  end
  local officialWorldDesc = self.model:GetWorldDescById(templateData.owid)
  if not officialWorldDesc then
    return false
  end
  if not officialWorldDesc.realowneruin then
    return false
  end
  if officialWorldDesc.realowneruin == AccountManager:getUin() then
    return true
  end
  return false
end

function GameTemplatePanelCtrl:TemplateListItemRenderer(comp, idx, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  if not itemObj then
    return
  end
  local templateData = self.model:GetGameTemplateItemByIndex(idx)
  templateData.temptype = 3
  if not templateData then
    return
  end
  self.view:UpdateListItemTitle(itemObj, templateData.name)
  local isFirstItem = idx == 0
  self.view:FirstListItemViewVisible(isFirstItem, itemObj)
  if templateData.UseOldDevelopMode then
    return
  end
  
  local function DownloadThumbnailCallback(status, errcode, filepath, userdata)
    if not filepath then
      return
    end
    if not status == NewMiniWorksServiceDownloadStatus.downloadSucess then
      return
    end
    local gameTemplatePanel = GetInst("MiniUIManager"):GetUI("GameTemplatePanelAutoGen")
    if not (gameTemplatePanel and gameTemplatePanel.ctrl) or not gameTemplatePanel.ctrl.view then
      return
    end
    if gameTemplatePanel.ctrl.view.UpdateListItemThumbnail then
      gameTemplatePanel.ctrl.view:UpdateListItemThumbnail(itemObj, filepath)
    end
  end
  
  GetInst("NewMiniWorksService"):GetMapThumbnail(templateData, nil, DownloadThumbnailCallback)
end

function GameTemplatePanelCtrl:TemplateListClickItem(obj, context)
  local clickIndex = self:GetListClickItemIndex(context)
  if clickIndex == -1 then
    return
  end
  local clickItem = tolua.cast(context:getData(), "miniui.GObject")
  if not clickItem then
    return
  end
  if not self:IsArchiveNumValid() then
    self.model:SetCurClickMapInfo(nil)
    self.view:SetClickItemCheckBkgVisible(clickItem, false)
    return
  end
  self.view:SetClickItemCheckBkgVisible(clickItem, true)
  if clickIndex == 0 then
    self.model:SetCurClickMapInfo(nil)
    if not CreateWorldData then
      CreateWorldFrameReset()
    end
    if GetcreatingWorldModInfo() == nil and ModEditorMgr:requestCreateTempMapMod() == true then
      local creatingWorldModInfo = {}
      local uuid = ModEditorMgr:getCurrentEditModUuid()
      creatingWorldModInfo.defaultMapModUuid = uuid
      creatingWorldModInfo.componentCount = 0
      creatingWorldModInfo.modCount = 0
      SetcreatingWorldModInfo(creatingWorldModInfo)
    end
    CreateWorldFrameAdvancedSetBtn_OnClick()
    self:ResetRuleFramePos(true)
    if getglobal("CreateWorldRuleFrameBgMask") then
      getglobal("CreateWorldRuleFrameBgMask"):Show()
    end
    if getglobal("CreateWorldRuleFrameClickIntercept") then
      getglobal("CreateWorldRuleFrameClickIntercept"):Show()
    end
    standReportEvent("301", "MINI_WORKSHOP_STARTCREATE", "CustomMap", "click")
    return
  end
  local templateData = self.model:GetGameTemplateItemByIndex(clickIndex)
  if not templateData then
    self.model:SetCurClickMapInfo(nil)
    return
  end
  self.model:SetCurClickMapInfo(templateData)
  self:DownloadBtnClick()
  standReportEvent("301", "MINI_WORKSHOP_STARTCREATE", "TemplateMap", "click")
end

function GameTemplatePanelCtrl:IsArchiveNumValid()
  if GetCreateArchiveNum() >= CreateArchiveMaxNum() then
    if CanShowNotEnoughArchiveWithOperate(nil) then
      return false
    end
    local text = GetS(10)
    MessageBox(4, text)
    GetInst("MessageBoxFrameMgr"):SetClientString("\229\136\155\229\187\186\229\156\176\229\155\190\228\184\138\233\153\144")
    return false
  end
  return true
end

function GameTemplatePanelCtrl:ResetRuleFramePos(isOffset)
  local createRuleFrameBottomBkg = getglobal("CreateWorldRuleFrameBottomBkg")
  if not createRuleFrameBottomBkg then
    return
  end
  if isOffset then
    createRuleFrameBottomBkg:SetPoint("center", "CreateWorldRuleFrame", "center", 0, 22)
  else
    createRuleFrameBottomBkg:SetPoint("center", "CreateWorldRuleFrame", "center", 56, 12)
  end
end

function GameTemplatePanelCtrl:DownloadBtnClick()
  local templateData = self.model:GetCurClickMapInfo()
  if not templateData then
    return
  end
  if not CSOWorld or not CSOWorld.getDownloadDevTempWorldState then
    return
  end
  local buttontype = CSOWorld:getDownloadDevTempWorldState(templateData, 0, 0, false)
  if DOWNBTN_CONTINUE_DOWNLOAD == buttontype then
    CSOWorld:ContinueDownloadMap(templateData)
  elseif DOWNBTN_DOWNLOAD == buttontype then
    CSOWorld:DownloadMap(templateData)
  end
end

function GameTemplatePanelCtrl:StartGameBtnClick(obj, context)
  standReportEvent("301", "MINI_WORKSHOP_STARTCREATE", "StartGame", "click")
  local templateData = self.model:GetCurClickMapInfo()
  if not templateData then
    return
  end
  local worldDesc = self.model:GetWorldDescById(templateData.owid)
  if not worldDesc then
    return
  end
  if worldDesc.TempType ~= 3 then
    return
  end
  
  local function RespUseTempMap(wid, wid2, ts, sign)
    if not WorldArchiveMgr or not WorldArchiveMgr.requestCreateWorldByDevTemp then
      return
    end
    local mapIndex = GetInst("SimpleLocalData"):GetTempNameIndexByOwid(templateData.owid)
    local mapNewName = templateData.name .. mapIndex
    local result = WorldArchiveMgr:requestCreateWorldByDevTemp(wid, wid2, mapNewName, ts, sign)
    if not AccountManager.requestEnterWorld then
      return
    end
    if result == 0 and AccountManager:requestEnterWorld(wid2 or 0) then
      standReportEvent("301", "MINI_WORKSHOP_STARTCREATE", "StartGame", "view")
      local standbyParam = {
        0,
        1,
        1
      }
      if self:IsSelfUploadOfficialMap() then
        standbyParam[1] = 1
      else
        standbyParam[1] = 2
      end
      standbyParam[3] = templateData.worldtype or templateData.gameLabel or 0
      local standby1Report = table.concat(standbyParam, "")
      standReportEvent("301", "MINI_WORKSHOP_STARTCREATE", "StartGame", "game_open", {
        cid = tostring(templateData.owid),
        standby1 = standby1Report,
        standby2 = tostring(mapNewName)
      })
      GetInst("MiniUIManager"):CloseUI("GameTemplatePanelAutoGen")
      GetInst("UIManager"):HideAll()
      UIFrameMgr:hideAllFrame()
      ShowLoadingFrame()
      self:statisticsUseDevTempResult(wid2)
      local cInterface = GetInst("CreationCenterInterface")
      if cInterface and cInterface.EnterGameCloseCreationCenterFrames then
        cInterface:EnterGameCloseCreationCenterFrames()
      end
    end
  end
  
  ReqUseTempMap(worldDesc.fromowid, templateData.owid, RespUseTempMap)
end

function GameTemplatePanelCtrl:CloseBtnClick(obj, context)
  standReportEvent("301", "MINI_WORKSHOP_STARTCREATE", "Reteurn", "click")
  GetInst("MiniUIManager"):CloseUI("GameTemplatePanelAutoGen")
  JsBridge:PopFunction()
end

function GameTemplatePanelCtrl:DeleteTemplateBtnClick(obj, context)
  if IsStandAloneMode() then
    return
  end
  local templateData = self.model:GetCurClickMapInfo()
  if not templateData then
    return
  end
  if not templateData.owid then
    return
  end
  local worldInfo = self.model:GetWorldDescById(templateData.owid)
  if not worldInfo then
    return
  end
  if worldInfo and worldInfo.openpushtype >= 4 then
    ShowGameTips(GetS(15), 3)
    return
  end
  if worldInfo.openpushtype == 3 then
    ShowGameTips("empty world", 3)
    return
  end
  if not worldInfo.worldid or type(worldInfo.worldid) ~= "number" then
    return
  end
  if AccountManager:requestOpenOWorld(templateData.owid, 0) then
    ShowGameTips(GetS(515), 3)
    self:ModifyMapTempTypeValue(worldInfo)
    AccountManager:requestDeleteWorld(worldInfo.worldid)
    self.model:SetCurClickMapInfo(nil)
    threadpool:delay(0.5, function()
      getOfficialRankTemplateList()
    end)
  end
end

function GameTemplatePanelCtrl:ModifyMapTempTypeValue(mapInfo)
  if not mapInfo or type(mapInfo.TempType) ~= "number" then
    return
  end
  WorldArchiveMgr:reqDeleteDevTempWorld(mapInfo.worldid)
end

function GameTemplatePanelCtrl:statisticsUseDevTempResult(pNewOwid)
  local worlddesc = AccountManager:getMyWorldList():findWorldDesc(pNewOwid)
  local _gid = 0
  local _pid = 0
  if worlddesc then
    _gid = worlddesc.pwid
    _pid = worlddesc.pwid
  end
end
