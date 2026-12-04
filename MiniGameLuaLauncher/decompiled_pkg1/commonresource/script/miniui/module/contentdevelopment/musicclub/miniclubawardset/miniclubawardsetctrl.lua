local MiniClubAwardSetCtrl = Class("MiniClubAwardSetCtrl", ClassList.UIBaseCtrl)

function MiniClubAwardSetCtrl:Create(param)
  return ClassList.MiniClubAwardSetCtrl.new(param)
end

function MiniClubAwardSetCtrl:Init(param)
end

function MiniClubAwardSetCtrl:Start()
  if CurWorld then
    self.worldid = CurWorld:getOWID()
  end
  local itemIdx = self.model:GetItemIdx()
  if itemIdx then
    local data = GetInst("MiniClubInterface"):GetBlockSetDataByIdx(itemIdx)
    if data then
      self.view:InitUI(data)
      if data.awardId then
        self.model:SetAward(data.awardId)
        self.view.widgets.selectBtn:setText(GetS(35883))
      end
    end
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.condScore, UIEventType_LostFocus, function(obj, context)
    local scoreStr = self.view.widgets.condScore:getText()
    if not tonumber(scoreStr) then
      ShowGameTipsWithoutFilter(GetS(111524))
      self.view.widgets.condScore:setText("")
      return
    end
    if 7 < #scoreStr then
      ShowGameTipsWithoutFilter(GetS(111545))
      self.view.widgets.condScore:setText("")
      return
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.awardWay, UIEventType_Click, function(obj, context)
    standReportEvent("411", "MINICLUB_REWARD", "AwardMode", "click", {
      cid = tostring(self.worldid)
    })
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.awardWay, UIEventType_Changed, function(obj, context)
    local waySelIdx = self.view.widgets.awardWay:getSelectedIndex()
    if waySelIdx == 0 then
      standReportEvent("411", "MINICLUB_REWARD", "AwardModeRank", "click", {
        cid = tostring(self.worldid)
      })
    elseif waySelIdx == 1 then
      standReportEvent("411", "MINICLUB_REWARD", "AwardModeScore", "click", {
        cid = tostring(self.worldid)
      })
    end
  end)
  standReportEvent("411", "MINICLUB_REWARD", "-", "view", {
    cid = tostring(self.worldid)
  })
end

function MiniClubAwardSetCtrl:SelectBtnClick()
  local param = {}
  param.useLibrary = 2
  param.sstype = {modpacketid = "", modlib = false}
  
  function param.callback(ID)
    if ID and ID ~= 0 then
      self.model:SetAward(ID)
      self.view:ShowAward(ID)
      self.view.widgets.selectBtn:setText(GetS(35883))
    end
  end
  
  GetInst("MiniUIManager"):OpenUI("ResourceSelectorFrame", "miniui/miniworld/ugc_resourceselector", "ResourceSelectorFrameAutoGen", param)
  standReportEvent("411", "MINICLUB_REWARD", "SelectPrizes", "click", {
    cid = tostring(self.worldid)
  })
end

function MiniClubAwardSetCtrl:DelBtnClick()
  local itemIdx = self.model:GetItemIdx()
  if itemIdx then
    GetInst("MiniClubInterface"):DelBlockSetDataByIdx(itemIdx)
    if self.model.refreshCb then
      self.model:refreshCb(true)
    end
  end
  standReportEvent("411", "MINICLUB_REWARD", "DeleteButton", "click", {
    cid = tostring(self.worldid)
  })
  self:CloseBtnClick(true)
end

function MiniClubAwardSetCtrl:SaveBtnClick()
  local waySelIdx = self.view.widgets.awardWay:getSelectedIndex()
  local rankSelIdx = self.view.widgets.condRank:getSelectedIndex()
  local scoreStr = self.view.widgets.condScore:getText()
  local data = {}
  data.awardWay = waySelIdx
  if waySelIdx == 0 then
    data.ranking = rankSelIdx
  else
    if not tonumber(scoreStr) then
      ShowGameTipsWithoutFilter(GetS(111524))
      return
    end
    data.score = tonumber(scoreStr)
  end
  data.awardId = self.model:GetAward()
  if data.awardId then
    local itemIdx = self.model:GetItemIdx()
    if itemIdx then
      GetInst("MiniClubInterface"):ModifyBlockSetDataByIdx(itemIdx, data)
    else
      GetInst("MiniClubInterface"):AddSetDataToBlock(data)
    end
  else
    ShowGameTipsWithoutFilter(GetS(111528))
    return
  end
  if self.model.refreshCb then
    self.model:refreshCb(true)
  end
  standReportEvent("411", "MINICLUB_REWARD", "SaveButton", "click", {
    cid = tostring(self.worldid)
  })
  self:CloseBtnClick(true)
end

function MiniClubAwardSetCtrl:CloseBtnClick(isSaveOrDelClose)
  if self.model.refreshCb then
    self.model:refreshCb(false)
  end
  GetInst("MiniUIManager"):CloseUI("MiniClubAwardSetAutoGen")
  if not isSaveOrDelClose then
    standReportEvent("411", "MINICLUB_REWARD", "Close", "click", {
      cid = tostring(self.worldid)
    })
  end
end
