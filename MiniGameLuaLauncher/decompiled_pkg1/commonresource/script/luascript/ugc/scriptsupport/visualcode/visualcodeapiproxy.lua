_G.VisualCodeApiProxy = {}
VisualCodeApiProxy.VCEventKeys = {}
VisualCodeApiProxy.VCFactorToEvent = {
  [1020013] = {
    nameFn = "GetCustomEventName"
  },
  [1020016] = {
    nameFn = "GetCustomEventName",
    exname = ".sever"
  },
  [1030041] = "Player.InvateFriend"
}
VisualCodeApiProxy.VCFactorToMethod = {
  [10055] = "Trigger.Item:CheckItem",
  [10056] = "Trigger.Item:CheckItem",
  [10057] = "Trigger.CloudSever:GetRoomID",
  [20010] = "Trigger.VCMathLogic:mathExtractOpt",
  [20014] = "Trigger.VCMathLogic:mathUnFixedBaseLog",
  [20019] = "Trigger.VCMathLogic:mathXor",
  [40004] = "Trigger.World:getDefSpawn",
  [40008] = "Trigger:getLastCreateEffectId",
  [40010] = "Trigger.Block:getLastCreateBlockId",
  [50052] = "Trigger.Player:calcSpaceNumForItem",
  [50053] = "Trigger.Player:getGridItemID",
  [50054] = "Trigger.Player:getGridItemName",
  [50055] = "Trigger.Player:getGridItemNum",
  [50056] = "Trigger.Buff:getBuffLeftTime",
  [60011] = "Trigger.Actor:GetProjectileShootPlayer",
  [60012] = "Trigger.Player:GetFirstInviter",
  [60013] = "Trigger.Player:GetNewInviteGroup",
  [60014] = "Trigger.Player:GetInviteGroupS",
  [70021] = "Trigger.Creature:GetMonsterDefName",
  [70022] = "Trigger.Creature:GetMonsterDefDesc",
  [80010] = "Trigger.Creature:getLastCreateCreatureObjId",
  [80011] = "Trigger.Creature:getLastCreateCreatureId",
  [80012] = "Trigger.Actor:GetProjectileShootMob",
  [90018] = "Trigger:getLastCreateItemId",
  [221001] = "Trigger.MiniCode:getSimilarityUgcVC",
  [221003] = "Trigger.MiniCode:getAreaBlockTotalNum",
  [221004] = "Trigger.MiniCode:getAreaSpecBlockNum",
  [310001] = "Trigger.UI:MakeElementAnim",
  [310002] = "Trigger.UI:MakeUITextAnim",
  [310003] = "Trigger.UI:MakeSmoothMoveTo",
  [310004] = "Trigger.UI:MakeSmoothMoveBy",
  [310005] = "Trigger.UI:MakeSmoothScaleTo",
  [310006] = "Trigger.UI:MakeSmoothScaleBy",
  [310007] = "Trigger.UI:MakeSmoothRotateTo",
  [310008] = "Trigger.UI:MakeSmoothRotateBy",
  [320001] = "Trigger.Player:MakeCamerPosAttr",
  [320002] = "Trigger.Player:MakeCamerRotAttr",
  [320003] = "Trigger.Player:MakeCamerFvoAttr",
  [2020005] = "Trigger:getTriggerActive",
  [2020006] = "Trigger.VCCommon:getCanvasStatus",
  [2040019] = "Trigger.Actor:CheckActorType",
  [2040021] = "Trigger.Player:GetPlayerRelations",
  [2090003] = "Trigger.Block:checkVCBlockSwitchStatus",
  [2090005] = "Trigger.VCCommon:checkBlockDir",
  [2100005] = "Trigger.VCCommon:checkEventFinish",
  [2130001] = "Trigger.VCCommon:checkEventFinish",
  [2140002] = "Trigger.MiniCode:compareCourseAnswer",
  [2140003] = "Trigger.MiniCode:compareCourseAnswerWithEventBlock",
  [2140004] = "Trigger.MiniCode:emptyConditon",
  [3010005] = "Trigger.VCCommon:dispatchCustomEventAsync",
  [3010006] = "Trigger.VCCommon:dispatchCustomEvent",
  [3010007] = "Trigger.World:SetTimeVanishingSpeed",
  [3010008] = "Trigger.World:SetSkyBoxMaps",
  [3010009] = "Trigger.World:SetSkyBoxColor",
  [3010010] = "Trigger.World:SetSkyBoxAttr",
  [3010011] = "Trigger.VCCommon:dispatchCloudCustomEvent",
  [3010012] = "Trigger.World:SetSkyBoxTemplate",
  [3010013] = "Trigger.World:SetGroupWeather",
  [3010014] = "Trigger.World:SetSkyBoxSwitch",
  [3020004] = "Trigger.VCCommon:setCanvasStatus",
  [3040018] = "Trigger.Block:ReplaceBluePrint",
  [3050014] = "Trigger.Player:addVCItemToBackpack",
  [3050063] = "Trigger.Player:setMobileVibrate",
  [3050064] = "Trigger.World:SetSkyBoxFilterColor",
  [3050065] = "Trigger.World:SetSkyBoxFilter",
  [3050066] = "Trigger.CloudSever:TransmitToMap",
  [3050067] = "Trigger.CloudSever:TransmitToRoom",
  [3050068] = "Trigger.CloudSever:TransmitOtherRoom",
  [3050069] = "Trigger.Player:SetCameraAnim",
  [3050070] = "Trigger.Player:SetCameraAnim",
  [3050071] = "Trigger.Player:SetCameraAttrState",
  [3050072] = "Trigger.Player:SetCameraRotMode",
  [3050073] = "Trigger.Player:SetCameraMountObj",
  [3050074] = "Trigger.Player:SetCameraMountPos",
  [3050075] = "Trigger.Player:ResetCameraAttr",
  [3050076] = "Trigger.World:SetSkyBoxFilterLUT",
  [3050077] = "Trigger.World:SetSkyBoxFilterTemplate",
  [3050078] = "Trigger.CloudSever:TransmitToCategoryRoom",
  [3050079] = "Trigger.Actor:ChangePlayerSkin",
  [3050080] = "Trigger.CloudSever:TransmitToMapIDCategoryRoom",
  [3050081] = "Trigger.Player:OpenInviteBulletBox",
  [3070020] = "Trigger.Actor:ChangePlayerSkin",
  [3160009] = "Trigger.Player:openDevGoodsSkinDetail",
  [3160010] = "Trigger.Player:openDevGoodsSkinBuyDialog",
  [3160011] = "Trigger.Player:openDevGoodsSkin",
  [3161001] = "Trigger.MiniCode:emptyAction",
  [3161002] = "Trigger.MiniCode:emptyAction",
  [3190014] = "Trigger.UI:setState",
  [3190015] = "Trigger.Player:openUIView",
  [3190016] = "Trigger.Player:hideUIView",
  [3190017] = "Trigger.UI:showElement",
  [3190018] = "Trigger.UI:hideElement",
  [3190019] = "Trigger.UI:PlayAnim",
  [3190021] = "Trigger.UI:setText",
  [3190022] = "Trigger.UI:PlaySmoothAnim",
  [3190023] = "Trigger.UI:PlaySmoothAnim",
  [3190024] = "Trigger.UI:PlaySmoothAnim",
  [3190025] = "Trigger.UI:PlaySmoothAnim",
  [3190026] = "Trigger.UI:PlaySmoothAnim",
  [3190027] = "Trigger.UI:PlaySmoothAnim",
  [3190028] = "Trigger.UI:StopAnim",
  [3220003] = "Trigger.Player:OpenMapInteractionView"
}
VisualCodeApiProxy.VCFactorToEnum = {
  [50001] = "math.deg",
  [50002] = "math.rad",
  [70001] = "math.floor",
  [70002] = "Round",
  [70003] = "math.ceil",
  [100001] = "true",
  [100002] = "false",
  [620001] = "return",
  [680001] = "ITEMATTR.ATTACK",
  [680002] = "ITEMATTR.STACKMAX",
  [680003] = "ITEMATTR.SHORTDEFENSE",
  [680004] = "ITEMATTR.LONGDEFENSE",
  [680005] = "ITEMATTR.EXPLODEDEFENSE",
  [680006] = "ITEMATTR.FIREDEFENSE",
  [680007] = "ITEMATTR.POISONDEFENSE",
  [680008] = "ITEMATTR.WITHERDEFENSE",
  [680009] = "ITEMATTR.DURATION",
  [680010] = "ITEMATTR.FIREINTERVAL",
  [680011] = "ITEMATTR.MAGAZINES",
  [690001] = "DROPMODE.DISCARDITEM",
  [690002] = "DROPMODE.DESTROYBOX",
  [690003] = "DROPMODE.DEFEATMOB",
  [690004] = "DROPMODE.DESTROYBLOCK",
  [690005] = "DROPMODE.SPAWNITEM",
  [690006] = "DROPMODE.CHANGEPLAYMODE",
  [700001] = "ANIMMODE.ANIM_MODE_LOOP",
  [700002] = "ANIMMODE.ANIM_MODE_ONCE",
  [700003] = "ANIMMODE.ANIM_MODE_ONCE_STOP",
  [700004] = "ANIMMODE.ANIM_MODE_DEFAULT",
  [710001] = "BACKPACK_TYPE.INVENTORY",
  [710002] = "BACKPACK_TYPE.SHORTCUT",
  [710003] = "BACKPACK_TYPE.EQUIP",
  [720001] = "0",
  [720002] = "1",
  [720003] = "2",
  [720004] = "3",
  [720005] = "4",
  [720006] = "5",
  [720007] = "6",
  [720008] = "7",
  [720009] = "8",
  [720010] = "9",
  [720011] = "10",
  [720012] = "11",
  [720013] = "12",
  [720014] = "13",
  [720015] = "14",
  [720016] = "15",
  [720017] = "16",
  [720018] = "17",
  [720019] = "18",
  [720020] = "19",
  [720021] = "20",
  [720022] = "21",
  [720023] = "22",
  [720024] = "23",
  [720025] = "24",
  [720026] = "25",
  [720027] = "26",
  [720028] = "27",
  [720029] = "28",
  [720030] = "29",
  [730001] = "OBJ_TYPE.OBJTYPE_PLAYER",
  [730002] = "OBJ_TYPE.OBJTYPE_CREATURE",
  [730003] = "OBJ_TYPE.OBJTYPE_DROPITEM",
  [740001] = "0",
  [740002] = "90",
  [740003] = "180",
  [740004] = "270",
  [820001] = "AreaSimilarity.CmpBlockType",
  [820002] = "AreaSimilarity.IgnBlockType",
  [820003] = "820003",
  [820004] = "820004",
  [820005] = "820005",
  [820006] = "820006",
  [830001] = "[[x]]",
  [830002] = "[[y]]",
  [840001] = "1",
  [840002] = "2",
  [840003] = "3",
  [850001] = "LinearTransformation.None",
  [850002] = "LinearTransformation.Linear",
  [850003] = "LinearTransformation.QuadIn",
  [850004] = "LinearTransformation.QuadOut",
  [850005] = "LinearTransformation.QuadInOut",
  [850006] = "LinearTransformation.ExpoIn",
  [850007] = "LinearTransformation.ExpoOut",
  [850008] = "LinearTransformation.ExpoInOut",
  [850009] = "LinearTransformation.CircIn",
  [850010] = "LinearTransformation.CircOut",
  [850011] = "LinearTransformation.CircInOut",
  [850012] = "LinearTransformation.BackIn",
  [850013] = "LinearTransformation.BackOut",
  [850014] = "LinearTransformation.BackInOut",
  [850015] = "LinearTransformation.ElasticIn",
  [850016] = "LinearTransformation.ElasticOut",
  [850017] = "LinearTransformation.ElasticInOut",
  [850018] = "LinearTransformation.BounceIn",
  [850019] = "LinearTransformation.BounceOut",
  [850020] = "LinearTransformation.BounceInOut",
  [860001] = "[[w]]",
  [860002] = "[[h]]",
  [900001] = "-1",
  [900002] = "0",
  [900003] = "4",
  [900004] = "6",
  [900005] = "8",
  [900006] = "12",
  [900007] = "16",
  [900008] = "18",
  [900009] = "20",
  [910001] = "SKYBOXMAP.SKYMAP",
  [910002] = "SKYBOXMAP.SUNMAP",
  [910003] = "SKYBOXMAP.MOONMAP",
  [920001] = "SKYBOXCOLOR.TOPCOLOR",
  [920002] = "SKYBOXCOLOR.MIDDLECOLOR",
  [920003] = "SKYBOXCOLOR.BOTTOMCOLOR",
  [920004] = "SKYBOXCOLOR.LIGHTCOLOR",
  [920005] = "SKYBOXCOLOR.ENVCOLOR",
  [920006] = "SKYBOXCOLOR.SUNCOLOR",
  [920007] = "SKYBOXCOLOR.MOONCOLOR",
  [920008] = "SKYBOXCOLOR.CLOUDCOLOR",
  [920009] = "SKYBOXCOLOR.FOGCOLOR",
  [930001] = "SKYBOXATTR.SUNSCALE",
  [930002] = "SKYBOXATTR.MOONSCALE",
  [930003] = "SKYBOXATTR.STARDENSITY",
  [930004] = "SKYBOXATTR.CLOUDSPEED",
  [930005] = "SKYBOXATTR.CLOUDENSITY",
  [930006] = "SKYBOXATTR.CLOUDHIGH",
  [930007] = "SKYBOXATTR.FOGREMINDIS",
  [930008] = "SKYBOXATTR.FOGREMAXDIS",
  [940001] = "SKYBOXPARTICLE.STRENGTH",
  [940002] = "SKYBOXPARTICLE.RANGE",
  [940003] = "SKYBOXPARTICLE.SPEED",
  [940004] = "SKYBOXPARTICLE.RANDOMNESS",
  [950001] = "SKYBOXFILTER.CONTRAST",
  [950002] = "SKYBOXFILTER.SATURATION",
  [950003] = "SKYBOXFILTER.FLOOD",
  [950004] = "SKYBOXFILTER.EXPOSURE",
  [950005] = "SKYBOXFILTER.VOLUMELIGHT",
  [950006] = "SKYBOXFILTER.GAMMA",
  [950007] = "SKYBOXFILTER.FTMSLOPE",
  [950008] = "SKYBOXFILTER.FTMTOE",
  [950009] = "SKYBOXFILTER.FTMSHOULDER",
  [950010] = "SKYBOXFILTER.FTMBLACKCLIP",
  [960001] = "CameraModel.MoveFollow",
  [960002] = "CameraModel.RotateFollow",
  [960003] = "CameraModel.Autoindent",
  [960004] = "CameraModel.RelativeRotate",
  [970001] = "CameraRotate.AllDir",
  [970002] = "CameraRotate.OnlyYaw",
  [970003] = "CameraRotate.OnlyPitch",
  [970004] = "CameraRotate.NoTurn",
  [980001] = "[[x]]",
  [980002] = "[[y]]",
  [980003] = "[[z]]",
  [990001] = "WEATHERGROUP.COMMON",
  [990002] = "WEATHERGROUP.OCEAN",
  [990003] = "WEATHERGROUP.DESERT",
  [990004] = "WEATHERGROUP.FRIGIDZONE",
  [990005] = "WEATHERGROUP.COLDZONE",
  [990006] = "WEATHERGROUP.VOLCANO",
  [990007] = "WEATHERGROUP.NUNJA",
  [990008] = "WEATHERGROUP.PLAIN",
  [990009] = "WEATHERGROUP.AIRISLAND",
  [1000001] = "SKYBOXSWITCH.FOGENABLE",
  [1010001] = "SKYBOXFILTERSWITCH.DOFENABLE",
  [2060001] = "RELATIVECAMPTYPE.ANY",
  [2060002] = "RELATIVECAMPTYPE.FRIENDLY",
  [2060003] = "RELATIVECAMPTYPE.ENEMY",
  [2060004] = "RELATIVECAMPTYPE.NEUTRAL",
  [2070001] = "ABSOLUTECAMPTYPE.ANY",
  [2070002] = "ABSOLUTECAMPTYPE.ENEMY",
  [2070003] = "ABSOLUTECAMPTYPE.PASSIVE",
  [2070010] = "ABSOLUTECAMPTYPE.NOTEAM",
  [2070011] = "ABSOLUTECAMPTYPE.TEAM_1",
  [2070012] = "ABSOLUTECAMPTYPE.TEAM_2",
  [2070013] = "ABSOLUTECAMPTYPE.TEAM_3",
  [2070014] = "ABSOLUTECAMPTYPE.TEAM_4",
  [2070015] = "ABSOLUTECAMPTYPE.TEAM_5",
  [2070016] = "ABSOLUTECAMPTYPE.TEAM_6",
  [2090001] = "BTREE_RANGE_TYPE.AROUND",
  [2090002] = "BTREE_RANGE_TYPE.FRONT",
  [2090003] = "BTREE_RANGE_TYPE.BEHIND",
  [2030001] = "1",
  [2030002] = "2",
  [2030003] = "3",
  [2030004] = "4",
  [2040001] = "1",
  [2040002] = "2",
  [2050001] = "0",
  [2050002] = "1",
  [2050003] = "2",
  [2100001] = "PlayerRelations.FollowTheAuthor",
  [2100002] = "PlayerRelations.CollectMaps",
  [2100003] = "PlayerRelations.EvaluateMaps"
}
VisualCodeApiProxy.VCFactorToParam = {
  [40003] = {
    "CurEventParam.EventTargetPos"
  },
  [40005] = {
    "CurEventParam.EventTargetAct"
  },
  [40006] = {
    "CurEventParam.EventTargetBuff"
  },
  [40007] = {
    "CurEventParam.EventTargetEffect"
  },
  [40009] = {
    "CurEventParam.EventTargetBlock"
  },
  [40011] = {
    "CurEventParam.EventShortCutIdx"
  },
  [40012] = {
    "CurEventParam.EquipItemPos"
  },
  [40013] = {
    "CurEventParam.EventElementID"
  },
  [40014] = {
    "CurEventParam.EventUIID"
  },
  [40015] = {
    "CurEventParam.EventString"
  },
  [40016] = {
    "CurEventParam.SelectUIID"
  },
  [40017] = {
    "CurEventParam.EventQQMusic"
  },
  [40018] = {"_exeObjid_"},
  [40022] = {
    "CurEventParam.EventAreaid"
  },
  [40023] = {
    "CurEventParam.Hurtlv"
  },
  [60009] = {
    "CurEventParam.TriggerByPlayer"
  },
  [60010] = {
    "CurEventParam.EventTargetPlayer"
  },
  [80006] = {
    "CurEventParam.TriggerByCreature"
  },
  [80007] = {
    "CurEventParam.EventTargetCreature"
  },
  [80008] = {
    "CurEventParam.Actorid"
  },
  [80009] = {
    "CurEventParam.targetactorid"
  },
  [90014] = {
    "CurEventParam.EventTargetItemID"
  },
  [90015] = {
    "CurEventParam.TriggerByMissile"
  },
  [90016] = {
    "CurEventParam.EventTargetDropItem"
  },
  [90017] = {
    "CurEventParam.Itemnum"
  }
}
VisualCodeApiProxy.VCGenCodeAPI = {
  [10018] = "logic_returnparam",
  [10019] = "logic_returnparam",
  [10020] = "logic_returnparam",
  [10021] = "logic_returnparam",
  [10022] = "logic_returnparam",
  [10011] = {
    "math_arithmetic2",
    ".."
  },
  [20002] = {
    "math_double",
    "math.mod"
  },
  [20005] = {
    "math_arithmetic2",
    "/"
  },
  [20009] = {
    "math_double",
    "math.pow"
  },
  [20006] = {
    "math_arithmetic2",
    "."
  },
  [10012] = {
    "math_single",
    "tostring"
  },
  [10038] = {
    "math_single",
    "tonumber"
  },
  [20011] = {
    "math_single",
    "math.abs"
  },
  [20003] = {
    "math_double",
    "math.random"
  },
  [20012] = "math_trianglefunc",
  [20013] = "math_mutilparam",
  [20014] = {
    "math_double",
    "math.log"
  },
  [20016] = "math_singleparam",
  [20001] = "math_arithmetic",
  [20004] = "math_maxmin",
  [20015] = "math_singleparam",
  [20020] = "math_arithmeticEx",
  [10025] = "logic_anyvalue",
  [10026] = "logic_anyvalue",
  [10027] = "logic_anyvalue",
  [10028] = "logic_anyvalue",
  [50035] = "logic_anyvalue",
  [50036] = "logic_anyvalue",
  [90009] = "logic_anyvalue",
  [70015] = "logic_anyvalue",
  [70016] = "logic_anyvalue",
  [70020] = "logic_anyvalue",
  [100011] = "logic_anyvalue",
  [100012] = "logic_anyvalue",
  [100013] = "logic_anyvalue",
  [120002] = "logic_anyvalue",
  [140001] = "logic_anyvalue",
  [10029] = "var_groupValue",
  [10030] = "var_groupValue",
  [10031] = "var_groupValue",
  [50038] = "var_groupValue",
  [70018] = "var_groupValue",
  [70019] = "var_groupValue",
  [90012] = "var_groupValue",
  [100014] = "var_groupValue",
  [100015] = "var_groupValue",
  [100016] = "var_groupValue",
  [120003] = "var_groupValue",
  [140002] = "var_groupValue",
  [40001] = "var_teamAttr",
  [50001] = "var_playerPos",
  [50003] = "var_playerAttr",
  [60004] = "var_playerGroupNo",
  [70002] = "var_creatureAttr",
  [80002] = "var_creatureGroupNo",
  [90001] = "var_dropItemPos",
  [50019] = "var_valueLib",
  [50020] = "var_valueLib",
  [50021] = "var_valueLib",
  [50022] = "var_valueLib",
  [50023] = "var_valueLib",
  [50024] = "var_valueLib",
  [50025] = "var_valueLib",
  [50026] = "var_valueLib",
  [50027] = "var_valueLib",
  [50028] = "var_valueLib",
  [50029] = "var_valueLib",
  [50030] = "var_valueLib",
  [50031] = "var_valueLib",
  [50032] = "var_valueLib",
  [50119] = "var_valueLib",
  [50120] = "var_valueLib",
  [50121] = "var_valueLib",
  [50122] = "var_valueLib",
  [50123] = "var_valueLib",
  [50124] = "var_valueLib",
  [50125] = "var_valueLib",
  [50126] = "var_valueLib",
  [50127] = "var_valueLib",
  [50128] = "var_valueLib",
  [50129] = "var_valueLib",
  [50130] = "var_valueLib",
  [50131] = "var_valueLib",
  [50132] = "var_valueLib",
  [50039] = "var_groupValueLib",
  [50040] = "var_groupValueLib",
  [50041] = "var_groupValueLib",
  [50042] = "var_groupValueLib",
  [50043] = "var_groupValueLib",
  [50044] = "var_groupValueLib",
  [50045] = "var_groupValueLib",
  [50046] = "var_groupValueLib",
  [50047] = "var_groupValueLib",
  [50048] = "var_groupValueLib",
  [50139] = "var_groupValueLib",
  [50140] = "var_groupValueLib",
  [50141] = "var_groupValueLib",
  [50142] = "var_groupValueLib",
  [50143] = "var_groupValueLib",
  [50144] = "var_groupValueLib",
  [50145] = "var_groupValueLib",
  [50146] = "var_groupValueLib",
  [50147] = "var_groupValueLib",
  [50148] = "var_groupValueLib",
  [50149] = "var_valueLib",
  [50150] = "var_valueLib",
  [170001] = "var_valueGroupNo",
  [180001] = "var_valueGroupNo",
  [190001] = "var_valueGroupNo",
  [200001] = "var_valueGroupNo",
  [210001] = "var_valueGroupNo",
  [220001] = "var_valueGroupNo",
  [230001] = "var_valueGroupNo",
  [240001] = "var_valueGroupNo",
  [250001] = "var_valueGroupNo",
  [260001] = "var_valueGroupNo",
  [50099] = "var_privateValue",
  [100006] = {
    "logic_param13check",
    "Trigger.Area:posInArea"
  },
  [2010001] = "logic_compare",
  [2010002] = "logic_compare",
  [2010003] = "logic_compare",
  [2010004] = "logic_compare",
  [2010005] = "logic_compare",
  [2010006] = "logic_compare",
  [2010007] = "logic_compare",
  [2010008] = "logic_compare",
  [2010009] = "logic_compare",
  [2010010] = "logic_compare",
  [2010011] = "logic_compare",
  [2010012] = "logic_compare",
  [2010013] = "logic_compare",
  [2010018] = {
    "logic_param13check",
    "Trigger.VCMathLogic:logicCompareTable"
  },
  [2010019] = "logic_and",
  [2010020] = "logic_or",
  [2010021] = "logic_negate",
  [2020001] = "logic_compare",
  [2020002] = "logic_compare",
  [2020003] = "logic_compare",
  [2020004] = "logic_compare",
  [2030001] = "logic_compare",
  [2040001] = "logic_compare",
  [2040002] = "logic_compare",
  [2040003] = "logic_compare",
  [2040004] = "logic_compare",
  [2040005] = "logic_compare",
  [2040006] = "logic_compare",
  [2040007] = {
    "logic_param13check",
    "Trigger.PlayerGroup:IsPlayerInGroup"
  },
  [2040008] = {
    "logic_param13check",
    "Trigger.Area:objInArea"
  },
  [2040009] = {
    "logic_param13check",
    "Trigger.Buff:hasBuff"
  },
  [2040010] = "logic_compare",
  [2040011] = {
    "logic_param12check",
    "Trigger.Player:checkActionAttrState"
  },
  [2040012] = "logic_compare",
  [2040013] = "logic_compare",
  [2040014] = "logic_compare",
  [2040015] = {
    "logic_param13check",
    "Trigger.Player:isEquipByResID"
  },
  [2040016] = "logic_compare",
  [2050001] = "logic_compare",
  [2050002] = "logic_compare",
  [2050003] = "logic_compare",
  [2060001] = "logic_compare",
  [2060002] = "logic_compare",
  [2060003] = {
    "logic_param13check",
    "Trigger.CreatureGroup:IsCreatureInGroup"
  },
  [2060004] = {
    "logic_param1check",
    "Trigger.Creature:getActorID"
  },
  [2060005] = "logic_compare",
  [2060006] = "logic_compare",
  [2060007] = {
    "logic_param13check",
    "Trigger.Area:objInArea"
  },
  [2060008] = {
    "logic_param13check",
    "Trigger.Buff:hasBuff"
  },
  [2060009] = "logic_compare",
  [2060010] = "logic_compare",
  [2060011] = {
    "logic_param12check",
    "Trigger.Creature:getActionAttrStatus"
  },
  [2060012] = "logic_compare",
  [2070001] = "logic_compare",
  [2070002] = "logic_compare",
  [2080001] = "logic_compare",
  [2080002] = {
    "logic_param13check",
    "Trigger.Area:objInArea"
  },
  [2080003] = {
    "logic_param13check",
    "Trigger.Item:CompareItemid"
  },
  [2080004] = {
    "logic_param13check",
    "Trigger.Area:objInArea"
  },
  [2090001] = "logic_compare",
  [2090002] = {
    "logic_param13check",
    "Trigger.Block:CompareBlockid"
  },
  [2090004] = {
    "logic_param13check",
    "Trigger.Area:blockInArea"
  },
  [2090006] = {
    "logic_param1check",
    "Trigger.Block:getBlockByPos"
  },
  [2090007] = {
    "logic_param12check",
    "Trigger.Block:getBlockSettingAttState"
  },
  [2100001] = "logic_compare",
  [2100002] = "logic_compare",
  [2100003] = "logic_compare",
  [2100004] = "logic_compare",
  [2100006] = {
    "logic_param13check",
    "Trigger.Player:IsMiniVip"
  },
  [2110001] = "logic_compare",
  [2120001] = "logic_compare",
  [2140001] = {
    "logic_param13check",
    "Trigger.Buff:compareBuff"
  },
  [2150001] = {
    "logic_param34check",
    "Trigger.UI:getElementID"
  },
  [2150002] = "logic_compare",
  [40002] = "logic_compare",
  [50008] = "logic_compare",
  [70007] = "logic_compare",
  [90005] = "logic_compare",
  [100003] = "logic_compare",
  [100004] = "logic_compare",
  [2010014] = "logic_compare",
  [2010015] = "logic_compare",
  [2010016] = "logic_compare",
  [2010017] = "logic_compare",
  [3020001] = {
    "exe_trigger",
    "Trigger:exeTrigger"
  },
  [3020002] = {
    "loop_exe_trigger",
    "Trigger:exeTriggerTimes"
  },
  [3110006] = {
    "control_keepwait",
    "Trigger:wait"
  },
  [3050030] = {
    "logic_exeObject",
    "Trigger.Actor:appendSpeed"
  },
  [3070017] = {
    "logic_exeObject",
    "Trigger.Actor:appendSpeed"
  },
  [3100012] = {
    "logic_exeObject",
    "Trigger.Item:createProjectileByObjDir"
  },
  [3100013] = {
    "logic_exeObject",
    "Trigger.Item:createProjectileByObjDir"
  },
  [3170002] = {
    "logic_exeObject",
    "Trigger.Graphics:createGraphicsByActor"
  },
  [3170003] = {
    "logic_exeObject",
    "Trigger.Graphics:createGraphicsByActor"
  },
  [3170004] = {
    "logic_exeObject",
    "Trigger.Graphics:createGraphicsByActor"
  },
  [3120001] = "logic_assignment",
  [3120002] = "logic_assignment",
  [3120003] = "logic_assignment",
  [3120004] = "logic_assignment",
  [3120005] = "logic_assignment",
  [3120006] = "logic_assignment",
  [3120007] = "logic_assignment",
  [3120008] = "logic_assignment",
  [3120009] = "logic_assignment",
  [3120010] = "logic_assignment",
  [3120011] = "logic_assignment",
  [5000008] = "logic_return",
  [5000009] = "group_operate"
}
VisualCodeApiProxy.VCLogicVar = {
  [30001] = "Trigger.World.CurHour",
  [30003] = "GameRule.GravityFactor"
}
VisualCodeApiProxy.VCFactorToName = {
  [1020013] = "LISTENMSG",
  [1020016] = "LISTENMSG"
}
VisualCodeApiProxy.VCFactorToEnumFunc = {
  [350001] = {
    "Trigger.Actor:getOrthogonalDirection",
    DIR_POS_Y
  },
  [350002] = {
    "Trigger.Actor:getOrthogonalDirection",
    DIR_NEG_Y
  },
  [350003] = {
    "Trigger.Actor:getOrthogonalDirection",
    DIR_NEG_X
  },
  [350004] = {
    "Trigger.Actor:getOrthogonalDirection",
    DIR_POS_X
  },
  [350005] = {
    "Trigger.Actor:getOrthogonalDirection",
    DIR_POS_Z
  },
  [350006] = {
    "Trigger.Actor:getOrthogonalDirection",
    DIR_NEG_Z
  }
}
VisualCodeApiProxy.VCFactorToEventParam = {
  [1020002] = {"hour"},
  [1020003] = {"second", "ticks"},
  [1020004] = {
    "eventobjid",
    "shortix",
    "x",
    "y",
    "z"
  },
  [1020005] = {
    "eventobjid",
    "shortix",
    "x",
    "y",
    "z"
  },
  [1020007] = {
    "eventobjid",
    "shortix",
    "x",
    "y",
    "z"
  },
  [1020008] = {
    "eventobjid",
    "shortix",
    "x",
    "y",
    "z"
  },
  [1020009] = {
    "timerid",
    "timername",
    "timertime"
  },
  [1020010] = {
    "timerid",
    "timername",
    "timertime"
  },
  [1020011] = {"second", "ticks"},
  [1020012] = {
    "eventobjid",
    "content",
    "customdata"
  },
  [1020015] = {"areaid"},
  [1030001] = {
    "eventobjid",
    "shortix",
    "x",
    "y",
    "z"
  },
  [1030002] = {
    "eventobjid",
    "shortix",
    "x",
    "y",
    "z"
  },
  [1030003] = {
    "eventobjid",
    "shortix",
    "playerattr",
    "playerattrval",
    "x",
    "y",
    "z"
  },
  [1030004] = {
    "eventobjid",
    "toobjid",
    "targetactorid"
  },
  [1030005] = {
    "eventobjid",
    "shortix",
    "x",
    "y",
    "z"
  },
  [1030006] = {
    "eventobjid",
    "toobjid",
    "targetactorid"
  },
  [1030007] = {
    "eventobjid",
    "toobjid",
    "targetactorid",
    "hurtlv"
  },
  [1030008] = {"eventobjid", "hurtlv"},
  [1030009] = {
    "eventobjid",
    "shortix",
    "x",
    "y",
    "z"
  },
  [1030010] = {"eventobjid", "act"},
  [1030011] = {
    "eventobjid",
    "itemid",
    "itemnum",
    "itemix"
  },
  [1030012] = {
    "eventobjid",
    "itemid",
    "itemnum"
  },
  [1030013] = {
    "eventobjid",
    "itemid",
    "itemnum"
  },
  [1030014] = {
    "eventobjid",
    "toobjid",
    "targetactorid"
  },
  [1030015] = {
    "eventobjid",
    "blockid",
    "x",
    "y",
    "z"
  },
  [1030016] = {
    "eventobjid",
    "toobjid",
    "targetactorid"
  },
  [1030017] = {
    "eventobjid",
    "toobjid",
    "targetactorid"
  },
  [1030018] = {
    "eventobjid",
    "playermotion"
  },
  [1030019] = {"eventobjid", "toobjid"},
  [1030020] = {
    "eventobjid",
    "toobjid",
    "itemid",
    "itemnum"
  },
  [1030021] = {"eventobjid", "areaid"},
  [1030022] = {"eventobjid", "areaid"},
  [1030023] = {
    "eventobjid",
    "itemid",
    "itemnum",
    "itemix"
  },
  [1030024] = {
    "eventobjid",
    "itemid",
    "itemnum",
    "itemix"
  },
  [1030025] = {
    "eventobjid",
    "itemid",
    "itemnum",
    "itemix"
  },
  [1030026] = {
    "eventobjid",
    "itemid",
    "itemnum"
  },
  [1030027] = {
    "eventobjid",
    "itemid",
    "itemnum",
    "toobjid"
  },
  [1030028] = {
    "eventobjid",
    "itemid",
    "itemnum",
    "itemix"
  },
  [1030029] = {
    "eventobjid",
    "itemid",
    "itemnum",
    "itemix"
  },
  [1030030] = {"eventobjid", "content"},
  [1030031] = {"eventobjid", "content"},
  [1030032] = {"eventobjid", "vkey"},
  [1030033] = {"eventobjid", "vkey"},
  [1030034] = {"eventobjid", "vkey"},
  [1030035] = {
    "eventobjid",
    "buffid",
    "bufflvl"
  },
  [1030036] = {
    "eventobjid",
    "buffid",
    "bufflvl"
  },
  [1030037] = {
    "eventobjid",
    "buffid",
    "bufflvl"
  },
  [1030038] = {"eventobjid"},
  [1030039] = {"eventobjid", "content"},
  [1030040] = {
    "eventobjid",
    "itemid",
    "itemnum"
  },
  [1030041] = {"eventobjid", "toobjid"},
  [1040001] = {
    "eventobjid",
    "toobjid",
    "hurtlv",
    "actorid"
  },
  [1040002] = {
    "eventobjid",
    "toobjid",
    "actorid",
    "targetactorid"
  },
  [1040003] = {
    "eventobjid",
    "toobjid",
    "actorid",
    "targetactorid"
  },
  [1040004] = {
    "eventobjid",
    "toobjid",
    "hurtlv",
    "actorid",
    "targetactorid"
  },
  [1040005] = {
    "eventobjid",
    "toobjid",
    "actorid"
  },
  [1040006] = {
    "eventobjid",
    "toobjid",
    "actorid",
    "targetactorid"
  },
  [1040007] = {"eventobjid", "areaid"},
  [1040008] = {"eventobjid", "areaid"},
  [1040009] = {
    "eventobjid",
    "areaid",
    "actormotion"
  },
  [1040010] = {
    "eventobjid",
    "toobjid",
    "actorid",
    "targetactorid"
  },
  [1040011] = {
    "eventobjid",
    "actorid",
    "actorattr",
    "actorattrval"
  },
  [1040012] = {"eventobjid", "actorid"},
  [1040013] = {
    "eventobjid",
    "actorid",
    "buffid",
    "bufflvl"
  },
  [1040014] = {
    "eventobjid",
    "actorid",
    "buffid",
    "bufflvl"
  },
  [1040015] = {
    "eventobjid",
    "actorid",
    "buffid",
    "bufflvl"
  },
  [1040016] = {
    "eventobjid",
    "toobjid",
    "hurtlv",
    "actorid"
  },
  [1040017] = {
    "eventobjid",
    "toobjid",
    "actorid",
    "targetactorid"
  },
  [1040018] = {
    "eventobjid",
    "toobjid",
    "actorid",
    "targetactorid"
  },
  [1040019] = {
    "eventobjid",
    "toobjid",
    "hurtlv",
    "actorid",
    "targetactorid"
  },
  [1040020] = {
    "eventobjid",
    "toobjid",
    "actorid"
  },
  [1040021] = {
    "eventobjid",
    "toobjid",
    "actorid",
    "targetactorid"
  },
  [1040022] = {
    "eventobjid",
    "areaid",
    "actormotion"
  },
  [1040023] = {
    "eventobjid",
    "toobjid",
    "actorid",
    "targetactorid"
  },
  [1040024] = {
    "eventobjid",
    "actorid",
    "actorattr",
    "actorattrval"
  },
  [1040025] = {"eventobjid", "actorid"},
  [1040026] = {
    "eventobjid",
    "actorid",
    "buffid",
    "bufflvl"
  },
  [1040027] = {
    "eventobjid",
    "actorid",
    "buffid",
    "bufflvl"
  },
  [1040028] = {
    "eventobjid",
    "toobjid",
    "actorid"
  },
  [1050001] = {
    "eventobjid",
    "blockid",
    "x",
    "y",
    "z"
  },
  [1050002] = {
    "blockid",
    "x",
    "y",
    "z"
  },
  [1050003] = {
    "eventobjid",
    "blockid",
    "x",
    "y",
    "z"
  },
  [1050004] = {
    "blockid",
    "itemid",
    "itemnum",
    "x",
    "y",
    "z"
  },
  [1050005] = {
    "blockid",
    "x",
    "y",
    "z"
  },
  [1050006] = {
    "blockid",
    "itemid",
    "itemnum",
    "x",
    "y",
    "z"
  },
  [1050007] = {
    "blockid",
    "itemid",
    "itemnum",
    "x",
    "y",
    "z"
  },
  [1050008] = {
    "eventobjid",
    "blockid",
    "x",
    "y",
    "z"
  },
  [1050009] = {
    "eventobjid",
    "blockid",
    "x",
    "y",
    "z"
  },
  [1050010] = {
    "eventobjid",
    "blockid",
    "x",
    "y",
    "z"
  },
  [1050011] = {
    "eventobjid",
    "blockid",
    "x",
    "y",
    "z"
  },
  [1050012] = {
    "eventobjid",
    "blockid",
    "x",
    "y",
    "z"
  },
  [1050013] = {
    "eventobjid",
    "blockid",
    "x",
    "y",
    "z"
  },
  [1050014] = {
    "blockid",
    "x",
    "y",
    "z"
  },
  [1050015] = {
    "eventobjid",
    "blockid",
    "x",
    "y",
    "z"
  },
  [1050016] = {
    "eventobjid",
    "toobjid",
    "itemid",
    "itemnum",
    "x",
    "y",
    "z"
  },
  [1050017] = {
    "eventobjid",
    "blockid",
    "x",
    "y",
    "z"
  },
  [1060001] = {
    "eventobjid",
    "toobjid",
    "itemid",
    "targetactorid",
    "x",
    "y",
    "z",
    "helperobjid"
  },
  [1060002] = {
    "eventobjid",
    "areaid",
    "itemid",
    "helperobjid"
  },
  [1060003] = {
    "eventobjid",
    "areaid",
    "itemid",
    "helperobjid"
  },
  [1060004] = {
    "eventobjid",
    "areaid",
    "itemid"
  },
  [1060005] = {
    "eventobjid",
    "areaid",
    "itemid"
  },
  [1060006] = {
    "eventobjid",
    "toobjid",
    "itemid",
    "itemnum",
    "x",
    "y",
    "z"
  },
  [1060007] = {
    "eventobjid",
    "itemid",
    "itemnum",
    "x",
    "y",
    "z"
  },
  [1060008] = {
    "eventobjid",
    "itemid",
    "toobjid",
    "x",
    "y",
    "z"
  },
  [1060009] = {
    "eventobjid",
    "toobjid",
    "itemid",
    "itemnum",
    "x",
    "y",
    "z"
  },
  [1060010] = {
    "eventobjid",
    "itemid",
    "itemnum",
    "toobjid"
  },
  [1060011] = {
    "eventobjid",
    "itemid",
    "itemnum",
    "x",
    "y",
    "z"
  },
  [1060012] = {
    "eventobjid",
    "itemid",
    "itemnum"
  },
  [1060013] = {
    "eventobjid",
    "toobjid",
    "itemid",
    "targetactorid",
    "x",
    "y",
    "z",
    "helperobjid"
  },
  [1060014] = {
    "eventobjid",
    "itemid",
    "toobjid",
    "x",
    "y",
    "z"
  },
  [1060015] = {
    "eventobjid",
    "itemid",
    "itemnum"
  },
  [1060016] = {
    "eventobjid",
    "itemid",
    "itemnum"
  },
  [1060017] = {
    "eventobjid",
    "itemid",
    "itemnum",
    "itemix"
  },
  [1060018] = {
    "eventobjid",
    "itemid",
    "itemnum",
    "itemix"
  },
  [1060019] = {
    "eventobjid",
    "itemid",
    "itemnum"
  },
  [1060020] = {
    "eventobjid",
    "itemid",
    "itemnum",
    "itemix"
  },
  [1060021] = {
    "eventobjid",
    "itemid",
    "defaultvalue",
    "x",
    "y",
    "z"
  },
  [1060022] = {
    "eventobjid",
    "itemid",
    "defaultvalue",
    "x",
    "y",
    "z"
  },
  [1070001] = {
    "effectid",
    "x",
    "y",
    "z"
  },
  [1070002] = {
    "eventobjid",
    "effectid",
    "x",
    "y",
    "z"
  },
  [1070003] = {
    "eventobjid",
    "effectid",
    "x",
    "y",
    "z"
  },
  [1070004] = {
    "eventobjid",
    "effectid",
    "x",
    "y",
    "z"
  },
  [1070005] = {
    "eventobjid",
    "effectid",
    "x",
    "y",
    "z"
  },
  [1080001] = {
    "eventobjid",
    "actorid",
    "buffid",
    "bufflvl"
  },
  [1080002] = {
    "eventobjid",
    "actorid",
    "buffid",
    "bufflvl"
  },
  [1080003] = {
    "eventobjid",
    "buffid",
    "bufflvl"
  },
  [1080004] = {
    "eventobjid",
    "buffid",
    "bufflvl"
  },
  [1090001] = {
    "eventobjid",
    "craftid",
    "itemid",
    "itemnum"
  },
  [1090002] = {
    "eventobjid",
    "craftid",
    "itemid",
    "itemnum"
  },
  [1100001] = {
    "furanceid",
    "x",
    "y",
    "z"
  },
  [1100002] = {
    "furanceid",
    "x",
    "y",
    "z"
  },
  [1100003] = {
    "furanceid",
    "x",
    "y",
    "z"
  },
  [1100004] = {
    "furanceid",
    "x",
    "y",
    "z"
  },
  [1110001] = {
    "eventobjid",
    "toobjid",
    "plotid",
    "targetactorid"
  },
  [1110002] = {
    "eventobjid",
    "toobjid",
    "plotid",
    "targetactorid"
  },
  [1110003] = {
    "eventobjid",
    "toobjid",
    "plotid",
    "targetactorid"
  },
  [1110004] = {
    "eventobjid",
    "toobjid",
    "plotid",
    "targetactorid"
  },
  [1120001] = {
    "eventobjid",
    "CustomUI",
    "uielement"
  },
  [1120002] = {"eventobjid", "CustomUI"},
  [1120003] = {"eventobjid", "CustomUI"},
  [1120004] = {
    "eventobjid",
    "CustomUI",
    "uielement"
  },
  [1120005] = {
    "eventobjid",
    "CustomUI",
    "uielement",
    "content"
  },
  [1120006] = {
    "eventobjid",
    "CustomUI",
    "uielement"
  },
  [1120007] = {
    "eventobjid",
    "CustomUI",
    "uielement"
  },
  [1120008] = {
    "eventobjid",
    "CustomUI",
    "uielement",
    "content"
  },
  [1130001] = {"eventobjid", "qqMusicId"},
  [1140001] = {"eventobjid"},
  [1140002] = {"eventobjid"},
  [1140003] = {"eventobjid", "itemid"}
}

function VisualCodeApiProxy:GetEventInfo(id)
  if not id then
    return
  end
  return self.VCFactorToEvent[id] or _G.TriggerFactorToEvent[id]
end

function VisualCodeApiProxy:GetMethodInfo(id)
  if not id then
    return
  end
  local methodInfo = self.VCFactorToMethod[id] or _G.TriggerFactorToMethod[id]
  if type(methodInfo) ~= "table" then
    return methodInfo
  end
  local methodStr
  if not methodInfo[2] or not methodInfo[1] then
    print("Method Error ", methodInfo)
  else
    methodStr = methodInfo[2] .. ":" .. methodInfo[1]
  end
  return methodStr
end

function VisualCodeApiProxy:GetEnumInfo(id)
  if not id then
    return
  end
  local enumInfo = self.VCFactorToEnum[id] or _G.TriggerFactorToEnum[id]
  return enumInfo
end

function VisualCodeApiProxy:GetEnumFuncInfo(id)
  if not id then
    return
  end
  local enumInfo = self.VCFactorToEnumFunc[id]
  return enumInfo
end

function VisualCodeApiProxy:GetGenCodeApi(id)
  if not id then
    return
  end
  return self.VCGenCodeAPI[id]
end

function VisualCodeApiProxy:GetArgInfo(id)
  if not id then
    return
  end
  return self.VCFactorToParam[id]
end

function VisualCodeApiProxy:GetBlockLogicVar(id)
  if not id then
    return
  end
  return self.VCLogicVar[id]
end

function VisualCodeApiProxy:GetBlockName(id)
  if not id then
    return
  end
  return self.VCFactorToName[id]
end

function VisualCodeApiProxy:GetObjectInfo()
  return "Trigger.ObjLib:getObjWithKey"
end

function VisualCodeApiProxy:GetCustomEventName(cfg)
  if cfg and cfg.messages and cfg.messages[1] and cfg.messages[1].args and cfg.messages[1].args[1] then
    return cfg.messages[1].args[1].value
  end
end
