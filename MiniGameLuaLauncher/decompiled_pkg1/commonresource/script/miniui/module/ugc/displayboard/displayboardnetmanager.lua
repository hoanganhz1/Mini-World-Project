local DisplayBoardNetManager = Class("DisplayBoardNetManager")
local instance

function DisplayBoardNetManager:GetInst()
  if instance == nil then
    instance = ClassList.DisplayBoardNetManager.instance()
  end
  return instance
end

function DisplayBoardNetManager:Init()
end

function DisplayBoardNetManager:Host2ClientVideoTime(content)
  if not content then
    return
  end
  local board_id = content.board_id
  local play_time = content.play_time
  if board_id and play_time then
    self:SeekToVideoPlayTime(board_id, play_time)
  end
end

function DisplayBoardNetManager:Client2HostVideoTime(content)
  print("SandboxLuaMsg:SubscibeMsgHandle(CONST_NET_EVENT_C2H_REQ_VIDEO_TIME")
  if not content then
    return
  end
  local uin = content.uin
  local board_id = content.board_id
  if uin and board_id then
    local msTime = self:GetVideoTimeMs(board_id)
    if SandboxLuaMsg then
      SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.UGC.CONST_NET_EVENT_H2C_RSP_VIDEO_TIME, {board_id = board_id, play_time = msTime})
    end
  end
end

function DisplayBoardNetManager:ReqHostVideoPlayTime(board_id)
  if CurMainPlayer and SandboxLuaMsg then
    local uin = CurMainPlayer:getUin() or 0
    SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.UGC.CONST_NET_EVENT_C2H_REQ_VIDEO_TIME, {uin = uin, board_id = board_id})
  end
end

function DisplayBoardNetManager:GetVideoTimeMs(board_id)
  if TriggerObjLibMgr then
    local boardmgr = TriggerObjLibMgr:getDisplayBoardMgr()
    if boardmgr and boardmgr.GetVideoPlayTime then
      local time = boardmgr:GetVideoPlayTime(board_id)
      return time
    end
  end
  return 0
end

function DisplayBoardNetManager:SeekToVideoPlayTime(board_id, time)
  if TriggerObjLibMgr then
    local boardmgr = TriggerObjLibMgr:getDisplayBoardMgr()
    if boardmgr and boardmgr.SeekToVideoPlayTime then
      boardmgr:SeekToVideoPlayTime(board_id, time)
    end
  end
end

function gFunc_ReqHostVideoPlayTime(board_id)
  GetInst("DisplayBoardNetManager"):ReqHostVideoPlayTime(board_id)
end
