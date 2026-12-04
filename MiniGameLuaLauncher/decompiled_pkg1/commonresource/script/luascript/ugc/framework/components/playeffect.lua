local PlayEffect = ComponentClass("PlayEffect")
PlayEffect.displayName = UGCTools.GetS(307041)
PlayEffect.propertys = {
  startMsg = {
    type = Mini.CustomMsg,
    displayName = UGCTools.GetS(307042),
    sort = 1
  },
  endMsg = {
    type = Mini.CustomMsg,
    displayName = UGCTools.GetS(307043),
    sort = 2
  },
  effect = {
    type = Mini.Number,
    style = ComponentUIStyle.Effect,
    displayName = UGCTools.GetS(307044),
    tips = "tips",
    sort = 3
  },
  isFollow = {
    type = Mini.Bool,
    displayName = UGCTools.GetS(307045),
    sort = 4
  },
  isLoop = {
    type = Mini.Bool,
    displayName = UGCTools.GetS(307046),
    sort = 5
  },
  runtime = {
    type = Mini.Number,
    format = "%.1f",
    default = 3,
    minValue = 0,
    maxValue = math.pow(2, 31) - 1,
    displayName = UGCTools.GetS(307047),
    sort = 6
  },
  offsetPosition = {
    type = Mini.Vec3,
    default = Mini.Vec3(0, 0, 0),
    displayName = UGCTools.GetS(307049),
    stride = 1,
    sort = 8,
    style = ComponentUIStyle.Vector3Input,
    format = "%.0f"
  },
  scale = {
    type = Mini.Vec3,
    default = Mini.Vec3(1, 1, 1),
    displayName = UGCTools.GetS(25008),
    style = ComponentUIStyle.Vector3Input,
    format = "%.2f",
    minValue = {
      x = 0.1,
      y = 0.1,
      z = 0.1
    },
    maxValue = {
      x = 999,
      y = 999,
      z = 999
    },
    stride = 0.1,
    sort = 9
  },
  rotation = {
    type = Mini.Vec3,
    default = Mini.Vec3(0, 0, 0),
    displayName = UGCTools.GetS(307009),
    style = ComponentUIStyle.Vector3Input,
    format = "%.0f",
    stride = 1,
    sort = 10
  },
  offsetEnter = {
    type = Mini.GroupView,
    displayName = UGCTools.GetS(307048),
    tips = "tips",
    sort = 7,
    style = ComponentUIStyle.Jump,
    children = {
      "offsetPosition",
      "scale",
      "rotation"
    }
  }
}

function PlayEffect:Init(data)
end

function PlayEffect:OnStart()
end
