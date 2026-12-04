if not class then
  return
end
return class.define("ApiGameEventQue", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  postGasTimer = function(self, stage, curtime, starttime, endtime)
    self.Mini.gameeventque.postGasTimer(stage, curtime, starttime, endtime)
  end,
  postCurPlayerNum = function(self, alivenum, total)
    self.Mini.gameeventque.postCurPlayerNum(alivenum, total)
  end
}, class.Base)
