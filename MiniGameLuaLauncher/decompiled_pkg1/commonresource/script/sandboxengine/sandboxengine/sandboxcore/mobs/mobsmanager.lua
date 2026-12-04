local config = {
  ["3107"] = "SpiderMob",
  ["3267"] = "SpiderMob"
}

function CreateMobsManagerGetConfig(id)
  if id == nil then
    return ""
  end
  return config[tostring(id)] or ""
end
