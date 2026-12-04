local main_postcardView = Class("main_postcardView", ClassList.UIBaseView)

function main_postcardView:Create(param)
  return ClassList.main_postcardView.new(param)
end

function main_postcardView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function main_postcardView:SetMapIco(path)
  self.widgets.mapIco:setIcon(path)
end

function main_postcardView:SetRoleInfo(profile, uin)
  local roleInfo = profile.RoleInfo
  if roleInfo then
    self.widgets.nickname:setText(roleInfo.NickName)
    HeadCtrl:SetPlayerHeadByUin(self.widgets.avatar, uin, roleInfo.Model, roleInfo.SkinID, roleInfo.HasAvatar)
  end
end

function main_postcardView:SetContent()
  local contents = {
    GetS(140007),
    GetS(140008),
    GetS(140009),
    GetS(140010),
    GetS(140011),
    GetS(140012),
    GetS(140013)
  }
  self.widgets.content:setText(contents[math.random(#contents)])
end
