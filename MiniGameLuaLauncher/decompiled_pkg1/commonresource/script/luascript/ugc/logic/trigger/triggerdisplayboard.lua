if not class then
  return
end
class.define("TriggerDisplayBoard", {
  constructor = function(self)
  end,
  showBoard = function(self, playerid, boardid)
    return GameVM.DisPlayBoard:showBoard(playerid, boardid) == ErrorCode.OK
  end,
  hideBoard = function(self, playerid, boardid)
    return GameVM.DisPlayBoard:hideBoard(playerid, boardid) == ErrorCode.OK
  end,
  setBoardPicture = function(self, playerid, boardid, pictureid)
    return GameVM.DisPlayBoard:setBoardPicture(playerid, boardid, pictureid) == ErrorCode.OK
  end,
  setBoardVideoUrl = function(self, playerid, boardid, url)
    return GameVM.DisPlayBoard:setBoardVideoUrl(playerid, boardid, url) == ErrorCode.OK
  end,
  setBoardCustomUI = function(self, playerid, boardid, uiid)
    return GameVM.DisPlayBoard:setBoardCustomUI(playerid, boardid, uiid) == ErrorCode.OK
  end,
  setViedoPlayMode = function(self, playerid, boardid, playmode)
    return GameVM.DisPlayBoard:setViedoPlayMode(playerid, boardid, playmode) == ErrorCode.OK
  end,
  setNetViedo = function(self, playerid, boardid, url)
    return GameVM.DisPlayBoard:setNetViedo(playerid, boardid, url) == ErrorCode.OK
  end
}, class.Base)
