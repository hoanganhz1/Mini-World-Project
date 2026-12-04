local WelfareShowComponentView = Class("WelfareShowComponentView", ClassList.UIBaseView)

function WelfareShowComponentView:Create(param)
  return ClassList.WelfareShowComponentView.new(param)
end

function WelfareShowComponentView:Init(param)
  self.super:Init(param)
  self.needflash = false
end

function WelfareShowComponentView:InitView()
  self.widgets.n0:setVirtual()
end

function WelfareShowComponentView:ItemReander(comp, idx, obj, data, ids, mapid, haveOParation, haveComment)
  local item = tolua.cast(obj, "miniui.GComponent")
  local icon = item:getChild("n7")
  local label = item:getChild("n10")
  local nametext = item:getChild("name")
  local button = item:getChild("n9")
  local num = item:getChild("num")
  local labelctlr = label:getController("c1")
  local buttontext = button:getChild("n4")
  local redpoint = button:getChild("redpoint")
  local actDesc = item:getChild("actDesc")
  GetInst("NewDeveloperStoreInterface"):LoadingSetItemIcon(icon, data.item_id)
  local name, desc = GetInst("NewDeveloperStoreInterface"):GetItemNameAndDesc(data.item_id)
  labelctlr:setSelectedIndex(data.ctype - 1)
  name = GetInst("NewDeveloperStoreInterface"):DealShowItemNmae(name)
  nametext:setText(name)
  num:setText("X" .. data.item_num)
  redpoint:setVisible(false)
  local CtypeTbl = GetInst("NewDeveloperStoreInterface"):GetWelfareCtypeTbl()
  if data.ctype >= CtypeTbl.ct_consume_money and data.ctype <= CtypeTbl.ct_consume_minidian and data.limit_stime and data.limit_day then
    local leftDay = utils.ts2day(data.limit_stime + data.limit_day * 86400) - utils.ts2day(getServerNow())
    local str = GetS(23200) .. leftDay .. GetS(23107)
    actDesc:setText(str)
    actDesc:setVisible(true)
  else
    actDesc:setVisible(false)
  end
  local ltype, strtime = self:CheckTime(data.ctype, ids, data.id, mapid, haveOParation, haveComment, data.cost_num)
  if ltype ~= 1 then
    button:setGrayed(true)
    if strtime ~= "" then
      buttontext:setText(GetS(23111, strtime))
    elseif ltype == 2 then
      buttontext:setText(GetS(23162))
    else
      button:setGrayed(false)
      buttontext:setText(GetS(23095))
    end
  elseif data.ctype >= CtypeTbl.ct_consume_money and data.ctype <= CtypeTbl.ct_consume_minidian then
    redpoint:setVisible(false)
    button:setGrayed(false)
    buttontext:setText(strtime)
  else
    redpoint:setVisible(true)
    button:setGrayed(false)
    buttontext:setText(GetS(23095))
  end
  self:ReportPoint(data.ctype, mapid)
end

function WelfareShowComponentView:CheckTime(ctype, ids, id, mapid, haveOParation, haveComment, costNum)
  local ltype = 4
  local strtime = ""
  local CtypeTbl = GetInst("NewDeveloperStoreInterface"):GetWelfareCtypeTbl()
  if id then
    if ids then
      for k, v in pairs(ids) do
        if v == id then
          ltype = 2
          if ctype < CtypeTbl.ct_evaluate_map then
            strtime = self:GetStrTip(ctype)
          end
          break
        end
      end
    end
    if ltype ~= 2 then
      if ctype >= CtypeTbl.ct_consume_money and ctype <= CtypeTbl.ct_consume_minidian then
        ltype = 1
        strtime = self:GetStrTip(ctype, costNum)
      elseif GetInst("NewDeveloperStoreInterface"):CheckCondition(ctype, mapid, haveOParation, haveComment) then
        ltype = 1
      else
        ltype = 3
        strtime = self:GetStrTip(ctype, costNum)
      end
    end
  elseif ctype >= CtypeTbl.ct_consume_money and ctype <= CtypeTbl.ct_consume_minidian then
    ltype = 1
    strtime = self:GetStrTip(ctype, costNum)
  end
  return ltype, strtime
end

function WelfareShowComponentView:isNeedFlushData()
  return self.needflash
end

function WelfareShowComponentView:FlushedData()
  self.needflash = false
end

function WelfareShowComponentView:GetStrTip(ctype, costNum)
  local now_time = getServerTime()
  local timeTable = os.date("*t", now_time)
  local time = 0
  local tips = ""
  local Timelen = 0
  local lentable = {}
  local Newtable = {}
  local Timetable = {}
  local wday = 7 - timeTable.wday + 2
  if ctype == 1 then
    time = os.time({
      year = timeTable.year,
      month = timeTable.month,
      day = timeTable.day,
      hour = timeTable.hour + 1,
      min = 0,
      sec = 0
    })
  elseif ctype == 2 then
    time = os.time({
      year = timeTable.year,
      month = timeTable.month,
      day = timeTable.day + 1,
      hour = 0,
      min = 0,
      sec = 0
    })
  elseif ctype == 3 then
    time = os.time({
      year = timeTable.year,
      month = timeTable.month,
      day = timeTable.day + wday,
      hour = 0,
      min = 0,
      sec = 0
    })
  elseif ctype == 4 then
    time = os.time({
      year = timeTable.year,
      month = timeTable.month + 1,
      day = 1,
      hour = 0,
      min = 0,
      sec = 0
    })
  elseif ctype == 5 then
    tips = GetS(23159)
  elseif ctype == 6 then
    tips = GetS(23160)
  elseif ctype == 7 then
    tips = GetS(23161)
  elseif ctype == 8 then
    tips = GetS(23201) .. (costNum or 0) .. GetS(23203) .. GetS(23202)
  elseif ctype == 9 then
    tips = GetS(23201) .. (costNum or 0) .. GetS(23204) .. GetS(23202)
  elseif ctype == 10 then
    tips = GetS(23201) .. (costNum or 0) .. GetS(23042) .. GetS(23202)
  elseif ctype == 11 then
  end
  local lasttimeTable = os.date("*t", time)
  if tips == "" and 0 < time then
    tips = self:GetTimeLenStr(time - now_time)
  end
  return tips
end

function WelfareShowComponentView:GetTimeLenStr(timelen)
  local day, h, m, s = 0, 0, 0, 0
  local ltimelen = timelen
  day = timelen / 86400
  day = self:Getceil(day)
  ltimelen = ltimelen - day * 3600 * 24
  h = ltimelen / 3600
  h = self:Getceil(h)
  ltimelen = ltimelen - h * 3600
  m = ltimelen / 60
  m = self:Getceil(m)
  s = ltimelen - m * 60
  if s < 0 then
    s = 0
  end
  local strtime = ""
  if 0 < day then
    strtime = day .. GetS(23107)
  elseif 0 < h then
    strtime = h .. GetS(23108)
  elseif 0 < m then
    strtime = m .. GetS(23109)
  elseif 0 < s then
    strtime = s .. GetS(23110)
    if s <= 1 then
      self.needflash = true
    end
  end
  return strtime
end

function WelfareShowComponentView:Getceil(Num)
  Num = string.format("%d", Num)
  Num = tonumber(Num)
  return Num
end

function WelfareShowComponentView:ReportPoint(ctype, mapid, isclick)
  local eventName = isclick and "click" or "view"
  if eventName == "view" then
    if not self.define.recordList then
      self.define.recordList = {}
      self.define.recordList[mapid] = {}
    end
    if self.define.recordList[mapid][ctype] then
      return
    end
    self.define.recordList[mapid][ctype] = true
  end
  if ctype == 1 then
    standReportEvent("6001", "PROP_FREEAWARD", "LogHour", eventName, {cid = mapid})
  elseif ctype == 2 then
    standReportEvent("6001", "PROP_FREEAWARD", "LogDay", eventName, {cid = mapid})
  elseif ctype == 3 then
    standReportEvent("6001", "PROP_FREEAWARD", "LogWeek", eventName, {cid = mapid})
  elseif ctype == 4 then
    standReportEvent("6001", "PROP_FREEAWARD", "LogMonth", eventName, {cid = mapid})
  elseif ctype == 5 then
    standReportEvent("6001", "PROP_FREEAWARD", "MapEvaluate", eventName, {cid = mapid})
  elseif ctype == 6 then
    standReportEvent("6001", "PROP_FREEAWARD", "MapComment", eventName, {cid = mapid})
  elseif ctype == 7 then
    standReportEvent("6001", "PROP_FREEAWARD", "MapCollenct", eventName, {cid = mapid})
  end
end
