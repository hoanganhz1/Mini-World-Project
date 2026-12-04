local TransferBoxCtrl = Class("TransferBoxCtrl", ClassList.UIBaseCtrl)

function TransferBoxCtrl:Create(param)
  return ClassList.TransferBoxCtrl.new(param)
end

function TransferBoxCtrl:Init(param)
  self.super:Init(param)
end

function TransferBoxCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(7000)
  self.view.root:center(true)
  local richText = self.view.widgets.inviteLabel
  GetInst("MiniUIEventDispatcher"):addEventListener(richText, UIEventType_Click, function(obj, context)
    if self.InvitePlayer_onClick then
      self:InvitePlayer_onClick()
    end
  end)
end

function TransferBoxCtrl:Refresh()
  self.super:Refresh()
  self.model:RefreshData()
  GetInst("CloudPortalInterface"):SetShowPanel(true)
  local content = self.view.widgets.content
  local mapName = self.model:GetMapName()
  if content then
    content:setText(GetS(111708, mapName))
  end
  self.view.widgets.button_sure:setTitle(GetS(3010))
  self.view.widgets.button_cancel:setTitle(GetS(3018))
  local richText = self.view.widgets.inviteLabel
  if richText then
    richText:setText(GetS(111707))
    local data = self.model:GetIncomingParam()
    if data and data.hideinvite then
      richText:setVisible(false)
    else
      richText:setVisible(true)
    end
  end
end

function TransferBoxCtrl:Reset()
  self.super:Reset()
end

function TransferBoxCtrl:FGUIHandleEvent(eventName)
end

function TransferBoxCtrl:InvitePlayer_onClick()
  GetInst("MiniUIManager"):HideUI("TransferBoxAutoGen")
  GetInst("MiniUIManager"):OpenUI("MemberList", "miniui/miniworld/cloudportal", "MemberListAutoGen")
end

function TransferBoxCtrl:Button_closeClick()
  GetInst("MiniUIManager"):CloseUI("TransferBoxAutoGen")
end

function TransferBoxCtrl:Button_sureClick()
  local data = self.model:GetIncomingParam()
  local callback
  if data.btrigger then
    local roominfo = "_#_#" .. (WorldMgr and WorldMgr:getFromWorldID() or 0) .. "#" .. self.model:GetMapId()
    do
      local mode = 0
      if AccountManager:getMultiPlayer() == 0 then
        mode = 1
      elseif ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
        mode = 3
      else
        mode = 2
      end
      standReportEvent("5012", "MINI_ADVANCEDMODEDEPLAY_MAINSCENE", "TransferAPI", "trans_start", {
        standby1 = "3",
        standby2 = roominfo,
        standby3 = mode
      })
    end
    if GameVmInterface then
      GameVmInterface:SetTransmitFlag({itype = "3", info = roominfo})
    end
    
    function callback(ret)
      if not ret and GameVmInterface then
        GameVmInterface:SetTransmitFlag(nil)
      end
    end
  end
  GetInst("CloudPortalInterface"):PreTransfer(callback)
end

function TransferBoxCtrl:Button_cancelClick()
  self:Button_closeClick()
end
