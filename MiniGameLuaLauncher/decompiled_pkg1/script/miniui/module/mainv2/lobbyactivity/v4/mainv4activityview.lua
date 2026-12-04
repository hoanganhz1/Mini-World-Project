local MainV4ActivityView = Class("MainV4ActivityView", ClassList.MainV2ActivityView)

local function getAttachNode(rootNode, modelIndex)
  local attachNode = rootNode:getChildByPath("list_submodule" .. modelIndex)
  return attachNode
end

function MainV4ActivityView:initActivityBar()
  local ActivityCfg = self:GetActivityInfo()
  self.activityList = nil
  if not ActivityCfg or not ActivityCfg.Index then
    MiniLog("MainV4ActivityView Error: not activity list index config")
    return
  end
  self.activityList = getAttachNode(self.rootNode, ActivityCfg.Index)
end

function MainV4ActivityView:GetActivityInfo()
  return {
    FixedShowId = {
      [10003] = true
    },
    Index = 2,
    AcivityIDList = {
      [G_V2LobbyConstants.EUIType.BP] = {ID = 10003},
      [G_V2LobbyConstants.EUIType.Welfare] = {ID = 3}
    },
    StringInfo = {
      [10005] = 30011,
      [10004] = 395,
      [10002] = 35570,
      [10007] = 41158,
      [10001] = 35851,
      [10000] = 50142
    },
    txtWidthInfo = {
      [10001] = 90
    }
  }
end

function MainV4ActivityView:addActivityBtn(info)
  if not self.activityList then
    return
  end
  if not self.activityBtnPool then
    self.activityBtnPool = {}
  end
  if not self.entryIdBtn then
    self.entryIdBtn = {}
  end
  print("[\233\133\141\231\189\174\229\140\150-\230\180\187\229\138\168]infoId=", info.ID, ",frameName=", info.FrameName)
  local ActivityCfg = self:GetActivityInfo()
  if ActivityCfg.FixedShowId[info.ID] then
    return
  end
  local cell = self.activityBtnPool[info.ID]
  local cellName = ""
  if ActivityCfg.StringInfo and ActivityCfg.StringInfo[info.ID] then
    cellName = GetS(ActivityCfg.StringInfo[info.ID])
  end
  cell = MainLobbyMgr:addBtnFromCfg(self.activityList, {
    uiName = "btn_icon",
    id = info.ID
  }, "ui://mainv4lobby")
  local activityName
  if info.activityCfg then
    activityName = CanViewActivity:GetCfgLanguageName(info.activityCfg)
  end
  if activityName then
    cell:setText(activityName)
  else
    cell:setText(cellName)
  end
  self:SetTimeTip(info, cell)
  self.activityBtnPool[info.ID] = cell
  if info.activityCfg then
    self.entryIdBtn[info.activityCfg.id] = cell
  end
  self:SetBtnShow(cell, info)
  if ActivityCfg.txtWidthInfo[info.ID] then
    local title = cell:getChild("title")
    title:setWidth(ActivityCfg.txtWidthInfo[info.ID])
  end
  if cell and not tolua.isnull(cell) then
    local btnIcon = cell:getChild("icon")
    if info.icon and info.icon ~= "" then
      btnIcon:setURL(info.icon)
    end
    if info.activityCfg and info.activityCfg then
      MiniLog("info.activityCfg is", TableToStr(info.activityCfg))
      local imgUrl = CanViewActivity:GetCfgLanguageUrl(info.activityCfg)
      self:DownloadPicAndSet(btnIcon, imgUrl)
    end
  end
end

function MainV4ActivityView:addFixedBtn()
  if not self.activityBtnPool then
    return
  end
  local ActivityCfg = self:GetActivityInfo()
  if ActivityCfg.AcivityIDList then
    for uiType, info in pairs(ActivityCfg.AcivityIDList) do
      local activityId = info.ID
      local cell = activityId and self.activityBtnPool[activityId] or nil
      if not cell or tolua.isnull(cell) then
        local info = MainLobbyMgr:GetMainUIAttribute(uiType)
        local btn = MainLobbyMgr:addBtnFromCfg(self.activityList, info, "ui://mainv4lobby")
        local lastSaveData = btn:getCustomData()
        local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
        MiniUIEventDispatcher:addEventListener(btn, UIEventType_Click, function()
          self:onClickBtn(btn)
        end)
        local btnInfo = {btnId = uiType, activityId = nil}
        btn:setCustomData(btnInfo)
        if activityId then
          self.activityBtnPool[activityId] = btn
        end
      end
    end
  end
end

function MainV4ActivityView:onClickBtn(context)
  if uiType == G_V2LobbyConstants.EUIType.ActivityBar then
    if not self:isAllowUIClick() then
      return
    end
  elseif not self:isAllowLogicClick() then
    return
  end
  local customData = context:getCustomData()
  local uiType = customData.btnId
  local activityId = customData.activityId
  local activityInfo = self.owner.model:getActivityInfoById(uiType)
  if activityInfo and activityInfo.clickFunc then
    activityInfo.clickFunc(activityId)
    return
  end
  local info = MainLobbyMgr:GetMainUIAttribute(uiType)
  local lobbyCtrl = MainLobbyMgr:GetLobbyUI()
  MiniLog("[onOpenUI]uiType=", uiType)
  if lobbyCtrl and lobbyCtrl.doOpenUI then
    lobbyCtrl:doOpenUI(uiType, info)
  end
end

function MainV4ActivityView:SetBtnShow(cell, activityInfo)
  if activityInfo.FrameName then
    cell:setName("activity_" .. activityInfo.FrameName)
  end
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local lastSaveData = cell:getCustomData()
  local btnInfo = {
    btnId = activityInfo.ID,
    activityId = activityInfo.activityCfg and activityInfo.activityCfg.id or nil
  }
  cell:setCustomData(btnInfo)
  if lastSaveData then
    return
  end
  MiniUIEventDispatcher:addEventListener(cell, UIEventType_Click, function()
    self:onClickBtn(cell)
  end)
end

function MainV4ActivityView:ShowActivityBar()
end

function MainV4ActivityView:HideAllActivityBtn()
  self.activityList:removeChildrenToPool(0, self.activityList:getNumItems())
  self.activityBtnPool = {}
end

function MainV4ActivityView:openActivityBar()
end

function MainV4ActivityView:hideActivityBarNow()
end

function MainV4ActivityView:hideActivityBar()
end

function MainV4ActivityView:playActivityBarTween()
end

function MainV4ActivityView:getActivityCount()
end
