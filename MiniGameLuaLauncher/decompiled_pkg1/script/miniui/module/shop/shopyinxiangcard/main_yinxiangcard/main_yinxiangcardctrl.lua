local main_yinxiangCardCtrl = Class("main_yinxiangCardCtrl", ClassList.UIBaseCtrl)

function main_yinxiangCardCtrl:Create(param)
  return ClassList.main_yinxiangCardCtrl.new(param)
end

function main_yinxiangCardCtrl:Init(param)
  self.super:Init(param)
  self.define.btnType = {
    seasonCard = 1,
    addCard = 2,
    halfYearCard = 3
  }
  self.define.selectIdx = {selectType = 1, idx = 1}
end

function main_yinxiangCardCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(1011)
end

function main_yinxiangCardCtrl:Refresh()
  self.super:Refresh()
  local selectType = self.model:GetIncomingParam().activeType or 1
  if selectType == self.define.btnType.seasonCard then
    self.view:setSeasonCardView()
  elseif selectType == self.define.btnType.addCard then
    self.view:setAddCardView()
  elseif selectType == self.define.btnType.halfYearCard then
    self.view:setHalfYearCardView()
  end
end

function main_yinxiangCardCtrl:Reset()
  self.super:Reset()
end

function main_yinxiangCardCtrl:FGUIHandleEvent(eventName)
end

function main_yinxiangCardCtrl:Tab_seasonCardClick()
  self.view:setSeasonCardView()
end

function main_yinxiangCardCtrl:Tab_addCardClick()
  self.view:setAddCardView()
end

function main_yinxiangCardCtrl:Tab_halfYearCardClick()
  self.view:setHalfYearCardView()
end

function main_yinxiangCardCtrl:Btn_scannerClick()
  if not SdkManager:ShowCameraQRScanner() then
    ShowGameTips(GetS(4751), 3)
  end
end

function main_yinxiangCardCtrl:Btn_ruleClick()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(4765),
    textContent = GetS(30722)
  })
end

function main_yinxiangCardCtrl:Btn_receiveClick()
  local cardType = self.define.selectIdx.selectType
  local YXCData = GetInst("YinxiangCardManager"):GetYinXiangCardStatus()
  if not YXCData[cardType] or next(YXCData[cardType]) == nil then
    local isOpen, buyUrl = GetInst("YinxiangCardManager"):GetBuyBtnStatus(cardType)
    if isOpen then
      if buyUrl ~= "" then
        open_http_link(buyUrl)
      else
        print("yinxiangCard Activity OpenUrl nil")
      end
    else
      print("yinxiangCard Activity isOpen false")
    end
    return
  end
  local canGet = false
  for key, value in pairs(YXCData[cardType] or {}) do
    if value.next_begintime == 0 then
      canGet = true
      break
    end
  end
  if not canGet then
    ShowGameTipsWithoutFilter(GetS(30742))
    return
  end
  
  local function callBack(data)
    if not data or next(data) == nil then
      return
    end
    for key, value in pairs(data.prizelst or {}) do
      SetGameRewardFrameInfo(GetS(3160), {
        {
          id = value.id,
          num = value.num
        }
      }, "")
    end
    self:RefreshSelectView()
  end
  
  GetInst("YinxiangCardManager"):RequestYXCardReward(cardType, callBack)
end

function main_yinxiangCardCtrl:RefreshSelectView()
  local cardType = self.define.selectIdx.selectType
  if cardType == self.define.btnType.seasonCard then
    self.view:setSeasonCardView()
  elseif cardType == self.define.btnType.addCard then
    self.view:setAddCardView()
  else
    self.view:setHalfYearCardView()
  end
end

function main_yinxiangCardCtrl:Btn_rightClick()
  self.define.selectIdx.idx = self.define.selectIdx.idx + 1
  self.view:setGetView()
end

function main_yinxiangCardCtrl:Btn_leftClick()
  self.define.selectIdx.idx = self.define.selectIdx.idx - 1
  self.view:setGetView()
end
