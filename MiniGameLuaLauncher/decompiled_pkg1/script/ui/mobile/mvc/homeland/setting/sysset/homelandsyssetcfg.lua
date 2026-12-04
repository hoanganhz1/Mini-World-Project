local Cfg = {}
local ClsName = "HomeLandSysSet"
Cfg.ClsName = "HomeLandSysSet"
Cfg.NavId = {Permission = 0}
Cfg.OnlinePermission = {
  AllCanEnter = 0,
  FriendCanEnter = 1,
  Custom = 2,
  Max = 3
}
Cfg.Layout = {
  NavBar = {
    StartPos = {x = 0, y = 11}
  }
}
Cfg.Nav = {
  {
    id = Cfg.NavId.Permission,
    tag = "Permission",
    title = GetS(412),
    xml = "ui/mobile/texture0/homechest.xml",
    searchbar = "true",
    icon = "icon_homeland_tab",
    nColor = {
      158,
      225,
      231
    },
    cColor = {
      255,
      153,
      63
    },
    statisticsId = 1
  }
}
Cfg.EditPwdMaxChar = 4
HomeLandSysSetConfig = Cfg
return Cfg
