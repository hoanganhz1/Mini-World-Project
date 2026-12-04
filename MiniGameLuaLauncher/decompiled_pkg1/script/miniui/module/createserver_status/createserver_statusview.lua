local CreateServer_StatusView = Class("CreateServer_StatusView", ClassList.UIBaseView)

function CreateServer_StatusView:Create(param)
  return ClassList.CreateServer_StatusView.new(param)
end

function CreateServer_StatusView:Init(param)
  self.super:Init(param)
end

function CreateServer_StatusView:InitView()
  self.maintain_contorl = self.root:getController(self.define.maintain_contorl)
  self.stat_contorl = self.widgets.btn_switch:getController(self.define.stat_contorl)
  self.widgets.notice_content = self.root:getChild("notice_content")
  self.widgets.server_status = self.root:getChild("server_status")
  self.widgets.online_people = self.root:getChild("server_num")
  self.widgets.createtime = self.root:getChild("server_createtime")
  self.widgets.runtime = self.root:getChild("server_runtime")
  self.widgets.server_status_icon = self.root:getChild("icon_repair")
end

function CreateServer_StatusView:ShowStatusInfo()
  local data = GetInst("CreateServerManager"):GetServerData()
  if data == nil then
    return
  end
  self.maintain_contorl:setSelectedIndex(data.maintain)
  self.stat_contorl:setSelectedIndex(data.stat)
  self.widgets.notice_content:setText(data.notice)
  local creatDate = os.date("%Y-%m-%d", data.init_time or 0)
  self.widgets.createtime:setText(GetS(55355, creatDate))
  local playernum = GetS(55397, string.format("%d/%d", data.player_count, data.player_max))
  self.widgets.online_people:setText(playernum)
  local server_status = ""
  if data.stat and data.stat == 0 then
    server_status = "[color=#E45454]" .. self.define.server_statusText[2] .. "[/color]"
  elseif data.stat and data.stat == 1 then
    server_status = "[color=#01C210]" .. self.define.server_statusText[1] .. "[/color]"
  end
  self.widgets.server_status:setText(GetS(55396, server_status))
  if data.maintain then
    local isshow = data.maintain == 1 and true or false
    self.widgets.server_status_icon:setVisible(isshow)
  end
  local open_time = data.open_time or 0
  self:SetServerRunTime(open_time)
end

function CreateServer_StatusView:SetServerSwitch(val)
  self.stat_contorl:setSelectedIndex(val)
end

function CreateServer_StatusView:SetServerMaintain(val)
  self.maintain_contorl:setSelectedIndex(val)
end

function CreateServer_StatusView:SetServerRunTime(open_time)
  if open_time == nil then
    return
  end
  if open_time == 0 then
    local minutestr = "0" .. GetS(4975)
    self.widgets.runtime:setText(GetS(55353, minutestr))
  else
    local limitTime = getServerNow() - open_time
    if limitTime < 0 then
      local minutestr = "0" .. GetS(4975)
      self.widgets.runtime:setText(GetS(55353, minutestr))
    else
      local day, hour, minute = GetDayTime(limitTime)
      if day == 0 then
        if hour == 0 then
          local minutestr = minute .. GetS(4975)
          self.widgets.runtime:setText(GetS(55353, minutestr))
        else
          local hourstr = hour .. GetS(558)
          self.widgets.runtime:setText(GetS(55353, hourstr))
        end
      else
        local daystr = GetS(55354, day, hour)
        self.widgets.runtime:setText(GetS(55353, daystr))
      end
    end
  end
end
