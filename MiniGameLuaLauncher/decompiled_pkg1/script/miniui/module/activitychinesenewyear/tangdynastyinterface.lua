function TangDynastyPlayerUserItem(player, itemid)
end

function TangDynastyPlayerGainItem(player, itemid)
end

function TangDynastyPlayerInteractActor(actor)
  if not actor then
    return
  end
  if actor:getDefID() == 3899 then
    if not GetInst("ActivityAnniversaryManager") then
      GetInst("MiniUIManager"):OpenUI("main_treasurebox", "miniui/miniworld/activity_Water_Carnival", "main_treasureboxAutoGen", {mob = actor})
      return
    end
    GetInst("ActivityAnniversaryManager"):ReqConfig(function()
      local startTime = GetInst("ActivityAnniversaryManager"):getTimeStamp(GetInst("ActivityAnniversaryManager").startTime)
      local endTime = GetInst("ActivityAnniversaryManager"):getTimeStamp(GetInst("ActivityAnniversaryManager").endTime)
      local curTimestamp = getServerTime()
      if startTime <= curTimestamp and endTime >= curTimestamp then
        local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
        if CltVersion and 68352 <= CltVersion then
          GetInst("ActivityAnniversaryManager"):OpenPartyBoxView(actor)
        else
          GetInst("MiniUIManager"):OpenUI("main_treasurebox", "miniui/miniworld/activity_Water_Carnival", "main_treasureboxAutoGen", {mob = actor})
        end
      end
    end)
  end
end

function ChineseNewYearRewardUI(itemId, itemNum)
  local param = {}
  param.itemId = itemId
  param.itemNum = itemNum
  GetInst("MiniUIManager"):OpenUI("main_popup_Carnival", "miniui/miniworld/activity_Water_Carnival", "main_popup_hdjlAutoGen", param)
end
