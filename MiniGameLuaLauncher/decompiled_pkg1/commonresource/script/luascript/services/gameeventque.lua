if not class then
  return
end
return class.define("GameEventQue", {
  postGasTimer = function(self, stage, curtime, starttime, endtime)
    if GameEventQue and GameEventQue.postGasTimer ~= nil then
      GameEventQue:postGasTimer(stage, curtime, starttime, endtime)
    end
  end,
  postCurPlayerNum = function(self, alivenum, total)
    if GameEventQue and GameEventQue.postCurPlayerNum ~= nil then
      GameEventQue:postCurPlayerNum(alivenum, total)
    end
  end
}, class.ServiceBase)
