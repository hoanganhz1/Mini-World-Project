local HolographicMainmenuCtrl = Class("HolographicMainmenuCtrl", ClassList.UIBaseCtrl)

function HolographicMainmenuCtrl:Create(param)
  return ClassList.HolographicMainmenuCtrl.new(param)
end

function HolographicMainmenuCtrl:Init(param)
end

function HolographicMainmenuCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
end

function HolographicMainmenuCtrl:Refresh()
  print("\230\175\143\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  if ClientCurGame then
    ClientCurGame:setOperateUI(true)
  end
end

function HolographicMainmenuCtrl:Reset()
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
end

function HolographicMainmenuCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function HolographicMainmenuCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end

function HolographicMainmenuCtrl:Screenshot_OnClick()
  ShowGameTipsWithoutFilter(GetS(3995))
end

function HolographicMainmenuCtrl:Other_OnClick()
  ShowGameTipsWithoutFilter(GetS(3995))
end

function HolographicMainmenuCtrl:Cartoon_OnClick()
  GetInst("UIManager"):Open("HolographicCartoon")
  GetInst("UIManager"):Close(self.define.uiName)
end
