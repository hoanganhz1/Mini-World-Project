if not class then
  return
end
return class.define("SSDisplayBoard", {
  constructor = function(self)
    self.UITOOL3DTYPE = {
      UITOOL3DTYPE_TEXTURE = 1,
      UITOOL3DTYPE_VIDEO = 2,
      UITOOL3DTYPE_UI = 3,
      UITOOL3DTYPE_GLOADER = 4,
      UITOOL3DTYPE_VIDEOEX = 5,
      UITOOL3DTYPE_VIDEOLOCALEX = 6,
      UITOOL3DTYPE_NETVIDEO = 7
    }
  end,
  getPlayerByUin = function(self, objid)
    local player
    objid = objid or 0
    objid = tonumber(objid)
    if objid then
      if objid == 0 then
        player = CurMainPlayer
      elseif WorldMgr and WorldMgr.getPlayerByUin then
        player = WorldMgr:getPlayerByUin(objid)
      elseif CurWorld then
        player = CurWorld:getActorMgr():findPlayerByUin(objid)
      end
    end
    if player then
      return ErrorCode.OK, player
    else
      return ErrorCode.FAILED
    end
  end,
  showBoard = function(self, playerid, boardid)
    if "number" ~= type(boardid) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(playerid)
    if player and boardid then
      local tdata = {}
      tdata[1] = boardid
      tdata[2] = true
      local param = {}
      param[1] = "SetDisplayBoardVisible"
      param[2] = tdata
      local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_OP_DISPLAYBOARD, param)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  hideBoard = function(self, playerid, boardid)
    if "number" ~= type(boardid) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(playerid)
    if player and boardid then
      local tdata = {}
      tdata[1] = boardid
      tdata[2] = false
      local param = {}
      param[1] = "SetDisplayBoardVisible"
      param[2] = tdata
      local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_OP_DISPLAYBOARD, param)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  setBoardPicture = function(self, playerid, boardid, pictureid)
    if "number" ~= type(boardid) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(playerid)
    if player and boardid and pictureid then
      local tdata = {}
      tdata[1] = boardid
      tdata[2] = pictureid
      tdata[3] = self.UITOOL3DTYPE.UITOOL3DTYPE_TEXTURE
      local param = {}
      param[1] = "UpdateDisplayBoard4Trigger"
      param[2] = tdata
      local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_OP_DISPLAYBOARD, param)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  setBoardVideoUrl = function(self, playerid, boardid, url)
    if "number" ~= type(boardid) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(playerid)
    if player and boardid and url and url ~= "" then
      if string.sub(url, 1, 4) ~= "http" then
        url = "http://" .. url
      end
      local tdata = {}
      tdata[1] = boardid
      tdata[2] = url
      tdata[3] = self.UITOOL3DTYPE.UITOOL3DTYPE_VIDEOLOCALEX
      local param = {}
      param[1] = "UpdateDisplayBoard4Trigger"
      param[2] = tdata
      local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_OP_DISPLAYBOARD, param)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  setBoardCustomUI = function(self, playerid, boardid, uiid)
    if "number" ~= type(boardid) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(playerid)
    if player and boardid and uiid and uiid ~= "" then
      local tdata = {}
      tdata[1] = boardid
      tdata[2] = uiid
      tdata[3] = self.UITOOL3DTYPE.UITOOL3DTYPE_UI
      local param = {}
      param[1] = "UpdateDisplayBoard4Trigger"
      param[2] = tdata
      local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_OP_DISPLAYBOARD, param)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  setViedoPlayMode = function(self, playerid, boardid, playmode)
    if "number" ~= type(boardid) and "number" ~= type(playmode) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(playerid)
    if player and boardid then
      local tdata = {}
      tdata[1] = boardid
      tdata[2] = playmode
      local param = {}
      param[1] = "ChangeVideoPlayMode4Trigger"
      param[2] = tdata
      local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_OP_DISPLAYBOARD, param)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  setNetViedo = function(self, playerid, boardid, url)
    if "number" ~= type(boardid) then
      return ErrorCode.FAILED
    end
    local ret, player = self:getPlayerByUin(playerid)
    if player and boardid and url and url ~= "" then
      if string.sub(url, 1, 4) ~= "http" then
        url = "http://" .. url
      end
      local tdata = {}
      tdata[1] = boardid
      tdata[2] = url
      tdata[3] = self.UITOOL3DTYPE.UITOOL3DTYPE_NETVIDEO
      local param = {}
      param[1] = "UpdateDisplayBoard4Trigger"
      param[2] = tdata
      local boardmgr = TriggerObjLibMgr:getDisplayBoardMgr()
      if boardmgr and boardmgr.SetVideoDisplayBoard4Trigger then
        boardmgr:SetVideoDisplayBoard4Trigger(boardid, self.UITOOL3DTYPE.UITOOL3DTYPE_NETVIDEO, url)
      else
        print("error  boardmgr and boardmgr.SetVideoDisplayBoard4Trigger")
      end
      local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.PLAYER_OP_DISPLAYBOARD, param)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
