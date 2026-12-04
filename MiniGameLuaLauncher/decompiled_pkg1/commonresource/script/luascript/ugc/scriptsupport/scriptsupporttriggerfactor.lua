_G.TriggerEventKeys = {
  Default = "def",
  ExCustomParams = "ex_customparams",
  EventObj = "eventobjid",
  ToObj = "toobjid",
  ItemID = "itemid",
  ItemNum = "itemnum",
  ItemIx = "itemix",
  Blockid = "blockid",
  PosX = "x",
  PosY = "y",
  PosZ = "z",
  TimerID = "timerid",
  TimerName = "timername",
  TimerTime = "timertime",
  Content = "content",
  EffectID = "effectid",
  Buff = "buff",
  BuffID = "buffid",
  BuffLevel = "bufflvl",
  Weather = "weather",
  Hour = "hour",
  Second = "second",
  Ticks = "ticks",
  PlayerAttr = "playerattr",
  PlayerMotion = "playermotion",
  CreatureAttr = "actorattr",
  CreatureMotion = "actormotion",
  Areaid = "areaid",
  Act = "act",
  InputKey = "vkey",
  AdvertisingName = "EventADName",
  ExeResult = "EventExeResult",
  Hurtlv = "hurtlv",
  Actorid = "actorid",
  Craftid = "craftid",
  Furanceid = "furanceid",
  Plotid = "plotid",
  Itemnum = "itemnum",
  targetactorid = "targetactorid",
  Varlibid = "libvarid",
  DropItemType = "defaultvalue",
  WeatherGroupid = "weathergroupid"
}
_G.TriggerFactorToEvent = {
  [1010001] = "Weather.Changed",
  [1010002] = {
    "GroupWeather.Changed",
    TriggerEventKeys.WeatherGroupid
  },
  [1020001] = "Game.Start",
  [1020002] = {
    "Game.Hour",
    TriggerEventKeys.Hour
  },
  [1020003] = {
    "Game.RunTime",
    {
      key = TriggerEventKeys.Ticks,
      func = "function (_ticks, _value) --\228\184\150\231\149\140Tick\229\143\152\229\140\150\n        _value = _value > 0.05 and _value or 0.05\n        _value = math.floor(_value*20)\n        return _ticks == _value\n    end"
    }
  },
  [1020004] = "Game.AnyPlayer.Victory",
  [1020005] = "Game.AnyPlayer.Defeat",
  [1020007] = "Game.AnyPlayer.EnterGame",
  [1020008] = "Game.AnyPlayer.LeaveGame",
  [1020009] = "minitimer.change",
  [1020010] = {
    "minitimer.change",
    TriggerEventKeys.TimerID
  },
  [1020011] = {
    "Game.RunTime",
    {
      key = TriggerEventKeys.Ticks,
      func = [[
function (_ticks, _value) --nowiki--
        _value = _value > 0.05 and _value or 0.05
        _value = math.floor(_value*20)
        return math.mod(_ticks, _value) == 0
    end]]
    }
  },
  [1020012] = "mapservice.notify",
  [1020015] = "BluePrint.BuildBegin",
  [1030001] = "Player.Die",
  [1030002] = "Player.Revive",
  [1030003] = {
    "Player.ChangeAttr",
    TriggerEventKeys.PlayerAttr
  },
  [1030004] = "Player.DefeatActor",
  [1030005] = "Player.Attack",
  [1030006] = "Player.AttackHit",
  [1030007] = "Player.DamageActor",
  [1030008] = "Player.BeHurt",
  [1030009] = "Player.MoveOneBlockSize",
  [1030010] = "Player.PlayAction",
  [1030011] = "Player.UseItem",
  [1030012] = "Player.AddItem",
  [1030013] = "Player.ConsumeItem",
  [1030014] = "Player.ClickActor",
  [1030015] = "Player.ClickBlock",
  [1030016] = "Player.MountActor",
  [1030017] = "Player.DismountActor",
  [1030018] = {
    "Player.MotionStateChange",
    TriggerEventKeys.PlayerMotion
  },
  [1030019] = "Player.Collide",
  [1030020] = "Player.PickUpItem",
  [1030021] = {
    "Player.AreaIn",
    TriggerEventKeys.Areaid
  },
  [1030022] = {
    "Player.AreaOut",
    TriggerEventKeys.Areaid
  },
  [1030023] = "Player.EquipChange",
  [1030024] = "Player.BackPackChange",
  [1030025] = "Player.ShortcutChange",
  [1030026] = "Player.SelectShortcut",
  [1030027] = "Player.DiscardItem",
  [1030028] = "Player.EquipOn",
  [1030029] = "Player.EquipOff",
  [1030030] = {
    "Player.InputContent",
    TriggerEventKeys.Content
  },
  [1030031] = {
    "Player.NewInputContent",
    TriggerEventKeys.Content
  },
  [1030032] = {
    "Player.InputKeyDown",
    TriggerEventKeys.InputKey
  },
  [1030033] = {
    "Player.InputKeyOnPress",
    TriggerEventKeys.InputKey
  },
  [1030034] = {
    "Player.InputKeyUp",
    TriggerEventKeys.InputKey
  },
  [1030035] = "Player.AddBuff",
  [1030036] = "Player.RemoveBuff",
  [1030037] = {
    "Player.RemoveBuff",
    TriggerEventKeys.Buff
  },
  [1030038] = "Player.LevelModelUpgrade",
  [1030039] = {
    "Player.NewInputContent",
    {
      key = TriggerEventKeys.Content,
      func = "(string.find(val,v2,1,true)~=nil)"
    }
  },
  [1030040] = {
    "Player.SelectShortcut",
    TriggerEventKeys.ItemID
  },
  [1040001] = "Actor.BeHurt",
  [1040002] = "Actor.Attack",
  [1040003] = "Actor.AttackHit",
  [1040004] = "Actor.Damage",
  [1040005] = "Actor.Die",
  [1040006] = "Actor.Beat",
  [1040007] = {
    "Actor.AreaIn",
    TriggerEventKeys.Areaid
  },
  [1040008] = {
    "Actor.AreaOut",
    TriggerEventKeys.Areaid
  },
  [1040009] = {
    "Actor.ChangeMotion",
    TriggerEventKeys.CreatureMotion
  },
  [1040010] = "Actor.Collide",
  [1040011] = {
    "Actor.ChangeAttr",
    TriggerEventKeys.CreatureAttr
  },
  [1040012] = "Actor.Create",
  [1040013] = "Actor.AddBuff",
  [1040014] = "Actor.RemoveBuff",
  [1040015] = {
    "Actor.RemoveBuff",
    TriggerEventKeys.Buff
  },
  [1040016] = "Actor.BeHurt",
  [1040017] = "Actor.Attack",
  [1040018] = "Actor.AttackHit",
  [1040019] = "Actor.Damage",
  [1040020] = "Actor.Die",
  [1040021] = "Actor.Beat",
  [1040022] = {
    "Actor.ChangeMotion",
    TriggerEventKeys.CreatureMotion
  },
  [1040023] = "Actor.Collide",
  [1040024] = {
    "Actor.ChangeAttr",
    TriggerEventKeys.CreatureAttr
  },
  [1040025] = "Actor.Create",
  [1040026] = "Actor.AddBuff",
  [1040027] = "Actor.RemoveBuff",
  [1040028] = "Actor.ClickActor",
  [1050001] = "Block.Dig.End",
  [1050002] = "Block.Remove",
  [1050003] = "Block.Trigger",
  [1050004] = "Backpack.ItemChange",
  [1050005] = "Block.Add",
  [1050006] = "Backpack.ItemPutIn",
  [1050007] = "Backpack.ItemTakeOut",
  [1050008] = "Block.Dig.Begin",
  [1050009] = "Block.Dig.Cancel",
  [1050010] = "Block.Dig.Begin",
  [1050011] = "Block.Dig.End",
  [1050012] = "Block.Dig.Cancel",
  [1050013] = "Block.DestroyBy",
  [1050014] = "Block.Add",
  [1050015] = "Block.Trigger",
  [1050016] = "Item.Pickup",
  [1050017] = "Player.ClickBlock",
  [1050018] = "Block.ChangeColor",
  [1060001] = "Actor.Projectile.Hit",
  [1060002] = {
    "Missile.AreaIn",
    TriggerEventKeys.Areaid
  },
  [1060003] = {
    "Missile.AreaOut",
    TriggerEventKeys.Areaid
  },
  [1060004] = {
    "DropItem.AreaIn",
    TriggerEventKeys.Areaid
  },
  [1060005] = {
    "DropItem.AreaOut",
    TriggerEventKeys.Areaid
  },
  [1060006] = "Item.Pickup",
  [1060007] = "Item.Disappear",
  [1060008] = "Missile.Create",
  [1060009] = "Item.Pickup",
  [1060010] = "Player.DiscardItem",
  [1060011] = "Item.Disappear",
  [1060012] = "Item.Damage",
  [1060013] = "Actor.Projectile.Hit",
  [1060014] = "Missile.Create",
  [1060015] = "Item.expend",
  [1060016] = "Player.UseGiftPack",
  [1060017] = "Player.EquipOn",
  [1060018] = "Player.EquipOff",
  [1060019] = "Item.Destroy",
  [1060020] = "Player.UseItem",
  [1060021] = {
    "Item.Create",
    TriggerEventKeys.DropItemType
  },
  [1060022] = "Item.Create",
  [1070001] = "Particle.Pos.OnCreate",
  [1070002] = "Particle.Player.OnCreate",
  [1070003] = "Particle.Mob.OnCreate",
  [1070004] = "Particle.Projectile.OnCreate",
  [1070005] = "Particle.Item.OnCreate",
  [1080001] = "Actor.AddBuff",
  [1080002] = "Actor.RemoveBuff",
  [1080003] = "Player.AddBuff",
  [1080004] = "Player.RemoveBuff",
  [1090001] = "Craft.end",
  [1090002] = "Craft.end",
  [1100001] = "Furnace.begin",
  [1100002] = "Furnace.end",
  [1100003] = "Furnace.begin",
  [1100004] = "Furnace.end",
  [1110001] = "Plot.begin",
  [1110002] = "Plot.end",
  [1110003] = "Plot.begin",
  [1110004] = "Plot.end",
  [1120001] = "UI.Button.Click",
  [1120002] = "UI.Show",
  [1120003] = "UI.Hide",
  [1120004] = "UI.Button.TouchBegin",
  [1120005] = "UI.LostFocus",
  [1120006] = "UI.Button.Click<1>",
  [1120007] = "UI.Button.TouchBegin<1>",
  [1120008] = "UI.LostFocus<1>",
  [1130001] = "QQMusic.PlayBegin",
  [1140001] = "MiNiVip_1",
  [1140002] = "MiNiVip_3",
  [1140003] = "Developer.BuyItem"
}
_G.TriggerEventNameWithParamNum = {
  [1120006] = 1,
  [1120007] = 1,
  [1120008] = 1
}
_G.TriggerFactorToMethod = {
  [10001] = {
    "createAreaRect",
    "Trigger.Area"
  },
  [10002] = {
    "offsetArea",
    "Trigger.Area"
  },
  [10003] = {
    "expandArea",
    "Trigger.Area"
  },
  [10005] = {
    "xyzToPos",
    "Trigger.World"
  },
  [10006] = {
    "offsetPos",
    "Trigger.World"
  },
  [10007] = {
    "getCenterPos",
    "Trigger.Area"
  },
  [10008] = {
    "getRandomPos",
    "Trigger.Area"
  },
  [10009] = {
    "getTimerTime",
    "Trigger.Timer"
  },
  [10010] = {
    "getRayLength",
    "Trigger.World"
  },
  [10015] = {
    "getRayBlock",
    "Trigger.World"
  },
  [10016] = {
    "calcDirectionByYawDirection",
    "Trigger.Actor"
  },
  [10017] = {
    "calcDirectionByYawAngle",
    "Trigger.Actor"
  },
  [10024] = {
    "offsetPosVal",
    "Trigger.World"
  },
  [10032] = {
    "getGrouplength",
    "Trigger.Group"
  },
  [10033] = {
    "getCountByValue",
    "Trigger.Group"
  },
  [10034] = {
    "getNoByValue",
    "Trigger.Group"
  },
  [10035] = {
    "hasValue",
    "Trigger.Group"
  },
  [10036] = {
    "hasValueByNo",
    "Trigger.Group"
  },
  [10037] = {
    "substring",
    "Trigger.Tool"
  },
  [10039] = {
    "getDate",
    "Trigger.World"
  },
  [10040] = {
    "getDate",
    "Trigger.World"
  },
  [10044] = {
    "getDate",
    "Trigger.World"
  },
  [10046] = {
    "getDate",
    "Trigger.World"
  },
  [10045] = {
    "getDateFromTime",
    "Trigger.World"
  },
  [10047] = {
    "getDateFromTime",
    "Trigger.World"
  },
  [10048] = {
    "GetStringLength",
    "Trigger.World"
  },
  [10049] = {
    "GetBuffDefName",
    "Trigger.Buff"
  },
  [10050] = {
    "GetBuffDefDesc",
    "Trigger.Buff"
  },
  [10051] = {
    "findNearestBlock",
    "Trigger.Actor"
  },
  [10052] = {
    "GetBackPackGridID",
    "Trigger.Player"
  },
  [10053] = {
    "GetShortCutGridID",
    "Trigger.Player"
  },
  [10054] = {
    "GetEquipGridID",
    "Trigger.Player"
  },
  [10041] = {
    "randomBlockID",
    "Trigger.Block"
  },
  [10042] = {"SplitStr", "Trigger"},
  [10043] = {
    "getStringInJson",
    "Trigger"
  },
  [20007] = {
    "calcHorizontalAngle",
    "Trigger.World"
  },
  [20008] = {
    "calcVerticalAngle",
    "Trigger.World"
  },
  [30002] = {
    "getRankTeam",
    "Trigger.Team"
  },
  [50002] = {
    "getAimPoint",
    "Trigger.Player"
  },
  [50004] = {
    "getBackpackItemNum",
    "Trigger.Player"
  },
  [50006] = {
    "getFaceYaw",
    "Trigger.Player"
  },
  [50007] = {
    "getPlayerName",
    "Trigger.Player"
  },
  [50009] = {
    "IsPlayerInGroup",
    "Trigger.PlayerGroup"
  },
  [50010] = {
    "objInArea",
    "Trigger.Area"
  },
  [50011] = {
    "hasBuff",
    "Trigger.Buff"
  },
  [50012] = {
    "getHost",
    "Trigger.Player"
  },
  [50018] = {
    "getTeam",
    "Trigger.Player"
  },
  [50033] = {
    "getFaceDirection",
    "Trigger.Player"
  },
  [50034] = {
    "getPropsType",
    "Trigger.Player"
  },
  [50037] = {
    "getActorFacade",
    "Trigger.Actor"
  },
  [50049] = {
    "randomFacadeID",
    "Trigger.Actor"
  },
  [50050] = {
    "playerid2string",
    "Trigger.CloudSever"
  },
  [50051] = {
    "string2playerid",
    "Trigger.CloudSever"
  },
  [50052] = {
    "GetProjectileShootPlayer",
    "Trigger.Actor"
  },
  [60001] = {
    "getPlayerNum",
    "Trigger.PlayerGroup"
  },
  [60002] = {
    "getPlayerIdx",
    "Trigger.PlayerGroup"
  },
  [60003] = {
    "getPlayerTotal",
    "Trigger.World"
  },
  [60005] = {
    "randomPlayer",
    "Trigger.PlayerGroup"
  },
  [60006] = {
    "getAllPlayers",
    "Trigger.World"
  },
  [60007] = {
    "getTeamPlayers",
    "Trigger.Team"
  },
  [60008] = {
    "getAreaPlayers",
    "Trigger.Area"
  },
  [70001] = {
    "getPosition",
    "Trigger.Creature"
  },
  [70004] = {
    "getCreatureIdx",
    "Trigger.CreatureGroup"
  },
  [70005] = {
    "getFaceYaw",
    "Trigger.Creature"
  },
  [70006] = {
    "getActorName",
    "Trigger.Creature"
  },
  [70008] = {
    "getActorID",
    "Trigger.Creature"
  },
  [70009] = {
    "IsCreatureInGroup",
    "Trigger.CreatureGroup"
  },
  [70010] = {
    "objInArea",
    "Trigger.Area"
  },
  [70011] = {
    "hasBuff",
    "Trigger.Buff"
  },
  [70012] = {
    "getTeam",
    "Trigger.Creature"
  },
  [70013] = {
    "getActorID",
    "Trigger.Creature"
  },
  [70014] = {
    "randomActorID",
    "Trigger.Creature"
  },
  [70017] = {
    "getActorFacade",
    "Trigger.Actor"
  },
  [70021] = {
    "GetProjectileShootMob",
    "Trigger.Actor"
  },
  [80001] = {
    "getCreatureNum",
    "Trigger.CreatureGroup"
  },
  [80003] = {
    "randomCreature",
    "Trigger.CreatureGroup"
  },
  [80004] = {
    "getTeamCreatures",
    "Trigger.Team"
  },
  [80005] = {
    "getAreaCreatures",
    "Trigger.Area"
  },
  [90002] = {
    "getItemNum",
    "Trigger.Item"
  },
  [90003] = {
    "getEventItemNum",
    "Trigger.Item"
  },
  [90004] = {
    "getItemName",
    "Trigger.Item"
  },
  [90006] = {
    "objInArea",
    "Trigger.Area"
  },
  [90007] = {
    "objInArea",
    "Trigger.Area"
  },
  [90008] = {
    "getItemID",
    "Trigger.Item"
  },
  [90010] = {
    "getActorFacade",
    "Trigger.Actor"
  },
  [90013] = {
    "randomItemID",
    "Trigger.Item"
  },
  [90019] = {
    "getItemDesc",
    "Trigger.Item"
  },
  [90020] = {
    "GetAttr",
    "Trigger.Item"
  },
  [100001] = {
    "getWeather",
    "Trigger.World"
  },
  [100002] = {
    "calcDistance",
    "Trigger.World"
  },
  [100005] = {
    "checkBlockSwitchStatus",
    "Trigger.Block"
  },
  [100006] = {
    "posInArea",
    "Trigger.Area"
  },
  [100007] = {
    "getBlockByPos",
    "Trigger.Block"
  },
  [100008] = {
    "calcDirectionByPos2Pos",
    "Trigger.World"
  },
  [100009] = {
    "calcDirectionByCoord",
    "Trigger.World"
  },
  [100010] = {
    "calcDirectionByAngle",
    "Trigger.World"
  },
  [100017] = {
    "randomWeatherID",
    "Trigger.World"
  },
  [100018] = {
    "GetGroupWeather",
    "Trigger.World"
  },
  [110001] = {
    "getMountObjid",
    "Trigger.Player"
  },
  [120001] = {
    "randomParticleEffectID",
    "Trigger.World"
  },
  [130001] = {
    "getEventAdname",
    "Trigger.World"
  },
  [140003] = {
    "GetBlockDefName",
    "Trigger.Block"
  },
  [140004] = {
    "GetBlockDefDesc",
    "Trigger.Block"
  },
  [140005] = {
    "GetBlockFacade",
    "Trigger.Block"
  },
  [150001] = {
    "makeGraphicsText",
    "Trigger.Graphics"
  },
  [150002] = {
    "makeflotageText",
    "Trigger.Graphics"
  },
  [150003] = {
    "makeGraphicsPro",
    "Trigger.Graphics"
  },
  [150004] = {
    "makeGraphicsArrowToActor",
    "Trigger.Graphics"
  },
  [150005] = {
    "makeGraphicsArrowToPos",
    "Trigger.Graphics"
  },
  [150006] = {
    "makeGraphicsSurfaceToActor",
    "Trigger.Graphics"
  },
  [150007] = {
    "makeGraphicsSurfaceToPos",
    "Trigger.Graphics"
  },
  [150008] = {
    "makeGraphicsLineToActor",
    "Trigger.Graphics"
  },
  [150009] = {
    "makeGraphicsLineToPos",
    "Trigger.Graphics"
  },
  [150010] = {
    "makeGraphicsImage",
    "Trigger.Graphics"
  },
  [160001] = {
    "getRandomColor",
    "Trigger.Graphics"
  },
  [170002] = {
    "getGroupRandomPos",
    "Trigger.Group"
  },
  [180002] = {
    "getGroupRandomArea",
    "Trigger.Group"
  },
  [190002] = {
    "getGroupRandomNumber",
    "Trigger.Group"
  },
  [190003] = {
    "getNumGroupMaxValue",
    "Trigger.Group"
  },
  [190004] = {
    "getNumGroupMinValue",
    "Trigger.Group"
  },
  [200002] = {
    "getGroupRandomString",
    "Trigger.Group"
  },
  [210002] = {
    "getGroupRandomBool",
    "Trigger.Group"
  },
  [220002] = {
    "getGroupRandomBlock",
    "Trigger.Group"
  },
  [230002] = {
    "getGroupRandomItem",
    "Trigger.Group"
  },
  [240002] = {
    "getGroupRandomActor",
    "Trigger.Group"
  },
  [250002] = {
    "getGroupRandomTimer",
    "Trigger.Group"
  },
  [260002] = {
    "getGroupRandomEffect",
    "Trigger.Group"
  },
  [270001] = {
    "getElementWidth",
    "Trigger.UI"
  },
  [270002] = {
    "getElementHeight",
    "Trigger.UI"
  },
  [270003] = {
    "getElementAngle",
    "Trigger.UI"
  },
  [270004] = {
    "getItemIcon",
    "Trigger.UI"
  },
  [270005] = {
    "getMonsterObjIcon",
    "Trigger.UI"
  },
  [270006] = {
    "getMonsterIcon",
    "Trigger.UI"
  },
  [270007] = {
    "getStatusIcon",
    "Trigger.UI"
  },
  [270008] = {
    "getBlockIcon",
    "Trigger.UI"
  },
  [270009] = {
    "getRoleIcon",
    "Trigger.UI"
  },
  [270010] = {
    "getShuctIcon",
    "Trigger.UI"
  },
  [280001] = {
    "randomProjectileID",
    "Trigger.Item"
  },
  [290001] = {
    "randomSoundID",
    "Trigger.World"
  },
  [300001] = {
    "getCloudValue",
    "Trigger.CloudSever"
  },
  [300002] = {
    "getCloudValue",
    "Trigger.CloudSever"
  },
  [300003] = {
    "getCloudNumber",
    "Trigger.CloudSever"
  },
  [300004] = {
    "getCloudString",
    "Trigger.CloudSever"
  },
  [300005] = {
    "getCloudValue",
    "Trigger.CloudSever"
  },
  [300006] = {
    "getCloudPlayer",
    "Trigger.CloudSever"
  },
  [300007] = {
    "getCloudNumber",
    "Trigger.CloudSever"
  },
  [300008] = {
    "getCloudNumber",
    "Trigger.CloudSever"
  },
  [300009] = {
    "getCloudNumber",
    "Trigger.CloudSever"
  },
  [300010] = {
    "getCloudNumber",
    "Trigger.CloudSever"
  },
  [300011] = {
    "getCloudNumber",
    "Trigger.CloudSever"
  },
  [300012] = {
    "getCloudNumber",
    "Trigger.CloudSever"
  },
  [300013] = {
    "getCloudIndex",
    "Trigger.CloudSever"
  },
  [300014] = {
    "getCloudKey",
    "Trigger.CloudSever"
  },
  [2040007] = {
    "IsPlayerInGroup",
    "Trigger.PlayerGroup"
  },
  [2040008] = {
    "objInArea",
    "Trigger.Area"
  },
  [2040009] = {
    "hasBuff",
    "Trigger.Buff"
  },
  [2040011] = {
    "checkActionAttrState",
    "Trigger.Player"
  },
  [2040015] = {
    "isEquipByResID",
    "Trigger.Player"
  },
  [2040017] = {
    "enoughSpaceForItem",
    "Trigger.Player"
  },
  [2040018] = {
    "hasItemByBackpackBar",
    "Trigger.Player"
  },
  [2040020] = {
    "HasFriend",
    "Trigger.Player"
  },
  [2060003] = {
    "IsCreatureInGroup",
    "Trigger.CreatureGroup"
  },
  [2060004] = {
    "getActorID",
    "Trigger.Creature"
  },
  [2060007] = {
    "objInArea",
    "Trigger.Area"
  },
  [2060008] = {
    "hasBuff",
    "Trigger.Buff"
  },
  [2060011] = {
    "getActionAttrStatus",
    "Trigger.Creature"
  },
  [2080002] = {
    "objInArea",
    "Trigger.Area"
  },
  [2080003] = {
    "CompareItemid",
    "Trigger.Item"
  },
  [2080004] = {
    "objInArea",
    "Trigger.Area"
  },
  [2090002] = {
    "CompareBlockid",
    "Trigger.Block"
  },
  [2090004] = {
    "blockInArea",
    "Trigger.Area"
  },
  [2090005] = {
    "getBlockDir",
    "Trigger.Block"
  },
  [2090006] = {
    "getBlockByPos",
    "Trigger.Block"
  },
  [2090007] = {
    "getBlockSettingAttState",
    "Trigger.Block"
  },
  [221002] = {
    "getAreaBlockTypes",
    "Trigger.MiniCode"
  },
  [2100006] = {
    "IsMiniVip",
    "Trigger.Player"
  },
  [2120001] = {
    "getEffectType",
    "Trigger.World"
  },
  [2140001] = {
    "compareBuff",
    "Trigger.Buff"
  },
  [2150001] = {
    "getElementID",
    "Trigger.UI"
  },
  [3010001] = {
    "setWeather",
    "Trigger.World"
  },
  [3010002] = {
    "setWorldTime",
    "Trigger.World"
  },
  [3010003] = {
    "setGravity",
    "Trigger.World"
  },
  [3010004] = {
    "setMidJoin",
    "Trigger.World"
  },
  [3010013] = {
    "SetGroupWeather",
    "Trigger.World"
  },
  [3020001] = {"exeTrigger", "Trigger"},
  [3020002] = {
    "exeTriggerTimes",
    "Trigger"
  },
  [3020003] = {
    "setTriggerActive",
    "Trigger"
  },
  [3020004] = {
    "setTriggerListActive",
    "Trigger"
  },
  [3040001] = {
    "createBlock",
    "Trigger.Block"
  },
  [3040002] = {
    "destroyBlock",
    "Trigger.Block"
  },
  [3040003] = {
    "replaceBlock",
    "Trigger.Block"
  },
  [3040004] = {
    "setBlockSwitchStatus",
    "Trigger.Block"
  },
  [3040005] = {
    "setBlockSettingAttStatus",
    "Trigger.Block"
  },
  [3040006] = {
    "fillByBlock",
    "Trigger.Area"
  },
  [3040007] = {
    "clearAllBlock",
    "Trigger.Area"
  },
  [3040008] = {
    "cloneArea",
    "Trigger.Area"
  },
  [3040009] = {
    "replaceBlockToNewBlock",
    "Trigger.Area"
  },
  [3040010] = {
    "destroyBlockDrop",
    "Trigger.Block"
  },
  [3040011] = {
    "createBlock",
    "Trigger.Block"
  },
  [3040012] = {
    "PlayAct",
    "Trigger.Block"
  },
  [3040013] = {
    "replaceBlock",
    "Trigger.Block"
  },
  [3040014] = {
    "ClearAreaBlock",
    "Trigger.Area"
  },
  [3040015] = {
    "DestroySpecifyBlockType",
    "Trigger.Area"
  },
  [3040016] = {
    "DestroyBlock",
    "Trigger.Area"
  },
  [3040017] = {
    "ReplaceBlock",
    "Trigger.Area"
  },
  [3050001] = {
    "killPlayer",
    "Trigger.Player"
  },
  [3050002] = {
    "reviveToPos",
    "Trigger.Player"
  },
  [3050003] = {
    "setRevivePoint",
    "Trigger.Player"
  },
  [3050004] = {
    "setPlayerAttr",
    "Trigger.Player"
  },
  [3050005] = {
    "addBuff",
    "Trigger.Buff"
  },
  [3050006] = {
    "removeBuff",
    "Trigger.Buff"
  },
  [3050007] = {
    "setActionAttrState",
    "Trigger.Player"
  },
  [3050008] = {
    "setGameDefeat",
    "Trigger.Player"
  },
  [3050009] = {
    "setJoinJudge",
    "Trigger.Player"
  },
  [3050010] = {
    "setTeam",
    "Trigger.Player"
  },
  [3050011] = {
    "setPosition",
    "Trigger.Player"
  },
  [3050012] = {
    "setFaceDir",
    "Trigger.Player"
  },
  [3050013] = {
    "rotateCamera",
    "Trigger.Player"
  },
  [3050014] = {
    "addItemToBackpack",
    "Trigger.Player"
  },
  [3050016] = {
    "discardItem",
    "Trigger.Player"
  },
  [3050017] = {
    "removeGridItemByItemID",
    "Trigger.Player"
  },
  [3050018] = {
    "mountActor",
    "Trigger.Player"
  },
  [3050019] = {
    "mountActor",
    "Trigger.Player"
  },
  [3050020] = {
    "changeViewMode",
    "Trigger.Player"
  },
  [3050021] = {
    "setActionAttrState",
    "Trigger.Player"
  },
  [3050022] = {
    "tryNavigationToPos",
    "Trigger.Player"
  },
  [3050023] = {
    "setGameWin",
    "Trigger.Player"
  },
  [3050024] = {
    "playAct_TriggerByPlayer",
    "Trigger.Player"
  },
  [3050025] = {
    "notifyGameInfo2Self",
    "Trigger.Player"
  },
  [3050026] = {
    "useItem",
    "Trigger.Player"
  },
  [3050027] = {
    "notifySystemMsg2Self",
    "Trigger.Player"
  },
  [3050028] = {
    "setItemThrowAttAction",
    "Trigger.Player"
  },
  [3050029] = {
    "setItemDropAttAction",
    "Trigger.Player"
  },
  [3050030] = {
    "appendSpeed",
    "Trigger.Actor"
  },
  [3050031] = {
    "replaceBuff",
    "Trigger.Buff"
  },
  [3050032] = {
    "actEquipUpByResID",
    "Trigger.Player"
  },
  [3050033] = {
    "actEquipOffByEquipID",
    "Trigger.Player"
  },
  [3050034] = {
    "actCreateEquip",
    "Trigger.Player"
  },
  [3050035] = {
    "actDestructEquip",
    "Trigger.Player"
  },
  [3050036] = {
    "changeCustomModel",
    "Trigger.Actor"
  },
  [3050037] = {
    "recoverinitialModel",
    "Trigger.Actor"
  },
  [3050040] = {
    "playerHurt",
    "Trigger.Actor"
  },
  [3050041] = {
    "playerHurt",
    "Trigger.Actor"
  },
  [3050042] = {
    "playerHurtArea",
    "Trigger.Actor"
  },
  [3050043] = {
    "setNickName",
    "Trigger.Player"
  },
  [3050044] = {
    "changPlayerMoveType",
    "Trigger.Player"
  },
  [3050045] = {
    "setQuitJudge",
    "Trigger.Player"
  },
  [3050046] = {
    "setImmuneAttackType",
    "Trigger.Player"
  },
  [3050047] = {
    "removeImmuneAttackType",
    "Trigger.Player"
  },
  [3050048] = {
    "shakeCamera",
    "Trigger.Player"
  },
  [3050049] = {
    "stopShakeCamera",
    "Trigger.Player"
  },
  [3050050] = {
    "setGridItem",
    "Trigger.Player"
  },
  [3050051] = {
    "removeGridItem",
    "Trigger.Player"
  },
  [3050052] = {
    "SendFriendApply",
    "Trigger.Player"
  },
  [3050053] = {
    "clearPack",
    "Trigger.Player"
  },
  [3050054] = {
    "moveGridItem",
    "Trigger.Player"
  },
  [3050055] = {
    "swapGridItem",
    "Trigger.Player"
  },
  [3050056] = {
    "clearAllBuff",
    "Trigger.Buff"
  },
  [3050057] = {
    "clearAllBadBuff",
    "Trigger.Buff"
  },
  [3050058] = {
    "setFaceYaw",
    "Trigger.Player"
  },
  [3050059] = {
    "openBoxByPos",
    "Trigger.Player"
  },
  [3050060] = {
    "forceOpenBoxUI",
    "Trigger.Player"
  },
  [3050061] = {
    "OpenBuiltinRank",
    "Trigger.Player"
  },
  [3050062] = {
    "HideBuiltinRank",
    "Trigger.Player"
  },
  [3060001] = {
    "addPlayerToGroup",
    "Trigger.PlayerGroup"
  },
  [3060002] = {
    "removePlayerFromGroup",
    "Trigger.PlayerGroup"
  },
  [3060003] = {
    "clearPlayerGroup",
    "Trigger.PlayerGroup"
  },
  [3060004] = {
    "execTriggerWithGroup",
    "Trigger.PlayerGroup"
  },
  [3060005] = {
    "notifySystemMsg2Self",
    "Trigger.PlayerGroup"
  },
  [3060006] = {
    "notifyGameInfo2Self",
    "Trigger.PlayerGroup"
  },
  [3070001] = {
    "createActor",
    "Trigger.Creature"
  },
  [3070003] = {
    "killActor",
    "Trigger.Creature"
  },
  [3070004] = {
    "removeActor",
    "Trigger.Creature"
  },
  [3070005] = {
    "killActorsWithId",
    "Trigger.Creature"
  },
  [3070006] = {
    "removeActorsWithId",
    "Trigger.Creature"
  },
  [3070007] = {
    "setAttribute",
    "Trigger.Creature"
  },
  [3070008] = {
    "setAttackType",
    "Trigger.Creature"
  },
  [3070009] = {
    "setImmuneAttackType",
    "Trigger.Creature"
  },
  [3070010] = {
    "setSettingAttStatus",
    "Trigger.Creature"
  },
  [3070011] = {
    "playAct",
    "Trigger.Creature"
  },
  [3070012] = {
    "addBuff",
    "Trigger.Buff"
  },
  [3070013] = {
    "removeBuff",
    "Trigger.Buff"
  },
  [3070014] = {
    "setFaceYaw",
    "Trigger.Creature"
  },
  [3070015] = {
    "setPosition",
    "Trigger.Creature"
  },
  [3070016] = {
    "tryMoveToPos",
    "Trigger.Creature"
  },
  [3070017] = {
    "appendSpeed",
    "Trigger.Actor"
  },
  [3070018] = {
    "changeCustomModel",
    "Trigger.Actor"
  },
  [3070019] = {
    "recoverinitialModel",
    "Trigger.Actor"
  },
  [3070022] = {
    "actorHurt",
    "Trigger.Actor"
  },
  [3070023] = {
    "actorHurt",
    "Trigger.Actor"
  },
  [3070024] = {
    "actorHurtArea",
    "Trigger.Actor"
  },
  [3070025] = {
    "replaceActor",
    "Trigger.Creature"
  },
  [3070026] = {
    "setTeam",
    "Trigger.Creature"
  },
  [3070027] = {
    "removeImmuneAttackType",
    "Trigger.Creature"
  },
  [3070028] = {
    "clearAllBuff",
    "Trigger.Buff"
  },
  [3070029] = {
    "clearAllBadBuff",
    "Trigger.Buff"
  },
  [3080001] = {
    "addCreatureToGroup",
    "Trigger.CreatureGroup"
  },
  [3080002] = {
    "removeCreatureFromGroup",
    "Trigger.CreatureGroup"
  },
  [3080003] = {
    "clearCreatureGroup",
    "Trigger.CreatureGroup"
  },
  [3080004] = {
    "execTriggerWithGroup",
    "Trigger.CreatureGroup"
  },
  [3100001] = {
    "createItemToStorageBox",
    "Trigger.Item"
  },
  [3100002] = {
    "despawnItemFromStorageBox",
    "Trigger.Item"
  },
  [3100003] = {
    "clearStorageBox",
    "Trigger.Item"
  },
  [3100004] = {
    "createProjectile",
    "Trigger.Item"
  },
  [3100005] = {
    "createProjectileForPlayer",
    "Trigger.Item"
  },
  [3100006] = {
    "destroyProjectile",
    "Trigger.Item"
  },
  [3100007] = {
    "createDropItem",
    "Trigger.Item"
  },
  [3100008] = {
    "destroyDropItem",
    "Trigger.Item"
  },
  [3100009] = {
    "setCD",
    "Trigger.Item"
  },
  [3100010] = {
    "enterCD",
    "Trigger.Item"
  },
  [3100011] = {
    "createProjectileForActor",
    "Trigger.Item"
  },
  [3100012] = {
    "createProjectileByObjDir",
    "Trigger.Item"
  },
  [3100013] = {
    "createProjectileByObjDir",
    "Trigger.Item"
  },
  [3100015] = {
    "changeCustomModel",
    "Trigger.Actor"
  },
  [3100016] = {
    "PlayActInHand",
    "Trigger.Player"
  },
  [3100017] = {
    "PlayAct",
    "Trigger.Item"
  },
  [3100018] = {
    "PlayAct",
    "Trigger.Item"
  },
  [3110001] = {
    "startBackwardTimer",
    "Trigger.Timer"
  },
  [3110002] = {
    "startForwardTimer",
    "Trigger.Timer"
  },
  [3110003] = {
    "pauseTimer",
    "Trigger.Timer"
  },
  [3110004] = {
    "resumeTimer",
    "Trigger.Timer"
  },
  [3110005] = {
    "stopTimer",
    "Trigger.Timer"
  },
  [3110006] = {"wait", "Trigger"},
  [3110007] = {
    "changeTimerTime",
    "Trigger.Timer"
  },
  [3110009] = {
    "showTimerTips",
    "Trigger.Timer"
  },
  [3110010] = {
    "hideTimerTips",
    "Trigger.Timer"
  },
  [3130001] = {
    "playEffectOnPosition",
    "Trigger.World"
  },
  [3130002] = {
    "playBodyEffectById",
    "Trigger.Player"
  },
  [3130003] = {
    "playBodyEffectById",
    "Trigger.Creature"
  },
  [3130004] = {
    "playBodyEffectById",
    "Trigger.Item"
  },
  [3130005] = {
    "stopEffectOnPosition",
    "Trigger.World"
  },
  [3130006] = {
    "stopBodyEffectById",
    "Trigger.Player"
  },
  [3130007] = {
    "stopBodyEffectById",
    "Trigger.Creature"
  },
  [3130008] = {
    "stopBodyEffectById",
    "Trigger.Item"
  },
  [3130009] = {
    "setEffectScaleOnPosition",
    "Trigger.World"
  },
  [3130010] = {
    "setBodyEffectScale",
    "Trigger.Player"
  },
  [3130011] = {
    "setBodyEffectScale",
    "Trigger.Creature"
  },
  [3130012] = {
    "setBodyEffectScale",
    "Trigger.Item"
  },
  [3130013] = {
    "playBodyEffectById",
    "Trigger.Item"
  },
  [3130014] = {
    "stopBodyEffectById",
    "Trigger.Item"
  },
  [3130015] = {
    "PlayShortCutIxEffect",
    "Trigger.Player"
  },
  [3130016] = {
    "StopShortCutIxEffect",
    "Trigger.Player"
  },
  [3130017] = {
    "PlayShortCutItemEffect",
    "Trigger.Player"
  },
  [3130018] = {
    "StopShortCutItemEffect",
    "Trigger.Player"
  },
  [3140012] = {
    "playSoundEffectById",
    "Trigger.Player"
  },
  [3140013] = {
    "playSoundEffectById",
    "Trigger.Creature"
  },
  [3140014] = {
    "playSoundEffectOnPos",
    "Trigger.World"
  },
  [3140015] = {
    "stopSoundEffectById",
    "Trigger.Player"
  },
  [3140016] = {
    "stopSoundEffectById",
    "Trigger.Creature"
  },
  [3140017] = {
    "stopSoundEffectOnPos",
    "Trigger.World"
  },
  [3140018] = {
    "playMusic",
    "Trigger.PlayerGroup"
  },
  [3140019] = {
    "playMusic",
    "Trigger.Player"
  },
  [3140020] = {
    "stopMusic",
    "Trigger.PlayerGroup"
  },
  [3140021] = {
    "stopMusic",
    "Trigger.Player"
  },
  [3140022] = {
    "playQQMusic",
    "Trigger.Player"
  },
  [3140023] = {
    "operateQQMusic",
    "Trigger.Player"
  },
  [3160001] = {
    "playAdvertising",
    "Trigger.Player"
  },
  [3160002] = {
    "openDevStore",
    "Trigger.Player"
  },
  [3160003] = {
    "openDevGoodsBuyDialog",
    "Trigger.Player"
  },
  [3160004] = {
    "openVideoUrl",
    "Trigger.Player"
  },
  [3160005] = {
    "playAdvertisingNew",
    "Trigger.Player"
  },
  [3160006] = {
    "openDevStoreNew",
    "Trigger.Player"
  },
  [3160007] = {
    "openDevStoreTab",
    "Trigger.Player"
  },
  [3160008] = {
    "openDevGoodsBuyDetailedDialog",
    "Trigger.Player"
  },
  [3170001] = {
    "createGraphicsByPos",
    "Trigger.Graphics"
  },
  [3170002] = {
    "createGraphicsByActor",
    "Trigger.Graphics"
  },
  [3170003] = {
    "createGraphicsByActor",
    "Trigger.Graphics"
  },
  [3170004] = {
    "createGraphicsByActor",
    "Trigger.Graphics"
  },
  [3170005] = {
    "removeGraphicsByPos",
    "Trigger.Graphics"
  },
  [3170006] = {
    "removeGraphicsByObjID",
    "Trigger.Graphics"
  },
  [3170007] = {
    "removeGraphicsByObjID",
    "Trigger.Graphics"
  },
  [3170008] = {
    "removeGraphicsByObjID",
    "Trigger.Graphics"
  },
  [3170009] = {
    "createGraphicsByPos2",
    "Trigger.Graphics"
  },
  [3170010] = {
    "createGraphicsByActor2",
    "Trigger.Graphics"
  },
  [3170011] = {
    "createGraphicsByActor2",
    "Trigger.Graphics"
  },
  [3170012] = {
    "createGraphicsByActor2",
    "Trigger.Graphics"
  },
  [3180001] = {
    "insertInGroup",
    "Trigger.Group"
  },
  [3180002] = {
    "removeValueByIndex",
    "Trigger.Group"
  },
  [3180003] = {
    "removeValueByValue",
    "Trigger.Group"
  },
  [3180004] = {
    "clearGroup",
    "Trigger.Group"
  },
  [3180005] = {
    "insertAnyValue",
    "Trigger.Group"
  },
  [3180006] = {
    "deleteValueByNo",
    "Trigger.Group"
  },
  [3180007] = {
    "deleteValue",
    "Trigger.Group"
  },
  [3180008] = {
    "clearNoValue",
    "Trigger.Group"
  },
  [3180009] = {
    "addGroup",
    "Trigger.Group"
  },
  [3180010] = {
    "removeGroup",
    "Trigger.Group"
  },
  [3180011] = {
    "deleteGroup",
    "Trigger.Group"
  },
  [3180012] = {
    "insertGroup",
    "Trigger.Group"
  },
  [3180013] = {
    "setGroupValueByNo",
    "Trigger.Group"
  },
  [3180014] = {
    "replaceVlue",
    "Trigger.Group"
  },
  [3180015] = {
    "sortGroup",
    "Trigger.Group"
  },
  [3190001] = {
    "hideElement",
    "Trigger.UI"
  },
  [3190002] = {"setText", "Trigger.UI"},
  [3190003] = {"setTexture", "Trigger.UI"},
  [3190004] = {"setSize", "Trigger.UI"},
  [3190005] = {
    "setFontSize",
    "Trigger.UI"
  },
  [3190006] = {"setColor", "Trigger.UI"},
  [3190007] = {
    "showElement",
    "Trigger.UI"
  },
  [3190008] = {
    "rotateElement",
    "Trigger.UI"
  },
  [3190009] = {
    "openUIView",
    "Trigger.Player"
  },
  [3190010] = {
    "hideUIView",
    "Trigger.Player"
  },
  [3190011] = {"setAlpha", "Trigger.UI"},
  [3190012] = {"setState", "Trigger.UI"},
  [3190013] = {
    "setPosition",
    "Trigger.UI"
  },
  [3200001] = {
    "setBoardPicture",
    "Trigger.DisPlayBoard"
  },
  [3200002] = {
    "setBoardVideoUrl",
    "Trigger.DisPlayBoard"
  },
  [3200003] = {
    "setBoardCustomUI",
    "Trigger.DisPlayBoard"
  },
  [3200004] = {
    "showBoard",
    "Trigger.DisPlayBoard"
  },
  [3200005] = {
    "hideBoard",
    "Trigger.DisPlayBoard"
  },
  [3200006] = {
    "setViedoPlayMode",
    "Trigger.DisPlayBoard"
  },
  [3200007] = {
    "setNetViedo",
    "Trigger.DisPlayBoard"
  },
  [3210001] = {
    "setDataListValue",
    "Trigger.CloudSever"
  },
  [3210002] = {
    "setDataListValue",
    "Trigger.CloudSever"
  },
  [3210003] = {
    "removeDataListValue",
    "Trigger.CloudSever"
  },
  [3210004] = {
    "removeDataListValue",
    "Trigger.CloudSever"
  },
  [3210005] = {
    "automaticByKey",
    "Trigger.CloudSever"
  },
  [3210006] = {
    "automaticByKey",
    "Trigger.CloudSever"
  },
  [3210007] = {
    "getAnyValueByIndex",
    "Trigger.CloudSever"
  },
  [3210008] = {
    "getAnyValueByPlayer",
    "Trigger.CloudSever"
  },
  [3210009] = {
    "getAnyValueByKey",
    "Trigger.CloudSever"
  },
  [3210010] = {
    "setDataListAnyValue",
    "Trigger.CloudSever"
  },
  [3210011] = {
    "removeDataListValue",
    "Trigger.CloudSever"
  },
  [3210012] = {
    "getAnyValueByKey",
    "Trigger.CloudSever"
  },
  [3210013] = {
    "ClearList",
    "Trigger.CloudSever"
  },
  [3210014] = {
    "ClearList",
    "Trigger.CloudSever"
  },
  [3210015] = {
    "StandReportEvent",
    "Trigger.Player"
  },
  [3220001] = {
    "OpenAppraiseView",
    "Trigger.Player"
  },
  [3220002] = {
    "OpenCollectionView",
    "Trigger.Player"
  }
}
_G.TriggerDefaultMethod = {
  "defaultMethod",
  "Trigger"
}
_G.TriggerFactorToEnum = {
  [10001] = "WEATHERSTATUS.SHINE_AND_RAIN",
  [10002] = "WEATHERSTATUS.SHINE",
  [10003] = "WEATHERSTATUS.RAIN",
  [10004] = "WEATHERSTATUS.THUNDERWEATHER",
  [10005] = "WEATHERSTATUS.BADWEATHER",
  [10006] = "WEATHERSTATUS.SNOWWEATHER",
  [10007] = "WEATHERSTATUS.SANDDUSTSTORMWEATHER",
  [10008] = "WEATHERSTATUS.TEMPESTWEATHER",
  [10009] = "WEATHERSTATUS.BLIZZARDWEATHER",
  [20001] = "FACE_DIRECTION.DIR_POS_X",
  [20002] = "FACE_DIRECTION.DIR_NEG_Z",
  [20003] = "FACE_DIRECTION.DIR_NEG_X",
  [20004] = "FACE_DIRECTION.DIR_POS_Z",
  [20005] = "FACE_DIRECTION.DIR_POS_Y",
  [20006] = "FACE_DIRECTION.DIR_NEG_Y",
  [30001] = "VIEWPORTTYPE.MAINVIEW",
  [30002] = "VIEWPORTTYPE.BACKVIEW",
  [30003] = "VIEWPORTTYPE.FRONTVIEW",
  [30004] = "VIEWPORTTYPE.TOPVIEW",
  [30005] = "VIEWPORTTYPE.CUSTOMVIEW",
  [30006] = "VIEWPORTTYPE.BACK2VIEW",
  [40001] = "x",
  [40002] = "y",
  [40003] = "z",
  [50001] = "Angle",
  [50002] = "Radian",
  [60001] = "math.log10",
  [60002] = "math.log",
  [70001] = "Floor",
  [70002] = "Round",
  [70003] = "Ceil",
  [80001] = "HURTTYPE.MELEE",
  [80002] = "HURTTYPE.REMOTE",
  [80003] = "HURTTYPE.BOMB",
  [80004] = "HURTTYPE.BURNING",
  [80005] = "HURTTYPE.TOXIN",
  [80006] = "HURTTYPE.WITHER",
  [80007] = "HURTTYPE.FALL",
  [80008] = "HURTTYPE.ASPHYXIA",
  [90001] = "==",
  [90002] = "~=",
  [100001] = "true",
  [100002] = "false",
  [110001] = "math.max",
  [110002] = "math.min",
  [120001] = "==",
  [120002] = "~=",
  [120003] = ">",
  [120004] = "<",
  [120005] = ">=",
  [120006] = "<=",
  [130001] = "+",
  [130002] = "-",
  [130003] = "*",
  [130004] = "/",
  [140001] = "PLAYERATTR.MAX_HP",
  [140002] = "PLAYERATTR.CUR_HP",
  [140003] = "PLAYERATTR.HP_RECOVER",
  [140004] = "PLAYERATTR.LIFE_NUM",
  [140005] = "PLAYERATTR.MAX_HUNGER",
  [140006] = "PLAYERATTR.CUR_HUNGER",
  [140007] = "PLAYERATTR.MAX_OXYGEN",
  [140008] = "PLAYERATTR.CUR_OXYGEN",
  [140009] = "PLAYERATTR.RECOVER_OXYGEN",
  [140010] = "PLAYERATTR.WALK_SPEED",
  [140011] = "PLAYERATTR.RUN_SPEED",
  [140012] = "PLAYERATTR.SNEAK_SPEED",
  [140013] = "PLAYERATTR.SWIN_SPEED",
  [140014] = "PLAYERATTR.JUMP_POWER",
  [140015] = "PLAYERATTR.DODGE",
  [140016] = "PLAYERATTR.ATK_MELEE",
  [140017] = "PLAYERATTR.ATK_REMOTE",
  [140018] = "PLAYERATTR.DEF_MELEE",
  [140019] = "PLAYERATTR.DEF_REMOTE",
  [140020] = "PLAYERATTR.DIMENSION",
  [140021] = "PLAYERATTR.SCORE",
  [140022] = "PLAYERATTR.LEVEL",
  [140023] = "PLAYERATTR.CUR_LEVELEXP",
  [140024] = "PLAYERATTR.CUR_LEVEL",
  [140025] = "PLAYERATTR.MAX_STRENGTH",
  [140026] = "PLAYERATTR.CUR_STRENGTH",
  [140027] = "PLAYERATTR.STRENGTH_RECOVER",
  [140028] = "PLAYERATTR.ATK_PHYSICAL",
  [140029] = "PLAYERATTR.ATK_MAGIC",
  [140030] = "PLAYERATTR.DEF_PHYSICAL",
  [140031] = "PLAYERATTR.DEF_MAGIC",
  [160001] = "PLAYERATTR.ENABLE_MOVE",
  [160002] = "PLAYERATTR.ENABLE_PLACEBLOCK",
  [160003] = "PLAYERATTR.ENABLE_OPERATEBLOCK",
  [160004] = "PLAYERATTR.ENABLE_DESTROYBLOCK",
  [160005] = "PLAYERATTR.ENABLE_USEITEM",
  [160006] = "PLAYERATTR.ENABLE_ATTACK",
  [160007] = "PLAYERATTR.ENABLE_BEATTACKED",
  [160008] = "PLAYERATTR.ENABLE_BEKILLED",
  [160009] = "PLAYERATTR.ENABLE_PICKUP",
  [160010] = "PLAYERATTR.ENABLE_DEATHDROPITEM",
  [160011] = "PLAYERATTR.ENABLE_DISCARDITEM",
  [150001] = "PLAYERMOTION.STATIC",
  [150002] = "PLAYERMOTION.WALK",
  [150003] = "PLAYERMOTION.TURNBACK",
  [150004] = "PLAYERMOTION.RUN",
  [150005] = "PLAYERMOTION.JUMP",
  [150006] = "PLAYERMOTION.JUMP_TWICE",
  [150007] = "PLAYERMOTION.SNEAK",
  [150008] = "PLAYERMOTION.UP",
  [150009] = "PLAYERMOTION.DOWN",
  [150010] = "PLAYERMOTION.FALL",
  [150011] = "PLAYERMOTION.FALL_GROUND",
  [170001] = "1",
  [170002] = "2",
  [170003] = "3",
  [170004] = "4",
  [170005] = "5",
  [170006] = "6",
  [170007] = "0",
  [180001] = "TEAMATTR.PLAYER_NUM",
  [180002] = "TEAMATTR.SCORE",
  [190001] = "BLOCKATTR.ENABLE_DESTROYED",
  [190002] = "BLOCKATTR.ENABLE_BEOPERATED",
  [190003] = "BLOCKATTR.ENABLE_BEPUSHED",
  [190004] = "BLOCKATTR.ENABLE_DROPITEM",
  [200001] = "CREATUREMOTION.IDLE",
  [200002] = "CREATUREMOTION.STANDBY",
  [200003] = "CREATUREMOTION.STROLL",
  [200004] = "CREATUREMOTION.ATK_MELEE",
  [200005] = "CREATUREMOTION.ATK_REMOTE",
  [200006] = "CREATUREMOTION.FOLLOW",
  [200007] = "CREATUREMOTION.SWIM",
  [200008] = "CREATUREMOTION.RUN_AWAY",
  [200009] = "CREATUREMOTION.SELF_BOMB",
  [200010] = "CREATUREMOTION.BEATTRACTED",
  [200011] = "CREATUREMOTION.COPULATION",
  [210001] = "CREATUREATTR.MAX_HP",
  [210002] = "CREATUREATTR.CUR_HP",
  [210003] = "CREATUREATTR.HP_RECOVER",
  [210004] = "CREATUREATTR.MAX_HUNGER",
  [210005] = "CREATUREATTR.CUR_HUNGER",
  [210006] = "CREATUREATTR.MAX_OXYGEN",
  [210007] = "CREATUREATTR.CUR_OXYGEN",
  [210008] = "CREATUREATTR.RECOVER_OXYGEN",
  [210009] = "CREATUREATTR.WALK_SPEED",
  [210011] = "CREATUREATTR.SWIN_SPEED",
  [210012] = "CREATUREATTR.JUMP_POWER",
  [210013] = "CREATUREATTR.WEIGHT",
  [210014] = "CREATUREATTR.DODGE",
  [210015] = "CREATUREATTR.ATK_MELEE",
  [210016] = "CREATUREATTR.ATK_REMOTE",
  [210017] = "CREATUREATTR.DEF_MELEE",
  [210018] = "CREATUREATTR.DEF_REMOTE",
  [210019] = "CREATUREATTR.DIMENSION",
  [210020] = "CREATUREATTR.VIEW_DISTANCE",
  [210021] = "CREATUREATTR.BODY_LERP_SPEED",
  [210022] = "CREATUREATTR.ATK_PHYSICAL",
  [210023] = "CREATUREATTR.ATK_MAGIC",
  [210024] = "CREATUREATTR.DEF_PHYSICAL",
  [210025] = "CREATUREATTR.DEF_MAGIC",
  [220001] = "CREATUREATTR.ENABLE_MOVE",
  [220002] = "CREATUREATTR.ENABLE_BEATTACKED",
  [220003] = "CREATUREATTR.ENABLE_BEKILLED",
  [220004] = "CREATUREATTR.ENABLE_PICKUP",
  [220005] = "CREATUREATTR.ENABLE_DEATHDROPITEM",
  [240001] = "CurEventParam.EventTargetPos",
  [240002] = "Trigger.World:getDefSpawn()",
  [250001] = "CurEventParam.TriggerByPlayer",
  [250002] = "CurEventParam.EventTargetPlayer",
  [260001] = "BLOCKID.AIR",
  [260002] = "CurEventParam.EventTargetBlock",
  [260003] = "Trigger.Block:getLastCreateBlockId()",
  [270001] = "CurEventParam.EventTargetItemID",
  [270002] = "Trigger:getLastCreateItemId()",
  [280001] = "CurEventParam.TriggerByMissile",
  [290001] = "CurEventParam.EventTargetDropItem",
  [300001] = "CurEventParam.TriggerByCreature",
  [300002] = "CurEventParam.EventTargetCreature",
  [300004] = "Trigger.Creature:getLastCreateCreatureObjId()",
  [310001] = "CurEventParam.EventTargetAct",
  [320001] = "true",
  [320002] = "false",
  [330001] = "math.sin",
  [330002] = "math.cos",
  [330003] = "math.tan",
  [340001] = "CurEventParam.EventTargetEffect",
  [340002] = "Trigger:getLastCreateEffectId()",
  [400001] = "CurEventParam.EventShortCutIdx",
  [360001] = "_exeObjid_",
  [370001] = "2.00",
  [370002] = "2.12",
  [370003] = "2.24",
  [370004] = "2.38",
  [370005] = "2.52",
  [370006] = "2.67",
  [370007] = "2.83",
  [370008] = "3.00",
  [370009] = "3.17",
  [370010] = "3.36",
  [370011] = "3.56",
  [370012] = "3.78",
  [370013] = "1.00",
  [370014] = "1.06",
  [370015] = "1.12",
  [370016] = "1.19",
  [370017] = "1.26",
  [370018] = "1.33",
  [370019] = "1.41",
  [370020] = "1.50",
  [370021] = "1.59",
  [370022] = "1.68",
  [370023] = "1.78",
  [370024] = "1.89",
  [370025] = "0.50",
  [370026] = "0.53",
  [370027] = "0.56",
  [370028] = "0.59",
  [370029] = "0.63",
  [370030] = "0.67",
  [370031] = "0.71",
  [370032] = "0.75",
  [370033] = "0.79",
  [370034] = "0.84",
  [370035] = "0.89",
  [370036] = "0.94",
  [380001] = "KEYSTYPE.W",
  [380002] = "KEYSTYPE.A",
  [380003] = "KEYSTYPE.S",
  [380004] = "KEYSTYPE.D",
  [380005] = "KEYSTYPE.SPACE",
  [380006] = "KEYSTYPE.SHIFT",
  [380007] = "KEYSTYPE.B",
  [380008] = "KEYSTYPE.C",
  [380009] = "KEYSTYPE.E",
  [380010] = "KEYSTYPE.F",
  [380011] = "KEYSTYPE.G",
  [380012] = "KEYSTYPE.H",
  [380013] = "KEYSTYPE.I",
  [380014] = "KEYSTYPE.J",
  [380015] = "KEYSTYPE.K",
  [380016] = "KEYSTYPE.L",
  [380017] = "KEYSTYPE.M",
  [380018] = "KEYSTYPE.N",
  [380019] = "KEYSTYPE.O",
  [380020] = "KEYSTYPE.P",
  [380021] = "KEYSTYPE.Q",
  [380022] = "KEYSTYPE.R",
  [380023] = "KEYSTYPE.T",
  [380024] = "KEYSTYPE.U",
  [380025] = "KEYSTYPE.V",
  [380026] = "KEYSTYPE.X",
  [380027] = "KEYSTYPE.Y",
  [380028] = "KEYSTYPE.Z",
  [390001] = "0",
  [390002] = "1",
  [390003] = "2",
  [390004] = "3",
  [390005] = "4",
  [390006] = "5",
  [390007] = "6",
  [390008] = "7",
  [410001] = "CurEventParam.EventTargetBuff",
  [420001] = "8000",
  [420002] = "8001",
  [420003] = "8002",
  [420004] = "8003",
  [420005] = "8004",
  [430001] = "CurEventParam.EquipItemPos",
  [440001] = "CurEventParam.Actorid",
  [440002] = "CurEventParam.targetactorid",
  [440003] = "Trigger.Creature:getLastCreateCreatureId()",
  [450001] = "CurEventParam.Craftid",
  [460001] = "CurEventParam.Furanceid",
  [470001] = "CurEventParam.Plotid",
  [480001] = "CurEventParam.Itemnum",
  [490001] = "GRAPHICS.GRAPHICS_HORNBOOK",
  [490002] = "GRAPHICS.GRAPHICS_SUSPENDBOOK",
  [490003] = "GRAPHICS.GRAPHICS_PROGRESS",
  [490004] = "GRAPHICS.GRAPHICS_ARROW_ACTOR",
  [490005] = "GRAPHICS.GRAPHICS_ARROW_POS",
  [490006] = "GRAPHICS.GRAPHICS_SURFACE_ACTOR",
  [490007] = "GRAPHICS.GRAPHICS_SURFACE_POS",
  [490008] = "GRAPHICS.GRAPHICS_LINE_ACTOR",
  [490009] = "GRAPHICS.GRAPHICS_LINE_POS",
  [490010] = "GRAPHICS.GRAPHICS_IMAGE",
  [500001] = "SORT.UP",
  [500002] = "SORT.DOWN",
  [510001] = "CurEventParam.EventElementID",
  [520001] = "CurEventParam.SelectUIID",
  [520002] = "CurEventParam.EventUIID",
  [530001] = "MOVETYPE.FLY",
  [530002] = "MOVETYPE.IDLE",
  [540001] = "EVENTDATE.YEAR",
  [540002] = "EVENTDATE.MONTH",
  [540003] = "EVENTDATE.DAY",
  [540004] = "EVENTDATE.HOUR",
  [540005] = "EVENTDATE.MINUTE",
  [540006] = "EVENTDATE.SECOND",
  [540007] = "EVENTDATE.TIMESTAMP",
  [550001] = "CurEventParam.EventString",
  [560001] = "Trigger.Item:getLastProjectileId()",
  [570001] = "CurEventParam.EventQQMusic",
  [580001] = "QQMUSICOP.PAUSE",
  [580002] = "QQMUSICOP.RESUME",
  [580003] = "QQMUSICOP.STOP",
  [600001] = "CurEventParam",
  [610001] = "VIEDOPLAYMODE.REPEAT",
  [610002] = "VIEDOPLAYMODE.ONCE",
  [990001] = "WEATHERGROUP.COMMON",
  [990002] = "WEATHERGROUP.OCEAN",
  [990003] = "WEATHERGROUP.DESERT",
  [990004] = "WEATHERGROUP.FRIGIDZONE",
  [990005] = "WEATHERGROUP.COLDZONE",
  [990006] = "WEATHERGROUP.VOLCANO",
  [990007] = "WEATHERGROUP.NUNJA",
  [990008] = "WEATHERGROUP.PLAIN",
  [990009] = "WEATHERGROUP.AIRISLAND"
}
_G.TRIGGERPARAMTYPE = {
  PLAYER = 1018,
  DROPITEM = 1030,
  CREATURE = 1031,
  MISSILE = 1044
}
_G.TriggerObjectType = {
  [TRIGGERPARAMTYPE.PLAYER] = true,
  [TRIGGERPARAMTYPE.CREATURE] = true,
  [TRIGGERPARAMTYPE.DROPITEM] = true,
  [TRIGGERPARAMTYPE.MISSILE] = true
}

function _G.TriggerEventToFactor(event)
  if not event or event == "" then
    return ""
  end
  
  local function checkDynamicString(valueStr, eventStr)
    if string.find(valueStr, "<1>") then
      local value = string.sub(valueStr, 1, string.find(valueStr, "<") - 1)
      if string.find(eventStr, value) then
        return true
      end
    end
    return false
  end
  
  for index, value in pairs(TriggerFactorToEvent) do
    if type(value) == "table" then
      if value[1] == event then
        return tostring(index)
      elseif checkDynamicString(value[1], event) then
        return tostring(index)
      end
    elseif type(value) == "string" then
      if value == event then
        return tostring(index)
      elseif checkDynamicString(value, event) then
        return tostring(index)
      end
    end
  end
  return ""
end
