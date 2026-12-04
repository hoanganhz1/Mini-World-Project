local InGameCastCtrl = Class("InGameCastCtrl", ClassList.UIBaseCtrl)

function InGameCastCtrl:Create(param)
  return ClassList.InGameCastCtrl.new(param)
end

function InGameCastCtrl:Init(param)
  self.super:Init(param)
end

function InGameCastCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function InGameCastCtrl:Refresh()
  self.super:Refresh()
  self.schedHandler = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
    self:OnUpdate()
  end, 1, -1, 0, false)
end

function InGameCastCtrl:Reset()
  self.super:Reset()
end

function InGameCastCtrl:FGUIHandleEvent(eventName)
end

function InGameCastCtrl:PlayAnimation(data, userinfo)
  self.model:SetuserInfo(userinfo)
  local castinfo = GetInst("BroadcastMgr"):GetBroadcastInfoByID(data.id)
  self.view:PlayAnimation(data, userinfo, castinfo)
  local delayTime = castinfo.Items[1].ShowTime or 5
  threadpool:delay(delayTime, function()
    local casterCtl = GetInst("MiniUIManager"):GetCtrl("InGameCast")
    if casterCtl and casterCtl.SetCasterSelectIdx then
      casterCtl:SetCasterSelectIdx(0)
    end
    GetInst("BroadcastMgr"):SetOnExcute(false)
  end)
end

function InGameCastCtrl:OnCasterClick()
  local userinfo = self.model:GetuserInfo()
  if next(userinfo) then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/userInfoInteract"
    })
    GetInst("MiniUIManager"):OpenUI("main_userinfocard", "miniui/miniworld/userInfoInteract", "main_userinfocardAutoGen", userinfo)
  end
end

function InGameCastCtrl:SetVisible(bVisible)
  self.view:SetVisible(bVisible)
end

function InGameCastCtrl:OnUpdate()
  GetInst("BroadcastMgr"):ExcutePlayAnimation()
end

function InGameCastCtrl:SetCasterSelectIdx(idx)
  self.view:SetCasterSelectIdx(idx)
end
