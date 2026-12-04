local PushOpenTipCtrl = Class("PushOpenTipCtrl", ClassList.UIBaseCtrl)

function PushOpenTipCtrl:Create(param)
  return ClassList.PushOpenTipCtrl.new(param)
end

function PushOpenTipCtrl:Init(param)
end

function PushOpenTipCtrl:Start()
end

function PushOpenTipCtrl:Refresh()
end

function PushOpenTipCtrl:Reset()
end

function PushOpenTipCtrl:OnPushOpenTipOpenClick()
  if GetClientInfo().OpenNotificationPermission then
    GetClientInfo():OpenNotificationPermission()
    print("\230\137\147\229\188\128\230\142\168\233\128\129\229\188\128\229\133\179\232\174\190\231\189\174")
    self:OnPushOpenTipCloseClick()
  end
end

function PushOpenTipCtrl:OnPushOpenTipCloseClick()
  GetInst("UIManager"):Close("PushOpenTip")
end

function OpenPushTipFrame()
  if not GetClientInfo():isMobile() then
    return print("OpenPushTipFrame: not mobile phone.")
  end
  if GetClientInfo().CheckNotificationPermission then
    local pushStatus = GetClientInfo():CheckNotificationPermission()
    print("OpenPushTipFrame", pushStatus)
    if pushStatus and pushStatus == 0 then
      GetInst("UIManager"):Open("PushOpenTip")
    end
  end
end
