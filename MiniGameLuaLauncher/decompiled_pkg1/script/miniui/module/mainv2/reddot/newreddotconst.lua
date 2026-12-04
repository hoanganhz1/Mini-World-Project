local NewRedDotConst = {}
local E_RedDotType = {
  RedDot = 100,
  New = 200,
  Bubble = 300
}
NewRedDotConst.E_RedDotType = E_RedDotType
local E_MergeDataType = {
  LobbySurvival = "LobbySurvival",
  LobbyMultiPlayer = "LobbyMultiPlayer",
  LobbyMoreGame = "LobbyMoreGame",
  LobbySocialHall = "LobbySocialHall",
  LobbyProfile = "LobbyProfile",
  LobbyShop = "LobbyShop",
  LobbyRecharge = "LobbyRecharge",
  LobbyWelfare = "LobbyWelfare",
  LobbyBaoKu = "LobbyBaoKu",
  LobbyMisira = "LobbyMisira",
  LobbyPuzzle = "LobbyPuzzle",
  LobbyCompetition = "LobbyCompetition",
  LobbyH5Competion = "LobbyH5Competion",
  LobbyBp = "LobbyBp",
  LobbyDuanZaoTai = "LobbyDuanZaoTai",
  LobbyPvp = "LobbyPvp",
  LobbyMsgCenter = "LobbyMsgCenter",
  LobbyFriend = "LobbyFriend",
  PCEPageMain = "PCEPageMain",
  PCEPagePost = "PCEPagePost",
  ShopPreferential = "ShopPreferential",
  ShopGashapon = "ShopGashapon",
  ShopCustomSkinLib = "ShopCustomSkinLib",
  ShopDebris = "ShopDebris",
  ShopSkin = "ShopSkin",
  ShopAdvert = "ShopAdvert",
  ShopAdvertShop = "ShopAdvertShop",
  FriendMyFriend = "FriendMyFriend",
  FriendMyGroup = "FriendMyGroup",
  RechargeGroup = "RechargeGroup"
}
NewRedDotConst.E_MergeDataType = E_MergeDataType
local E_DataType = {
  HomeFruit = "HomeFruit",
  Achieve = "Achieve",
  Reply = "Reply",
  Notice = "Notice",
  BaoKu = "BaoKu",
  Recharge = "Recharge",
  RechargeGroupNew = "RechargeGroupNew",
  FriendApply = "FriendApply",
  FriendAccept = "FriendAccept",
  FriendChat = "FriendChat",
  FriendGroupApply = "FriendGroupApply",
  FriendGroupAccept = "FriendGroupAccept",
  FriendGroupChat = "FriendGroupChat",
  BaoKuPush = "BaoKuPush",
  RechargePush = "RechargePush",
  MisiraPush = "MisiraPush",
  PuzzlePush = "PuzzlePush",
  CompetitionPush = "CompetitionPush",
  H5CompetitionPush = "H5CompetitionPush",
  BpPush = "BpPush",
  PvpPush = "PvpPush",
  WelfarePush = "WelfarePush",
  DuanZaoTaiPush = "DuanZaoTaiPush",
  Survival = "Survival",
  MultiPlayer = "MultiPlayer",
  MoreGame = "MoreGame",
  SocialHall = "SocialHall",
  Profile = "Profile",
  Skin = "Skin",
  Giftpack = "Giftpack",
  Item = "Item",
  Graffiti = "Graffiti",
  Dreampack = "Dreampack",
  Starpack = "Starpack",
  Mountpack = "Mountpack",
  Adsshop = "Adsshop",
  Adsdraw = "Adsdraw",
  Weapon = "Weapon",
  Avatar = "Avatar",
  Mount = "Mount",
  Minicoin = "Minicoin",
  ShopSkinFreeBag = "ShopSkinFreeBag",
  ShopAdvertFreeBag = "ShopAdvertFreeBag",
  BpReward = "BpReward",
  BPMission = "BPMission",
  BpChallenge = "BpChallenge",
  MsgCenterC1 = "MsgCenterC1",
  MsgCenterC2 = "MsgCenterC2",
  MsgCenterC10001 = "MsgCenterC10001",
  MsgCenterC10002 = "MsgCenterC10002",
  MsgCenterC10003 = "MsgCenterC10003",
  MsgCenterC10004 = "MsgCenterC10004",
  MsgCenterC20001 = "MsgCenterC20001",
  MsgCenterC20002 = "MsgCenterC20002",
  MsgCenterC20003 = "MsgCenterC20003"
}
NewRedDotConst.E_DataType = E_DataType
NewRedDotConst.RedDotInfo = {
  Reply = E_RedDotType.Bubble,
  Notice = E_RedDotType.Bubble,
  Survival = E_RedDotType.New,
  MultiPlayer = E_RedDotType.New,
  MoreGame = E_RedDotType.New,
  SocialHall = E_RedDotType.New,
  Profile = E_RedDotType.New,
  Skin = E_RedDotType.New,
  Giftpack = E_RedDotType.New,
  Item = E_RedDotType.New,
  Graffiti = E_RedDotType.New,
  Dreampack = E_RedDotType.New,
  Starpack = E_RedDotType.New,
  Mountpack = E_RedDotType.New,
  Adsshop = E_RedDotType.New,
  Adsdraw = E_RedDotType.New,
  Weapon = E_RedDotType.New,
  Avatar = E_RedDotType.New,
  Mount = E_RedDotType.New,
  Minicoin = E_RedDotType.New,
  RechargePush = E_RedDotType.New,
  BaoKuPush = E_RedDotType.New,
  MisiraPush = E_RedDotType.New,
  PuzzlePush = E_RedDotType.New,
  CompetitionPush = E_RedDotType.New,
  H5CompetitionPush = E_RedDotType.New,
  BpPush = E_RedDotType.New,
  PvpPush = E_RedDotType.New,
  WelfarePush = E_RedDotType.New,
  DuanZaoTaiPush = E_RedDotType.New,
  FriendChat = E_RedDotType.Bubble,
  FriendApply = E_RedDotType.New,
  FriendAccept = E_RedDotType.Bubble,
  FriendGroupChat = E_RedDotType.Bubble,
  FriendGroupApply = E_RedDotType.New,
  FriendGroupAccept = E_RedDotType.Bubble,
  RechargeGroupNew = E_RedDotType.New,
  MsgCenterC1 = E_RedDotType.Bubble,
  MsgCenterC2 = E_RedDotType.Bubble,
  MsgCenterC10001 = E_RedDotType.Bubble,
  MsgCenterC10002 = E_RedDotType.Bubble,
  MsgCenterC10003 = E_RedDotType.Bubble,
  MsgCenterC10004 = E_RedDotType.Bubble,
  MsgCenterC20001 = E_RedDotType.Bubble,
  MsgCenterC20002 = E_RedDotType.Bubble,
  MsgCenterC20003 = E_RedDotType.Bubble
}
NewRedDotConst.E_MergeDataInfo = {
  LobbySurvival = {
    E_DataType.Survival
  },
  LobbyMultiPlayer = {
    E_DataType.MultiPlayer
  },
  LobbyMoreGame = {
    E_DataType.MoreGame
  },
  LobbySocialHall = {
    E_DataType.SocialHall
  },
  LobbyWelfare = {
    E_DataType.WelfarePush
  },
  LobbyProfile = {
    E_DataType.HomeFruit,
    E_DataType.Achieve,
    E_DataType.Reply,
    E_DataType.Profile
  },
  LobbyMsgCenter = {
    E_DataType.MsgCenterC1,
    E_DataType.MsgCenterC2,
    E_DataType.MsgCenterC10001,
    E_DataType.MsgCenterC10002,
    E_DataType.MsgCenterC10003,
    E_DataType.MsgCenterC10004,
    E_DataType.MsgCenterC20001,
    E_DataType.MsgCenterC20002,
    E_DataType.MsgCenterC20003
  },
  LobbyBaoKu = {
    E_DataType.BaoKu,
    E_DataType.BaoKuPush
  },
  LobbyMisira = {
    E_DataType.MisiraPush
  },
  LobbyRecharge = {
    E_DataType.Recharge,
    E_DataType.RechargePush,
    E_DataType.RechargeGroupNew
  },
  LobbyPuzzle = {
    E_DataType.PuzzlePush
  },
  LobbyCompetition = {
    E_DataType.CompetitionPush
  },
  LobbyH5Competion = {
    E_DataType.H5CompetitionPush
  },
  LobbyBp = {
    E_DataType.BpPush,
    E_DataType.BpReward,
    E_DataType.BPMission,
    E_DataType.BpChallenge
  },
  LobbyDuanZaoTai = {
    E_DataType.DuanZaoTaiPush
  },
  LobbyPvp = {
    E_DataType.PvpPush
  },
  LobbyFriend = {
    E_DataType.FriendApply,
    E_DataType.FriendAccept,
    E_DataType.FriendChat,
    E_DataType.FriendGroupApply,
    E_DataType.FriendGroupChat,
    E_DataType.FriendGroupAccept
  },
  LobbyNotice = {
    E_DataType.Notice
  },
  PCEPageMain = {
    E_DataType.HomeFruit,
    E_DataType.Achieve
  },
  PCEPagePost = {
    E_DataType.Reply
  },
  LobbyShop = {
    E_DataType.Skin,
    E_DataType.Giftpack,
    E_DataType.Item,
    E_DataType.Graffiti,
    E_DataType.Dreampack,
    E_DataType.Starpack,
    E_DataType.Mountpack,
    E_DataType.Adsshop,
    E_DataType.Adsdraw,
    E_DataType.Weapon,
    E_DataType.Avatar,
    E_DataType.Mount,
    E_DataType.ShopSkinFreeBag,
    E_DataType.ShopAdvertFreeBag
  },
  ShopPreferential = {
    E_DataType.Giftpack,
    E_DataType.Item,
    E_DataType.Graffiti
  },
  ShopGashapon = {
    E_DataType.Dreampack,
    E_DataType.Starpack,
    E_DataType.Mountpack
  },
  ShopCustomSkinLib = {
    E_DataType.Avatar
  },
  ShopDebris = {
    E_DataType.Mount
  },
  ShopSkin = {
    E_DataType.Skin,
    E_DataType.ShopSkinFreeBag
  },
  ShopAdvert = {
    E_DataType.Adsdraw,
    E_DataType.Adsshop,
    E_DataType.ShopAdvertFreeBag
  },
  ShopAdvertShop = {
    E_DataType.Adsshop,
    E_DataType.ShopAdvertFreeBag
  },
  FriendMyFriend = {
    E_DataType.FriendChat,
    E_DataType.FriendAccept
  },
  FriendMyGroup = {
    E_DataType.FriendGroupChat,
    E_DataType.FriendGroupAccept
  },
  RechargeGroup = {
    E_DataType.Recharge,
    E_DataType.RechargeGroupNew
  }
}
_G.NewRedDotConst = NewRedDotConst
MiniLog("NewRedDotConst loaded")
