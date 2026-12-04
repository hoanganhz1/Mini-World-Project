local StarStationTransferFrameAutoGen = Class("StarStationTransferFrameAutoGen", ClassList.MiniUICommonNodeClass)
local StarStationTransferFrameCtrl, StarStationTransferFrameModel, StarStationTransferFrameView = GetInst("MiniUIManager"):GetMVC("StarStationTransferFrameAutoGen")

function StarStationTransferFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("StarStationTransferFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function StarStationTransferFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function StarStationTransferFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function StarStationTransferFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function StarStationTransferFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_btn_close, UIEventType_Click, function(obj, context)
    GetInst("StarStationManager"):closeStarStationView(2)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.transferBtn, UIEventType_Click, function(obj, context)
    if not CurMainPlayer then
      return
    end
    local destStarStationID = self.model.destStarStationList[self.model.chooseIndex].starStationID
    local def = StarStationTransferMgr:getStarStationDef(destStarStationID)
    GetInst("StarStationManager"):setDefine("gDestStarStationID", destStarStationID)
    if self.model.isSanjiaomen then
      if not IsRoomClient() then
        local def = StarStationTransferMgr:getStarStationDef(destStarStationID)
        if def then
          local ret = StarStationTransferMgr:useStarForSanJiaoMenTransfer(CurMainPlayer, destStarStationID, self.model:getCostStar(self.model.destMapID, self.model.destMapID))
          if ret == -2 then
            ShowGameTips(GetS(555), 3)
            return
          end
        end
        GetInst("StarStationManager"):closeStarStationView(2)
      else
        StarStationTransferMgr:useStarForSanJiaoMenTransfer(CurMainPlayer, destStarStationID, self.model:getCostStar(self.model.destMapID, self.model.destMapID))
      end
      return
    end
    if GetInst("StarStationManager"):checkCabinPos() then
      local gCabinPos = GetInst("StarStationManager"):getCabinPos()
      if not IsRoomClient() then
        local costStar = self.model:getCostStar(self.model.srcMapID, self.model.destMapID)
        local nRet = StarStationTransferMgr:useStarForTransfer(CurMainPlayer, self.model.srcStarStationID, gCabinPos.x, gCabinPos.y, gCabinPos.z, destStarStationID, self.model.destMapID, costStar)
        if nRet == 0 then
          GetInst("StarStationManager"):closeStarStationView(2)
          local param = {
            status = STARSTATION_TRANSFERING,
            starStationID = self.model.srcStarStationID,
            destStarStationID = destStarStationID,
            destMapID = self.model.destMapID,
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
        StarStationTransferMgr:useStarForTransfer(CurMainPlayer, self.model.srcStarStationID, gCabinPos.x, gCabinPos.y, gCabinPos.z, destStarStationID, self.model.destMapID, self.model:getCostStar(self.model.srcMapID, self.model.destMapID))
      end
    else
      ShowGameTips("\229\134\133\233\131\168\233\148\153\232\175\175", 3)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.switchBtn, UIEventType_Click, function(obj, context)
    local param = {
      readOnly = false,
      starStationID = self.model.srcStarStationID
    }
    GetInst("StarStationManager"):closeStarStationView(2)
    GetInst("StarStationManager"):closeStarStationView(1)
    GetInst("StarStationManager"):openStarStationView(1, param)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list, UIEventType_ClickItem, function(obj, context)
    if self.listClickItem then
      self:listClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.listItemRenderer then
      self:listItemRenderer(comp, idx, obj)
    end
  end)
end

function StarStationTransferFrameCtrl:useStarRet_2()
  if MainPlayerAttrib then
    local costStar = self.model:getCostStar(self.model.srcMapID, self.model.destMapID)
    local curPlayerStar = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
    local needStar = costStar - curPlayerStar
    local needNum = math.ceil(needStar / MiniCoin_Star_Ratio)
    local text = GetS(466, needStar, needNum)
    StoreMsgBox(5, text, GetS(469), -2, needNum, costStar, nil, function(ret)
      if ret == "right" and ClientCurGame then
        local hasNum = AccountManager:getAccountData():getMiniCoin()
        if hasNum >= needNum then
          local starCtrl = self
          
          local function callback(success)
            if success then
              starCtrl:ConfirmBtn_OnClick()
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

function StarStationTransferFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.list = self.root:getChild("n16")
  self.widgets.switchBtn = self.root:getChild("n19")
  self.widgets.transferBtn = self.root:getChild("m_confrimBtn")
  self.widgets.m_btn_close = self.root:getChild("m_btn_close")
  self.widgets.title = self.root:getChild("title")
  self.widgets.bg = self.root:getChild("bg")
end
