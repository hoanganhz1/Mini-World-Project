local CloudServerCopyCtrl = Class("CloudServerCopyCtrl", ClassList.UIBaseCtrl)

function CloudServerCopyCtrl:Create(param)
  return ClassList.CloudServerCopyCtrl.new(param)
end

function CloudServerCopyCtrl:Init(param)
  self.define.listOffsetX = 0
  self.define.listOffsetY = 10
  self.define.serverHeight = 108
  self.define.listCount = 10
end

function CloudServerCopyCtrl:Start()
  local param = self.model:GetCopyData()
  local selectIndex = self.model:GetSelectIndex()
  self.view:ShowCopyPanel(selectIndex, param)
end

function CloudServerCopyCtrl:Refresh()
  self:ShowPanelData()
end

function CloudServerCopyCtrl:Reset()
end

function CloudServerCopyCtrl:ShowPanelData()
  local data = GetInst("UIManager"):GetCtrl("CloudServerLobby"):getAllServerlist()
  local room_id = self.model:GetIncomingParam().roomId
  self.model:SetArchiveData(data, room_id)
  local roomData = self.model:GetArchiveData()
  local selectIndex = self.model:GetSelectIndex()
  self.view:ShowCopyPanel(selectIndex, roomData)
end

function CloudServerCopyCtrl:MapArchiveClicked()
  local index = this:GetClientID()
  if 0 < index then
    self.model:SetSelectIndex(index)
    self.view:SetSelectedArchive(index)
  end
end

function CloudServerCopyCtrl:CopySureBtnClick()
  local room_id = self.model:GetIncomingParam().roomId
  local des_room_id = self.model:GetSelectRoomId()
  local data_type = self.model:GetIncomingParam().type
  
  local function callback(ret)
    self:RespCopyRentServerPlayer(ret)
  end
  
  CloudServerNetMgr:CopyCloudServerArchivePlayerData(des_room_id, room_id, data_type, callback)
end

function CloudServerCopyCtrl:RespCopyRentServerPlayer(ret)
  if not ret then
    return
  end
  if ret.ret == 0 then
    GetInst("UIManager"):GetCtrl("CloudServerPlayer"):SetDataAndShow(self.model:GetIncomingParam().roomId)
    GetInst("UIManager"):Close("CloudServerCopy")
  elseif ret.msg == "empty" then
    ShowGameTips(GetS(9763))
  elseif ret.msg == "b_in_w_master" then
    ShowGameTips(GetS(9765))
  elseif ret.msg == "w_master_in_b" then
    ShowGameTips(GetS(9766))
  else
    ShowGameTips(ret.msg)
  end
end
