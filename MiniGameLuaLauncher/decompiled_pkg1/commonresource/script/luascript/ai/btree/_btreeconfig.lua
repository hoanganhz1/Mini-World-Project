_G.BTreeConfig = {
  MOB_3200 = "BT_MOB_3200",
  MOB_3201 = "BT_MOB_3200",
  MOB_3202 = "BT_MOB_3200",
  MOB_3233 = "BT_MOB_3200",
  MOB_3234 = "BT_MOB_3200",
  MOB_3235 = "BT_MOB_3200",
  MOB_3236 = "BT_MOB_3200",
  MOB_3237 = "BT_MOB_3200",
  MOB_3238 = "BT_MOB_3200",
  MOB_3239 = "BT_MOB_3200",
  MOB_3210 = "BT_MOB_3210",
  MOB_3211 = "BT_MOB_3210",
  MOB_3212 = "BT_MOB_3212",
  MOB_3213 = "BT_MOB_3213",
  MOB_3204 = "BT_MOB_3204",
  MOB_3205 = "BT_MOB_3204",
  MOB_3206 = "BT_MOB_3204",
  MOB_3207 = "BT_MOB_3204",
  MOB_3208 = "BT_MOB_3208",
  MOB_3209 = "BT_MOB_3208",
  MOB_3214 = "BT_MOB_3214",
  MOB_3215 = "BT_MOB_3214",
  MOB_3216 = "BT_MOB_3216",
  MOB_3217 = "BT_MOB_3216",
  MOB_3218 = "BT_MOB_3218",
  MOB_3219 = "BT_MOB_3218",
  MOB_3229 = "BT_MOB_3229",
  MOB_3220 = "BT_MOB_3220",
  MOB_3221 = "BT_MOB_3220",
  MOB_3222 = "BT_MOB_3222",
  MOB_3223 = "BT_MOB_3223",
  MOB_3912 = "BT_MOB_3912",
  MOB_3913 = "BT_MOB_3913",
  MOB_3915 = "BT_MOB_3915",
  MOB_3022 = "BT_MOB_3022"
}

function CheckBTreeConfig(btscript)
  return BTreeConfig[btscript] and true or false
end

function GetBTreeConfig(btscript)
  return BTreeConfig[btscript] or ""
end
