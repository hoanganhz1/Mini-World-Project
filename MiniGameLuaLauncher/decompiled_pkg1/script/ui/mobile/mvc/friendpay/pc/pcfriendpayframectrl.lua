local PCFriendPayFrameCtrl = Class("PCFriendPayFrameCtrl", ClassList.UIBaseCtrl)

function PCFriendPayFrameCtrl:Create(param)
  return ClassList.PCFriendPayFrameCtrl.new(param)
end

function PCFriendPayFrameCtrl:Init(param)
end

function PCFriendPayFrameCtrl:Start()
  print("PCFriendPayFrameCtrl:Start")
end

function PCFriendPayFrameCtrl:Refresh()
  print("PCFriendPayFrameCtrl:Refresh")
  local minicoinid = self.model:GetIncomingParam().minicoinid
  local miniCoinTab = DefMgr:getMiniCoinDef(minicoinid)
  local num = miniCoinTab.Num
  local money = miniCoinTab.Cost
  self.view:UpdateView(money, num)
end

function PCFriendPayFrameCtrl:CloseBtnOnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function PCFriendPayFrameCtrl:CopyUrlClick()
  local minicoinid = self.model:GetIncomingParam().minicoinid
  local miniCoinTab = minicoinid and DefMgr:getMiniCoinDef(minicoinid)
  local money = miniCoinTab and miniCoinTab.Cost
  MakePayUrl(money, function(url)
    if url then
      GetClientInfo():clickCopy(tostring(url))
      ShowGameTips(GetS(739))
    end
  end)
end
