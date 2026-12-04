local StarStationTransferCtrl = Class("StarStationTransferCtrl", ClassList.UIBaseCtrl)

function StarStationTransferCtrl:Create(param)
  return ClassList.StarStationTransferCtrl.new(param)
end

function StarStationTransferCtrl:Init(param)
  self.define.SrcStarStationID = param.srcStarStationID or 0
  self.define.DestMapID = param.destMapID or 1
  self.define.SelectItemIndex = 1
  self.define.DestStarStationList = param.destStarStationList or {}
  local transferDef = StarStationTransferMgr:getStarStationDef(self.define.SrcStarStationID)
  if transferDef then
    self.define.SrcMapID = transferDef.mapID
    self.define.SrcStarStationName = transferDef.starStationName
  else
    self.define.SrcMapID = nil
    self.define.SrcStarStationName = ""
  end
end

function StarStationTransferCtrl:Start()
end

function StarStationTransferCtrl:Refresh()
  local costStar = self.model:getCostStar(self.define.SrcMapID, self.define.DestMapID)
  if self.define.isOpenBySanJiaoMen then
    self.define.SrcStarStationName = GetS(80036)
    costStar = self.model:getCostStar(self.define.DestMapID, self.define.DestMapID)
  end
  self.view:InitEntry()
  self.view:LayoutSanJiaoMen()
  self.view:LayoutDestStarStationSelectBtnInfo("StarStationTransferBox", self.define.SelectItemIndex)
  self.view:UpdateDestStarStationSelectBtnInfo(self.define.SelectItemIndex, costStar)
end

function StarStationTransferCtrl:OnShow()
end

function StarStationTransferCtrl:Close()
  self.define.isOpenBySanJiaoMen = false
  self:HideStarStationTransfer()
end

function StarStationTransferCtrl:HideStarStationTransfer()
  GetInst("UIManager"):Close("StarStationTransfer")
end

function StarStationTransferCtrl:DestStarStationSelectBtnTemplate_OnClick()
  local idx = this:GetClientID()
  if self.define.SelectItemIndex == idx then
    return
  end
  self.define.SelectItemIndex = idx
  self:Refresh()
end

function StarStationTransferCtrl:SwitchStarBtn_OnClick()
  self:HideStarStationTransfer()
  local param = {
    readOnly = false,
    starStationID = self.define.SrcStarStationID
  }
  GetInst("StarStationManager"):closeStarStationView(1)
  GetInst("StarStationManager"):openStarStationView(1, param)
end

function StarStationTransferCtrl:ConfirmBtn_OnClick()
  if not CurMainPlayer then
    return
  end
  local destStarStationID = self.define.DestStarStationList[self.define.SelectItemIndex].starStationID
  local def = StarStationTransferMgr:getStarStationDef(destStarStationID)
  GetInst("StarStationManager"):setDefine("gDestStarStationID", destStarStationID)
  if self.define.isOpenBySanJiaoMen then
    if not IsRoomClient() then
      local def = StarStationTransferMgr:getStarStationDef(destStarStationID)
      if def then
        local ret = StarStationTransferMgr:useStarForSanJiaoMenTransfer(CurMainPlayer, destStarStationID, self.model:getCostStar(self.define.DestMapID, self.define.DestMapID))
        if ret == -2 then
          ShowGameTips(GetS(555), 3)
          return
        end
      end
      self:HideStarStationTransfer()
    else
      StarStationTransferMgr:useStarForSanJiaoMenTransfer(CurMainPlayer, destStarStationID, self.model:getCostStar(self.define.DestMapID, self.define.DestMapID))
      self.view:UpdateBtnStatus(false)
    end
    return
  end
  if GetInst("StarStationManager"):checkCabinPos() then
    local gCabinPos = GetInst("StarStationManager"):getCabinPos()
    if not IsRoomClient() then
      local costStar = self.model:getCostStar(self.define.SrcMapID, self.define.DestMapID)
      local nRet = StarStationTransferMgr:useStarForTransfer(CurMainPlayer, self.define.SrcStarStationID, gCabinPos.x, gCabinPos.y, gCabinPos.z, destStarStationID, self.define.DestMapID, costStar)
      if nRet == 0 then
        self:HideStarStationTransfer()
        local param = {
          status = STARSTATION_TRANSFERING,
          starStationID = self.define.SrcStarStationID,
          destStarStationID = destStarStationID,
          destMapID = self.define.DestMapID,
          disableOperateUI = false
        }
        GetInst("StarStationManager"):openStarStationView(3, param)
      elseif nRet == -2 then
        self:useStarRet_2()
      elseif nRet == -3 then
        ShowGameTips(GetS(80031), 3)
      elseif nRet == -4 then
        ShowGameTips(GetS(80029), 3)
      else
        ShowGameTips("\229\134\133\233\131\168\233\148\153\232\175\175", 3)
      end
    else
      StarStationTransferMgr:useStarForTransfer(CurMainPlayer, self.define.SrcStarStationID, gCabinPos.x, gCabinPos.y, gCabinPos.z, destStarStationID, self.define.DestMapID, self.model:getCostStar(self.define.SrcMapID, self.define.DestMapID))
      self.view:UpdateBtnStatus(false)
    end
  else
    ShowGameTips("\229\134\133\233\131\168\233\148\153\232\175\175", 3)
  end
end

function StarStationTransferCtrl:CloseBtn_OnClick()
  self:HideStarStationTransfer()
  if not self.define.isOpenBySanJiaoMen and CurMainPlayer and CurMainPlayer:isSittingInStarStationCabin() then
    local param = {
      status = STARSTATION_ACTIVATED,
      starStationID = self.define.SrcStarStationID,
      disableOperateUI = false
    }
    GetInst("StarStationManager"):openStarStationView(3, param)
  end
end

function StarStationTransferCtrl:SetSanjiaoMenUse(bUse)
  self.define.isOpenBySanJiaoMen = bUse
  self:Refresh()
end

function StarStationTransferCtrl:OnStarStationTransferResult(transferType, result)
  if transferType == 0 then
    if result == 0 then
      self:HideStarStationTransfer()
      local gDestStarStationID = GetInst("StarStationManager"):getDefine("gDestStarStationID")
      local param = {
        status = STARSTATION_TRANSFERING,
        starStationID = self.define.SrcStarStationID,
        destStarStationID = gDestStarStationID,
        destMapID = self.define.DestMapID,
        disableOperateUI = false
      }
      GetInst("StarStationManager"):openStarStationView(3, param)
    else
      if result == -2 then
        self:useStarRet_2()
      elseif result == -3 then
        ShowGameTips(GetS(80031), 3)
      elseif result == -4 then
        ShowGameTips(GetS(80029), 3)
      elseif result == -5 then
        ShowGameTips(GetS(80029), 3)
      else
        ShowGameTips("\229\134\133\233\131\168\233\148\153\232\175\175", 3)
      end
      self.view:UpdateBtnStatus(true)
    end
  elseif result == 0 then
    self:HideStarStationTransfer()
  else
    if result == -2 then
      self:useStarRet_2()
    else
      ShowGameTips("\229\134\133\233\131\168\233\148\153\232\175\175", 3)
    end
    self.view:UpdateBtnStatus(true)
  end
end

function StarStationTransferCtrl:useStarRet_2()
  if MainPlayerAttrib then
    local costStar = self.model:getCostStar(self.define.SrcMapID, self.define.DestMapID)
    local curPlayerStar = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
    local needStar = costStar - curPlayerStar
    local needNum = math.ceil(needStar / MiniCoin_Star_Ratio)
    local text = GetS(466, needStar, needNum)
    StoreMsgBox(5, text, GetS(469), -2, needNum, costStar, nil, function(ret)
      if ret == "right" and ClientCurGame then
        local hasNum = AccountManager:getAccountData():getMiniCoin()
        if hasNum >= needNum then
          local function callback(success)
            if success then
              self:ConfirmBtn_OnClick()
            end
          end
          
          AccountManager:getAccountData():coinConvertStar(needNum, callback)
        else
          local lackNum = needNum - hasNum
          local cost, buyNum = GetPayRealCost(lackNum)
          local text = GetS(453, cost, buyNum)
          StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, NotEnoughMiniCoinCharge, cost)
        end
      end
    end)
    GetInst("UGCCommon"):DispatchStoreMsgBoxUI("")
  else
    ShowGameTips(GetS(555), 3)
  end
end
