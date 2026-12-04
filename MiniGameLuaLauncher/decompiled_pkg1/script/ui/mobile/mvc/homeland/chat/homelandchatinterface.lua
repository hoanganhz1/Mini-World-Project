local G_Table = _G
local mnw = G_Table.mnw_my_global
local ChatCfg = G_Table.HomeLandChatCfg
local HomeLandChatInterface = {}
local listViewFrameName = {
  ChatCfg.UiName.QQPanel .. ChatCfg.UiName.Relative.FriendListView,
  ChatCfg.UiName.MiniPanel .. ChatCfg.UiName.Relative.FriendListView,
  ChatCfg.UiName.HomeLandPanel .. ChatCfg.UiName.Relative.ChatMsgList,
  ChatCfg.UiName.QQPanel .. ChatCfg.UiName.Relative.ChatMsgList,
  ChatCfg.UiName.MiniPanel .. ChatCfg.UiName.Relative.ChatMsgList
}

local function isHadCtrl()
  return GetInst("UIManager"):GetCtrl("HomeLandChat")
end

function HomeLandChatInterface:sayHello()
  self:my_print("HomeLandChatInterface:sayHello..")
end

function HomeLandChatInterface:__isHadCtrl()
  self.__ctrl = isHadCtrl()
  return self.__ctrl
end

function HomeLandChatInterface:AddOrDeleteLoadingFlagAnim(kId, v)
  if not self:__isHadCtrl() then
    return
  end
  self.__ctrl.model:AddOrDeleteLoadingFlagAnim(kId, v)
end

function HomeLandChatInterface:setMsgSendFailed(kId, v)
  if not self:__isHadCtrl() then
    return
  end
  self.__ctrl.model:setMsgSendFailed(kId, v)
end

function HomeLandChatInterface:isMsgSendFailed(kId)
  if not self:__isHadCtrl() then
    return
  end
  self.__ctrl.model:isMsgSendFailed(kId)
end

function HomeLandChatInterface:getCurChattingFriendUin()
  if not self:__isHadCtrl() then
    return
  end
  return self.__ctrl.model:curChattingFriendUin()
end

function HomeLandChatInterface:DoRefresh(...)
  if not self:__isHadCtrl() then
    return
  end
  local paramList = {
    ...
  }
  if not self:__isHadCtrl() then
    return
  end
  if not (self.__ctrl.view and self.__ctrl.view.root) or not self.__ctrl.view.root:IsShown() then
    return
  end
  local cmd = paramList[1]
  if cmd == "chat_content_frame_event" then
    self.__ctrl:RespChatContentFrameEvent()
  elseif cmd == "req_send_msg" then
    self.__ctrl:ReqSendChatMsg(paramList[2])
  elseif cmd == "resp_send_msg" then
    self.__ctrl:RespSendChatMsg(paramList[2])
  elseif cmd == "on_friend_notify" then
    self.__ctrl:OnFriendNotify(paramList[2])
  elseif cmd == "on_friend_msg" then
    self.__ctrl:OnRecvFriendMsg(paramList[2])
  elseif cmd == "req_chat_msg" then
    self.__ctrl:Refresh()
  elseif cmd == "permits_change" then
    self.__ctrl:OnPermitsChange()
  elseif cmd == "on_qq_friend_info" then
    self.__ctrl:OnQQFriendInfoRefresh()
  end
end

function HomeLandChatInterface:Test()
  if not self:__isHadCtrl() then
    return
  end
  return self.__ctrl:Test()
end

local __obj = mnw.interface:inherit({HomeLandChatInterface})

function HomeLandChatCall(funName, ...)
  if not IsEnableHomeLand or not IsEnableHomeLand() then
    return
  end
  if not __obj or not type(__obj.funName) == "function" then
    print("HomeLandChatCall error ", tostring(__obj), "-", tostring(funName), "-", ...)
    return
  end
  return __obj[funName](__obj, ...)
end

for _, frameName in pairs(listViewFrameName) do
  G_Table[frameName .. "_tableCellAtIndex"] = function(tableView, index)
    local ctrl = isHadCtrl()
    if ctrl then
      return ctrl:TableCellAtIndex(tableView, index)
    end
  end
  G_Table[frameName .. "_numberOfCellsInTableView"] = function(tableView, index)
    local ctrl = isHadCtrl()
    if ctrl then
      return ctrl:NumberOfCellsInTableView(tableView, index)
    end
    return 0
  end
  G_Table[frameName .. "_tableCellSizeForIndex"] = function(tableView, index)
    local ctrl = isHadCtrl()
    if ctrl then
      return ctrl:TableCellSizeForIndex(tableView, index)
    end
    return 0, 0, 0, 0
  end
  G_Table[frameName .. "_tableCellWillRecycle"] = function(tableView, cell)
    local ctrl = isHadCtrl()
    if ctrl then
      ctrl:TableCellWillRecycle(tableView, cell)
    end
  end
  G_Table[frameName .. "_tableCellTouched"] = function(tableview, cell)
    local ctrl = isHadCtrl()
    if ctrl then
      ctrl:TableCellTouched(tableview, cell)
    end
  end
  G_Table[frameName .. "_scrollViewDidScroll"] = function(tableview, cell)
    local ctrl = isHadCtrl()
    if ctrl then
      ctrl:ScrollViewDidScroll(tableview, cell)
    end
  end
end
