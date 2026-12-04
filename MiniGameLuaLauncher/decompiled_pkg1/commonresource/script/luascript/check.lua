local ret = ""

local function check()
  if AccountManager and AccountManager.origin then
    local origin = AccountManager.origin
    if type(origin) == "userdata" and origin.getAccountData then
      local acc = origin:getAccountData()
      if type(acc) == "userdata" then
        local Model = origin:getRoleModel()
        local GenuisLV = acc:getGenuisLv(Model)
        local SkinID = origin:getRoleSkinModel()
        return {
          GenuisLV,
          Model,
          SkinID
        }
      end
    end
  end
  return {
    0,
    0,
    0
  }
end

return check()
