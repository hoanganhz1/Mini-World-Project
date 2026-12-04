local CreateServerView = Class("CreateServerView", ClassList.UIBaseView)

function CreateServerView:Create(param)
  return ClassList.CreateServerView.new(param)
end

function CreateServerView:Init(param)
  self.super:Init(param)
end

function CreateServerView:InitView()
  self.widgets.baseinfo = self.root:getChildByPath("baseinfo")
  self.peopelNumContr = self.widgets.baseinfo:getController(self.define.controllers.peopelNum)
  self.widgets.input_password = self.root:getChildByPath("baseinfo.input_password")
  self.widgets.input_password:setKeyboardType(9216)
  self.widgets.input_password:setPassword(true)
  self.widgets.input_password:setText("")
  self.widgets.tips = self.root:getChild("tips")
  self.tipsFrameContr = self.root:getController(self.define.controllers.showtips)
  self.tipsContentContr = self.widgets.tips:getController(self.define.controllers.createroom_success)
  self.widgets.tips1 = self.root:getChild("tips1")
  self.widgets.tips2 = self.root:getChild("tips2")
  self.widgets.tips3 = self.root:getChild("tips3")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function CreateServerView:ShowArchiveList(count)
  local showmap_contrl = self.root:getController(self.define.controllers.showmap)
  if 0 < count then
    showmap_contrl:setSelectedIndex(1)
    self.widgets.maplistArchiveList:setNumItems(count)
    standReportEvent("6607", "CREATE_SERVER_ROOM", "-", "view")
  else
    showmap_contrl:setSelectedIndex(0)
    self.widgets.maplistArchiveList:setNumItems(0)
    self:SetTips()
  end
end

function CreateServerView:RefreshArchive(obj, data, index)
  if data == nil then
    return
  end
  local name = obj:getChild("name")
  local map = obj:getChild("img")
  local typetext = obj:getChild("typetext")
  name:setText(data.worldname)
  typetext:setText(GetInst("MapKindMgr"):GetKindName(data.gameLabel))
  local imgPath = string.format("data/w%s/thumb.png_", data.worldid)
  if gFunc_isStdioFileExist(imgPath) then
    map:setURL(imgPath)
  else
    map:setURL("ui/snap_empty.png")
  end
end

function CreateServerView:ShowArchiveInfo(data)
  if data == nil then
    return
  end
  if self.widgets.servername:getText() == "" then
    self.widgets.servername:setText(GetS(55401, AccountManager:getNickName()))
  end
end

function CreateServerView:GetServerName()
  return self.widgets.servername:getText() or ""
end

function CreateServerView:GetServerDesc()
  return self.widgets.serverdesc:getText() or ""
end

function CreateServerView:GetPeopleNum()
  return self.peopelNumContr:getSelectedIndex() + 1 or 6
end

function CreateServerView:GetPassword()
  return self.widgets.input_password:getText()
end

function CreateServerView:CleartPassword()
  self.widgets.input_password:setText("")
end

function CreateServerView:GetFriendAuthority()
  return self.widgets.baseinfoEnter1:isSelected() and 1 or 0
end

function CreateServerView:GetWhiteListAuthority()
  return self.widgets.baseinfoEnter2:isSelected() and 1 or 0
end

function CreateServerView:ShoworHidePassword(isshow)
  self.widgets.input_password:setPassword(isshow)
end

function CreateServerView:ShowCreatServerFrameContent(issuccess)
  if issuccess then
    self.tipsContentContr:setSelectedIndex(0)
  else
    self.tipsContentContr:setSelectedIndex(1)
  end
end

function CreateServerView:ShowCreatServerFrame(isshow)
  if isshow then
    self.tipsFrameContr:setSelectedIndex(1)
  else
    self.tipsFrameContr:setSelectedIndex(0)
  end
end

function CreateServerView:SetDefaultPlayerNum()
  self.peopelNumContr:setSelectedIndex(5)
end

function CreateServerView:SetTips()
  if GetInst("CreateServerManager"):CheckConditions() then
    self.widgets.tips1:setText(GetS(55323))
    self.widgets.tips2:setVisible(true)
    self.widgets.tips3:setVisible(true)
  else
    self.widgets.tips1:setText(GetS(55445))
    self.widgets.tips2:setVisible(false)
    self.widgets.tips3:setVisible(false)
  end
end
