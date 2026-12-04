UgcAssetType = {
  UNKOWN = 0,
  OMOD = 1,
  OBJ = 2,
  FCM = 3,
  CM = 4,
  TEXTURE = 5,
  AUDIO = 6,
  PREFAB = 7,
  SCENE = 8,
  MIDI = 9
}
local UGCResourceDef = {}
UGCResourceDef.ResTypeToAssetType = {
  [11] = {
    UgcAssetType.OMOD,
    UgcAssetType.OBJ,
    UgcAssetType.FCM,
    UgcAssetType.CM
  },
  [13] = {
    UgcAssetType.TEXTURE
  },
  [14] = {
    UgcAssetType.AUDIO,
    UgcAssetType.MIDI
  },
  [16] = {
    UgcAssetType.PREFAB
  },
  [80] = {
    UgcAssetType.SCENE
  }
}
UGCResourceDef.AssetTypeToResType = {
  [UgcAssetType.OMOD] = 11,
  [UgcAssetType.OBJ] = 11,
  [UgcAssetType.FCM] = 11,
  [UgcAssetType.CM] = 11,
  [UgcAssetType.TEXTURE] = 13,
  [UgcAssetType.AUDIO] = 14,
  [UgcAssetType.MIDI] = 14,
  [UgcAssetType.PREFAB] = 16,
  [UgcAssetType.SCENE] = 80
}
UGCResourceDef.ResourceMapInfoKey = "110100010101010101"
UGCResourceDef.PickUpPicStatus = {
  Succ = 0,
  NeedName = 1,
  Complete = 2,
  PickNothing = 3,
  FileMd5Exist = 4,
  FileLoadFail = 5,
  FileSizeError = 6,
  FileWidthHeightError = 7
}
UGCResourceDef.PickUpMusicStatus = {
  Succ = 0,
  Complete = 1,
  PickNothing = 2,
  FileMd5Exist = 3,
  PCUpdateLimit = 4,
  FileSizeError = 5
}
UGCResourceDef.ServerResState = {
  needUpload = 0,
  pending = 1,
  pass = 2,
  reject = 3,
  ban = 4
}
UGCResourceDef.ResUploadState = {
  None = 0,
  NeedUpload = 1,
  NeedUpdate = 2
}
UGCResourceDef.EnterWorldType = {
  None = 0,
  local_self = 1,
  local_other = 2,
  remote = 3
}
_G.UGCResourceDef = UGCResourceDef
