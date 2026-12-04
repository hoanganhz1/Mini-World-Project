local class = _G.class
if not class then
  return
end
local container = _G.container
class.define("BuddyDetail", {
  uin = 0,
  model = 0,
  nickname = "",
  skinid = 0,
  credit = 0,
  vipinfo = {},
  yvid = 0,
  isonline = false,
  chest = {
    ChestTreeLevel = 0,
    water = 0,
    worms = 0
  },
  account = {
    get = function(self)
      return self:get_account()
    end
  },
  constructor = function(self, info, account)
    if info then
      self.uin = info.Uin
      self.model = info.RoleInfo.Model
      self.nickname = info.RoleInfo.NickName
      self.skinid = info.RoleInfo.SkinID
      self.credit = info.Credit
      self.yvid = info.yayaid
      self.vipinfo = account:qqinfo2vipinfo(info.QQLoginInfo or info)
      local chest = self.chest
      chest.water = account:random(0, 3)
      chest.worms = account:random(0, 1)
    end
    
    function self.get_account()
      return account
    end
  end
})
