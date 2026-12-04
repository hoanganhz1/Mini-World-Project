if not class then
  return
end
return class.define("Quest", {
  createQuest = function(self, playerid, questid)
    return ErrorCode.OK
  end,
  destroyQuest = function(self, playerid, questid)
    return ErrorCode.OK
  end
}, class.ServiceBase)
