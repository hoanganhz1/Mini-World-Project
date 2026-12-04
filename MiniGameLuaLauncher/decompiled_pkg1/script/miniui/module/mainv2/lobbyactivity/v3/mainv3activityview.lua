local MainV3ActivityView = Class("MainV3ActivityView", ClassList.MainV2ActivityView)

local function getAttachNode(rootNode, modelIndex)
  local attachNode = rootNode:getChildByPath("list_submodule" .. modelIndex)
  return attachNode
end

function MainV3ActivityView:initActivityBar()
  local ActivityCfg = self:GetActivityInfo()
  self.activityList1 = nil
  self.activityList2 = nil
  if not (ActivityCfg and ActivityCfg.Index1) or not ActivityCfg.Index2 then
    MiniLog("MainV3ActivityView Error: not activity list index config")
    return
  end
  self.activityList2 = getAttachNode(self.rootNode, ActivityCfg.Index2)
  self.activityList1 = getAttachNode(self.rootNode, ActivityCfg.Index1)
end

function MainV3ActivityView:GetActivityInfo()
  return {
    Index1 = 5,
    Index2 = 4,
    List1ActivityId = {
      [1083] = 1,
      [6] = 2,
      [10003] = 3,
      [10006] = 4
    },
    MapCanviewId = {
      [1083] = 1083,
      [6] = 6
    },
    stringInfo = {
      [10005] = 30011,
      [1083] = 3444,
      [10002] = 35570,
      [6] = 41158,
      [10001] = 35851,
      [10000] = 50142
    },
    txtWidthInfo = {
      [10001] = 90
    }
  }
end

function MainV3ActivityView:addActivityBtn(info)
  print("[\233\133\141\231\189\174\229\140\150-\230\180\187\229\138\168]info=", info.FrameName, info)
  local ActivityCfg = self:GetActivityInfo()
  local list1Info = ActivityCfg.List1ActivityId
  local activityList1Position = list1Info[info.ID]
  local addList = self.activityList2
  if activityList1Position then
    addList = self.activityList1
    local _MapCanviewId = ActivityCfg.MapCanviewId
    if _MapCanviewId then
      local canviewActivityCfg = info.activityCfg
      if not canviewActivityCfg or not canviewActivityCfg.ID then
        print("[\233\133\141\231\189\174\229\140\150-\230\180\187\229\138\168]\229\143\175\232\167\134\229\140\150\233\133\141\231\189\174\231\188\186ID", info.FrameName)
        return
      end
      local properties = canviewActivityCfg.properties
      if not properties then
        print("[\233\133\141\231\189\174\229\140\150-\230\180\187\229\138\168]properties is nil", info.FrameName)
        return
      end
      local jump = properties.jump
      if not jump then
        print("[\233\133\141\231\189\174\229\140\150-\230\180\187\229\138\168]jump is nil", info.FrameName)
        return
      end
      if _MapCanviewId[info.ID] and _MapCanviewId[info.ID] ~= jump.imageLinkCode then
        print("[\233\133\141\231\189\174\229\140\150-\230\180\187\229\138\168]ID\228\184\141\229\140\185\233\133\141 info.ID=", info.ID, jump.imageLinkCode)
        return
      end
      print("[\233\133\141\231\189\174\229\140\150-\230\180\187\229\138\168]\229\177\158\228\186\142\229\138\168\230\128\129\233\133\141\231\189\174 info.ID=", info.ID, jump.imageLinkCode)
    else
      return
    end
  end
  if not self.activityBtnPool then
    self.activityBtnPool = {}
  end
  if not self.entryIdBtn then
    self.entryIdBtn = {}
  end
  local cellName = ""
  if ActivityCfg.stringInfo[info.ID] then
    cellName = GetS(ActivityCfg.stringInfo[info.ID])
  end
  local cell = MainLobbyMgr:addBtnFromCfg(addList, {
    uiName = "btn_icon",
    id = info.ID
  }, "ui://mainv3lobby")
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
    MiniLog("title:setWidth", ActivityCfg.txtWidthInfo[info.ID])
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
  if info.showFunc then
    info.showFunc()
  end
end

function MainV3ActivityView:SetBtnShow(cell, activityInfo)
  if activityInfo.FrameName then
    cell:setName("activity_" .. activityInfo.FrameName)
  end
  local oldActivityId = cell:getCustomData()
  local btnInfo = {
    btnId = activityInfo.ID,
    activityId = activityInfo.activityCfg and activityInfo.activityCfg.id or nil
  }
  cell:setCustomData(btnInfo)
  if oldActivityId then
    return
  end
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListener(cell, UIEventType_Click, function()
    self:onClickActivityInfo(cell)
  end)
end

function MainV3ActivityView:onClickActivityInfo(btn)
  local btnInfo = btn:getCustomData()
  local btnId = btnInfo.btnId
  local activityId = btnInfo.activityId
  local activityInfo = self.owner.model:getActivityInfoById(btnId)
  if activityInfo then
    activityInfo.clickFunc(activityId)
  end
end

function MainV3ActivityView:ShowActivityBar()
end

function MainV3ActivityView:HideAllActivityBtn()
  if self.activityList2 then
    self.activityList2:removeChildrenToPool(0, self.activityList2:getNumItems())
  end
  if self.activityList1 then
    self.activityList1:removeChildrenToPool(0, self.activityList1:getNumItems())
  end
end

function MainV3ActivityView:openActivityBar()
end

function MainV3ActivityView:hideActivityBarNow()
end

function MainV3ActivityView:hideActivityBar()
end

function MainV3ActivityView:playActivityBarTween()
end

function MainV3ActivityView:getActivityCount()
end
