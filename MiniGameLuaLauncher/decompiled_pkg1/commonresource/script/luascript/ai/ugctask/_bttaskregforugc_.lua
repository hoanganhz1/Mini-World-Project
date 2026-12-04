return {
  {
    script = "UGCTask_CompNumber",
    desc = "\230\157\161\228\187\182\232\138\130\231\130\185 \230\149\176\229\128\188\231\177\187\229\158\139\230\175\148\232\190\131",
    subparam = {
      param_left = "number",
      param_right = "number",
      compareType = "<=~>"
    }
  },
  {
    script = "UGCTask_CompBoolean",
    desc = "\230\157\161\228\187\182\232\138\130\231\130\185 \229\184\131\229\176\148\229\128\188\231\177\187\229\158\139\230\175\148\232\190\131",
    subparam = {
      param_left = "boolean",
      param_right = "boolean",
      compareType = "==/~="
    }
  },
  {
    script = "UGCTask_CompString",
    desc = "\230\157\161\228\187\182\232\138\130\231\130\185 \229\173\151\231\172\166\228\184\178\231\177\187\229\158\139\230\175\148\232\190\131",
    subparam = {
      param_left = "string",
      param_right = "string",
      compareType = "==/~="
    }
  },
  {
    script = "UGCTask_CompObject",
    desc = "\230\157\161\228\187\182\232\138\130\231\130\185 \229\175\185\232\177\161\231\177\187\229\158\139\230\175\148\232\190\131",
    subparam = {
      param_left = "objid",
      param_right = "objid",
      compareType = "==/~="
    }
  },
  {
    script = "UGCTask_CompPosition",
    desc = "\230\157\161\228\187\182\232\138\130\231\130\185 \228\189\141\231\189\174\231\177\187\229\158\139\230\175\148\232\190\131",
    subparam = {
      param_left = "{x, y, z}",
      param_right = "{x, y, z}",
      compareType = "==/~="
    }
  },
  {
    script = "UGCTask_CompPosInArea",
    desc = "\230\157\161\228\187\182\232\138\130\231\130\185 \228\189\141\231\189\174\230\152\175\229\144\166\229\156\168\229\140\186\229\159\159\229\134\133",
    subparam = {
      position = {
        x,
        y,
        z
      },
      areaId = 739819391,
      compareType = 2
    }
  },
  {
    script = "UGCTask_CompObjExist",
    desc = "\230\157\161\228\187\182\232\138\130\231\130\185 \229\175\185\232\177\161\229\173\152\229\156\168\229\136\164\230\150\173",
    subparam = {objid = "objid"}
  },
  {
    script = "UGCTask_CompObjType",
    desc = "\230\157\161\228\187\182\232\138\130\231\130\185 \229\175\185\232\177\161\231\177\187\229\158\139\229\136\164\230\150\173",
    subparam = {
      objId = "objid",
      compareType = "==/~=",
      objType = "objtype"
    }
  },
  {
    script = "UGCTask_CompObjTeam",
    desc = "\230\157\161\228\187\182\232\138\130\231\130\185 \229\141\149\228\189\141\233\151\180\233\152\159\228\188\141\229\133\179\231\179\187\229\136\164\230\150\173",
    subparam = {
      objid1 = "objid",
      objid2 = "objid",
      campType = "\228\184\173\231\171\139/\230\149\140\229\175\185"
    }
  },
  {
    script = "UGCTask_BlockExist",
    desc = "\230\157\161\228\187\182\232\138\130\231\130\185 \230\150\185\229\157\151\229\173\152\229\156\168\229\136\164\230\150\173",
    subparam = {
      position = {
        x = x,
        y = y,
        z = z
      }
    }
  },
  {
    script = "UGCTask_BuffExist",
    desc = "\230\157\161\228\187\182\232\138\130\231\130\185 Buff\229\173\152\229\156\168\229\136\164\230\150\173",
    subparam = {objid = 100, buffid = 123}
  },
  {
    script = "UGCTask_SpecifyBlockExist",
    desc = "\230\157\161\228\187\182\232\138\130\231\130\185 \230\140\135\229\174\154\230\150\185\229\157\151\229\173\152\229\156\168\229\136\164\230\150\173",
    subparam = {
      position = {
        x = x,
        y = y,
        z = z
      },
      blockType = 100
    }
  },
  {
    script = "UGCTask_IsVoidNight",
    desc = "\230\157\161\228\187\182\232\138\130\231\130\185 \230\152\175\229\144\166\228\184\186\232\153\154\231\169\186\228\185\139\229\164\156",
    subparam = {}
  },
  {
    script = "UGCTask_CompTypeHandItem",
    desc = "\229\175\185\232\177\161\230\137\139\230\140\129\233\129\147\229\133\183\231\177\187\229\158\139\229\136\164\230\150\173",
    subparam = {
      targetObj = {actor = objid},
      compareType = true,
      itemId = 0
    }
  },
  {
    script = "UGCTask_IsInShieldDefence",
    desc = "\230\152\175\229\144\166\229\164\132\228\186\142\228\184\190\231\155\190\233\152\178\229\190\161\231\138\182\230\128\129",
    subparam = {}
  },
  {
    script = "UGCTask_IsPickup",
    desc = "\230\152\175\229\144\166\228\184\186\230\138\177\232\181\183\231\138\182\230\128\129",
    subparam = {}
  },
  {
    script = "UGCTask_CommonSetValue",
    desc = "\233\128\154\231\148\168\232\181\139\229\128\188\232\138\130\231\130\185",
    subparam = {bbkey = "bbkey", bbvalue = "bbvalue"}
  },
  {
    script = "UGCTask_CommonSetBoolean",
    desc = "Bool\232\181\139\229\128\188\232\138\130\231\130\185",
    subparam = {bbkey = "bbkey", bbvalue = "bbvalue"}
  },
  {
    script = "UGCTask_CommonSetArea",
    desc = "\229\140\186\229\159\159\232\181\139\229\128\188\232\138\130\231\130\185",
    subparam = {bbkey = "bbkey", bbvalue = "bbvalue"}
  },
  {
    script = "UGCTask_CommonSetObject",
    desc = "\229\175\185\232\177\161\232\181\139\229\128\188\232\138\130\231\130\185",
    subparam = {bbkey = "bbkey", bbvalue = "bbvalue"}
  },
  {
    script = "UGCTask_CommonSetPosition",
    desc = "\228\189\141\231\189\174\232\181\139\229\128\188\232\138\130\231\130\185",
    subparam = {bbkey = "bbkey", bbvalue = "bbvalue"}
  },
  {
    script = "UGCTask_FindNearestPlayer",
    desc = "\229\175\187\230\137\190\230\156\128\232\191\145\231\155\174\230\160\135\231\142\169\229\174\182\229\143\138\228\189\141\231\189\174",
    subparam = {
      range = 5,
      bbret_targetpos = {
        x,
        y,
        z
      },
      bbret_targetobj = {actor = 10001}
    }
  },
  {
    script = "UGCTask_PlayParticleEffectOnPos",
    desc = "\229\156\168\230\140\135\229\174\154\228\189\141\231\189\174\228\184\138\230\146\173\230\148\190\231\178\146\229\173\144\231\137\185\230\149\136",
    subparam = {
      position = {
        x,
        y,
        z
      },
      particleId = 1000,
      scale = 1
    }
  },
  {
    script = "UGCTask_PlayParticleEffectOnBody",
    desc = "\229\156\168\229\175\185\232\177\161\232\186\171\228\184\138\230\146\173\230\148\190\231\178\146\229\173\144\231\137\185\230\149\136",
    subparam = {
      targetObj = {actor = objid},
      particleId = 0,
      scale = 1
    }
  },
  {
    script = "UGCTask_StopParticleEffectOnPos",
    desc = "\229\156\168\230\140\135\229\174\154\228\189\141\231\189\174\228\184\138\229\133\179\233\151\173\231\178\146\229\173\144\231\137\185\230\149\136",
    subparam = {
      position = {
        x,
        y,
        z
      },
      particleId = 1000
    }
  },
  {
    script = "UGCTask_StopParticleEffectOnBody",
    desc = "\229\156\168\229\175\185\232\177\161\232\186\171\228\184\138\229\133\179\233\151\173\231\178\146\229\173\144\231\137\185\230\149\136",
    subparam = {
      targetObj = {actor = objid},
      particleId = 0
    }
  },
  {
    script = "UGCTask_PlaySoundEffectOnPos",
    desc = "\229\156\168\230\140\135\229\174\154\228\189\141\231\189\174\228\184\138\230\146\173\230\148\190\233\159\179\233\162\145\230\149\136\230\158\156",
    subparam = {
      soundId = 10001,
      volume = 1,
      position = {
        x,
        y,
        z
      }
    }
  },
  {
    script = "UGCTask_RideTarget",
    desc = "\233\170\145\228\185\152\231\155\174\230\160\135",
    subparam = {
      targetObj = {actor = objid}
    }
  },
  {
    script = "UGCTask_KillTarget",
    desc = "\229\135\187\232\180\165\231\155\174\230\160\135",
    subparam = {
      targetObj = {actor = objid}
    }
  },
  {
    script = "UGCTask_RemoveTarget",
    desc = "\231\167\187\233\153\164\231\155\174\230\160\135",
    subparam = {
      targetObj = {actor = objid}
    }
  },
  {
    script = "UGCTask_PickupTarget",
    desc = "\230\138\177\232\181\183\231\155\174\230\160\135",
    subparam = {
      targetObj = {actor = objid}
    }
  },
  {
    script = "UGCTask_PutdownTarget",
    desc = "\230\148\190\228\184\139\231\155\174\230\160\135",
    subparam = {}
  },
  {
    script = "UGCTask_PlayAnimationBySeqId",
    desc = "\230\146\173\230\148\190\229\138\168\231\148\187",
    subparam = {seqId = 100100}
  },
  {
    script = "UGCTask_ShieldDefenceEnable",
    desc = "\228\184\190\231\155\190\233\152\178\229\190\161-\230\191\128\230\180\187",
    subparam = {itemId = 12319}
  },
  {
    script = "UGCTask_ShieldDefenceDisable",
    desc = "\228\184\190\231\155\190\233\152\178\229\190\161-\229\143\150\230\182\136",
    subparam = {}
  },
  {
    script = "UGCTask_SkillGravitationBomb",
    desc = "\230\138\128\232\131\189\239\188\154\228\184\135\232\177\161\229\164\169\229\188\149",
    subparam = {
      targetObj = {actor = objid}
    }
  },
  {
    script = "UGCTask_TimerStart",
    desc = "\232\191\144\232\161\140\230\173\163\229\144\145\232\174\161\230\151\182\229\153\168",
    subparam = {timerId = 1}
  },
  {
    script = "UGCTask_TimerPause",
    desc = "\230\154\130\229\129\156\232\174\161\230\151\182\229\153\168",
    subparam = {timerId = 1}
  },
  {
    script = "UGCTask_TimerResume",
    desc = "\230\129\162\229\164\141\232\174\161\230\151\182\229\153\168",
    subparam = {timerId = 1}
  },
  {
    script = "UGCTask_TimerReset",
    desc = "\233\135\141\231\189\174\232\174\161\230\151\182\229\153\168",
    subparam = {timerId = 1}
  },
  {
    script = "UGCTask_MoveToPos",
    desc = "\231\167\187\229\138\168\229\136\176\230\140\135\229\174\154\228\189\141\231\189\174",
    subparam = {
      pos = {
        x,
        y,
        z
      },
      speed = 1,
      changeToward = true
    }
  },
  {
    script = "UGCTask_MoveToPosRandom",
    desc = "\231\167\187\229\138\168\229\136\176\233\154\143\230\156\186\228\189\141\231\189\174",
    subparam = {speed = 1, changeToward = true}
  },
  {
    script = "UGCTask_FollowTarget",
    desc = "\232\183\159\233\154\143\231\155\174\230\160\135\231\167\187\229\138\168",
    subparam = {
      targetObj = {actor = objid},
      distance = 5,
      speed = 1,
      changeToward = true
    }
  },
  {
    script = "UGCTask_RotateTo",
    desc = "\232\174\190\231\189\174\230\156\157\229\144\145",
    subparam = {
      pos = {
        x,
        y,
        z
      },
      duration = 1
    }
  },
  {
    script = "UGCTask_AttackRanged",
    desc = "\232\191\156\231\168\139\230\148\187\229\135\187",
    subparam = {
      targetObj = {actor = objid},
      frequency = 1,
      distance = 10,
      itemId = 12002
    }
  },
  {
    script = "UGCTask_AttackRangedCharged",
    desc = "\232\191\156\231\168\139\230\148\187\229\135\187-\232\147\132\229\138\155",
    subparam = {
      weaponId = 12050,
      projectileId = 12051,
      targetObj = {actor = objid},
      chargedTime = 1,
      frequency = 1,
      distance = 8
    }
  },
  {
    script = "UGCTask_AttackMelee",
    desc = "\232\191\145\230\136\152\230\148\187\229\135\187",
    subparam = {
      targetObj = {actor = objid},
      frequency = 0.5,
      distance = 2.5
    }
  },
  {
    script = "UGCTask_AttackMeleeCombo",
    desc = "\232\191\145\230\136\152\230\148\187\229\135\187-\232\191\158\229\135\187",
    subparam = {
      weaponId = 12005,
      comboNum = 5,
      targetObj = {actor = objid},
      distance = 1
    }
  },
  {
    script = "UGCTask_AttackMeleeComboIndex",
    desc = "\232\191\145\230\136\152\230\148\187\229\135\187-\232\191\158\229\135\187-\231\172\172N\230\174\181",
    subparam = {
      weaponId = 12005,
      comboIndex = 5,
      targetObj = {actor = objid},
      distance = 1,
      isReset = false
    }
  },
  {
    script = "UGCTask_AttackByWeapon",
    desc = "\232\191\156\231\168\139\230\148\187\229\135\187",
    subparam = {
      itemId = 12002,
      targetObj = {actor = objid},
      frequency = 1
    }
  },
  {
    script = "UGCTask_ChangeActorAttr",
    desc = "\230\148\185\229\143\152\229\175\185\232\177\161\229\177\158\230\128\167",
    subparam = {
      targetObj = {actor = objid},
      attrType = CREATUREATTR,
      attrValue = 99,
      operateType = 3
    }
  },
  {
    script = "UGCTask_ChangeMobAttr",
    desc = "\230\148\185\229\143\152\231\148\159\231\137\169\229\177\158\230\128\167",
    subparam = {
      targetObj = {actor = objid},
      attrType = CREATUREATTR,
      attrValue = 99,
      operateType = 3
    }
  },
  {
    script = "UGCTask_ChangePlayerAttr",
    desc = "\230\148\185\229\143\152\231\142\169\229\174\182\229\177\158\230\128\167",
    subparam = {
      targetObj = {actor = objid},
      attrType = CREATUREATTR,
      attrValue = 99,
      operateType = 3
    }
  },
  {
    script = "UGCTask_ChangeActorModel",
    desc = "\230\148\185\229\143\152\229\175\185\232\177\161\229\164\150\232\167\130",
    subparam = {
      targetObj = {actor = objid},
      modleName = "mob_3409"
    }
  },
  {
    script = "UGCTask_ChangeActor",
    desc = "\230\155\191\230\141\162\229\175\185\232\177\161",
    subparam = {
      targetObj = {actor = objid},
      actorId = 3206,
      hpPercent = true
    }
  },
  {
    script = "UGCTask_ItemPutInHand",
    desc = "\230\138\138\232\131\140\229\140\133\229\134\133\231\154\132\233\129\147\229\133\183\230\148\190\229\156\168\230\137\139\228\184\138",
    subparam = {itemId = 100}
  },
  {
    script = "UGCTask_ItemAddToBags",
    desc = "\231\148\159\230\136\144\233\129\147\229\133\183\229\185\182\231\155\180\230\142\165\230\148\190\229\133\165\232\131\140\229\140\133",
    subparam = {itemId = 100}
  },
  {
    script = "UGCTask_ItemDirectPutInHand",
    desc = "\231\148\159\230\136\144\233\129\147\229\133\183\231\155\180\230\142\165\230\148\190\229\156\168\230\137\139\228\184\138",
    subparam = {itemId = 100}
  },
  {
    script = "UGCTask_ItemStoreToPos",
    desc = "\228\187\142\232\131\140\229\140\133\228\184\173\229\173\152\229\130\168\231\137\169\229\147\129\229\136\176\230\140\135\229\174\154\228\189\141\231\189\174",
    subparam = {
      itemId = 100,
      itemNum = 5,
      targetPos = {
        x,
        y,
        z
      }
    }
  },
  {
    script = "UGCTask_ItemPickToBags",
    desc = "\230\139\190\229\143\150\229\145\168\232\190\185X\230\160\188\229\134\133\233\129\147\229\133\183\229\136\176\232\131\140\229\140\133",
    subparam = {range = 10, itemId = 100}
  },
  {
    script = "UGCTask_NewDigBlock",
    desc = "\230\140\150\230\150\185\229\157\151 \233\157\160\232\191\145\230\140\135\229\174\154\228\189\141\231\189\174\229\185\182\230\140\150\230\142\152",
    subparam = {
      blockpos = {
        x,
        y,
        z
      }
    }
  },
  {
    script = "UGCTask_EventBeHurt",
    desc = "\232\162\171\230\148\187\229\135\187\228\186\139\228\187\182\232\138\130\231\130\185\239\188\140\229\146\140\230\157\161\228\187\182\232\138\130\231\130\185\228\184\128\230\160\183\233\156\128\232\166\129\228\189\191\231\148\168",
    subparam = {bbkey = "11"}
  },
  {
    script = "UGCTask_EventBeInteract",
    desc = "\228\184\142\230\157\165\232\135\170\231\142\169\229\174\182\231\154\132\233\129\147\229\133\183\228\186\164\228\186\146",
    subparam = {itemId = 100}
  },
  {
    script = "UGCTask_BlockToPlace",
    desc = "\229\138\168\228\189\156\232\138\130\231\130\185 \230\148\190\231\189\174\230\150\185\229\157\151",
    subparam = {
      position = {
        x = 0,
        y = 0,
        z = 0
      },
      blockid = 100,
      face = "\228\184\156\229\141\151\232\165\191\229\140\151"
    }
  },
  {
    script = "UGCTask_BlockToReplace",
    desc = "\229\138\168\228\189\156\232\138\130\231\130\185 \230\155\191\230\141\162\230\150\185\229\157\151",
    subparam = {
      position = {
        x = 0,
        y = 0,
        z = 0
      },
      blockid = 100,
      face = "\228\184\156\229\141\151\232\165\191\229\140\151"
    }
  },
  {
    script = "UGCTask_BlockToDestroy",
    desc = "\229\138\168\228\189\156\232\138\130\231\130\185 \231\160\180\229\157\143\230\150\185\229\157\151",
    subparam = {
      position = {
        x = 0,
        y = 0,
        z = 0
      }
    }
  },
  {
    script = "UGCTask_BlockToTrigger",
    desc = "\229\138\168\228\189\156\232\138\130\231\130\185 \228\184\142\230\150\185\229\157\151\228\186\164\228\186\146",
    subparam = {
      position = {
        x = 0,
        y = 0,
        z = 0
      }
    }
  },
  {
    script = "UGCTask_BuffToAdd",
    desc = "\229\138\168\228\189\156\232\138\130\231\130\185 \231\187\153\228\186\136\229\175\185\232\177\161\231\138\182\230\128\129",
    subparam = {
      objid = "objid",
      buff = buffid,
      repeat_ = "\230\152\175\229\144\166\230\140\129\231\187\173",
      keepsec = "\230\140\129\231\187\173\230\151\182\233\149\191"
    }
  },
  {
    script = "UGCTask_BuffToRemove",
    desc = "\229\138\168\228\189\156\232\138\130\231\130\185 \231\167\187\233\153\164\229\175\185\232\177\161\231\138\182\230\128\129",
    subparam = {objid = "objid", buff = buffid}
  },
  {
    script = "UGCTask_BuffToReplace",
    desc = "\229\138\168\228\189\156\232\138\130\231\130\185 \230\155\191\230\141\162\229\175\185\232\177\161\231\138\182\230\128\129",
    subparam = {
      objid = "objid",
      curbuff = buffid,
      repbuff = buffid,
      repeat_ = "\230\152\175\229\144\166\230\140\129\231\187\173",
      keepsec = "\230\140\129\231\187\173\230\151\182\233\149\191"
    }
  },
  {
    script = "UGCTask_ChangeTeam",
    desc = "\229\138\168\228\189\156\232\138\130\231\130\185  \232\174\190\231\189\174\233\152\159\228\188\141",
    subparam = {objid = "objid", teamid = teamid}
  },
  {
    script = "UGCTask_EventBePlaySound",
    desc = "\230\146\173\230\148\190\233\159\179\230\149\136\228\186\139\228\187\182\232\138\130\231\130\185",
    subparam = {
      obj = "objid",
      dis = 10,
      soundid = 111,
      bbkey = "11"
    }
  },
  {
    script = "UGCTask_EventBeMsg",
    desc = "\230\148\182\229\136\176\229\185\191\230\146\173\230\182\136\230\129\175\228\186\139\228\187\182\232\138\130\231\130\185,",
    subparam = {
      msgid = 1,
      params = {}
    }
  },
  {
    script = "UGCTask_SendMsg",
    desc = "\229\143\145\233\128\129\229\185\191\230\146\173\230\182\136\230\129\175\228\186\139\228\187\182\232\138\130\231\130\185,",
    subparam = {
      msgid = 1,
      params = {}
    }
  },
  {
    script = "UGCTask_LeavePos",
    desc = "\232\191\156\231\166\187\230\159\144\228\184\170\231\130\185",
    subparam = {
      pos = {},
      speed = 1,
      changeToward = true
    }
  },
  {
    script = "UGCTask_AreaRandomMove",
    desc = "\229\140\186\229\159\159\231\130\185\233\154\143\230\156\186\231\167\187\229\138\168",
    subparam = {
      areaid = {},
      speed = 1,
      changeToward = true
    }
  },
  {
    script = "UGCTask_PathMove",
    desc = "\231\130\185\231\187\132\231\167\187\229\138\168",
    subparam = {
      pathid = 11,
      speed = 1,
      iswhile = true
    }
  },
  {
    script = "UGCTask_ChangMoveType",
    desc = "\232\174\190\231\189\174\229\175\185\232\177\161\231\167\187\229\138\168\230\150\185\229\188\143",
    subparam = {
      objid = {actor = 1},
      moveType = "fly"
    }
  },
  {
    script = "UGCTask_BlockDestroyInArea",
    desc = "\231\160\180\229\157\143\229\140\186\229\159\159\229\134\133\231\154\132\230\150\185\229\157\151",
    subparam = {areaId = 739819391, frequency = 0.5}
  },
  {
    script = "UGCTask_CreateMobByPos",
    desc = "\229\136\155\229\187\186\231\148\159\231\137\169",
    subparam = {
      position = {
        x,
        y,
        z
      },
      actorId = 0
    }
  },
  {
    script = "UGCTask_SetDieDropItemRate",
    desc = "\229\138\168\228\189\156\232\138\130\231\130\185  \232\174\190\231\189\174\230\173\187\228\186\161\233\129\147\229\133\183\231\154\132\230\142\137\232\144\189\230\166\130\231\142\135",
    subparam = {
      dropRate = 0,
      itemNum = 0,
      itemId = 0
    }
  }
}
