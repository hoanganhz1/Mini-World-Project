local MoreRewardExhibitionCtrl = Class("MoreRewardExhibitionCtrl", ClassList.UIBaseCtrl)
local nextShowInfo

function MoreRewardExhibitionCtrl:Create(param)
  return ClassList.MoreRewardExhibitionCtrl.new(param)
end

function MoreRewardExhibitionCtrl:Init(param)
  self.define.itemList = {
    viewW = 531,
    rowNum = 0,
    colNum = 5,
    btnWidth = 92,
    btnHeight = 92,
    btnIntervalW = 18,
    btnIntervalH = 14,
    onlyLineTop = 76,
    onlyLineHight = 92,
    moreLineTop = 14,
    moreLineHight = 224
  }
  self.enableEscapeClose = true
end

function MoreRewardExhibitionCtrl:Start()
end

function MoreRewardExhibitionCtrl:Refresh()
  self.model:InitRewardItemInfo()
  self.view:InitRewardItemFrame(self.model:GetRewardItemNum())
end

function MoreRewardExhibitionCtrl:GetRewardItemNum()
  return self.model:GetRewardItemNum()
end

function MoreRewardExhibitionCtrl:Close()
  self:HideMoreRewardExhibition()
end

function MoreRewardExhibitionCtrl:ConfirmOnClicked()
  self:HideMoreRewardExhibition()
  local param = self.model:GetIncomingParam()
  if param and param.callback then
    param.callback()
  end
  if mailservice.isOneKeyTakeMail then
    MailFrameMailOneKeyTakeContinue()
  end
  if nextShowInfo then
    GetInst("UIManager"):Open("MoreRewardExhibition", nextShowInfo)
    nextShowInfo = nil
  end
end

function MoreRewardExhibitionCtrl:HideMoreRewardExhibition()
  GetInst("UIManager"):Close("MoreRewardExhibition")
  GameRewardFrameSetMafBtnExtend(nil)
  GameRewardFrameSetMafBtnExtend2(nil)
  getglobal("MoreRewardExhibitionAgainBtn"):Hide()
  getglobal("MoreRewardExhibitionCount"):SetText("")
  getglobal("MoreRewardExhibitionConfirmBtn"):SetPoint("bottom", "MoreRewardExhibitionBkg", "bottom", 0, -25)
end

function MoreRewardExhibitionCtrl:MoreRewardBtnOnClicked()
  local index = this:GetClientUserData(0)
  SetMTipsInfo(-1, this:GetName(), true, self.model:IndexGetRewardItemInfo(index).id)
end

function MoreRewardExhibitionCtrl:MoreRewardBtnOnMouseEnterPC()
  local index = this:GetClientUserData(0)
  SetMTipsInfo(-1, this:GetName(), true, self.model:IndexGetRewardItemInfo(index).id)
end

function MoreRewardExhibitionCtrl:MoreRewardBtnOnMouseLeavePC()
  HideMTipsInfo()
end

function MoreRewardExhibitionCtrl:UpdateRewardItemCell(frameName, index)
  self.view:UpdateRewardItem(frameName, self.model:IndexGetRewardItemInfo(index))
end

function MoreRewardExhibitionCtrl:GetRewardCellSize(index)
  local itemListDef = self.define.itemList
  local row = math.floor(index / self.define.itemList.colNum)
  local col = index % self.define.itemList.colNum
  local topPoint = row * itemListDef.btnIntervalH
  local leftPoint = col * (itemListDef.btnIntervalW + itemListDef.btnWidth)
  return leftPoint, itemListDef.btnIntervalH, itemListDef.btnWidth, itemListDef.btnHeight
end

function MoreRewardExhibitionItemList_tableCellAtIndex(tableView, index)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", "MoreRewardExhibitionItemList" .. uiidx, "MoreRewardBtnTemplate", "MoreRewardExhibitionItemList")
  else
    cell:Show()
  end
  index = index + 1
  cell:SetClientUserData(0, index)
  GetInst("UIManager"):GetCtrl("MoreRewardExhibition"):UpdateRewardItemCell(cell:GetName(), index)
  return cell
end

function MoreRewardExhibitionItemList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MoreRewardExhibition"):GetRewardItemNum()
end

function MoreRewardExhibitionItemList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MoreRewardExhibition"):GetRewardCellSize(index)
end

function MoreRewardExhibitionItemList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShowMoreRewardExhibition(from, reward, titleText, rewardCallback)
  local REFrom = g_OverseaCusEnum.RewardExhibitionFrom
  local itemInfo = {
    titleText = titleText or GetS(3160)
  }
  itemInfo.callback = rewardCallback
  print("ShowMoreRewardExhibition1", reward)
  if from == REFrom.EMAIL_AVATAR or from == REFrom.SHOP_BUY then
    local temp = {}
    for i = 1, #reward do
      local itemID = ItemUseSkinDefTools:getItemIDByAvtModelID(reward[i])
      local tab = {id = itemID, num = 1}
      table.insert(temp, tab)
    end
    itemInfo.reward = temp
  else
    itemInfo.reward = reward
  end
  print("ShowMoreRewardExhibition2", itemInfo)
  local ctrl = GetInst("UIManager"):GetCtrl("MoreRewardExhibition")
  if ctrl and ctrl.view.root:IsShown() then
    nextShowInfo = itemInfo
  else
    GetInst("UIManager"):Open("MoreRewardExhibition", itemInfo)
  end
end

function MoreRewardExhibitionCtrl:AgainBtnOnClicked()
  print("MoreRewardExhibitionCtrlAgainBtnOnClicked")
  local extend = GameRewardFrameGetMafBtnExtend2()
  if extend == nil or extend.task_id == nil then
    return
  end
  local table = extend
  local task_id = extend.task_id
  self:Close()
  print("MoreRewardExhibitionCtrlAgainBtnOnClicked_tabletask_id ========= " .. task_id)
  if task_id == "showad9" then
    print("MoreRewardExhibitionCtrlAgainBtnOnClicked_task_id ========= 27")
    MAFBtnGet_OnClick(nil, table)
  elseif task_id == "showad27" then
    print("MoreRewardExhibitionCtrlAgainBtnOnClicked_task_id ========= 9")
    MAFBtnGet_OnClick(nil, table)
  elseif task_id == "showad26" and isAbroadEvn() then
    print("MoreRewardExhibitionCtrlAgainBtnOnClicked_task_id ========= 26")
    local ShopAdvertCtrl = GetInst("UIManager"):GetCtrl("ShopAdvert")
    if not ShopAdvertCtrl then
      GetInst("UIManager"):Open("ShopAdvert")
      GetInst("UIManager"):Close("ShopAdvert")
      ShopAdvertCtrl = GetInst("UIManager"):GetCtrl("ShopAdvert")
    end
    if ShopAdvertCtrl then
      ShopAdvertCtrl:PlayAdBtnClicked(true)
    end
  end
end

function MoreRewardExhibition_OnLoad()
  this:setUpdateTime(0.5)
end

function MoreRewardExhibition_OnUpdate()
  MoreRewardExhibitionCtrlCheckAdCanShow()
end

function MoreRewardExhibition_OnShow()
  MoreRewardExhibitionCtrlCheckAdCanShow()
end

function MoreRewardExhibitionCtrlCheckAdCanShow()
  print("CheckAdCanShow")
  local extend = GameRewardFrameGetMafBtnExtend()
  if extend and extend.task_id then
    local task_id = extend.task_id
    local ADTaskId = extend.ADTaskId
    local ad_info
    local curWatchADType27, id27 = t_ad_data.getWatchADIDAndType(27)
    local curWatchADType9, id9 = t_ad_data.getWatchADIDAndType(9)
    print("MoreRewardExhibitionCtrl_start__taskId=" .. task_id)
    if task_id == "showad27" and t_ad_data.canShow(27) and curWatchADType27 then
      ad_info = AccountManager:ad_position_info(27)
      print("MoreRewardExhibitionCtrl_task_id ========= 27")
    elseif task_id == "showad9" and t_ad_data.canShow(9) and curWatchADType9 then
      ad_info = AccountManager:ad_position_info(9)
      print("MoreRewardExhibitionCtrl_task_id ========= 9")
    elseif task_id == "showad26" and isAbroadEvn() and t_ad_data.canShow(26) then
      ad_info = AccountManager:ad_position_info(26)
      print("MoreRewardExhibitionCtrl_task_id ========= 26")
    end
    print("MoreRewardExhibitionCtrl_adinfo ========= ", ad_info)
    if ad_info and ad_info.finish.count ~= ad_info.num_total and ad_info.num_total ~= 0 then
      GameRewardFrameSetMafBtnExtend2(extend)
      print("MoreRewardExhibitionCtrl_finish.count ========= " .. ad_info.finish.count .. "num_total====" .. ad_info.num_total)
      getglobal("MoreRewardExhibitionCount"):SetText(GetS(30112, ad_info.finish.count, ad_info.num_total))
      getglobal("MoreRewardExhibitionAgainBtn"):Show()
      getglobal("MoreRewardExhibitionConfirmBtn"):SetPoint("bottom", "MoreRewardExhibitionBkg", "bottom", -106, -25)
      if isCheckAdFinish2 == false then
        if task_id == "showad27" then
          StatisticsAD("againshow", 27)
        elseif task_id == "showad9" then
          StatisticsAD("againshow", 9)
        elseif task_id == "showad26" then
          StatisticsAD("againshow", 26)
        end
      end
      isCheckAdFinish2 = true
    else
      getglobal("MoreRewardExhibitionAgainBtn"):Hide()
      getglobal("MoreRewardExhibitionCount"):SetText("")
      getglobal("MoreRewardExhibitionConfirmBtn"):SetPoint("bottom", "MoreRewardExhibitionBkg", "bottom", 0, -25)
    end
  else
    getglobal("MoreRewardExhibitionAgainBtn"):Hide()
    getglobal("MoreRewardExhibitionCount"):SetText("")
    getglobal("MoreRewardExhibitionConfirmBtn"):SetPoint("bottom", "MoreRewardExhibitionBkg", "bottom", 0, -25)
  end
  GameRewardFrameSetMafBtnExtend2(extend)
end
