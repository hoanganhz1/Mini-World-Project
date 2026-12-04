local CreateServer_InfoView = Class("CreateServer_InfoView", ClassList.UIBaseView)

function CreateServer_InfoView:Create(param)
  return ClassList.CreateServer_InfoView.new(param)
end

function CreateServer_InfoView:Init(param)
  self.super:Init(param)
end

function CreateServer_InfoView:InitView()
  self.widgets.map = self.root:getChild("map")
  self.widgets.maptype = self.root:getChild("maptype")
  self.widgets.servername = self.root:getChild("servername")
  self.widgets.serverdesc = self.root:getChild("serverdesc")
  self.widgets.headIcon = self.root:getChildByPath("head.headicon")
  self.widgets.headFrame = self.root:getChildByPath("head.headframe")
  self.widgets.nickname = self.root:getChild("nickname")
  self.widgets.uin = self.root:getChild("uin")
  self.widgets.serverid = self.root:getChild("serverid")
  self.widgets.createdate = self.root:getChild("createdate")
  self.widgets.online_people = self.root:getChild("playernum")
  self.widgets.server_status = self.root:getChild("stauts")
  self.widgets.server_status_icon = self.root:getChild("icon_repair_server")
  self.widgets.curtemplate = self.root:getChild("template")
  self.widgets.authority = self.root:getChild("authority")
  self.widgets.server_status_icon:setVisible(false)
end

function CreateServer_InfoView:ShowServerInfo()
  local data = GetInst("CreateServerManager"):GetServerData()
  if data == nil then
    return
  end
  self.widgets.maptype:setText(GetInst("MapKindMgr"):GetKindName(data.label))
  self.widgets.map:setURL("ui/snap_empty.png")
  if data.thumbnail and type(data.thumbnail) == "string" then
    GetInst("GameHallToolInterface"):DownloadPng(self.widgets.map, data.thumbnail)
  end
  local roomname = data.room_name or ""
  self.widgets.servername:setText(roomname)
  local roomdesc = data.room_memo or ""
  self.widgets.serverdesc:setText(roomdesc)
  self:SetUserInfo()
  local serverid = data._k_ or ""
  self.widgets.serverid:setText(GetS(55328, serverid))
  local creatDate = os.date("%Y-%m-%d", data.init_time or 0)
  self.widgets.createdate:setText(GetS(55329, creatDate))
  local playernum = GetS(55330, string.format("%d/%d", data.player_count, data.player_max))
  self.widgets.online_people:setText(playernum)
  local server_status = ""
  if data.stat and data.stat == 0 then
    server_status = "[color=#E45454]" .. self.define.server_statusText[2] .. "[/color]"
  elseif data.stat and data.stat == 1 then
    server_status = "[color=#01C210]" .. self.define.server_statusText[1] .. "[/color]"
  end
  self.widgets.server_status:setText(GetS(55331, server_status))
  if data.maintain then
    local isshow = data.maintain == 1 and true or false
    self.widgets.server_status_icon:setVisible(isshow)
  end
  self.widgets.curtemplate:setText(GetS(55440, data.worldname))
  local authority = ""
  local authority_tab = {}
  if data.password and data.password ~= "" then
    table.insert(authority_tab, GetS(55394))
  end
  if data.auth and data.auth.af and data.auth.af == 1 then
    table.insert(authority_tab, GetS(9538))
  end
  if data.auth and data.auth.awl and data.auth.awl == 1 then
    table.insert(authority_tab, GetS(9539))
  end
  if #authority_tab ~= 0 then
    authority = table.concat(authority_tab, " ")
  else
    authority = GetS(25804)
  end
  self.widgets.authority:setText(authority)
end

function CreateServer_InfoView:SetUserInfo()
  local uin = AccountManager:getUin() or 0
  local nickname = AccountManager:getNickName() or ""
  local nameStr = ReplaceFilterString(nickname)
  nameStr = GetInst("GameHallToolInterface"):CutStringByWord(nameStr, 7)
  G_VipNamePreFixEntrency(self.widgets.nickname, uin, nameStr, self.widgets.nickname:getColor())
  self.widgets.uin:setText(getShortUin(uin))
  HeadFrameCtrl:CurrentHeadFramePic(self.widgets.headFrame)
  HeadCtrl:CurrentIconHead(self.widgets.headIcon)
end
