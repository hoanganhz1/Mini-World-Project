local BirthdayPartyLetterCtrl = Class("BirthdayPartyLetterCtrl", ClassList.UIBaseCtrl)

function BirthdayPartyLetterCtrl:Create(params)
  return ClassList.BirthdayPartyLetterCtrl.new(params)
end

function BirthdayPartyLetterCtrl:Init(params)
  self.super:Init(params)
  print("=======BirthdayPartyLetterCtrl:Init()=======")
  self.define.monthListViewFag = 1
  self.define.dayListViewFag = 2
  self.define.maxDressCfgNum = 4
  self.define.actorView = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      0,
      -320
    }
  }
  self.define.dressShowCfgs = {
    {
      bg1Show = {false},
      flip = {false},
      bgOffX = {-13}
    },
    {
      bg1Show = {false, false},
      flip = {false, true},
      bgOffX = {-13, 13}
    },
    {
      bg1Show = {
        true,
        false,
        true
      },
      flip = {
        false,
        false,
        true
      },
      bgOffX = {
        -22,
        -13,
        22
      }
    },
    {
      bg1Show = {
        true,
        false,
        false,
        true
      },
      flip = {
        false,
        false,
        true,
        true
      },
      bgOffX = {
        -22,
        -13,
        13,
        22
      }
    }
  }
  self.define.monthDayCfgs = {}
  self.define.dayCfgs = {}
  for index = 1, 12 do
    self.define.monthDayCfgs[#self.define.monthDayCfgs + 1] = index
    local dayNum = 31
    local dayCfg = {}
    if index == 4 or index == 6 or index == 9 or index == 11 then
      dayNum = 30
    elseif index == 2 then
      dayNum = 29
    end
    for j = 1, dayNum do
      dayCfg[#dayCfg + 1] = j
    end
    self.define.dayCfgs[#self.define.dayCfgs + 1] = dayCfg
  end
  self.define.BIRTHDAY_HOMEPAGE = "BIRTHDAY_HOMEPAGE"
  self.define.BIRTHDAY_RECEIVE = "BIRTHDAY_RECEIVE"
end

function BirthdayPartyLetterCtrl:Start()
end

function BirthdayPartyLetterCtrl:Refresh()
  self.view:Refresh()
  self:StartLetterShow()
end

function BirthdayPartyLetterCtrl:Reset()
  self.super:Reset()
end

function BirthdayPartyLetterCtrl:StartLetterShow()
  self:HideSureContainerView()
  self.view:CloseInviteContainerView()
  self:RefreshAwardBtStatus()
  self.view:ShowContainerView()
  self:RefreshLetterMonDay()
  self.view:RefreshMonthCfgs(self:GetListViewItemNum(true))
  local skinCfgs = self.model:GetLetterCfg().show_skin or {}
  self.view:RefreshAllDressView(skinCfgs)
  self.view:SelectDressView(self.model:GetSelectResult().dress or 1, #skinCfgs)
  self.view:ClearHotShow()
  self.view:SetPolicyHint(self.model:GetLetterCfg().policyHint)
  for index = 1, #skinCfgs do
    self:ReportLetterStandData(self.define.BIRTHDAY_HOMEPAGE, "Dress", "view", {
      standby1 = tostring(skinCfgs[index].skinID or 0)
    })
  end
  local dressCfg = self.model:GetSelectDressCfg() or {}
  self:ReportLetterStandData(self.define.BIRTHDAY_HOMEPAGE, "Dress", "click", {
    standby1 = tostring(dressCfg.skinID or 0)
  })
  self:ReportLetterStandData(self.define.BIRTHDAY_HOMEPAGE, "-", "view")
  if self.model:GetFrom() == "mobpush" then
    standReportEvent("9923", "BACKFLOW", "Birthday_Party", "view", {standby1 = 1, standby2 = 0})
  elseif self.model:GetFrom() == "share" then
    standReportEvent("9923", "BACKFLOW", "Birthday_Party", "view", {standby1 = 0})
  end
end

function BirthdayPartyLetterCtrl:RefreshPlayerData(datas)
  self.model:RefreshPlayerData(datas or {})
end

function BirthdayPartyLetterCtrl:RefreshAwardBtStatus()
  local playerData = self.model:GetPlayerData() or {}
  local status = playerData.IsJoin or false
  self:SetAwardBtStatus(status)
end

function BirthdayPartyLetterCtrl:SetAwardBtStatus(status)
  status = status or false
  if status then
    self.view:SetAwardBt(true)
  else
    self.view:SetAwardBt(false)
  end
end

function BirthdayPartyLetterCtrl:RefreshLetterMonDay()
  local monDayResult = self.model:GetSelectResult()
  local mon = monDayResult.month or 0
  local day = monDayResult.day or 0
  local monStr = 0 < mon and GetS(4850 + mon - 1) or ""
  local dayStr = 0 < day and tostring(day) or ""
  self.view:RefreshListResultTxt(monStr, dayStr)
  local selectConstellationCallback = self.model:GetSelectConstellationCallback()
  if selectConstellationCallback then
    selectConstellationCallback(mon, day)
  end
end

function BirthdayPartyLetterCtrl:RefreshConstellation(desc)
  self.view:SetConstellationTxt(desc)
end

function BirthdayPartyLetterCtrl:GetAwards_OnClick()
  if self.model:GetPlayerData().IsJoin then
    return
  end
  if self.model:CheckSelectValid() then
    local dressCfg = self.model:GetSelectDressCfg() or {}
    self.view:ShowSureContainerView()
    self.view:RefreshSureContainerView(dressCfg)
    local selectResult = self.model:GetSelectResult()
    local mon = string.format("%02d", selectResult.month or 0)
    local day = string.format("%02d", selectResult.day or 0)
    self:ReportLetterStandData(self.define.BIRTHDAY_HOMEPAGE, "Receive", "click", {
      standby1 = tostring(dressCfg.skinID or 0),
      standby2 = mon + "-" + day
    })
    self:ReportLetterStandData(self.define.BIRTHDAY_RECEIVE, "-", "view", {
      standby1 = tostring(dressCfg.skinID or 0)
    })
  else
    MessageBox(4, GetS(110069))
  end
end

function BirthdayPartyLetterCtrl:AwardBack_OnClick()
  self:HideSureContainerView()
  local dressCfg = self.model:GetSelectDressCfg() or {}
  self:ReportLetterStandData(self.define.BIRTHDAY_RECEIVE, "Return", "click", {
    standby1 = tostring(dressCfg.skinID or 0)
  })
end

function BirthdayPartyLetterCtrl:HideSureContainerView()
  self.view:CloseSureContainerView()
end

function BirthdayPartyLetterCtrl:AwardSure_OnClick()
  self:SetAwardBtStatus(false)
  local resultCallback = self.model:GetSelectResultCallback()
  if resultCallback then
    resultCallback(self.model:GetSelectResult())
  end
  local dressCfg = self.model:GetSelectDressCfg() or {}
  self:ReportLetterStandData(self.define.BIRTHDAY_RECEIVE, "Sure", "click", {
    standby1 = tostring(dressCfg.skinID or 0)
  })
end

function BirthdayPartyLetterCtrl:BirthdaySelectPull_OnClick()
  local listViewContiner = this:GetParentFrame()
  self.view:ClickListView(listViewContiner)
  self.view:RefreshDayCfgs(self:GetListViewItemNum(false), true)
end

function BirthdayPartyLetterCtrl:BirthdaySelect_OnMouseDown()
  self.view:RefreshListItemFontColor(this, true)
end

function BirthdayPartyLetterCtrl:BirthdaySelect_OnMouseUp()
  self.view:RefreshListItemFontColor(this, false)
end

function BirthdayPartyLetterCtrl:BirthdaySelect_OnClick()
  local index = this:GetClientID()
  local listView = this:GetParentFrame()
  if self.view:IsMonthListView(listView) then
    local monDayResult = self.model:GetSelectResult()
    local preMon = monDayResult.month or 0
    local preDayCfg = self.define.dayCfgs[preMon] or {}
    local preDayLastNum = #preDayCfg
    local curMon = index + 1
    local curDayCfg = self.define.dayCfgs[curMon] or {}
    local curDayLastNum = #curDayCfg
    if preDayLastNum > curDayLastNum then
      self.model:SetSelectResult("day", curDayLastNum)
    end
    self.view:ClickListView(listView:GetParentFrame())
    self.model:SetSelectResult("month", curMon)
  else
    self.model:SetSelectResult("day", index + 1)
    self.view:ClickListView(listView:GetParentFrame())
  end
  self:RefreshLetterMonDay()
end

function BirthdayPartyLetterCtrl:GetListViewItemNum(bMonth)
  local listNum = #self.define.monthDayCfgs
  if not bMonth then
    local curSelMon = self.model:GetSelectResult().month or 0
    local dayCfg = self.define.dayCfgs[curSelMon] or {}
    listNum = #dayCfg
  end
  return listNum
end

function BirthdayPartyLetterCtrl:DressUp_OnMouseDown()
  local modelView = self.view:GetModelView(this:GetParentFrame())
  if modelView then
    self.model:SetModleViewAngle(modelView:getRotateAngle())
  end
end

function BirthdayPartyLetterCtrl:DressUp_OnMouseMove()
  local modelView = self.view:GetModelView(this:GetParentFrame())
  if not modelView then
    return
  end
  local posX = modelView:getActorPosX()
  local posY = modelView:getActorPosY()
  if arg1 > posX - 170 and arg1 < posX + 170 and arg2 > posY - 410 and arg2 < posY + 30 then
    local angle = (arg1 - arg3) * 1
    if 360 < angle then
      angle = angle - 360
    end
    if angle < -360 then
      angle = angle + 360
    end
    angle = angle + self.model:GetModleViewAngle()
    modelView:setRotateAngle(angle)
  end
end

function BirthdayPartyLetterCtrl:DressSelect_OnClick()
  local idx = this:GetParentFrame():GetClientID()
  local skinCfgs = self.model:GetLetterCfg().show_skin or {}
  if self.view:SelectDressView(idx, #skinCfgs) then
    local skinCfg = skinCfgs[idx]
    if skinCfg and skinCfg.skinID and 0 ~= AccountManager:getAccountData():getSkinTime(skinCfg.skinID) then
      ShowGameTips(GetS(110082))
    end
    self.model:SetSelectResult("dress", idx)
    local dressCfg = self.model:GetSelectDressCfg() or {}
    self:ReportLetterStandData(self.define.BIRTHDAY_HOMEPAGE, "Dress", "click", {
      standby1 = tostring(dressCfg.skinID or 0)
    })
  end
end

function BirthdayPartyLetterCtrl:HelpTips_OnClick()
  self.view:ClickHelpView()
  self:ReportLetterStandData(self.define.BIRTHDAY_HOMEPAGE, "Question", "click")
end

function BirthdayPartyLetterCtrl:CloseView_OnClick()
  local idx = this:GetClientID()
  if idx == 1 then
    self:HideView()
    self:ReportLetterStandData(self.define.BIRTHDAY_HOMEPAGE, "Close", "click")
  elseif idx == 2 then
    self:InviteSure_OnClick()
  end
end

function BirthdayPartyLetterCtrl:HideView()
  GetInst("UIManager"):Close("BirthdayPartyLetter")
end

function BirthdayPartyLetterCtrl:OpenInviteDlg()
  self:HideSureContainerView()
  self.view:ShowInviteContainerView()
end

function BirthdayPartyLetterCtrl:InviteSure_OnClick()
  self.view:CloseInviteContainerView()
  self:HideView()
  local refreshIconCallback = self.model:GetRefreshIconCallback()
  if refreshIconCallback then
    refreshIconCallback()
  end
end

function BirthdayPartyLetterCtrl:TableCellAtIndex(tableView, idx)
  local listData = self.define.monthDayCfgs
  local isMonthListView = self.view:IsMonthListView(tableView)
  if not isMonthListView then
    local curSelMon = self.model:GetSelectResult().month or 0
    listData = self.define.dayCfgs[curSelMon] or {}
  end
  if #listData == 0 then
    return nil
  end
  local cell, index = tableView:dequeueCell(0)
  if not cell then
    local parentName = self.view:GetListViewName(tableView)
    local cell_name = parentName .. "Item" .. index
    cell = UIFrameMgr:CreateFrameByTemplate("Button", cell_name, "BirthdayLetterListViewItemTemplate", parentName)
  else
    cell:Show()
  end
  local text = tostring(listData[idx + 1])
  if isMonthListView then
    text = GetS(4850 + listData[idx + 1] - 1)
  end
  self.view:RefreshListItem(cell, text)
  if cell then
    cell:SetClientID(idx + 1)
  end
  return cell
end

function BirthdayPartyLetterCtrl:NumberOfCellsInTableView(tableView)
  local isMonthListView = self.view:IsMonthListView(tableView)
  return self:GetListViewItemNum(isMonthListView)
end

function BirthdayPartyLetterCtrl:TableCellSizeForIndex(tableView, idx)
  return 0, 0, 153, 56
end

function BirthdayPartyLetterCtrl:TableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function BirthdayPartyLetterCtrl:ReportLetterStandData(cID, oID, evCode, evTb)
  standReportEvent("9801", cID, oID, evCode, evTb)
end
