local BattleEndFriendListCtrl = Class("BattleEndFriendListCtrl", ClassList.UIBaseCtrl)

function BattleEndFriendListCtrl:Create(param)
  return ClassList.BattleEndFriendListCtrl.new(param)
end

function BattleEndFriendListCtrl:Init(param)
  self.super:Init(param)
  self.params = param
end

function BattleEndFriendListCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function BattleEndFriendListCtrl:Refresh()
  self.super:Refresh()
  callGlobalFuncByName("Reporters", "BattleEndFriendListFramen_OnShow_report")
  self.view:UpdateFriendListNum(GetInst("BattleEndFriendListGData"):GetPlayMateNum())
  self.view:RefreshView()
end

function BattleEndFriendListCtrl:UnRegisterUIEvents()
  MiniLog("qiwi test UnRegisterUIEvents", self.eventInfos)
  for k, v in pairs(self.eventInfos) do
    GetInst("MiniUIEventDispatcher"):removeEventListener(v.obj, v.key)
  end
  self.eventInfos = {}
end

function BattleEndFriendListCtrl:Reset()
  self.super:Reset()
  self:UnRegisterUIEvents()
  if self.view.widgets.listview and not tolua.isnull(self.view.widgets.listview) then
    GetInst("MiniUIComponents"):clearCallback(self.view.widgets.listview)
  end
end

function BattleEndFriendListCtrl:FGUIHandleEvent(eventName)
end

function BattleEndFriendListCtrl:ListviewClickItem(obj, context)
end

function BattleEndFriendListCtrl:ListviewItemRenderer(comp, idx, cell)
  idx = idx + 1
  local info = self.model:GetPlayMateInfo(idx) or {}
  self.view:UpdateCellAtIndex(cell, idx, info)
  local item = tolua.cast(cell, "miniui.GButton")
  local btn = item:getChild("btn_add")
  GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    GetInst("BattleEndFriendListGData"):AddFriend(info.uin)
    self.view:SettAddFriendAlreadyState(cell)
    local btnIsShow = btn:isVisible()
    if btnIsShow then
      callGlobalFuncByName("Reporters", "BattleEndFriendListFrameAddFriendBtn_OnClick_report", info.uin)
    end
  end)
end

function BattleEndFriendListCtrl:Btn_closeClick()
  GetInst("BattleEndFriendListGData"):ClearCache()
  GetInst("MiniUIManager"):CloseUI("BattleEndFriendListAutoGen", true)
end

function BattleEndFriendListCtrl:Btn_MaskClick()
  self:Btn_closeClick()
end
