local StarConvertFrameCtrl = Class("StarConvertFrameCtrl", ClassList.UIBaseCtrl)

function StarConvertFrameCtrl:Create(param)
  return ClassList.StarConvertFrameCtrl.new(param)
end

function StarConvertFrameCtrl:Init(param)
  self.super:Init(param)
end

function StarConvertFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function StarConvertFrameCtrl:Refresh()
  self.super:Refresh()
end

function StarConvertFrameCtrl:coinChangeCallback()
  local num = AccountManager:getAccountData():getMiniCoin() or 0
  self.view.widgets.StarConvertFrameHasMiniNum:setText(num)
end

function StarConvertFrameCtrl:Reset()
  self.super:Reset()
end

function StarConvertFrameCtrl:StarConvertFrameConvertBtnClick()
  local minicoinNum = AccountManager:getAccountData():getMiniCoin()
  local starNum = 10
  local needMini = starNum / MiniCoin_Star_Ratio
  if minicoinNum >= needMini then
    local function callback(success)
      if success then
        local name = "\229\133\145\230\141\162\230\152\159\230\152\159" .. "\195\151" .. starNum
        
        StatisticsTools:expenseMiniCoin(name, 1, needMini)
        ShowGameTips(GetS(452) .. "\195\151" .. starNum, 4)
        StatisticsTools:gameEvent("ConvertStarNum")
      end
    end
    
    AccountManager:getAccountData():coinConvertStar(needMini, callback)
  else
    local lackNum = needMini - minicoinNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(453, cost, buyNum)
    StoreMsgBox(6, text, GetS(456), -1, lackNum, needMini, nil, NotEnoughMiniCoinCharge, cost)
    SetOpenStoreMsgBoxSrc(5001, "StarConvert")
  end
end

function StarConvertFrameCtrl:FGUIHandleEvent(eventName)
end
