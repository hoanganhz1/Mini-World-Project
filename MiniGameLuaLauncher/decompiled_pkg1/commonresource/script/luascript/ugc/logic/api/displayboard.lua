if not class then
  return
end
return class.define("ApiDisplayBoard", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  showBoard = function(self, playerid, boardid)
    return self.Mini.DisPlayBoard.showBoard(playerid, boardid)
  end,
  hideBoard = function(self, playerid, boardid)
    return self.Mini.DisPlayBoard.hideBoard(playerid, boardid)
  end,
  setBoardPicture = function(self, playerid, boardid, pictureid)
    return self.Mini.DisPlayBoard.setBoardPicture(playerid, boardid, pictureid)
  end,
  setBoardVideoUrl = function(self, playerid, boardid, url)
    return self.Mini.DisPlayBoard.setBoardVideoUrl(playerid, boardid, url)
  end,
  setBoardCustomUI = function(self, playerid, boardid, uiid)
    return self.Mini.DisPlayBoard.setBoardCustomUI(playerid, boardid, uiid)
  end,
  setViedoPlayMode = function(self, playerid, boardid, playmode)
    return self.Mini.DisPlayBoard.setViedoPlayMode(playerid, boardid, playmode)
  end,
  setNetViedo = function(self, playerid, boardid, url)
    return self.Mini.DisPlayBoard.setNetViedo(playerid, boardid, url)
  end
}, class.Base)
