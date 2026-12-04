_G.ShopJumpCfgType = {
  Skin = "skinJumpCfg",
  Avata = "avatarJumpCfg",
  Mount = "mountJumpCfg"
}
local data = Class("ShopJumpData")
local instance

function data:GetInst()
  if instance == nil then
    instance = ClassList.ShopJumpData.instance()
  end
  return instance
end

function data:SaveCfg()
  if not ns_shop_config2 then
    return
  end
  local skinJumpCfg = ns_shop_config2.skin_jump
  local avatarJumpCfg = ns_shop_config2.avatar_jump
  local mountJumpCfg = ns_shop_config2.mount_jump
  self.skinJumpCfg = self:checkCfg(skinJumpCfg)
  self.avatarJumpCfg = self:checkCfg(avatarJumpCfg)
  self.mountJumpCfg = self:checkCfg(mountJumpCfg)
  print("has save skinJumpCfg", skinJumpCfg)
end

function data:GetCfg(skinId, cfgType)
  if skinId == nil or tonumber(skinId) == nil then
    return
  end
  local skinCfg = self[cfgType]
  print("Get cfg skin cfg is", skinCfg)
  if not skinCfg then
    return
  end
  local jumpCfg = skinCfg[tonumber(skinId)]
  if not jumpCfg then
    MiniLog("not jump cfg")
    return
  end
  return jumpCfg.StringID, jumpCfg.JumpID
end

function data:checkCfg(cfgs)
  local ret = {}
  cfgs = cfgs or {}
  for id, cfg in pairs(cfgs) do
    local keyId = tonumber(id)
    if keyId and type(cfg) == "table" and check_apiid_ver_conditions(cfg) then
      ret[keyId] = cfg
    end
  end
  return ret
end

if not _G.ShopJumpData then
  _G.ShopJumpData = data:GetInst()
  _G.ShopJumpData:SaveCfg()
end
