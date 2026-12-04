local MiniCenterCtrl = Class("MiniCenterCtrl", ClassList.UIBaseCtrl)

function MiniCenterCtrl:Create(param)
  return ClassList.MiniCenterCtrl.new(param)
end

function MiniCenterCtrl:Init(param)
  self.ActivitysBox = getglobal("MiniCenterActivitysBox")
  self.define.isRunThread = false
  self.define.activityBtns = {}
  self.define.offsetWidth = 648
  self.isShrink = false
  self.isActivityFirstShow = true
  self.define.isPlayAnim = false
end

function MiniCenterCtrl:Start()
  HeadCtrl:HeadInit()
end

function MiniCenterCtrl:Refresh()
  print("MiniCenterCtrl:Refresh()")
  self:UpdatePlayerModel()
  GetInst("MiniCenterConfig"):RequestConfig()
  local BtnTags = {1, 3}
  self.view:RefreshTopBarBtns(BtnTags)
  self:ViewDataReport(BtnTags, self.define.activityBtns)
  self:RefreshActivityBtns(self.define.activityBtns)
  threadpool:work(function()
    ShopInit()
  end)
  self:SetMiniCurrency()
  standReportEvent("10002", "CONTENT_PAGE_2", "", "view")
  UpdateUI_WaterMark("MiniCenterWaterMarkFrameFont")
end

function MiniCenterCtrl:Show()
  print("MiniCenterCtrl:Show()")
end

function MiniCenterCtrl:Hide()
  print("MiniCenterCtrl:Hide()")
end

function MiniCenterCtrl:RefreshActivityBtns(showBtnsTag)
  if showBtnsTag then
    local num = #showBtnsTag
    if 0 < num then
      self.define.activityBtns = showBtnsTag
      self.define.offsetWidth = 141 + 102 * (num - 1)
      if self.isActivityFirstShow then
        self.ActivitysBox:SetAnchorOffset(self.define.offsetWidth, 0)
        self.ActivitysBox:Hide()
      end
      self:ViewDataReport(nil, self.define.activityBtns)
      self.view:RefreshActivityBtns(showBtnsTag)
      self:ShrinkActivityBtns()
    end
  end
end

function MiniCenterCtrl:ShrinkActivityBtns()
  if self.isActivityFirstShow then
    self:ActivityPlus()
  end
  if not self.isShrink then
    threadpool:work(function()
      threadpool:wait(10)
      if HasUIFrame("MiniCenter") and not self.isShrink then
        self:ActivityPlus()
      end
    end)
  end
end

function MiniCenterCtrl:ViewDataReport(topBarBtnsTag, activityBtnsTag)
  if topBarBtnsTag then
    local numTag = #topBarBtnsTag
    for i = 1, numTag do
      self:DataReport(topBarBtnsTag[i], false)
    end
  end
  if activityBtnsTag then
    local numTag = #activityBtnsTag
    for i = 1, numTag do
      local btnTag = activityBtnsTag[i] + 20
      self:DataReport(btnTag, false)
    end
  end
end

function MiniCenterCtrl:TopBarBtnsClicked()
  local barBtnId = this:GetClientID()
  if barBtnId == 1 then
    self:Close()
    ShowMiniContent()
  elseif barBtnId == 2 then
    JumpToBeanConvertFrame()
  elseif barBtnId == 3 then
    JumpToMiniCoinRechargeFrame()
    self:IsStandAloneMode()
  elseif barBtnId == 4 then
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.advert, 1)
    self:IsStandAloneMode()
  elseif barBtnId == 5 then
    JumpToSettingFrame()
  elseif barBtnId == 6 then
    JumpToMailFrame()
  elseif barBtnId == 7 then
    JumpToFacebookThumbUp()
  end
  self:DataReport(barBtnId, true)
end

function MiniCenterCtrl:ActivityBtnsClicked()
  local barBtnId = this:GetClientID()
  if IsUIFrameShown(this:GetName() .. "RedTag") then
    self.view:ActivityBtnsRedDotIsShow(barBtnId, false)
    self.model:SetReddotNum(barBtnId)
  end
  if barBtnId == 1 then
    JumpToComeBack()
  elseif barBtnId == 2 then
    print("ActivityBtnsClicked2:", barBtnId)
    JumpToBattlePass()
  elseif barBtnId == 3 then
    GetInst("UIManager"):Open("FrindsPointsActivity")
    GetInst("FPADataManager"):ClickFriendPointActivityBtn()
  elseif barBtnId == 4 then
    JumpToHomeChest()
  elseif barBtnId == 5 then
    getglobal("ActivityMainFrame"):Show()
    ActivityMainFrame:TypeBtnOnClick(3)
  elseif barBtnId == 6 then
    JumpToMatch()
  end
  barBtnId = 20 + barBtnId
  self:DataReport(barBtnId, true)
end

function MiniCenterCtrl:Close()
  print("MiniCenterCtrl:Close()")
  self.define.isRunThread = false
  self.view:Hide()
  GetInst("UIManager"):Close(self.define.uiName)
end

function MiniCenterCtrl:CenterBtnsClick()
  local barBtnId = this:GetClientID()
  if barBtnId == 1 then
    JumpToPlayerCenter()
  elseif barBtnId == 2 then
    EnterOwnHomeLand()
  elseif barBtnId == 3 then
    self:IsStandAloneMode()
    JumpToShop()
  elseif barBtnId == 4 then
    JumpToMiniWorks()
  elseif barBtnId == 5 then
    GetInst("ResourceDataManager"):SetIsFromLobby(ResourceCenterOpenFrom.FromLobby)
    local ret = OpenResShop({isFromLobby = true})
    if ret then
      local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
      if not ctrl then
        GetInst("UIManager"):Open("ResourceCenter", {UpdateView = false})
        GetInst("UIManager"):Close("ResourceCenter")
      end
      local frame = getglobal("ResourceShop")
      if frame and not frame:IsShown() then
        frame:Show()
      end
    end
  elseif barBtnId == 6 then
    JumpToMultiplayer()
  end
  barBtnId = 40 + barBtnId
  self:DataReport(barBtnId, true)
end

function MiniCenterCtrl:IsStandAloneMode()
  if IsStandAloneMode() then
    return
  end
  self:Close()
end

function MiniCenterCtrl:DataReport(comIdTag, isClick, exId)
  local event = "view"
  if isClick then
    event = "click"
  end
  local comId = ""
  if comIdTag then
    if comIdTag == 1 then
      comId = "Back"
    elseif comIdTag == 2 then
      comId = "minibean"
    elseif comIdTag == 3 then
      comId = "minicoin"
    elseif comIdTag == 4 then
      comId = "minipoint"
    elseif comIdTag == 5 then
      comId = "Set"
    elseif comIdTag == 6 then
      comId = "Mailbox"
    elseif comIdTag == 7 then
      comId = "Socialmedia"
    elseif comIdTag == 21 then
      comId = "Returnevent"
    elseif comIdTag == 22 then
      comId = "Battlepass"
    elseif comIdTag == 23 then
      comId = "Freindevent"
      local freindAty = GetInst("FPADataManager"):GetCurrentActivity()
      exId = freindAty.ID
    elseif comIdTag == 24 then
      comId = "Fruitbutton"
    elseif comIdTag == 25 then
      comId = "Bonus"
    elseif comIdTag == 26 then
      comId = "Match"
    elseif comIdTag == 41 then
      comId = "Profile"
    elseif comIdTag == 42 then
      comId = "Homeland"
    elseif comIdTag == 43 then
      comId = "Shop"
    elseif comIdTag == 44 then
      comId = "Gallery"
    elseif comIdTag == 45 then
      comId = "Resource"
    elseif comIdTag == 46 then
      comId = "Multiplayer"
    end
  end
  print("comId:", comId)
  standReportEvent("10002", "CONTENT_PAGE_2", comId, event, exId)
end

function MiniCenterCtrl:DataReportByComID(comId, isClick, exId)
  local event = "view"
  if isClick then
    event = "click"
  end
  standReportEvent("10002", "CONTENT_PAGE_2", comId, event, exId)
end

function MiniCenterCtrl:RotateBtnMouseDown()
  if self.define.isPlayAnim then
    return
  end
  local actorView = self.view:GetPlayerModelView()
  self.model:SetActorRotateParamByKey("isDrag", false)
  self.model:SetActorRotateParamByKey("isRotate", false)
  self.model:SetActorRotateParamByKey("flag", false)
  self.model:SetActorRotateParamByKey("firstClick", true)
  self.model:SetActorRotateParamByKey("initModelViewAngle", actorView:getModelAngle())
  self.model:SetActorRotateParamByKey("posX", actorView:getActorPosX())
  self.model:SetActorRotateParamByKey("posY", actorView:getActorPosY())
end

function MiniCenterCtrl:RotateBtnMouseMove()
  if self.define.isPlayAnim then
    return
  end
  local actorView = self.view:GetPlayerModelView()
  if not actorView then
    return
  end
  local actorRotateParam = self.model:GetActorRotateParam()
  if not actorRotateParam.initModelViewAngle then
    actorRotateParam.initModelViewAngle = actorView:getModelAngle()
  end
  local posX = actorView:getActorPosX()
  local posY = actorView:getActorPosY()
  local height = actorView:GetRealHeight()
  local width = actorView:GetRealWidth()
  if actorRotateParam.firstClick and math.abs(arg4 - arg2) > math.abs(arg3 - arg1) then
    actorRotateParam.isVertical = true
    actorRotateParam.firstClick = false
  elseif actorRotateParam.firstClick and math.abs(arg4 - arg2) < math.abs(arg3 - arg1) then
    actorRotateParam.isVertical = false
    actorRotateParam.firstClick = false
  end
  if actorRotateParam.isVertical == false and arg1 > posX - height and arg1 < posX + height and arg2 > posY - width and arg2 < posY + width then
    local angleX = (arg1 - arg3) / 2
    angleX = angleX + actorRotateParam.initModelViewAngle.xAngle
    actorView:setModelAngle(true, angleX, actorRotateParam.initModelViewAngle.yAngle, 0)
    actorRotateParam.isRotate = true
  end
end

function MiniCenterCtrl:RotateBtnMouseDownUpdate()
  if self.define.isPlayAnim then
    return
  end
  if arg1 < 1 then
    return
  end
  local actorRotateParam = self.model:GetActorRotateParam()
  if not actorRotateParam.isRotate then
    if actorRotateParam.isDrag then
      actorRotateParam.isRotate = false
      actorRotateParam.isDrag = true
    else
      actorRotateParam.isRotate = false
      actorRotateParam.isDrag = true
      actorRotateParam.x = arg3
      actorRotateParam.y = arg4
    end
  end
end

function MiniCenterCtrl:RotateBtnMouseUp()
  self.model:SetActorRotateParamByKey("isDrag", false)
  self.model:SetActorRotateParamByKey("isRotate", false)
  self.model:SetActorRotateParamByKey("isVertical", false)
  self.model:SetActorRotateParamByKey("firstClick", true)
end

local MOVE_TICK = 15
local isOpenActivityBox = false
local isLocalLoop = true
local plusLock = false

function MiniCenterCtrl:ActivityPlus()
  if self.isActivityFirstShow then
    self.isActivityFirstShow = false
    isOpenActivityBox = false
  else
    self.isShrink = true
  end
  if isOpenActivityBox then
    isOpenActivityBox = false
    self:DataReportByComID("bottombar_pull", true)
    self:DataReportByComID("bottombar_push", false)
  else
    isOpenActivityBox = true
    self:DataReportByComID("bottombar_push", true)
    self:DataReportByComID("bottombar_pull", false)
  end
  self.view:SetIsStretch(isOpenActivityBox)
  self:UpdateAtivitysAnimation()
end

function MiniCenterCtrl:UpdateAtivitysAnimation()
  print("UpdateAtivitysAnimation:", isOpenActivityBox)
  local isLocalLoop = true
  threadpool:work(function()
    for i = 1, 4 do
      threadpool:timer(0.1, 0.005, function()
        local posx = self.ActivitysBox:GetAnchorOffsetX()
        if isOpenActivityBox then
          if 0 < posx then
            posx = posx - MOVE_TICK
            if posx < 0 then
              posx = 0
            end
            self.ActivitysBox:SetAnchorOffset(posx, 0)
          end
        elseif posx < self.define.offsetWidth then
          posx = posx + MOVE_TICK
          if posx > self.define.offsetWidth then
            posx = self.define.offsetWidth
          end
          self.ActivitysBox:SetAnchorOffset(posx, 0)
        end
      end, nil)
    end
  end)
end

function MiniCenterCtrl:SetMiniCurrency()
  self.view:SetMiniCurrency(self.model:GetMiniCurrency())
end

function MiniCenterCtrl:SetActivityBtnsReddotConfig(data)
  self.model:SetReddotData(data)
  self.view:RefreshActivityBtnsRedDot(self.model:GetIsShowRedDot())
end

function MiniCenterCtrl:UpdatePlayerModel()
  local actorView = self.view:GetPlayerModelView()
  if actorView and actorView:IsShown() then
    self.define.isPlayAnim = true
    self.view:Show()
    threadpool:delay(15, function()
      self.define.isPlayAnim = false
    end)
  end
end

function MiniCenterCtrl:AnimComplete(animID)
  self.define.isPlayAnim = false
  self.view:AnimComplete(animID)
end

function MiniCenterActorAnimComplete(animID)
  local miniCenterCtr = GetInst("UIManager"):GetCtrl("MiniCenter")
  if miniCenterCtr then
    miniCenterCtr:AnimComplete(animID)
  end
end

function MiniCenterCtrl:OnCenterBtnMouseDown()
  getglobal("MiniCenterCenterShopName"):SetScale(0.94)
end

function MiniCenterCtrl:OnCenterBtnMouseUp()
  getglobal("MiniCenterCenterShopName"):SetScale(1)
end

function MiniCenterCtrl:OnMultiplayerMouseDown()
  getglobal("MiniCenterCenterMultiplayerName"):SetScale(0.94)
end

function MiniCenterCtrl:OnMultiplayerMouseUp()
  getglobal("MiniCenterCenterMultiplayerName"):SetScale(1)
end

function MiniCenterCtrl:OnHomelandMouseDown()
  getglobal("MiniCenterCenterHomeLandName"):SetScale(0.94)
end

function MiniCenterCtrl:OnHomelandMouseUp()
  getglobal("MiniCenterCenterHomeLandName"):SetScale(1)
end

function MiniCenterCtrl:OnMoreGamesMouseDown()
  getglobal("MiniCenterCenterMoreGamesName"):SetScale(0.94)
end

function MiniCenterCtrl:OnMoreGamesMouseUp()
  getglobal("MiniCenterCenterMoreGamesName"):SetScale(1)
end
