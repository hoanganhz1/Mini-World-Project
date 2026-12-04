local bt_action_idle_Leisure = {
  node = "BTNodeTaskLua",
  param = {
    script = "BTTask_commonPlayAction",
    desc = "\228\188\145\233\151\178\229\138\168\228\189\156",
    subparam = {
      animID = 100108,
      soundName = "bb_relaxSoundName",
      duration = 10
    }
  }
}
local bt_action_idle_lookAround = {
  node = "BTNodeTaskLua",
  param = {
    script = "BTTask_LookAt",
    subparam = {
      searchRange = 4,
      actorwaittime = 0.2,
      waittimemin = 1,
      waittimemax = 4
    }
  }
}
local ll_BTTask_getDisPos = {
  run = function()
    local obj = controller.target.get()
    local pos = controller.bb.get(controller.subparam.block_pos_key)
    local dist = controller.subparam.blockdist
    local targetPos = WCoord()
    targetPos.x = pos.x * BLOCK_SIZE
    targetPos.y = pos.y * BLOCK_SIZE
    targetPos.z = pos.z * BLOCK_SIZE
    local vec = obj:getPosition() - targetPos
    local len = vec:length()
    if dist < len then
      return controller.fail()
    end
    return controller.success()
  end
}

local function TaskMoveToFunc(name)
  local t = {
    node = "BTNTaskMoveTo",
    param = {
      bbkey_targetpos = name,
      minDistance = 1,
      speed = 1,
      CollideHorizontallyStop = false,
      bbkey_speed_ratio = "bbkeySpeedRatio"
    }
  }
  return t
end

local bt_moveto_finditem_out_boxpos = {
  node = "BTNTaskMoveTo",
  param = {
    bbkey_targetpos = "finditem_out_boxpos",
    speed = 1,
    minDistance = 1,
    avoidWater = true,
    bbkey_speed_ratio = "bbkeySpeedRatio"
  }
}
local bt_moveto_stoll_pos = TaskMoveToFunc("stollPos")
local bt_moveto_find_chair_pos = TaskMoveToFunc("findChairPos")
local bt_moveto_bonfirepos = TaskMoveToFunc("bonfirepos")
local bt_moveto_bbKeyEscapeTargetPos = TaskMoveToFunc("bbKeyEscapeTargetPos")
local bt_moveto_bbkey_targetpos = TaskMoveToFunc("bbkey_targetpos")
local bt_action_idle_stroll = {
  node = "BTNodeSequence",
  param = {
    tip = "bt_action_idle_stroll"
  },
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getVillagePos",
        subparam = {bb_villagepos = "villagepos"}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getRandStollPos",
        subparam = {
          bb_stollpos = "stollPos",
          bigCenterPos = "villagepos",
          bigRange = {
            x = AIFunctionDefsGetDefByKey("villageRange"),
            y = AIFunctionDefsGetDefByKey("villageRange"),
            z = AIFunctionDefsGetDefByKey("villageRange")
          }
        }
      }
    },
    bt_moveto_stoll_pos
  }
}
local bt_action_idle_sitWander = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeSelector",
      children = {
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FindPosByNeedType",
                subparam = {
                  searchType = 4,
                  equipslot = 0,
                  bempty = true,
                  bbkey_itemid = "",
                  bbkey_targetpos = "findChairPos"
                }
              }
            },
            bt_moveto_find_chair_pos,
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_sitDown",
                subparam = {
                  bbkey_chairPos = "findChairPos"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                subparam = {
                  animID = 100103,
                  soundName = "fantasy.ogg",
                  duration = 10
                }
              }
            }
          }
        },
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_sitDown"
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                subparam = {animID = 100103, duration = 10}
              }
            }
          }
        }
      }
    },
    {
      node = "BTNodeWait",
      param = {wait = 2}
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_standUp"
      }
    }
  }
}
local bt_action_idle_dance = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonFindTargetPos",
        subparam = {
          range = 16,
          targetType = AIFunctionDefsGetDefByKey("findTargetType").block,
          targetID = 1200,
          bbKeyTargetPos = "bonfirepos"
        }
      }
    },
    bt_moveto_bonfirepos,
    {
      node = "BTNodeSimpleParallel",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_PEventPlayAction",
            subparam = {
              flag = false,
              type = 4,
              duration = 5
            }
          }
        },
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").loopAction,
                  extraValue = {ACTOR_ANIM_FLAG_DANCE, true},
                  value = true
                }
              }
            },
            {
              node = "BTNodeWait",
              param = {wait = 5}
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").loopAction,
                  extraValue = {ACTOR_ANIM_FLAG_DANCE, true},
                  value = false
                }
              }
            }
          }
        }
      }
    }
  }
}
local bt_action_idle_sing = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonFindTargetPos",
        subparam = {
          range = 16,
          targetType = AIFunctionDefsGetDefByKey("findTargetType").block,
          targetID = 1200,
          bbKeyTargetPos = "bonfirepos"
        }
      }
    },
    bt_moveto_bonfirepos,
    {
      node = "BTNodeSimpleParallel",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_PEventPlayAction",
            subparam = {
              flag = false,
              type = 5,
              duration = 5
            }
          }
        },
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").loopAction,
                  extraValue = {ACTOR_ANIM_FLAG_SING, true},
                  value = true
                }
              }
            },
            {
              node = "BTNodeWait",
              param = {wait = 5}
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").loopAction,
                  extraValue = {ACTOR_ANIM_FLAG_SING, true},
                  value = false
                }
              }
            }
          }
        }
      }
    }
  }
}
local bt_action_idle_talk = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").disposition,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 2
        }
      }
    },
    {
      node = "BTNodeSelector",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonFindTargetPos",
            subparam = {
              range = 16,
              targetType = AIFunctionDefsGetDefByKey("findTargetType").actor,
              actorObjType = 62,
              targetID = 3200,
              bbKeyTargetPos = "chatActorPos"
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonFindTargetPos",
            subparam = {
              range = 16,
              targetType = AIFunctionDefsGetDefByKey("findTargetType").actor,
              actorObjType = 62,
              targetID = 3201,
              bbKeyTargetPos = "chatActorPos"
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonFindTargetPos",
            subparam = {
              range = 16,
              targetType = AIFunctionDefsGetDefByKey("findTargetType").actor,
              actorObjType = 62,
              targetID = 3202,
              bbKeyTargetPos = "chatActorPos"
            }
          }
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").targetDis,
          compareType = AIFunctionDefsGetDefByKey("compareType").less,
          compareValue = 400,
          extraValue = "chatActorPos"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        subparam = {animID = 200206, duration = 10}
      }
    }
  }
}
local bt_neardeath = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        desc = "\233\128\154\231\148\168\229\136\164\230\150\173\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\229\136\164\230\150\173\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
        subparam = {
          judgeType = 20,
          compareValue = 100,
          compareType = 1
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        desc = "\233\128\154\231\148\168\229\136\164\230\150\173\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\229\136\164\230\150\173\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
        subparam = {
          judgeType = 20,
          compareValue = 70,
          compareType = 5
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_checkEscape",
        desc = "\230\152\175\229\144\166\233\156\128\232\166\129\233\128\131\231\166\187",
        subparam = {
          range = 16,
          bossRange = 32,
          bbKeyTargetPos = "bbKeyEscapeTargetPos",
          bbKeyTargetObjId = "bbKeyEscapeTargetObjId"
        }
      }
    },
    {
      node = "BTNodeSimpleParallel",
      children = {
        {
          node = "BTNTaskMoveTo",
          param = {
            bbkey_targetpos = "bbKeyEscapeTargetPos",
            minDistance = 1,
            speed = 0.5,
            CollideHorizontallyStop = false
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonPlayAction",
            desc = "\233\128\154\231\148\168\230\146\173\230\148\190\229\138\168\228\189\156\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\230\146\173\230\148\190\229\138\168\228\189\156\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
            subparam = {
              soundName = "bb_dying1SoundName",
              duration = 5
            }
          }
        }
      }
    }
  }
}
local bt_action_work_needTrain = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        desc = "\233\128\154\231\148\168\232\174\190\231\189\174\229\128\188\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\232\174\190\231\189\174\229\128\188\230\147\141\228\189\156\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
        subparam = {
          valueType = 1,
          key = "",
          value = 4,
          extraValue = ""
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        desc = "\233\128\154\231\148\168\232\174\190\231\189\174\229\128\188\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\232\174\190\231\189\174\229\128\188\230\147\141\228\189\156\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
        subparam = {
          valueType = 2,
          key = "",
          value = "bb_tamedFoodId",
          extraValue = ""
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonTips",
        desc = "\233\128\154\231\148\168\230\143\144\231\164\186\229\143\182\229\173\144",
        subparam = {
          content = "\232\128\129\229\147\165\229\191\171\233\169\175\230\156\141\230\136\145",
          contentType = 0,
          type = 1,
          targetUin = 0
        }
      }
    },
    {
      node = "BTNodeWait",
      desc = "\231\173\137\229\190\133\232\138\130\231\130\185\239\188\140\229\143\182\229\173\144\232\138\130\231\130\185\239\188\140\231\173\137\229\190\133n\231\167\146(\231\148\177\229\143\130\230\149\176\229\134\179\229\174\154\239\188\140\233\187\152\232\174\164\228\184\128\228\184\170tick)\229\144\142\239\188\140\232\191\148\229\155\158\230\136\144\229\138\159",
      param = {wait = 3}
    }
  }
}
local bt_Untamed_Escape = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_checkEscape",
        desc = "\230\152\175\229\144\166\233\156\128\232\166\129\233\128\131\231\166\187",
        subparam = {
          range = 16,
          bossRange = 32,
          bbKeyTargetPos = "bbKeyEscapeTargetPos",
          bbKeyTargetObjId = "bbKeyEscapeTargetObjId"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonTips",
        desc = "\233\128\154\231\148\168\230\143\144\231\164\186\229\143\182\229\173\144",
        subparam = {
          content = "\229\143\145\231\142\176\233\135\142\228\186\186\239\188\129",
          contentType = 0,
          type = 1,
          targetUin = 0
        }
      }
    },
    {
      node = "BTNodeSimpleParallel",
      children = {
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").loopAction,
                  extraValue = {ACTOR_ANIM_FLAG_FLEE, true},
                  value = true
                }
              }
            },
            bt_moveto_bbKeyEscapeTargetPos,
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").loopAction,
                  extraValue = {ACTOR_ANIM_FLAG_FLEE, true},
                  value = false
                }
              }
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonPlayAction",
            desc = "\233\128\154\231\148\168\230\146\173\230\148\190\229\138\168\228\189\156\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\230\146\173\230\148\190\229\138\168\228\189\156\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
            subparam = {
              animID = 200104,
              soundName = "bb_escapeSoundName",
              effectID = "",
              duration = 5
            }
          }
        }
      }
    }
  }
}
local bt_Untamed_NeedTame = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeInversion",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_checkEscape",
            desc = "\230\152\175\229\144\166\233\156\128\232\166\129\233\128\131\231\166\187",
            subparam = {
              range = 16,
              bossRange = 32,
              bbKeyTargetPos = "bbKeyEscapeTargetPos",
              bbKeyTargetObjId = "bbKeyEscapeTargetObjId"
            }
          }
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonSetValue",
            desc = "\233\128\154\231\148\168\232\174\190\231\189\174\229\128\188\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\232\174\190\231\189\174\229\128\188\230\147\141\228\189\156\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
            subparam = {
              valueType = 1,
              key = "",
              value = 4,
              extraValue = ""
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonSetValue",
            desc = "\233\128\154\231\148\168\232\174\190\231\189\174\229\128\188\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\232\174\190\231\189\174\229\128\188\230\147\141\228\189\156\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
            subparam = {
              valueType = 2,
              key = "",
              value = "bb_tamedFoodId",
              extraValue = ""
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonTips",
            desc = "\233\128\154\231\148\168\230\143\144\231\164\186\229\143\182\229\173\144",
            subparam = {
              content = "\232\128\129\229\147\165\229\191\171\233\169\175\230\156\141\230\136\145",
              contentType = 0,
              type = 1,
              targetUin = 0
            }
          }
        },
        {
          node = "BTNodeRandom",
          children = {
            {
              node = "BTNodeSimpleParallel",
              children = {
                bt_action_idle_sitWander,
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonPlayAction",
                    desc = "\233\128\154\231\148\168\230\146\173\230\148\190\229\138\168\228\189\156\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\230\146\173\230\148\190\229\138\168\228\189\156\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
                    subparam = {
                      animID = 100103,
                      soundName = "npc.hungry",
                      effectID = "mob_3200_hungery",
                      tipsType = "",
                      tipsBgName = "",
                      tipsItemId = "bb_tamedFoodId",
                      duration = 5
                    }
                  }
                }
              }
            },
            {
              node = "BTNodeRandom",
              children = {bt_action_idle_Leisure, bt_action_idle_lookAround}
            }
          }
        },
        {
          node = "BTNodeWait",
          desc = "\231\173\137\229\190\133\232\138\130\231\130\185\239\188\140\229\143\182\229\173\144\232\138\130\231\130\185\239\188\140\231\173\137\229\190\133n\231\167\146(\231\148\177\229\143\130\230\149\176\229\134\179\229\174\154\239\188\140\233\187\152\232\174\164\228\184\128\228\184\170tick)\229\144\142\239\188\140\232\191\148\229\155\158\230\136\144\229\138\159",
          param = {wait = 3}
        }
      }
    }
  }
}
local bt_node_find_material = {
  node = "BTNodeSelector",
  param = {
    tip = "find_material"
  },
  children = {
    {
      node = "BTNodeInversion",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_getVillagePos",
          subparam = {bb_villagepos = "villagepos"}
        }
      }
    },
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isInRange,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 0,
              extraValue = AIFunctionDefsGetDefByKey("rangeType").village
            }
          }
        },
        {
          node = "BTNTaskMoveTo",
          param = {
            bbkey_targetpos = "villagepos",
            speed = 1,
            minDistance = AIFunctionDefsGetDefByKey("villageStoreRange"),
            avoidWater = true
          }
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isBindWithVillagePoint,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1,
              extraValue = "villagepos"
            }
          }
        },
        {
          node = "BTNodeSequence",
          param = {
            tip = "store range find items"
          },
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FindItemFromBox",
                subparam = {
                  findItemType = AI_FIND_CUSTOM,
                  findCustomItems = "finditem_itemids",
                  findPositionType = 1,
                  bbkey_out_boxpos = "finditem_out_boxpos",
                  bbkey_out_iteminfo = "finditem_out_iteminfo"
                }
              }
            },
            bt_moveto_finditem_out_boxpos,
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_TakeItemToPack",
                subparam = {
                  takeitemmode = 2,
                  bbkey_in_boxpos = "finditem_out_boxpos",
                  bbkey_multi_iteminfos = "finditem_itemids"
                }
              }
            }
          }
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_FindItemFromBox",
            subparam = {
              findItemType = AI_FIND_CUSTOM,
              findCustomItems = "finditem_itemids",
              findPositionType = 2,
              range = 11,
              bbkey_out_boxpos = "finditem_out_boxpos"
            }
          }
        },
        bt_moveto_finditem_out_boxpos,
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_TakeItemToPack",
            subparam = {
              takeitemmode = 2,
              bbkey_in_boxpos = "finditem_out_boxpos",
              bbkey_multi_iteminfos = "finditem_itemids"
            }
          }
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
              compareType = AIFunctionDefsGetDefByKey("compareType").more,
              compareValue = 0,
              curValue = "finditem_idle_times"
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonSetValue",
            subparam = {
              valueType = AIFunctionDefsGetDefByKey("valueType").value,
              key = "finditem_idle_times",
              operationType = AIFunctionDefsGetDefByKey("operationType").reduce,
              value = 1
            }
          }
        },
        bt_action_idle_stroll
      }
    }
  }
}
local bt_node_find_item = {
  node = "BTNodeSelector",
  param = {tip = "find_item"},
  children = {
    {
      node = "BTNodeInversion",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_getVillagePos",
          subparam = {bb_villagepos = "villagepos"}
        }
      }
    },
    {
      node = "BTNodeInversion",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_getWorkPos",
          subparam = {
            bb_workpos = "find_bind_workPoint"
          }
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isInRange,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 0,
              extraValue = AIFunctionDefsGetDefByKey("rangeType").village
            }
          }
        },
        {
          node = "BTNodeSelector",
          children = {
            {
              node = "BTNodeSequence",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonJudge",
                    subparam = {
                      judgeType = AIFunctionDefsGetDefByKey("judgeType").isBindWithWorkPoint,
                      compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                      compareValue = 1,
                      extraValue = "find_bind_workPoint"
                    }
                  }
                },
                {
                  node = "BTNTaskMoveTo",
                  param = {
                    bbkey_targetpos = "find_bind_workPoint",
                    speed = 1,
                    minDistance = AIFunctionDefsGetDefByKey("workRange"),
                    avoidWater = true
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_FindItemFromBox",
                    subparam = {
                      findItemType = AI_FIND_CUSTOM,
                      findCustomItems = "finditem_itemids",
                      findPositionType = 4,
                      bbkey_out_boxpos = "finditem_out_boxpos",
                      bbkey_out_iteminfo = "finditem_out_iteminfo"
                    }
                  }
                },
                bt_moveto_finditem_out_boxpos,
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_TakeItemToPack",
                    subparam = {
                      takeitemmode = 2,
                      bbkey_in_boxpos = "finditem_out_boxpos",
                      bbkey_multi_iteminfos = "finditem_itemids"
                    }
                  }
                }
              }
            },
            {
              node = "BTNTaskMoveTo",
              param = {
                bbkey_targetpos = "villagepos",
                speed = 1,
                minDistance = AIFunctionDefsGetDefByKey("villageStoreRange"),
                avoidWater = true
              }
            }
          }
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isBindWithVillagePoint,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1,
              extraValue = "villagepos"
            }
          }
        },
        {
          node = "BTNodeSequence",
          param = {
            tip = "store range find items"
          },
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FindItemFromBox",
                subparam = {
                  findItemType = AI_FIND_CUSTOM,
                  findCustomItems = "finditem_itemids",
                  findPositionType = 1,
                  bbkey_out_boxpos = "finditem_out_boxpos",
                  bbkey_out_iteminfo = "finditem_out_iteminfo"
                }
              }
            },
            bt_moveto_finditem_out_boxpos,
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_TakeItemToPack",
                subparam = {
                  takeitemmode = 2,
                  bbkey_in_boxpos = "finditem_out_boxpos",
                  bbkey_multi_iteminfos = "finditem_itemids"
                }
              }
            }
          }
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_FindItemFromBox",
            subparam = {
              findItemType = AI_FIND_CUSTOM,
              findCustomItems = "finditem_itemids",
              findPositionType = 2,
              range = 11,
              bbkey_out_boxpos = "finditem_out_boxpos"
            }
          }
        },
        bt_moveto_finditem_out_boxpos,
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_TakeItemToPack",
            subparam = {
              takeitemmode = 2,
              bbkey_in_boxpos = "finditem_out_boxpos",
              bbkey_multi_iteminfos = "finditem_itemids"
            }
          }
        }
      }
    },
    bt_action_idle_stroll
  }
}
local bt_node_store_material = {
  node = "BTNodeSelector",
  param = {
    tip = "find_material"
  },
  children = {
    {
      node = "BTNodeInversion",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_getVillagePos",
          subparam = {bb_villagepos = "villagepos"}
        }
      }
    },
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isInRange,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 0,
              extraValue = AIFunctionDefsGetDefByKey("rangeType").village
            }
          }
        },
        {
          node = "BTNTaskMoveTo",
          param = {
            bbkey_targetpos = "villagepos",
            speed = 1,
            minDistance = AIFunctionDefsGetDefByKey("villageStoreRange"),
            avoidWater = true
          }
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isBindWithVillagePoint,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1,
              extraValue = "villagepos"
            }
          }
        },
        {
          node = "BTNodeSequence",
          param = {
            tip = "store range find items"
          },
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FindBlock",
                subparam = {
                  findBlockType = AI_FIND_BOX_NOT_FULL,
                  findPositionType = 1,
                  range = AIFunctionDefsGetDefByKey("villageStoreRange"),
                  rangeY = 10,
                  result_blockpos = "finditem_out_boxpos"
                }
              }
            },
            bt_moveto_finditem_out_boxpos,
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_storeItemByList",
                subparam = {
                  in_TargetPos = "finditem_out_boxpos"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                subparam = {animID = 100105, duration = 1}
              }
            }
          }
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_FindBlock",
            subparam = {
              findBlockType = AI_FIND_BOX_NOT_FULL,
              findPositionType = 2,
              range = 11,
              rangeY = 10,
              result_blockpos = "finditem_out_boxpos"
            }
          }
        },
        bt_moveto_finditem_out_boxpos,
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_storeItemByList",
            subparam = {
              in_TargetPos = "finditem_out_boxpos"
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonPlayAction",
            subparam = {animID = 100105, duration = 1}
          }
        }
      }
    },
    bt_action_idle_stroll
  }
}
local bt_is_can_store_item = {
  node = "BTNodeSelector",
  tip = "work props judge",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").emptygrid,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 0
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").bagItemCount,
          compareType = AIFunctionDefsGetDefByKey("compareType").moreEqual,
          compareValue = 13,
          extraValue = {2, true}
        }
      }
    }
  }
}
local bt_node_store_item = {
  node = "BTNodeSelector",
  param = {tip = "find_item"},
  children = {
    {
      node = "BTNodeInversion",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_getVillagePos",
          subparam = {bb_villagepos = "villagepos"}
        }
      }
    },
    {
      node = "BTNodeInversion",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_getWorkPos",
          subparam = {
            bb_workpos = "find_bind_workPoint"
          }
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isInRange,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 0,
              extraValue = AIFunctionDefsGetDefByKey("rangeType").village
            }
          }
        },
        {
          node = "BTNodeSelector",
          children = {
            {
              node = "BTNodeSequence",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonJudge",
                    subparam = {
                      judgeType = AIFunctionDefsGetDefByKey("judgeType").isBindWithWorkPoint,
                      compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                      compareValue = 1,
                      extraValue = "find_bind_workPoint"
                    }
                  }
                },
                {
                  node = "BTNTaskMoveTo",
                  param = {
                    bbkey_targetpos = "find_bind_workPoint",
                    speed = 1,
                    minDistance = AIFunctionDefsGetDefByKey("workRange"),
                    avoidWater = true
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_FindBlock",
                    subparam = {
                      findBlockType = AI_FIND_BOX_NOT_FULL,
                      findPositionType = 4,
                      range = AIFunctionDefsGetDefByKey("workRange"),
                      rangeY = 10,
                      result_blockpos = "finditem_out_boxpos"
                    }
                  }
                },
                bt_moveto_finditem_out_boxpos,
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_storeItemByList",
                    subparam = {
                      in_TargetPos = "finditem_out_boxpos",
                      storeMode = 2
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonPlayAction",
                    subparam = {animID = 100105, duration = 1}
                  }
                }
              }
            },
            {
              node = "BTNTaskMoveTo",
              param = {
                bbkey_targetpos = "villagepos",
                speed = 1,
                minDistance = AIFunctionDefsGetDefByKey("villageStoreRange"),
                avoidWater = true
              }
            }
          }
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isBindWithVillagePoint,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1,
              extraValue = "villagepos"
            }
          }
        },
        {
          node = "BTNodeSequence",
          param = {
            tip = "store range find items"
          },
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FindBlock",
                subparam = {
                  findBlockType = AI_FIND_BOX_NOT_FULL,
                  findPositionType = 1,
                  range = AIFunctionDefsGetDefByKey("villageStoreRange"),
                  rangeY = 10,
                  result_blockpos = "finditem_out_boxpos"
                }
              }
            },
            bt_moveto_finditem_out_boxpos,
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_storeItemByList",
                subparam = {
                  in_TargetPos = "finditem_out_boxpos",
                  storeMode = 2
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                subparam = {animID = 100105, duration = 1}
              }
            }
          }
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_FindBlock",
            subparam = {
              findBlockType = AI_FIND_BOX_NOT_FULL,
              findPositionType = 2,
              range = 11,
              rangeY = 10,
              result_blockpos = "finditem_out_boxpos"
            }
          }
        },
        bt_moveto_finditem_out_boxpos,
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_storeItemByList",
            subparam = {
              in_TargetPos = "finditem_out_boxpos",
              storeMode = 2
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonPlayAction",
            subparam = {animID = 100105, duration = 1}
          }
        }
      }
    },
    bt_action_idle_stroll
  }
}
local bt_node_set_craftItem = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = "craftItem_flag",
          value = 1
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = "craftItem_target_items",
          value = "craft_need_items"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = "finditem_idle_times",
          value = 3
        }
      }
    }
  }
}
local bt_node_clear_craftItem = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = "craftItem_flag",
          value = 0
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = "craftItem_target_items",
          value = {}
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = "craftItem_cur_item",
          value = 0
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = "craftItem_need_materials",
          value = {}
        }
      }
    }
  }
}
local bt_node_craftItem_delivery = {
  node = "BTNodeCondition",
  param = {tip = "delivery"},
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
          compareType = AIFunctionDefsGetDefByKey("compareType").notequal,
          compareValue = 0,
          curValue = "craftItem_success_item"
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeSuccess",
          children = {
            node = "BTNodeSequence",
            children = {
              {
                node = "BTNodeSuccess",
                children = {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_EquipWeapon",
                    subparam = {
                      bbEquipItemId = "craftItem_success_item",
                      bbEquipItemNum = 1
                    }
                  }
                }
              },
              {
                node = "BTNTaskFollow",
                param = {
                  bbkey_followobj = "craft_guest_target",
                  speed = 1.3,
                  minDistance = 2.5
                }
              },
              {
                node = "BTNodeTaskLua",
                param = {
                  script = "BTTask_giveItem",
                  subparam = {
                    bbKeyTargetObjId = "craft_guest_target",
                    bbKeyGiveItemId = "craftItem_success_item",
                    bbKeyGiveItemCount = 1,
                    bbKeyGiveItemFromHand = true
                  }
                }
              }
            }
          }
        },
        {
          node = "BTNodeSuccess",
          children = {
            node = "BTNodeTaskLua",
            param = {
              script = "BTTask_UnbindWorkTarget"
            }
          }
        },
        {
          node = "BTNodeSuccess",
          children = {bt_node_store_material}
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonSetValue",
            subparam = {
              valueType = AIFunctionDefsGetDefByKey("valueType").value,
              key = "craftItem_success_item",
              value = 0
            }
          }
        }
      }
    }
  }
}
local bt_node_craftItem_success = {
  node = "BTNodeSequence",
  param = {
    tip = "craftItem_success"
  },
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonTips",
        subparam = {
          content = "\229\144\136\230\136\144\230\136\144\229\138\159"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = "craftItem_success_item",
          value = "craftItem_cur_item"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonTips",
        subparam = {
          bbflag = 1,
          content = "craftItem_success_item"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = "craft_working",
          value = 0
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        subparam = {
          soundName = "crafted.ogg",
          tipsBgName = "mob_3200_craft"
        }
      }
    },
    bt_node_clear_craftItem
  }
}
local bt_node_craftItem_fail = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = "craft_working",
          value = 0
        }
      }
    },
    {
      node = "BTNodeSuccess",
      children = {bt_node_store_material}
    },
    bt_node_clear_craftItem
  }
}
local bt_node_craftItem = {
  node = "BTNodeCondition",
  param = {tip = "craftItem"},
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 1,
          curValue = "craftItem_flag"
        }
      }
    },
    {
      node = "BTNodeSelector",
      children = {
        {
          node = "BTNodeCondition",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_GetItemFromBody",
                subparam = {
                  getMode = AI_FINDPOSITION_HAND_BAG,
                  itemType = AI_FIND_CUSTOM,
                  itemCustomDatas = "craft_need_items",
                  result_out_itemid = "craftItem_cur_item"
                }
              }
            },
            bt_node_craftItem_success
          }
        },
        {
          node = "BTNodeSequence",
          param = {
            tip = "compound from bag"
          },
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonJudge",
                subparam = {
                  judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
                  compareType = AIFunctionDefsGetDefByKey("compareType").notequal,
                  compareValue = 0,
                  curValue = "craftItem_cur_item"
                }
              }
            },
            {
              node = "BTNodeSelector",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_CraftingItemCompound",
                    subparam = {
                      compoundMode = 2,
                      bbkey_targetItems = "craftItem_cur_item",
                      bbkey_out_craftTimes = "craftItem_craft_times"
                    }
                  }
                },
                {
                  node = "BTNodeFail",
                  children = {
                    node = "BTNodeSequence",
                    children = {
                      {
                        node = "BTNodeTaskLua",
                        param = {
                          script = "BTTask_commonJudge",
                          subparam = {
                            judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
                            compareType = AIFunctionDefsGetDefByKey("compareType").more,
                            compareValue = 0,
                            curValue = "craftItem_craft_times"
                          }
                        }
                      },
                      {
                        node = "BTNodeTaskLua",
                        param = {
                          script = "BTTask_commonPlayAction",
                          subparam = {
                            animID = 100112,
                            soundName = "crafting.ogg",
                            tipsBgName = "mob_3200_make",
                            duration = 2
                          }
                        }
                      }
                    }
                  }
                }
              }
            },
            {
              node = "BTNodeSuccess",
              children = {
                node = "BTNodeSequence",
                children = {
                  {
                    node = "BTNodeTaskLua",
                    param = {
                      script = "BTTask_commonJudge",
                      subparam = {
                        judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
                        compareType = AIFunctionDefsGetDefByKey("compareType").more,
                        compareValue = 0,
                        curValue = "craftItem_craft_times"
                      }
                    }
                  },
                  {
                    node = "BTNodeTaskLua",
                    param = {
                      script = "BTTask_commonPlayAction",
                      subparam = {
                        animID = 100112,
                        soundName = "crafting.ogg",
                        tipsBgName = "mob_3200_make",
                        duration = 2
                      }
                    }
                  }
                }
              }
            },
            bt_node_craftItem_success
          }
        },
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonJudge",
                subparam = {
                  judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
                  compareType = AIFunctionDefsGetDefByKey("compareType").notequal,
                  compareValue = 0,
                  curValue = "craftItem_cur_item"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_CraftingItemSplit",
                subparam = {
                  bbkey_targetItem = "craftItem_cur_item",
                  bbkey_out_materails = "craftItem_need_materials"
                }
              }
            },
            {
              node = "BTNodeSequence",
              param = {
                tip = "find materials"
              },
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonSetValue",
                    subparam = {
                      valueType = AIFunctionDefsGetDefByKey("valueType").value,
                      key = "finditem_itemids",
                      value = "craftItem_need_materials"
                    }
                  }
                },
                bt_node_find_material
              }
            }
          }
        },
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_CraftingItemNext",
                subparam = {
                  bbkey_targetItems = "craftItem_target_items",
                  bbkey_out_first = "craftItem_cur_item"
                }
              }
            },
            {
              node = "BTNodeSuccess",
              children = {
                node = "BTNodeTaskLua",
                param = {
                  tip = "craftItem_cur_item",
                  script = "BTTask_commonTips",
                  subparam = {
                    bbflag = 1,
                    content = "craftItem_cur_item"
                  }
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "finditem_idle_times",
                  value = 3
                }
              }
            }
          }
        },
        bt_node_craftItem_fail
      }
    }
  }
}
local bt_fire_battle_is_guard = {
  node = "BTNodeSelector",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").disposition,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = DISPOSITION_BRAVE
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").professionType,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = PROFESSION_MELEE_GUARD
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").professionType,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = PROFESSION_REMOTE_GUARD
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").professionType,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = PROFESSION_HUNTER
        }
      }
    }
  }
}
bt_check_remote_weapon = {
  node = "BTNodeSelector",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").handItemType,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 5
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_GetBagData",
            subparam = {
              bbFirstItemId = "equipItemId",
              typeId = 9
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_EquipWeapon",
            subparam = {
              bbEquipItemId = "equipItemId",
              bbEquipItemNum = 1
            }
          }
        }
      }
    }
  }
}
bt_check_is_remote_profession = {
  node = "BTNodeSelector",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").professionType,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = PROFESSION_REMOTE_GUARD
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").professionType,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = PROFESSION_HUNTER
        }
      }
    }
  }
}

local function enemyValidFunc(name)
  local t = {
    node = "BTNodeSequence",
    children = {
      {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_commonJudge",
          subparam = {
            judgeType = AIFunctionDefsGetDefByKey("judgeType").isActorExist,
            compareType = AIFunctionDefsGetDefByKey("compareType").equal,
            extraValue = name,
            compareValue = 1
          }
        }
      },
      {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_commonJudge",
          subparam = {
            judgeType = AIFunctionDefsGetDefByKey("judgeType").isInRange,
            compareType = AIFunctionDefsGetDefByKey("compareType").equal,
            compareValue = 1,
            extraValue = {
              AIFunctionDefsGetDefByKey("rangeType").view,
              name
            }
          }
        }
      }
    }
  }
  return t
end

local function fireFunc(target_name)
  local bt_fire_battle_target = {
    node = "BTNodeSelector",
    children = {
      {
        node = "BTNodeSequence",
        children = {
          {
            node = "BTNodeTaskLua",
            param = {
              script = "BTTask_commonJudge",
              subparam = {
                judgeType = AIFunctionDefsGetDefByKey("judgeType").professionType,
                compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                compareValue = PROFESSION_MELEE_GUARD
              }
            }
          },
          {
            node = "BTNodeSelector",
            children = {
              {
                node = "BTNodeTaskLua",
                param = {
                  script = "BTTask_commonJudge",
                  subparam = {
                    judgeType = AIFunctionDefsGetDefByKey("judgeType").handItemType,
                    compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                    compareValue = 4
                  }
                }
              },
              {
                node = "BTNodeSequence",
                children = {
                  {
                    node = "BTNodeTaskLua",
                    param = {
                      script = "BTTask_GetBagData",
                      subparam = {
                        bbFirstItemId = "equipItemId",
                        typeId = 8
                      }
                    }
                  },
                  {
                    node = "BTNodeTaskLua",
                    param = {
                      script = "BTTask_EquipWeapon",
                      subparam = {
                        bbEquipItemId = "equipItemId",
                        bbEquipItemNum = 1
                      }
                    }
                  }
                }
              }
            }
          },
          {
            node = "BTNodeSequence",
            children = {
              {
                node = "BTNTaskFollow",
                param = {
                  bbkey_followobj = target_name,
                  speed = 1.3,
                  minDistance = 2.5
                }
              },
              {
                node = "BTNodeTaskLua",
                param = {
                  script = "BTTask_TurnToTarget",
                  subparam = {bbTargetKey = target_name}
                }
              },
              {
                node = "BTNTaskAttack",
                param = {bbkey_attackobj = target_name, keeptick = 10}
              }
            }
          }
        }
      },
      {
        node = "BTNodeSequence",
        children = {
          bt_check_is_remote_profession,
          bt_check_remote_weapon,
          {
            node = "BTNTaskRangeAttack",
            param = {
              bbkey_attackobj = target_name,
              bbkey_attackrange = AIFunctionDefsGetDefByKey("longRangeAttackSearch"),
              min_attack_time = 1,
              max_attack_time = 5,
              power = 1,
              count = 1
            }
          }
        }
      }
    }
  }
  return bt_fire_battle_target
end

local function clearEnemyFunc(name)
  local t = {
    node = "BTNodeSequence",
    children = {
      {
        node = "BTNodeFail",
        children = {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonSetValue",
            subparam = {
              valueType = AIFunctionDefsGetDefByKey("valueType").value,
              key = name,
              value = {actor = 0}
            }
          }
        }
      },
      {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_commonSetValue",
          subparam = {
            valueType = AIFunctionDefsGetDefByKey("valueType").loopAction,
            extraValue = {ACTOR_ANIM_FLAG_SHOOT, false},
            value = false
          }
        }
      }
    }
  }
  return t
end

local bt_fire_battle_valid_attack_behurt = enemyValidFunc("bbKeyBeHurtTargetObjId")
local bt_fire_battle_attack_behurt = fireFunc("bbKeyBeHurtTargetObjId")
local bt_fire_battle_clear_attack_behurt = clearEnemyFunc("bbKeyBeHurtTargetObjId")
local bt_fire_battle_valid_attack_enemy = enemyValidFunc("enemy_id")
local bt_fire_battle_attack_enemy = fireFunc("enemy_id")
local bt_fire_battle_clear_attack_enemy = clearEnemyFunc("enemy_id")
local bt_fire_battle_attack_target = fireFunc("bbKeyAttackTargetObjId")
local bt_fire_acttack_unfriendly_player = {
  node = "BTNodeBranch",
  children = {
    bt_fire_battle_valid_attack_behurt,
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNTaskFollow",
          param = {
            bbkey_followobj = "bbKeyBeHurtTargetObjId",
            speed = 1.3,
            minDistance = 2.5
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_TurnToTarget",
            subparam = {
              bbTargetKey = "bbKeyBeHurtTargetObjId"
            }
          }
        },
        {
          node = "BTNTaskAttack",
          param = {
            bbkey_attackobj = "bbKeyBeHurtTargetObjId",
            keeptick = 10
          }
        }
      }
    },
    bt_fire_battle_clear_attack_behurt
  }
}
local bt_escape = {
  node = "BTNodeCondition",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_checkEscape",
        subparam = {
          range = 12,
          bossRange = 32,
          bbKeyTargetPos = "bbKeyEscapeTargetPos"
        }
      }
    },
    {
      node = "BTNodeSimpleParallel",
      children = {
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").loopAction,
                  extraValue = {ACTOR_ANIM_FLAG_FLEE, true},
                  value = true
                }
              }
            },
            bt_moveto_bbKeyEscapeTargetPos,
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").loopAction,
                  extraValue = {ACTOR_ANIM_FLAG_FLEE, true},
                  value = false
                }
              }
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonPlayAction",
            subparam = {
              animID = 200104,
              soundName = "bb_escapeSoundName",
              effectID = "",
              duration = 5
            }
          }
        }
      }
    }
  }
}
local bt_general_villager = {
  node = "BTNodeSelector",
  children = {bt_escape, bt_fire_acttack_unfriendly_player}
}
local bt_fire = {
  node = "BTNodeBranch",
  param = {tip = "bt_fire"},
  children = {
    bt_fire_battle_is_guard,
    {
      node = "BTNodeSelector",
      param = {tip = "bt_fire1"},
      children = {
        {
          node = "BTNodeBranch",
          children = {
            bt_fire_battle_valid_attack_behurt,
            bt_fire_battle_attack_behurt,
            bt_fire_battle_clear_attack_behurt
          }
        },
        {
          node = "BTNodeBranch",
          param = {tip = "bt_fire2"},
          children = {
            bt_fire_battle_valid_attack_enemy,
            bt_fire_battle_attack_enemy,
            bt_fire_battle_clear_attack_enemy
          }
        },
        {
          node = "BTNodeSequence",
          param = {tip = "bt_fire3"},
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_checkAttack",
                subparam = {
                  range = 16,
                  bbKeyTargetPos = "bbKeyAttackTargetPos",
                  bbKeyTargetObjId = "bbKeyAttackTargetObjId"
                }
              }
            },
            bt_fire_battle_attack_target
          }
        }
      }
    },
    bt_general_villager
  }
}
local bt_need_Tamed_Eat_BagHaveFood = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        desc = "\229\136\164\230\150\173\239\188\154\232\131\140\229\140\133\229\134\133\230\156\137\233\163\159\231\137\169",
        subparam = {
          judgeType = 12,
          compareValue = 0,
          compareType = 3,
          extraValue = {1, true}
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_putFoodInHand",
        desc = "\230\138\138\233\163\159\231\137\169\230\148\190\229\156\168\230\137\139\228\184\138",
        subparam = {bbFoodId = ""}
      }
    },
    {
      node = "BTNodeWait",
      param = {wait = 1}
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").loopAction,
          extraValue = {ACTOR_ANIM_FLAG_EAT, true},
          value = true
        }
      }
    },
    {
      node = "BTNodeWait",
      param = {wait = 5}
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_EatHandFood",
        desc = "\229\144\131\230\137\139\228\184\138\231\154\132\233\163\159\231\137\169"
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").loopAction,
          extraValue = {ACTOR_ANIM_FLAG_EAT, true},
          value = false
        }
      }
    }
  }
}
local bt_need_Tamed_Eat_BagHaveNotFood = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        desc = "\229\136\164\230\150\173\239\188\154\232\131\140\229\140\133\228\184\173\230\178\161\230\156\137\233\163\159\231\137\169",
        subparam = {
          judgeType = 12,
          compareValue = 0,
          compareType = 2,
          extraValue = {1, true}
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FindPosByNeedType",
        desc = "\232\142\183\229\143\150\233\156\128\230\177\130\231\174\177\229\173\144\228\189\141\231\189\174 ",
        subparam = {
          searchType = 2,
          equipslot = 0,
          bbkey_itemid = "finditem",
          bbkey_targetpos = "BTTask_FindStoragePos"
        }
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "BTTask_FindStoragePos",
        minDistance = 1,
        speed = 1,
        CollideHorizontallyStop = false
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_TakeItemToPack",
        desc = "\228\187\142\231\174\177\229\173\144\228\184\173\229\143\150\229\135\186\228\184\128\229\174\154\230\149\176\233\135\143\231\154\132\233\129\147\229\133\183",
        subparam = {
          bbkey_one_takeid = "finditem",
          bbkey_one_takenum = 2,
          bbkey_in_boxpos = "BTTask_FindStoragePos"
        }
      }
    }
  }
}
local bt_need_Tamed_Hungry_Ask = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonFindTargetPos",
        desc = "\233\128\154\231\148\168\229\175\187\230\137\190\231\155\174\230\160\135\228\189\141\231\189\174\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\229\175\187\230\137\190\231\155\174\230\160\135\228\189\141\231\189\174\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
        subparam = {
          range = 16,
          targetType = 3,
          bbKeyTargetPos = "bbkey_targetpos",
          bbKeyTargetObjId = "bbKeyTargetObjId"
        }
      }
    },
    {
      node = "BTNTaskFollow",
      param = {
        bbkey_followobj = "bbKeyTargetObjId",
        speed = 1.3,
        minDistance = 5
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        desc = "\233\128\154\231\148\168\230\146\173\230\148\190\229\138\168\228\189\156\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\230\146\173\230\148\190\229\138\168\228\189\156\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
        subparam = {
          soundName = "hungry.ogg",
          effectID = "",
          tipsType = "",
          tipsBgName = "",
          tipsContentName = "bb_tamedFoodId"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").loopAction,
          extraValue = {ACTOR_ANIM_FLAG_STAND_BY_HUNGER, true},
          value = true
        }
      }
    },
    {
      node = "BTNodeWait",
      param = {wait = 5}
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").loopAction,
          extraValue = {ACTOR_ANIM_FLAG_STAND_BY_HUNGER, true},
          value = false
        }
      }
    }
  }
}
local bt_need_Tamed_Hungry_Pickup = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FindDropFoodPos",
        desc = "\230\144\156\229\175\187\232\140\131\229\155\180\229\134\133\230\142\137\232\144\189\233\163\159\231\137\169\231\154\132\228\189\141\231\189\174",
        subparam = {
          bbTargetIdKey = "find_food_targetid",
          bbPosKey = "find_food_pos"
        }
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "find_food_pos",
        speed = 1
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_Pick",
        desc = "\230\141\161\232\181\183\230\142\137\232\144\189\231\137\169\229\136\176\232\131\140\229\140\133",
        subparam = {
          dropItemId = "find_food_targetid"
        }
      }
    }
  }
}
local find_food = {
  node = "BTNodeSimpleParallel",
  children = {
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonSetValue",
            subparam = {
              valueType = AIFunctionDefsGetDefByKey("valueType").value,
              key = "finditem_itemids",
              value = GetInst("AIFunctionDefs"):GetToolCfg(6)
            }
          }
        },
        bt_node_find_item
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeSuccess",
          children = {
            node = "BTNodeTaskLua",
            param = {
              script = "BTTask_commonPlayAction",
              subparam = {
                tipsItemId = "bb_tamedFoodId",
                duration = 3
              }
            }
          }
        }
      }
    }
  }
}
local bt_need_eat = {
  node = "BTNodeSelector",
  param = {tip = "need eat"},
  children = {
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              curValue = "isEating",
              compareValue = 1
            }
          }
        },
        {
          node = "BTNodeSelector",
          children = {
            {
              node = "BTNodeSequence",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonJudge",
                    subparam = {
                      judgeType = AIFunctionDefsGetDefByKey("judgeType").fullUp,
                      compareValue = 60,
                      compareType = AIFunctionDefsGetDefByKey("compareType").moreEqual
                    }
                  }
                },
                {
                  node = "BTNodeSuccess",
                  children = {
                    node = "BTNodeTaskLua",
                    param = {
                      script = "BTTask_commonSetValue",
                      subparam = {
                        valueType = AIFunctionDefsGetDefByKey("valueType").value,
                        key = "isEating",
                        value = 0
                      }
                    }
                  }
                }
              }
            },
            bt_need_Tamed_Eat_BagHaveFood,
            {
              node = "BTNodeSimpleParallel",
              children = {
                {
                  node = "BTNodeSelector",
                  children = {
                    find_food,
                    {
                      node = "BTNodeSequence",
                      children = {
                        {
                          node = "BTNodeTaskLua",
                          param = {
                            script = "BTTask_commonJudge",
                            subparam = {
                              judgeType = AIFunctionDefsGetDefByKey("judgeType").huggerStatus,
                              compareType = AIFunctionDefsGetDefByKey("compareType").more,
                              compareValue = 0
                            }
                          }
                        },
                        {
                          node = "BTNodeSelector",
                          children = {
                            bt_need_Tamed_Hungry_Pickup,
                            {
                              node = "BTNodeSequence",
                              children = {
                                {
                                  node = "BTNodeTaskLua",
                                  param = {
                                    script = "BTTask_commonJudge",
                                    subparam = {
                                      judgeType = AIFunctionDefsGetDefByKey("judgeType").huggerStatus,
                                      compareType = AIFunctionDefsGetDefByKey("compareType").moreEqual,
                                      compareValue = 3
                                    }
                                  }
                                },
                                {
                                  node = "BTNodeSelector",
                                  children = {
                                    bt_need_Tamed_Hungry_Ask,
                                    {
                                      node = "BTNodeFail",
                                      children = {
                                        node = "BTNodeTaskLua",
                                        param = {
                                          script = "BTTask_commonPlayAction",
                                          subparam = {
                                            animID = 100164,
                                            soundName = "hungry.ogg",
                                            effectID = "mob_3200_hungery",
                                            duration = 5
                                          }
                                        }
                                      }
                                    }
                                  }
                                }
                              }
                            }
                          }
                        }
                      }
                    },
                    bt_action_idle_stroll
                  }
                },
                {
                  node = "BTNodeSequence",
                  children = {
                    {
                      node = "BTNodeSuccess",
                      children = {
                        node = "BTNodeTaskLua",
                        param = {
                          script = "BTTask_commonPlayAction",
                          subparam = {
                            tipsItemId = "bb_tamedFoodId",
                            duration = 3
                          }
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_AskHelperForNeed",
                        desc = "\229\144\145\229\184\174\230\137\139\231\148\179\232\175\183\233\156\128\230\177\130",
                        subparam = {needType = 6}
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").fullUp,
              compareType = AIFunctionDefsGetDefByKey("compareType").lessEqual,
              compareValue = 10
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonSetValue",
            subparam = {
              valueType = AIFunctionDefsGetDefByKey("valueType").value,
              key = "isEating",
              value = 1
            }
          }
        }
      }
    },
    {
      node = "BTNodeFail",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_commonSetValue",
          subparam = {
            valueType = AIFunctionDefsGetDefByKey("valueType").value,
            key = "isEating",
            value = 0
          }
        }
      }
    }
  }
}
local bt_action_sleep = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeSelector",
      children = {
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_getBedPos",
                subparam = {bb_bedpos = "bedpos"}
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonJudge",
                subparam = {
                  judgeType = AIFunctionDefsGetDefByKey("judgeType").isBindWithBedPoint,
                  compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                  compareValue = 1,
                  extraValue = "bedpos"
                }
              }
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_FindPosByNeedType",
            subparam = {
              searchType = 3,
              equipslot = 0,
              bempty = true,
              bbkey_targetpos = "bedpos"
            }
          }
        }
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "bedpos",
        speed = 1,
        minDistance = 0,
        avoidWater = true
      }
    },
    {
      node = "BTNodeSelector",
      children = {
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonJudge",
                subparam = {
                  judgeType = AIFunctionDefsGetDefByKey("judgeType").isBindWithBedPoint,
                  compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                  compareValue = 1,
                  extraValue = "bedpos"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonJudge",
                subparam = {
                  judgeType = AIFunctionDefsGetDefByKey("judgeType").isBlockOccupyed,
                  compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                  compareValue = 0,
                  extraValue = "bedpos"
                }
              }
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isBedBindWithOthers,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 0,
              extraValue = "bedpos"
            }
          }
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_sleepOnAndBindBed",
        subparam = {bb_bedpos = "bedpos"}
      }
    }
  }
}
local bt_action_stayingUpLate = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeSelector",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_PEventPlayAction",
            subparam = {
              flag = true,
              type = 2,
              duration = 3
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_PEventPlayAction",
            subparam = {
              flag = true,
              type = 3,
              duration = 3
            }
          }
        },
        bt_worship,
        bt_action_idle_stroll
      }
    }
  }
}
local bt_action_wakeup = {
  node = "BTNodeCondition",
  param = {
    tip = "bt_action_wakeup"
  },
  children = {
    {
      node = "BTNodeSelector",
      children = {
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_getBedPos",
                subparam = {bb_bedpos = "bedpos"}
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonJudge",
                subparam = {
                  judgeType = AIFunctionDefsGetDefByKey("judgeType").isBindWithBedPoint,
                  compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                  compareValue = 0,
                  extraValue = "bedpos"
                }
              }
            }
          }
        },
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_isReachTime",
                subparam = {
                  timeType = AIFunctionDefsGetDefByKey("timeType").wakeUp
                }
              }
            }
          }
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_wakeup"
      }
    }
  }
}
local bt_need_sleep = {
  node = "BTNodeSelector",
  param = {tip = "sleep"},
  children = {
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_isReachTime",
            subparam = {
              timeType = AIFunctionDefsGetDefByKey("timeType").stayUpLate
            }
          }
        },
        bt_action_stayingUpLate
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_isReachTime",
            subparam = {
              timeType = AIFunctionDefsGetDefByKey("timeType").sleep
            }
          }
        },
        {
          node = "BTNodeSimpleParallel",
          children = {
            {
              node = "BTNodeSelector",
              children = {
                bt_action_sleep,
                bt_action_idle_stroll,
                {
                  node = "BTNodeWait",
                  param = {wait = 1}
                }
              }
            },
            {
              node = "BTNodeSelector",
              children = {
                {
                  node = "BTNodeCondition",
                  children = {
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_commonJudge",
                        subparam = {
                          judgeType = AIFunctionDefsGetDefByKey("judgeType").stayBiome,
                          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                          compareValue = 2
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_commonPlayAction",
                        subparam = {tipsItemId = 484, duration = 3}
                      }
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonPlayAction",
                    subparam = {tipsItemId = 828, duration = 3}
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}

local function modelScaleFunc(scale)
  local t = {
    node = "BTNodeTaskLua",
    param = {
      tip = "cd current tick",
      script = "BTTask_commonSetValue",
      subparam = {
        valueType = AIFunctionDefsGetDefByKey("valueType").modelScale,
        value = scale
      }
    }
  }
  return t
end

local bt_model_scale1 = modelScaleFunc(1)
local bt_model_scale2 = modelScaleFunc(1.1)
local bbkeyEnableWorship = "bbkeyEnableWorship"
local bt_worship_is_vaild = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").bufferDuration,
          compareType = AIFunctionDefsGetDefByKey("compareType").more,
          compareValue = 1200
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_speedRatio",
        desc = "",
        subparam = {
          bbkeySpeedRatio = "bbkeySpeedRatio",
          value = 1
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = bbkeyEnableWorship,
          value = 0
        }
      }
    },
    bt_model_scale1,
    {node = "BTNodeFail"}
  }
}
local bt_worship_exit = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_speedRatio",
        desc = "",
        subparam = {
          bbkeySpeedRatio = "bbkeySpeedRatio",
          value = 1
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        tip = "cd current tick",
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").saveCdTick,
          value = true
        }
      }
    },
    bt_model_scale1,
    {node = "BTNodeFail"}
  }
}
local bt_worship_work = {
  node = "BTNodeBranch",
  param = {
    tip = "bt_worship_work"
  },
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").isHaveWorshipBlock,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 1
        }
      }
    },
    bt_worship_is_vaild,
    bt_worship_exit
  }
}
local bt_worship_ani = {
  node = "BTNodeSelector",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_PEventPlayAction",
        subparam = {
          flag2 = true,
          type = 6,
          duration = 3
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_PEventPlayAction",
        subparam = {
          flag2 = true,
          type = 7,
          duration = 3
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_PEventPlayAction",
        subparam = {
          flag2 = false,
          type = 8,
          duration = 3
        }
      }
    }
  }
}
local bt_worship_to_activation = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").isHaveWorshipBlock,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 1
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").cdDuration,
          compareType = AIFunctionDefsGetDefByKey("compareType").more,
          compareValue = 3600
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonFindTargetPos",
        desc = "\233\128\154\231\148\168\229\175\187\230\137\190\231\155\174\230\160\135\228\189\141\231\189\174\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\229\175\187\230\137\190\231\155\174\230\160\135\228\189\141\231\189\174\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
        subparam = {
          range = 15,
          targetType = 3,
          bbKeyTargetPos = "bbkey_targetpos",
          bbKeyTargetObjId = "bbKeyTargetObjId"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_speedRatio",
        desc = "",
        subparam = {
          bbkeySpeedRatio = "bbkeySpeedRatio",
          value = 2
        }
      }
    },
    {
      node = "BTNTaskFollow",
      param = {
        bbkey_followobj = "bbKeyTargetObjId",
        speed = 1.3,
        bbkey_speed_ratio = "bbkeySpeedRatio",
        minDistance = 3
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_TurnToTarget",
        subparam = {
          bbTargetKey = "bbKeyTargetObjId"
        }
      }
    },
    bt_worship_ani,
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = bbkeyEnableWorship,
          value = 1
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        tip = "cd current tick",
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").saveCdTick,
          value = true
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        tip = "cd current tick",
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").saveBufferTick,
          value = true
        }
      }
    },
    bt_model_scale2,
    {node = "BTNodeFail"}
  }
}
local bt_worship = {
  node = "BTNodeBranch",
  param = {tip = "bt_worship"},
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 1,
          curValue = bbkeyEnableWorship
        }
      }
    },
    bt_worship_work,
    bt_worship_to_activation
  }
}
local bt_warn = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 1,
          curValue = "bbkeyWarnThief"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = "bbkeyWarnThief",
          value = 0
        }
      }
    },
    {
      node = "BTNTaskFollow",
      param = {
        bbkey_followobj = "bbKeyTargetObjId",
        speed = 1.3,
        bbkey_speed_ratio = "bbkeySpeedRatio",
        minDistance = 2
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_TurnToTarget",
        subparam = {
          bbTargetKey = "bbKeyTargetObjId"
        }
      }
    },
    {
      node = "BTNodeWait",
      param = {wait = 10}
    }
  }
}
local bt_temperature_cold = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").isIceVillage,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 0
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").temperature,
          compareType = AIFunctionDefsGetDefByKey("compareType").lessEqual,
          compareValue = -3
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").equipItemId,
          compareType = AIFunctionDefsGetDefByKey("compareType").notequal,
          compareValue = 12313
        }
      }
    },
    {
      node = "BTNodeSimpleParallel",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonPlayAction",
            subparam = {tipsItemId = 12313, duration = 3}
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_PEventPlayAction",
            subparam = {
              flag = false,
              type = 9,
              duration = 3
            }
          }
        }
      }
    }
  }
}
local bt_need = {
  node = "BTNodeSelector",
  param = {tip = "need"},
  children = {bt_need_sleep, bt_need_eat}
}
local bt_need_guard_player = {
  node = "BTNodeBranch",
  param = {
    tip = "need_guard_player"
  },
  children = {
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isGuardForPlayer,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonPlayAction",
            subparam = {tipsItemId2 = 12711}
          }
        }
      }
    },
    bt_need_eat,
    bt_need
  }
}
local bt_interact_look_node = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
          curValue = "greeted_act_id",
          compareType = AIFunctionDefsGetDefByKey("compareType").more,
          compareValue = 0
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_TurnToTarget",
        subparam = {
          bbTargetKey = "greeted_obj_id"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        subparam = {
          animID = "greeted_act_id"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = "greeted_act_id",
          value = 0
        }
      }
    }
  }
}
local bt_action_idle_goHome = {
  node = "BTNodeSelector",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").isInRange,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 1,
          extraValue = AIFunctionDefsGetDefByKey("rangeType").village
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_getVillagePos",
            subparam = {bb_villagepos = "villagepos"}
          }
        },
        {
          node = "BTNTaskMoveTo",
          param = {
            bbkey_targetpos = "villagepos",
            minDistance = AIFunctionDefsGetDefByKey("villageRange") - 5,
            speed = 1
          }
        }
      }
    }
  }
}
local bt_action_idle_need = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").demand,
          compareType = AIFunctionDefsGetDefByKey("compareType").more,
          compareValue = 0
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").demand,
          compareType = AIFunctionDefsGetDefByKey("compareType").less,
          compareValue = 4
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getOwnerInfo",
        subparam = {bbKey_ownerPos = "OwnerPos", bbKey_ownerID = "OwnerID"}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").targetDis,
          compareType = AIFunctionDefsGetDefByKey("compareType").less,
          compareValue = 400,
          extraValue = "OwnerPos"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_TurnToTarget",
        subparam = {bbTargetKey = "OwnerID"}
      }
    },
    {
      node = "BTNodeSelector",
      children = {
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonJudge",
                subparam = {
                  judgeType = AIFunctionDefsGetDefByKey("judgeType").demand,
                  compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                  compareValue = 3
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                subparam = {
                  animID = 200206,
                  soundName = "need",
                  tipsType = 1,
                  tipsBgName = "mob_3200_bubble_do",
                  tipsItemId = 11056,
                  duration = 3
                }
              }
            }
          }
        },
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonJudge",
                subparam = {
                  judgeType = AIFunctionDefsGetDefByKey("judgeType").demand,
                  compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                  compareValue = 1
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                subparam = {
                  animID = 200206,
                  soundName = "need",
                  tipsType = 1,
                  tipsBgName = "mob_3200_bubble_do",
                  tipsItemId = 12851,
                  duration = 3
                }
              }
            }
          }
        },
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonJudge",
                subparam = {
                  judgeType = AIFunctionDefsGetDefByKey("judgeType").demand,
                  compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                  compareValue = 2
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                subparam = {
                  animID = 200206,
                  soundName = "need",
                  tipsType = 1,
                  tipsBgName = "mob_3200_bubble_do",
                  tipsItemId = 12851,
                  duration = 3
                }
              }
            }
          }
        }
      }
    }
  }
}
local bt_action_idle = {
  node = "BTNodeSequence",
  children = {
    bt_action_idle_goHome,
    {
      node = "BTNodeRandom",
      children = {
        bt_action_idle_Leisure,
        bt_action_idle_lookAround,
        bt_action_idle_stroll,
        bt_action_idle_sitWander,
        bt_action_idle_dance,
        bt_action_idle_sing,
        bt_action_idle_need
      }
    }
  }
}
local bt_action_idle_lazy = {
  node = "BTNodeSequence",
  param = {tip = "lazy"},
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").randomValue,
          compareType = AIFunctionDefsGetDefByKey("compareType").lessEqual,
          compareValue = 3,
          extraValue = 1000
        }
      }
    },
    bt_action_idle
  }
}
local bt_action_idle_stroll_for_guard_around_player = {
  node = "BTNodeSequence",
  param = {
    tip = "guard_around_player"
  },
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getWorkPos",
        subparam = {
          bb_workpos = "find_bind_workPoint"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").isBindWithWorkPoint,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 1,
          extraValue = "find_bind_workPoint"
        }
      }
    },
    {
      node = "BTNodeSelector",
      children = {
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_getRandStollPos",
                subparam = {
                  bb_stollpos = "stollPos",
                  bigCenterPos = "find_bind_workPoint",
                  bigRange = {
                    x = AIFunctionDefsGetDefByKey("guardStrollPlayerAroundRange"),
                    y = AIFunctionDefsGetDefByKey("guardStrollPlayerAroundRange"),
                    z = AIFunctionDefsGetDefByKey("guardStrollPlayerAroundRange")
                  }
                }
              }
            },
            bt_moveto_stoll_pos
          }
        }
      }
    }
  }
}
local bt_action_idle_stroll_for_guard = {
  node = "BTNodeSequence",
  param = {tip = "guard"},
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getVillagePos",
        subparam = {bb_villagepos = "villagepos"}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getWorkPos",
        subparam = {
          bb_workpos = "find_bind_workPoint"
        }
      }
    },
    {
      node = "BTNodeBranch",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isBindWithWorkPoint,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1,
              extraValue = "find_bind_workPoint"
            }
          }
        },
        {
          node = "BTNodeSelector",
          children = {
            {
              node = "BTNodeCondition",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonJudge",
                    subparam = {
                      judgeType = AIFunctionDefsGetDefByKey("judgeType").isInRange,
                      compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                      compareValue = 0,
                      extraValue = AIFunctionDefsGetDefByKey("rangeType").work
                    }
                  }
                },
                {
                  node = "BTNTaskMoveTo",
                  param = {
                    bbkey_targetpos = "find_bind_workPoint",
                    speed = 1,
                    minDistance = 2,
                    avoidWater = true
                  }
                }
              }
            },
            {
              node = "BTNodeSequence",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_getRandStollPos",
                    subparam = {
                      bb_stollpos = "stollPos",
                      bigCenterPos = "find_bind_workPoint",
                      bigRange = {
                        x = AIFunctionDefsGetDefByKey("guardStrollRange"),
                        y = AIFunctionDefsGetDefByKey("guardStrollRange"),
                        z = AIFunctionDefsGetDefByKey("guardStrollRange")
                      }
                    }
                  }
                },
                bt_moveto_stoll_pos
              }
            }
          }
        },
        {
          node = "BTNodeSelector",
          children = {
            {
              node = "BTNodeCondition",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonJudge",
                    subparam = {
                      judgeType = AIFunctionDefsGetDefByKey("judgeType").isInRange,
                      compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                      compareValue = 0,
                      extraValue = AIFunctionDefsGetDefByKey("rangeType").village
                    }
                  }
                },
                {
                  node = "BTNTaskMoveTo",
                  param = {
                    bbkey_targetpos = "villagepos",
                    speed = 1,
                    minDistance = 2,
                    avoidWater = true
                  }
                }
              }
            },
            {
              node = "BTNodeSequence",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_getRandStollPos",
                    subparam = {
                      bb_stollpos = "stollPos",
                      bigCenterPos = "villagepos",
                      bigRange = {
                        x = AIFunctionDefsGetDefByKey("villageRange"),
                        y = AIFunctionDefsGetDefByKey("villageRange"),
                        z = AIFunctionDefsGetDefByKey("villageRange")
                      }
                    }
                  }
                },
                bt_moveto_stoll_pos
              }
            }
          }
        }
      }
    }
  }
}
local bt_transform_got_item = {
  node = "BTNodeSuccess",
  children = {
    node = "BTNodeSequence",
    children = {
      {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_commonJudge",
          subparam = {
            judgeType = AIFunctionDefsGetDefByKey("judgeType").professionType,
            compareType = AIFunctionDefsGetDefByKey("compareType").equal,
            compareValue = PROFESSION_WOODCUTTER
          }
        }
      },
      {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_transformItem",
          subparam = {
            srcItemId = "bb_gotItemid",
            srcItemNum = "bb_gotItemNum"
          }
        }
      }
    }
  }
}
local bt_work_Tamed_Pick_Work_Drop = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FindDropByList",
        desc = "\230\144\156\229\175\187\232\140\131\229\155\180\229\134\133\229\136\151\232\161\168\233\135\140\231\154\132\230\142\137\232\144\189\231\137\169\231\154\132\228\189\141\231\189\174",
        subparam = {
          listsKey = "toolsList",
          bbTargetIdKey = "find_drop_targetid",
          bbPosKey = "find_drop_pos"
        }
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "find_drop_pos",
        minDistance = 1,
        speed = 1,
        CollideHorizontallyStop = false
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_Pick",
        desc = "\230\141\161\232\181\183\230\142\137\232\144\189\231\137\169\229\136\176\232\131\140\229\140\133",
        subparam = {
          dropItemId = "find_drop_targetid",
          out_Itemid = "bb_gotItemid",
          out_Itemnum = "bb_gotItemNum"
        }
      }
    },
    bt_transform_got_item,
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        desc = "\233\128\154\231\148\168\230\146\173\230\148\190\229\138\168\228\189\156\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\230\146\173\230\148\190\229\138\168\228\189\156\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
        subparam = {animID = 100105, duration = 0.5}
      }
    }
  }
}
local bt_work_store_drop_totem = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonTips",
        subparam = {
          content = "\230\148\190\228\184\156\232\165\191-1-",
          contentType = 0,
          type = 1,
          targetUin = 0
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getVillagePos",
        desc = "\232\142\183\229\143\150\230\157\145\229\173\144\231\187\145\229\174\154\231\130\185\228\189\141\231\189\174",
        subparam = {bb_villagepos = "villagepos"}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonTips",
        subparam = {
          content = "\230\148\190\228\184\156\232\165\191-2-",
          contentType = 0,
          type = 1,
          targetUin = 0
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        desc = "\233\128\154\231\148\168\229\136\164\230\150\173\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\229\136\164\230\150\173\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
        subparam = {
          judgeType = 44,
          compareValue = 1,
          compareType = 2,
          extraValue = "villagepos"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonTips",
        subparam = {
          content = "\230\148\190\228\184\156\232\165\191-3-",
          contentType = 0,
          type = 1,
          targetUin = 0
        }
      }
    },
    {
      node = "BTNodeSimpleParallel",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_FindEmptyStoreByType",
            desc = "\229\175\187\230\137\190\230\159\144\228\184\170\229\175\187\232\140\131\229\155\180\229\134\133\231\169\186\231\174\177\229\173\144\231\154\132\228\189\141\231\189\174",
            subparam = {
              type = 1,
              range = 16,
              bbCenterpos = "villagepos",
              bbTargetpos = "bbkey_targetpos"
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonPlayAction",
            subparam = {tipsItemId = 801, duration = 3}
          }
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonTips",
        subparam = {
          content = "\230\148\190\228\184\156\232\165\191-4-",
          contentType = 0,
          type = 1,
          targetUin = 0
        }
      }
    },
    bt_moveto_bbkey_targetpos,
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonTips",
        subparam = {
          content = "\230\148\190\228\184\156\232\165\191-5-",
          contentType = 0,
          type = 1,
          targetUin = 0
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        desc = "\233\128\154\231\148\168\230\146\173\230\148\190\229\138\168\228\189\156\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\230\146\173\230\148\190\229\138\168\228\189\156\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
        subparam = {animID = 100105, duration = 1}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonTips",
        subparam = {
          content = "\230\148\190\228\184\156\232\165\191-6-",
          contentType = 0,
          type = 1,
          targetUin = 0
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_storeItemByList",
        desc = "\230\138\138\229\136\151\232\161\168\233\135\140\231\154\132\231\137\169\229\147\129\229\190\128\231\174\177\229\173\144\233\135\140\229\173\152\230\148\190",
        subparam = {
          in_TargetPos = "bbkey_targetpos",
          storeMode = 2
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonTips",
        subparam = {
          content = "\230\148\190\228\184\156\232\165\191-7-",
          contentType = 0,
          type = 1,
          targetUin = 0
        }
      }
    }
  }
}
local bt_work_store_drop_village = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getVillagePos",
        desc = "\232\142\183\229\143\150\230\157\145\229\173\144\231\187\145\229\174\154\231\130\185\228\189\141\231\189\174",
        subparam = {bb_villagepos = "villagepos"}
      }
    },
    {
      node = "BTNodeSuccess",
      children = {
        {
          node = "BTNodeLoop",
          param = {timeover = 30},
          desc = "\233\151\178\233\128\155\230\144\156\231\180\162\231\174\177\229\173\144",
          children = {
            {
              node = "BTNodeSequence",
              children = {
                {
                  node = "BTNodeInversion",
                  children = {
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_FindEmptyStoreByType",
                        desc = "\229\175\187\230\137\190\230\159\144\228\184\170\229\175\187\232\140\131\229\155\180\229\134\133\231\169\186\231\174\177\229\173\144\231\154\132\228\189\141\231\189\174",
                        subparam = {
                          type = 2,
                          range = 16,
                          bbTargetpos = "bbkey_targetpos"
                        }
                      }
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_getRandStollPos",
                    subparam = {
                      centerPos = "villagepos",
                      rangeWidth = 8,
                      rangeHeight = 8,
                      bb_stollpos = "stollPos"
                    }
                  }
                },
                {
                  node = "BTNodeSimpleParallel",
                  children = {
                    {
                      node = "BTNTaskMoveTo",
                      param = {
                        bbkey_targetpos = "stollPos",
                        minDistance = 2,
                        speed = 1,
                        CollideHorizontallyStop = false
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_commonPlayAction",
                        subparam = {tipsItemId = 801, duration = 3}
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    },
    bt_moveto_bbkey_targetpos,
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        desc = "\233\128\154\231\148\168\230\146\173\230\148\190\229\138\168\228\189\156\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\230\146\173\230\148\190\229\138\168\228\189\156\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
        subparam = {animID = 100105, duration = 1}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_storeItemByList",
        desc = "\230\138\138\229\136\151\232\161\168\233\135\140\231\154\132\231\137\169\229\147\129\229\190\128\231\174\177\229\173\144\233\135\140\229\173\152\230\148\190",
        subparam = {
          in_TargetPos = "bbkey_targetpos",
          storeMode = 2
        }
      }
    }
  }
}
local bt_work_Plant_Seed = {
  node = "BTNodeSequence",
  param = {tip = "plant seed"},
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getWorkPos",
        subparam = {
          bb_workpos = "bbPlantTreesWorkPos"
        }
      }
    },
    {
      node = "BTNTaskPlant",
      param = {
        block_pos_key = "bbPlantTreesWorkPos",
        speed = 1,
        dist = 1600,
        plant_type = 2
      }
    },
    {
      node = "BTNodeWait",
      param = {wait = 0.5}
    }
  }
}
local bt_work_Plant_Trees = {
  node = "BTNodeSequence",
  param = {
    tip = "plant trees"
  },
  children = {
    {
      node = "BTNodeSelector",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").handItemIsSapling,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_GetBagData",
            subparam = {typeId = 2}
          }
        }
      }
    },
    {
      node = "BTNodeSuccess",
      children = {
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonJudge",
                subparam = {
                  judgeType = AIFunctionDefsGetDefByKey("judgeType").handItemType,
                  compareType = AIFunctionDefsGetDefByKey("compareType").notequal,
                  compareValue = 2
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_PutHandItemInBags",
                subparam = {}
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_GetBagData",
                subparam = {
                  bbFirstItemId = "equipItemId",
                  typeId = 6
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_EquipWeapon",
                subparam = {
                  bbEquipItemId = "equipItemId",
                  bbEquipItemNum = 1
                }
              }
            }
          }
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getWorkPos",
        subparam = {
          bb_workpos = "bbPlantTreesWorkPos"
        }
      }
    },
    {
      node = "BTNTaskPlant",
      param = {
        block_pos_key = "bbPlantTreesWorkPos",
        speed = 1,
        dist = 1600,
        plant_type = 1,
        isauto_change_land = 1
      }
    },
    {
      node = "BTNodeWait",
      param = {wait = 0.5}
    }
  }
}
local bt_rehack_tree = {
  node = "BTNodeSelector",
  param = {tip = "rehack"},
  children = {
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1,
              curValue = "bbHackTreeIng"
            }
          }
        },
        {
          node = "BTNodeSelector",
          children = {
            {
              node = "BTNodeSequence",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_FindBlock",
                    subparam = {
                      findBlockType = AI_FIND_WOOD_AND_LEAVE,
                      findPositionType = 100,
                      custom_centerPos = "bbHackTreesWorkPos",
                      range = 5,
                      rangeY = 20,
                      result_blockpos = "bbHackTreeTargetPos"
                    }
                  }
                },
                {
                  node = "BTNTaskMoveTo",
                  param = {
                    bbkey_targetpos = "bbHackTreeTargetPos",
                    speed = 1,
                    minDistance = 4,
                    avoidWater = true
                  }
                },
                {
                  node = "BTNodeSuccess",
                  children = {
                    node = "BTNodeSequence",
                    children = {
                      {
                        node = "BTNodeTaskLua",
                        param = {
                          script = "BTTask_commonJudge",
                          subparam = {
                            judgeType = AIFunctionDefsGetDefByKey("judgeType").handItemType,
                            compareType = AIFunctionDefsGetDefByKey("compareType").notequal,
                            compareValue = 1
                          }
                        }
                      },
                      {
                        node = "BTNodeTaskLua",
                        param = {
                          script = "BTTask_PutHandItemInBags",
                          subparam = {}
                        }
                      },
                      {
                        node = "BTNodeTaskLua",
                        param = {
                          script = "BTTask_GetBagData",
                          subparam = {
                            bbFirstItemId = "equipItemId",
                            typeId = 5
                          }
                        }
                      },
                      {
                        node = "BTNodeTaskLua",
                        param = {
                          script = "BTTask_EquipWeapon",
                          subparam = {
                            bbEquipItemId = "equipItemId",
                            bbEquipItemNum = 1
                          }
                        }
                      }
                    }
                  }
                },
                {
                  node = "BTNTaskDigBlock",
                  param = {
                    block_pos_key = "bbHackTreeTargetPos",
                    speed = 1,
                    dist = 6400,
                    dig_dist = 2000
                  }
                },
                {
                  node = "BTNodeWait",
                  param = {wait = 0.5}
                }
              }
            },
            {
              node = "BTNodeFail",
              children = {bt_action_idle_stroll}
            }
          }
        }
      }
    },
    {
      node = "BTNodeFail",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_commonSetValue",
          subparam = {
            valueType = AIFunctionDefsGetDefByKey("valueType").value,
            key = "bbHackTreeIng",
            value = 0
          }
        }
      }
    }
  }
}
local bt_node_collide_crop = {
  node = "BTNodeSelector",
  param = {
    tip = "collide_crop"
  },
  children = {
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1,
              curValue = "bbHackTreeIng"
            }
          }
        },
        {
          node = "BTNodeSuccess",
          children = {
            node = "BTNodeSequence",
            children = {
              {
                node = "BTNodeTaskLua",
                param = {
                  script = "BTTask_commonJudge",
                  subparam = {
                    judgeType = AIFunctionDefsGetDefByKey("judgeType").handItemType,
                    compareType = AIFunctionDefsGetDefByKey("compareType").notequal,
                    compareValue = 3
                  }
                }
              },
              {
                node = "BTNodeTaskLua",
                param = {
                  script = "BTTask_PutHandItemInBags",
                  subparam = {}
                }
              },
              {
                node = "BTNodeTaskLua",
                param = {
                  script = "BTTask_GetBagData",
                  subparam = {
                    bbFirstItemId = "equipItemId",
                    typeId = 7
                  }
                }
              },
              {
                node = "BTNodeTaskLua",
                param = {
                  script = "BTTask_EquipWeapon",
                  subparam = {
                    bbEquipItemId = "equipItemId",
                    bbEquipItemNum = 1
                  }
                }
              }
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_getWorkPos",
            subparam = {
              bb_workpos = "bbHackTreesWorkPos"
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_FindBlock",
            subparam = {
              findBlockType = AI_FIND_CROP,
              findPositionType = 100,
              custom_centerPos = "bbHackTreesWorkPos",
              range = AIFunctionDefsGetDefByKey("workRange"),
              rangeY = 5,
              result_blockpos = "bbHackTreeTargetPos"
            }
          }
        },
        {
          node = "BTNTaskMoveTo",
          param = {
            bbkey_targetpos = "bbHackTreeTargetPos",
            speed = 1,
            minDistance = 1,
            avoidWater = true
          }
        },
        {
          node = "BTNTaskDigBlock",
          param = {
            block_pos_key = "bbHackTreeTargetPos",
            speed = 1,
            dist = 6400,
            dig_dist = 200
          }
        },
        {
          node = "BTNodeWait",
          param = {wait = 0.5}
        }
      }
    },
    {
      node = "BTNodeFail",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_commonSetValue",
          subparam = {
            valueType = AIFunctionDefsGetDefByKey("valueType").value,
            key = "bbHackTreeIng",
            value = 0
          }
        }
      }
    }
  }
}
local bt_work_fell_wood_1 = {
  node = "BTNodeSelector",
  children = {
    bt_work_Plant_Trees,
    {
      node = "BTNodeSequence",
      children = {bt_is_can_store_item, bt_node_store_item}
    },
    bt_work_Tamed_Pick_Work_Drop,
    {
      node = "BTNodeSelector",
      children = {
        bt_rehack_tree,
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FindBlock",
                subparam = {
                  findBlockType = AI_FIND_WOOD,
                  findPositionType = 2,
                  range = 5,
                  rangeY = 20,
                  result_blockpos = "bbHackTreesWorkPos"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "bbHackTreeIng",
                  value = 1
                }
              }
            }
          }
        },
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FindBlock",
                subparam = {
                  findBlockType = AI_FIND_WOOD,
                  findPositionType = 4,
                  range = AIFunctionDefsGetDefByKey("workRange"),
                  rangeY = 20,
                  result_blockpos = "bbHackTreesWorkPos"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "bbHackTreeIng",
                  value = 1
                }
              }
            }
          }
        }
      }
    }
  }
}
local bt_work_fell_wood_2 = {
  node = "BTNodeSelector",
  children = {
    bt_work_Plant_Trees,
    {
      node = "BTNodeSequence",
      children = {bt_is_can_store_item, bt_node_store_item}
    },
    bt_work_Tamed_Pick_Work_Drop,
    {
      node = "BTNodeSelector",
      children = {
        bt_rehack_tree,
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FindBlock",
                subparam = {
                  findBlockType = AI_FIND_WOOD,
                  findPositionType = 2,
                  range = 5,
                  rangeY = 20,
                  result_blockpos = "bbHackTreesWorkPos"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "bbHackTreeIng",
                  value = 1
                }
              }
            }
          }
        },
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FindBlock",
                subparam = {
                  findBlockType = AI_FIND_WOOD,
                  findPositionType = 3,
                  range = AIFunctionDefsGetDefByKey("villageRange"),
                  rangeY = 20,
                  result_blockpos = "bbHackTreesWorkPos"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "bbHackTreeIng",
                  value = 1
                }
              }
            }
          }
        }
      }
    }
  }
}
local bt_work_collide_crops_1 = {
  node = "BTNodeSelector",
  children = {
    bt_work_Plant_Seed,
    {
      node = "BTNodeCondition",
      children = {bt_is_can_store_item, bt_node_store_item}
    },
    bt_work_Tamed_Pick_Work_Drop,
    {
      node = "BTNodeSelector",
      children = {
        bt_node_collide_crop,
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FindBlock",
                subparam = {
                  findBlockType = AI_FIND_CROP,
                  findPositionType = 4,
                  range = AIFunctionDefsGetDefByKey("workRange"),
                  rangeY = 5,
                  result_blockpos = "bbHackTreesWorkPos"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "bbHackTreeIng",
                  value = 1
                }
              }
            }
          }
        }
      }
    }
  }
}
local bt_work_collide_crops_2 = {
  node = "BTNodeSelector",
  children = {
    bt_work_Plant_Seed,
    {
      node = "BTNodeCondition",
      children = {bt_is_can_store_item, bt_node_store_item}
    },
    bt_work_Tamed_Pick_Work_Drop,
    {
      node = "BTNodeSelector",
      children = {
        bt_node_collide_crop,
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FindBlock",
                subparam = {
                  findBlockType = AI_FIND_CROP,
                  findPositionType = 3,
                  range = AIFunctionDefsGetDefByKey("villageRange"),
                  rangeY = 5,
                  result_blockpos = "bbHackTreesWorkPos"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "bbHackTreeIng",
                  value = 1
                }
              }
            }
          }
        }
      }
    }
  }
}
local bt_architect = {
  node = "BTNodeSelector",
  param = {tip = "architect", nextstep = false},
  children = {
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1,
              curValue = "bbArchitectIng"
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonSetValue",
            subparam = {
              valueType = AIFunctionDefsGetDefByKey("valueType").value,
              key = "bbMoveHeightFlags",
              value = 0
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_getArchitectInfo",
            subparam = {
              bb_workpos = "find_bind_workPoint",
              block_pos_key = "bbArchitectPos",
              blockid = "architectId",
              blockdata = "architectData"
            }
          }
        },
        {
          node = "BTNodeSelector",
          param = {tip = "Selector1"},
          children = {
            {
              node = "BTNodeSequence",
              children = {
                {
                  node = "BTNodeSuccess",
                  children = {
                    node = "BTNTaskMoveTo",
                    param = {
                      bbkey_targetpos = "bbArchitectPos",
                      speed = 1,
                      minDistance = 2,
                      avoidWater = true,
                      bbkey_speed_ratio = "bbkeySpeedRatio"
                    }
                  }
                },
                {
                  node = "BTNodeSuccess",
                  children = {
                    node = "BTNodeSelector",
                    children = {
                      {
                        node = "BTNodeTaskLua",
                        param = {
                          script = "__USE_LOCAL_TABLE_",
                          __USE_LOCAL_TABLE_ = ll_BTTask_getDisPos,
                          subparam = {
                            blockdist = 300,
                            block_pos_key = "bbArchitectPos"
                          }
                        }
                      },
                      {
                        node = "BTNodeSimpleParallel",
                        children = {
                          {
                            node = "BTNodeTaskLua",
                            param = {
                              script = "BTTask_commonSetValue",
                              subparam = {
                                valueType = AIFunctionDefsGetDefByKey("valueType").value,
                                key = "bbMoveHeightFlags",
                                value = 1
                              }
                            }
                          },
                          {
                            node = "BTNodeTaskLua",
                            param = {
                              script = "BTTask_tryGetJumpPos",
                              subparam = {
                                block_pos_key = "bbArchitectPos",
                                bb_workpos = "find_bind_workPoint"
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                },
                {
                  node = "BTNodeSimpleParallel",
                  children = {
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_architectBluePrint",
                        subparam = {
                          blockid = "architectId",
                          blockdata = "architectData",
                          block_pos_key = "bbArchitectPos",
                          bp_dig_dist = 600
                        }
                      }
                    },
                    {
                      node = "BTNodeSimpleParallel",
                      children = {
                        {
                          node = "BTNodeTaskLua",
                          param = {
                            script = "BTTask_commonPlayAction",
                            subparam = {animID = 100105, duration = 1}
                          }
                        }
                      }
                    }
                  }
                },
                {
                  node = "BTNodeSuccess",
                  children = {
                    node = "BTNodeCondition",
                    children = {
                      {
                        node = "BTNodeTaskLua",
                        param = {
                          script = "BTTask_commonJudge",
                          subparam = {
                            judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
                            compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                            compareValue = 1,
                            curValue = "bbMoveHeightFlags"
                          }
                        }
                      },
                      {
                        node = "BTNodeTaskLua",
                        param = {
                          script = "BTTask_tryGetJumpPos",
                          subparam = {
                            block_pos_key = "bbArchitectPos",
                            bb_workpos = "find_bind_workPoint"
                          }
                        }
                      }
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_setArchitectState",
                    subparam = {
                      block_pos_key = "bbArchitectPos",
                      bb_workpos = "find_bind_workPoint",
                      state = 1
                    }
                  }
                },
                {
                  node = "BTNodeWait",
                  param = {wait = 0}
                }
              }
            },
            {
              node = "BTNodeFail",
              children = {
                node = "BTNodeSequence",
                children = {
                  {
                    node = "BTNodeTaskLua",
                    param = {
                      script = "BTTask_setArchitectState",
                      subparam = {
                        block_pos_key = "bbArchitectPos",
                        bb_workpos = "find_bind_workPoint",
                        state = 2
                      }
                    }
                  },
                  bt_action_idle_stroll
                }
              }
            }
          }
        }
      }
    },
    {
      node = "BTNodeFail",
      children = {
        node = "BTNodeSequence",
        children = {
          {
            node = "BTNodeTaskLua",
            param = {
              script = "BTTask_commonSetValue",
              subparam = {
                valueType = AIFunctionDefsGetDefByKey("valueType").value,
                key = "bbArchitectIng",
                value = 0
              }
            }
          },
          {
            node = "BTNodeSuccess",
            children = {
              node = "BTNodeCondition",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonJudge",
                    subparam = {
                      judgeType = AIFunctionDefsGetDefByKey("judgeType").handItem,
                      compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                      compareValue = "architectId"
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_removeItem",
                    subparam = {
                      bbEquipItemId = "architectId",
                      bbEquipItemNum = 1,
                      isequipweapon = true
                    }
                  }
                }
              }
            }
          },
          {
            node = "BTNodeTaskLua",
            param = {
              script = "BTTask_commonSetValue",
              subparam = {
                valueType = AIFunctionDefsGetDefByKey("valueType").value,
                key = "architectId",
                value = 0
              }
            }
          }
        }
      }
    }
  }
}
local bt_architect_point = {
  node = "BTNodeSelector",
  param = {tip = "gzd"},
  children = {
    bt_architect,
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            tip = "checkBlue",
            script = "BTTask_checkBluePrint",
            subparam = {
              bb_workpos = "find_bind_workPoint"
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            tip = "setIng",
            script = "BTTask_commonSetValue",
            subparam = {
              valueType = AIFunctionDefsGetDefByKey("valueType").value,
              key = "bbArchitectIng",
              value = 1
            }
          }
        }
      }
    }
  }
}
local bt_work_worker = {
  node = "BTNodeSequence",
  param = {
    tip = "wood cutter"
  },
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getWorkPos",
        subparam = {
          bb_workpos = "find_bind_workPoint"
        }
      }
    },
    {
      node = "BTNodeBranch",
      param = {
        tip = "worker_Branch1"
      },
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isBindWithWorkPoint,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1,
              extraValue = "find_bind_workPoint"
            }
          }
        },
        {
          node = "BTNodeSelector",
          param = {tip = "jrgzd", nextstep = false},
          children = {
            {
              node = "BTNodeCondition",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonJudge",
                    subparam = {
                      judgeType = AIFunctionDefsGetDefByKey("judgeType").isInRange,
                      compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                      compareValue = 0,
                      extraValue = AIFunctionDefsGetDefByKey("rangeType").bpWork
                    }
                  }
                },
                {
                  node = "BTNodeSequence",
                  children = {
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_commonSetValue",
                        subparam = {
                          valueType = AIFunctionDefsGetDefByKey("valueType").value,
                          key = "bbArchitectIng",
                          value = 0
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_commonSetValue",
                        subparam = {
                          valueType = AIFunctionDefsGetDefByKey("valueType").value,
                          key = "architectId",
                          value = 0
                        }
                      }
                    },
                    {
                      node = "BTNodeSelector",
                      children = {
                        {
                          node = "BTNTaskMoveTo",
                          param = {
                            bbkey_targetpos = "find_bind_workPoint",
                            speed = 1,
                            minDistance = 2,
                            avoidWater = true,
                            bbkey_speed_ratio = "bbkeySpeedRatio"
                          }
                        }
                      }
                    }
                  }
                }
              }
            },
            bt_architect_point,
            bt_action_idle_stroll
          }
        },
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeFail",
              children = {
                node = "BTNodeTaskLua",
                param = {
                  script = "BTTask_commonSetValue",
                  subparam = {
                    valueType = AIFunctionDefsGetDefByKey("valueType").value,
                    key = "bbArchitectIng",
                    value = 0
                  }
                }
              },
              {
                node = "BTNodeTaskLua",
                param = {
                  script = "BTTask_commonSetValue",
                  subparam = {
                    valueType = AIFunctionDefsGetDefByKey("valueType").value,
                    key = "architectId",
                    value = 0
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
local bt_dead = {
  node = "BTNodeSequence",
  param = {tip = "dead"},
  children = {
    {
      node = "BTNodeSelector",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            desc = "\233\128\154\231\148\168\229\136\164\230\150\173\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\229\136\164\230\150\173\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").huggerStatus,
              compareValue = 4,
              compareType = 5
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            desc = "\233\128\154\231\148\168\229\136\164\230\150\173\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\229\136\164\230\150\173\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").fatigueStatus,
              compareValue = 4,
              compareType = 5
            }
          }
        }
      }
    },
    {
      node = "BTNodeRandom",
      children = {
        bt_action_idle_Leisure,
        bt_action_idle_lookAround,
        bt_action_idle_stroll,
        bt_action_idle_sitWander,
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                desc = "\233\128\154\231\148\168\230\146\173\230\148\190\229\138\168\228\189\156\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\230\146\173\230\148\190\229\138\168\228\189\156\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
                subparam = {animID = 100124, duration = 1.5}
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                desc = "\233\128\154\231\148\168\232\174\190\231\189\174\229\128\188\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\232\174\190\231\189\174\229\128\188\230\147\141\228\189\156\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").isTraitor,
                  key = "",
                  value = true,
                  extraValue = ""
                }
              }
            }
          }
        }
      }
    }
  }
}
local bt_freezing = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").isFreezing,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 1
        }
      }
    }
  }
}
local bt_need_help_thaw_other_villager = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").isOtherFreezing,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 1
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonFindTargetPos",
        desc = "\233\128\154\231\148\168\229\175\187\230\137\190\231\155\174\230\160\135\228\189\141\231\189\174\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\229\175\187\230\137\190\231\155\174\230\160\135\228\189\141\231\189\174\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
        subparam = {
          range = 5,
          targetType = 3,
          bbKeyTargetPos = "bbkey_targetpos",
          bbKeyTargetObjId = "bbKeyTargetObjId"
        }
      }
    },
    {
      node = "BTNTaskFollow",
      param = {
        bbkey_followobj = "bbKeyTargetObjId",
        speed = 1.3,
        bbkey_speed_ratio = "bbkeySpeedRatio",
        minDistance = 3
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_TurnToTarget",
        subparam = {
          bbTargetKey = "bbKeyTargetObjId"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        subparam = {animID = 200212, duration = 1}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_DesertVillgerGossip",
        tip = "around_gossipState",
        subparam = {
          gossiptype = 888,
          duration = 1,
          ico = "particles/texture/jiedong",
          w = 128,
          h = 128
        }
      }
    }
  }
}
local bt_Interact_PlayAction = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        desc = "\229\136\164\230\150\173\233\187\145\230\157\191\227\128\144\233\129\147\229\133\183\228\186\164\228\186\146\227\128\145\231\138\182\230\128\129",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
          compareType = AIFunctionDefsGetDefByKey("compareType").more,
          compareValue = 0,
          curValue = "InteractEvent"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_TurnToTarget",
        subparam = {
          bbTargetKey = "greeted_obj_id"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_PEventPlayAction",
        subparam = {
          flag = false,
          type = "InteractEvent",
          duration = 2
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = "InteractEvent",
          value = 0
        }
      }
    }
  }
}
local bt_acton_Tamed_Check_Tool_AXE = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        desc = "\229\136\164\230\150\173\239\188\154\232\131\140\229\140\133\228\184\173\230\178\161\230\156\137\229\183\165\229\133\183",
        subparam = {
          judgeType = 12,
          compareValue = 0,
          compareType = 2,
          extraValue = {AI_FIND_AXE, true}
        }
      }
    },
    {
      node = "BTNodeSuccess",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_AskHelperForNeed",
          desc = "\229\144\145\229\184\174\230\137\139\231\148\179\232\175\183\233\156\128\230\177\130",
          subparam = {needType = 1}
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FindItemFromBox",
        subparam = {
          findItemType = AI_FIND_AXE,
          findCustomItems = "finditem_itemids",
          findPositionType = 2,
          range = 16,
          bbkey_out_boxpos = "finditem_out_boxpos",
          bbkey_out_iteminfo = "finditem_out_iteminfo"
        }
      }
    },
    bt_moveto_finditem_out_boxpos,
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_TakeItemToPack",
        subparam = {
          takeitemmode = 1,
          bbkey_in_boxpos = "finditem_out_boxpos",
          bbkey_multi_iteminfos = "finditem_out_iteminfo"
        }
      }
    }
  }
}
local bt_acton_Tamed_Check_Tool_SHOVEL = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        desc = "\229\136\164\230\150\173\239\188\154\232\131\140\229\140\133\228\184\173\230\178\161\230\156\137\229\183\165\229\133\183",
        subparam = {
          judgeType = 12,
          compareValue = 0,
          compareType = 2,
          extraValue = {AI_FIND_SHOVEL, true}
        }
      }
    },
    {
      node = "BTNodeSuccess",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_AskHelperForNeed",
          desc = "\229\144\145\229\184\174\230\137\139\231\148\179\232\175\183\233\156\128\230\177\130",
          subparam = {needType = 2}
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FindItemFromBox",
        subparam = {
          findItemType = AI_FIND_SHOVEL,
          findCustomItems = "finditem_itemids",
          findPositionType = 2,
          range = 16,
          bbkey_out_boxpos = "finditem_out_boxpos",
          bbkey_out_iteminfo = "finditem_out_iteminfo"
        }
      }
    },
    bt_moveto_finditem_out_boxpos,
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_TakeItemToPack",
        subparam = {
          takeitemmode = 1,
          bbkey_in_boxpos = "finditem_out_boxpos",
          bbkey_multi_iteminfos = "finditem_out_iteminfo"
        }
      }
    }
  }
}
local bt_acton_Tamed_Check_Tool_HOEL = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        desc = "\229\136\164\230\150\173\239\188\154\232\131\140\229\140\133\228\184\173\230\178\161\230\156\137\229\183\165\229\133\183",
        subparam = {
          judgeType = 12,
          compareValue = 0,
          compareType = 2,
          extraValue = {AI_FIND_HOEL, true}
        }
      }
    },
    {
      node = "BTNodeSuccess",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_AskHelperForNeed",
          desc = "\229\144\145\229\184\174\230\137\139\231\148\179\232\175\183\233\156\128\230\177\130",
          subparam = {needType = 3}
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FindItemFromBox",
        subparam = {
          findItemType = AI_FIND_HOEL,
          findCustomItems = "finditem_itemids",
          findPositionType = 2,
          range = 16,
          bbkey_out_boxpos = "finditem_out_boxpos",
          bbkey_out_iteminfo = "finditem_out_iteminfo"
        }
      }
    },
    bt_moveto_finditem_out_boxpos,
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_TakeItemToPack",
        subparam = {
          takeitemmode = 1,
          bbkey_in_boxpos = "finditem_out_boxpos",
          bbkey_multi_iteminfos = "finditem_out_iteminfo"
        }
      }
    }
  }
}
local bt_acton_Tamed_Check_Tool_MELEE_WEAPON = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        desc = "\229\136\164\230\150\173\239\188\154\232\131\140\229\140\133\228\184\173\230\178\161\230\156\137\229\183\165\229\133\183",
        subparam = {
          judgeType = 12,
          compareValue = 0,
          compareType = 2,
          extraValue = {AI_FIND_MELEE_WEAPON, true}
        }
      }
    },
    {
      node = "BTNodeSuccess",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_AskHelperForNeed",
          desc = "\229\144\145\229\184\174\230\137\139\231\148\179\232\175\183\233\156\128\230\177\130",
          subparam = {needType = 4}
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FindItemFromBox",
        subparam = {
          findItemType = AI_FIND_MELEE_WEAPON,
          findCustomItems = "finditem_itemids",
          findPositionType = 2,
          range = 16,
          bbkey_out_boxpos = "finditem_out_boxpos",
          bbkey_out_iteminfo = "finditem_out_iteminfo"
        }
      }
    },
    bt_moveto_finditem_out_boxpos,
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_TakeItemToPack",
        subparam = {
          takeitemmode = 1,
          bbkey_in_boxpos = "finditem_out_boxpos",
          bbkey_multi_iteminfos = "finditem_out_iteminfo"
        }
      }
    }
  }
}
local bt_acton_Tamed_Check_Tool_REMOTE_WEAPON = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        desc = "\229\136\164\230\150\173\239\188\154\232\131\140\229\140\133\228\184\173\230\178\161\230\156\137\229\183\165\229\133\183",
        subparam = {
          judgeType = 12,
          compareValue = 0,
          compareType = 2,
          extraValue = {AI_FIND_REMOTE_WEAPON, true}
        }
      }
    },
    {
      node = "BTNodeSuccess",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_AskHelperForNeed",
          desc = "\229\144\145\229\184\174\230\137\139\231\148\179\232\175\183\233\156\128\230\177\130",
          subparam = {needType = 5}
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FindItemFromBox",
        subparam = {
          findItemType = AI_FIND_REMOTE_WEAPON,
          findCustomItems = "finditem_itemids",
          findPositionType = 2,
          range = 16,
          bbkey_out_boxpos = "finditem_out_boxpos",
          bbkey_out_iteminfo = "finditem_out_iteminfo"
        }
      }
    },
    bt_moveto_finditem_out_boxpos,
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_TakeItemToPack",
        subparam = {
          takeitemmode = 1,
          bbkey_in_boxpos = "finditem_out_boxpos",
          bbkey_multi_iteminfos = "finditem_out_iteminfo"
        }
      }
    }
  }
}
local bt_work_woodCutter = {
  node = "BTNodeSequence",
  param = {
    tip = "wood cutter"
  },
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getVillagePos",
        subparam = {bb_villagepos = "villagepos"}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getWorkPos",
        subparam = {
          bb_workpos = "find_bind_workPoint"
        }
      }
    },
    {
      node = "BTNodeBranch",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isBindWithWorkPoint,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1,
              extraValue = "find_bind_workPoint"
            }
          }
        },
        {
          node = "BTNodeSelector",
          param = {
            tip = "wood cutter work pos"
          },
          children = {
            {
              node = "BTNodeCondition",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonJudge",
                    subparam = {
                      judgeType = AIFunctionDefsGetDefByKey("judgeType").isInRange,
                      compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                      compareValue = 0,
                      extraValue = AIFunctionDefsGetDefByKey("rangeType").work
                    }
                  }
                },
                {
                  node = "BTNodeSequence",
                  children = {
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_commonSetValue",
                        subparam = {
                          valueType = AIFunctionDefsGetDefByKey("valueType").value,
                          key = "bbHackTreeIng",
                          value = 0
                        }
                      }
                    },
                    {
                      node = "BTNTaskMoveTo",
                      param = {
                        bbkey_targetpos = "find_bind_workPoint",
                        speed = 1,
                        minDistance = 2,
                        avoidWater = true
                      }
                    }
                  }
                }
              }
            },
            bt_work_fell_wood_1,
            {
              node = "BTNodeRandom",
              children = {
                bt_action_idle_Leisure,
                bt_action_idle_lookAround,
                bt_action_idle_stroll,
                bt_action_idle_sitWander
              }
            }
          }
        },
        {
          node = "BTNodeSelector",
          children = {
            {
              node = "BTNodeCondition",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonJudge",
                    subparam = {
                      judgeType = AIFunctionDefsGetDefByKey("judgeType").isInRange,
                      compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                      compareValue = 0,
                      extraValue = AIFunctionDefsGetDefByKey("rangeType").village
                    }
                  }
                },
                {
                  node = "BTNTaskMoveTo",
                  param = {
                    bbkey_targetpos = "villagepos",
                    speed = 1,
                    minDistance = 2,
                    avoidWater = true
                  }
                }
              }
            },
            bt_work_fell_wood_2,
            {
              node = "BTNodeSequence",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_getRandStollPos",
                    subparam = {
                      centerPos = "villagepos",
                      rangeWidth = 32,
                      rangeHeight = 2,
                      bb_stollpos = "bbHackTreesWorkPos"
                    }
                  }
                },
                {
                  node = "BTNTaskMoveTo",
                  param = {
                    bbkey_targetpos = "bbHackTreesWorkPos",
                    minDistance = 1,
                    speed = 1,
                    minDistance = 2,
                    avoidWater = true
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
local bt_work_farmer = {
  node = "BTNodeSequence",
  param = {tip = "farmer"},
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getVillagePos",
        subparam = {bb_villagepos = "villagepos"}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getWorkPos",
        subparam = {
          bb_workpos = "bbHackTreesWorkPos"
        }
      }
    },
    {
      node = "BTNodeBranch",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isBindWithWorkPoint,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1,
              extraValue = "bbHackTreesWorkPos"
            }
          }
        },
        {
          node = "BTNodeSelector",
          children = {
            {
              node = "BTNodeCondition",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonJudge",
                    subparam = {
                      judgeType = AIFunctionDefsGetDefByKey("judgeType").isInRange,
                      compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                      compareValue = 0,
                      extraValue = AIFunctionDefsGetDefByKey("rangeType").work
                    }
                  }
                },
                {
                  node = "BTNodeSequence",
                  children = {
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_commonSetValue",
                        subparam = {
                          valueType = AIFunctionDefsGetDefByKey("valueType").value,
                          key = "bbHackTreeIng",
                          value = 0
                        }
                      }
                    },
                    {
                      node = "BTNTaskMoveTo",
                      param = {
                        bbkey_targetpos = "bbHackTreesWorkPos",
                        speed = 1,
                        minDistance = 2,
                        avoidWater = true
                      }
                    }
                  }
                }
              }
            },
            bt_work_collide_crops_1,
            {
              node = "BTNodeRandom",
              children = {
                bt_action_idle_Leisure,
                bt_action_idle_lookAround,
                bt_action_idle_stroll,
                bt_action_idle_sitWander
              }
            }
          }
        },
        {
          node = "BTNodeSelector",
          children = {
            {
              node = "BTNodeCondition",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonJudge",
                    subparam = {
                      judgeType = AIFunctionDefsGetDefByKey("judgeType").isInRange,
                      compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                      compareValue = 0,
                      extraValue = AIFunctionDefsGetDefByKey("rangeType").village
                    }
                  }
                },
                {
                  node = "BTNTaskMoveTo",
                  param = {
                    bbkey_targetpos = "villagepos",
                    speed = 1,
                    minDistance = 2,
                    avoidWater = true
                  }
                }
              }
            },
            bt_work_collide_crops_2,
            {
              node = "BTNodeSequence",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_getRandStollPos",
                    subparam = {
                      centerPos = "villagepos",
                      rangeWidth = 32,
                      rangeHeight = 2,
                      bb_stollpos = "bbHackTreesWorkPos"
                    }
                  }
                },
                {
                  node = "BTNTaskMoveTo",
                  param = {
                    bbkey_targetpos = "bbHackTreesWorkPos",
                    speed = 1,
                    minDistance = 2,
                    avoidWater = true
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
local bt_work_helper = {
  node = "BTNodeSelector",
  param = {tip = "helper"},
  children = {
    bt_node_craftItem_delivery,
    bt_node_craftItem,
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1,
              curValue = "craft_working"
            }
          }
        },
        {
          node = "BTNTaskFollow",
          param = {
            bbkey_followobj = "craft_guest_target",
            speed = 1.3,
            minDistance = 2.5
          }
        },
        bt_node_set_craftItem
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_FindWorkTarget",
            subparam = {
              bbkey_out_targetId = "craft_guest_target",
              bbkey_out_needType = "craft_need_type",
              bbkey_out_needItems = "craft_need_items"
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonSetValue",
            subparam = {
              valueType = AIFunctionDefsGetDefByKey("valueType").value,
              key = "craft_working",
              value = 1
            }
          }
        }
      }
    },
    bt_action_idle_stroll
  }
}
local bt_work_meleeGuard = bt_action_idle_stroll_for_guard
local bt_work_remoteGuard = bt_action_idle_stroll_for_guard
local bt_work_time = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_isReachTime",
        subparam = {
          timeType = AIFunctionDefsGetDefByKey("timeType").work
        }
      }
    }
  }
}
bt_remote_weapon = {
  node = "BTNodeCondition",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").bagItemCount,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 0,
          extraValue = {AI_FIND_REMOTE_WEAPON, true}
        }
      }
    },
    {
      node = "BTNodeSimpleParallel",
      children = {
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "finditem_itemids",
                  value = GetInst("AIFunctionDefs"):GetToolCfg(5)
                }
              }
            },
            bt_node_find_item
          }
        },
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeSuccess",
              children = {
                node = "BTNodeTaskLua",
                param = {
                  script = "BTTask_commonPlayAction",
                  subparam = {tipsItemId = 12050, duration = 3}
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_AskHelperForNeed",
                subparam = {needType = 5}
              }
            }
          }
        }
      }
    }
  }
}
local bt_work = {
  node = "BTNodeSelector",
  param = {tip = "work"},
  children = {
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").professionType,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = PROFESSION_WOODCUTTER
            }
          }
        },
        {
          node = "BTNodeBranch",
          children = {
            bt_work_time,
            {
              node = "BTNodeSelector",
              children = {
                {
                  node = "BTNodeCondition",
                  children = {
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_commonJudge",
                        subparam = {
                          judgeType = AIFunctionDefsGetDefByKey("judgeType").bagItemCount,
                          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                          compareValue = 0,
                          extraValue = {AI_FIND_AXE, true}
                        }
                      }
                    },
                    {
                      node = "BTNodeSimpleParallel",
                      children = {
                        {
                          node = "BTNodeSequence",
                          children = {
                            {
                              node = "BTNodeTaskLua",
                              param = {
                                script = "BTTask_commonSetValue",
                                subparam = {
                                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                                  key = "finditem_itemids",
                                  value = GetInst("AIFunctionDefs"):GetToolCfg(1)
                                }
                              }
                            },
                            bt_node_find_item
                          }
                        },
                        {
                          node = "BTNodeSequence",
                          children = {
                            {
                              node = "BTNodeSuccess",
                              children = {
                                node = "BTNodeTaskLua",
                                param = {
                                  script = "BTTask_commonPlayAction",
                                  subparam = {tipsItemId = 11002, duration = 3}
                                }
                              }
                            },
                            {
                              node = "BTNodeTaskLua",
                              param = {
                                script = "BTTask_AskHelperForNeed",
                                subparam = {needType = 1}
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                },
                {
                  node = "BTNodeCondition",
                  children = {
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_commonJudge",
                        desc = "\229\136\164\230\150\173\239\188\154\232\131\140\229\140\133\228\184\173\230\156\137\233\147\178\229\173\144\229\183\165\229\133\183",
                        subparam = {
                          judgeType = AIFunctionDefsGetDefByKey("judgeType").bagItemCount,
                          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                          compareValue = 0,
                          extraValue = {AI_FIND_SHOVEL, true}
                        }
                      }
                    },
                    {
                      node = "BTNodeSimpleParallel",
                      children = {
                        {
                          node = "BTNodeSequence",
                          children = {
                            {
                              node = "BTNodeTaskLua",
                              param = {
                                script = "BTTask_commonSetValue",
                                subparam = {
                                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                                  key = "finditem_itemids",
                                  value = GetInst("AIFunctionDefs"):GetToolCfg(2)
                                }
                              }
                            },
                            bt_node_find_item
                          }
                        },
                        {
                          node = "BTNodeSequence",
                          children = {
                            {
                              node = "BTNodeSuccess",
                              children = {
                                node = "BTNodeTaskLua",
                                param = {
                                  script = "BTTask_commonPlayAction",
                                  subparam = {tipsItemId = 11022, duration = 3}
                                }
                              }
                            },
                            {
                              node = "BTNodeTaskLua",
                              param = {
                                script = "BTTask_AskHelperForNeed",
                                subparam = {needType = 2}
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                },
                bt_work_woodCutter
              }
            },
            bt_action_idle
          }
        }
      }
    },
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").professionType,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = PROFESSION_FARMER
            }
          }
        },
        {
          node = "BTNodeBranch",
          children = {
            bt_work_time,
            {
              node = "BTNodeSelector",
              children = {
                {
                  node = "BTNodeCondition",
                  children = {
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_commonJudge",
                        subparam = {
                          judgeType = AIFunctionDefsGetDefByKey("judgeType").bagItemCount,
                          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                          compareValue = 0,
                          extraValue = {AI_FIND_HOEL, true}
                        }
                      }
                    },
                    {
                      node = "BTNodeSimpleParallel",
                      children = {
                        {
                          node = "BTNodeSequence",
                          children = {
                            {
                              node = "BTNodeTaskLua",
                              param = {
                                script = "BTTask_commonSetValue",
                                subparam = {
                                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                                  key = "finditem_itemids",
                                  value = GetInst("AIFunctionDefs"):GetToolCfg(3)
                                }
                              }
                            },
                            bt_node_find_item
                          }
                        },
                        {
                          node = "BTNodeSequence",
                          children = {
                            {
                              node = "BTNodeSuccess",
                              children = {
                                node = "BTNodeTaskLua",
                                param = {
                                  script = "BTTask_commonPlayAction",
                                  subparam = {tipsItemId = 11032, duration = 3}
                                }
                              }
                            },
                            {
                              node = "BTNodeTaskLua",
                              param = {
                                script = "BTTask_AskHelperForNeed",
                                subparam = {needType = 3}
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                },
                bt_work_farmer
              }
            },
            bt_action_idle
          }
        }
      }
    },
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").professionType,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = PROFESSION_HELPER
            }
          }
        },
        {
          node = "BTNodeBranch",
          children = {
            bt_work_time,
            bt_work_helper,
            bt_action_idle
          }
        }
      }
    },
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").professionType,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = PROFESSION_MELEE_GUARD
            }
          }
        },
        {
          node = "BTNodeSelector",
          children = {
            {
              node = "BTNodeCondition",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonJudge",
                    subparam = {
                      judgeType = AIFunctionDefsGetDefByKey("judgeType").bagItemCount,
                      compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                      compareValue = 0,
                      extraValue = {AI_FIND_MELEE_WEAPON, true}
                    }
                  }
                },
                {
                  node = "BTNodeSimpleParallel",
                  children = {
                    {
                      node = "BTNodeSequence",
                      children = {
                        {
                          node = "BTNodeTaskLua",
                          param = {
                            script = "BTTask_commonSetValue",
                            subparam = {
                              valueType = AIFunctionDefsGetDefByKey("valueType").value,
                              key = "finditem_itemids",
                              value = GetInst("AIFunctionDefs"):GetToolCfg(4)
                            }
                          }
                        },
                        bt_node_find_item
                      }
                    },
                    {
                      node = "BTNodeSequence",
                      children = {
                        {
                          node = "BTNodeSuccess",
                          children = {
                            node = "BTNodeTaskLua",
                            param = {
                              script = "BTTask_commonPlayAction",
                              subparam = {tipsItemId = 12003, duration = 3}
                            }
                          }
                        },
                        {
                          node = "BTNodeTaskLua",
                          param = {
                            script = "BTTask_AskHelperForNeed",
                            subparam = {needType = 4}
                          }
                        }
                      }
                    }
                  }
                }
              }
            },
            bt_action_idle_stroll_for_guard_around_player,
            bt_work_meleeGuard
          }
        }
      }
    },
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").professionType,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = PROFESSION_REMOTE_GUARD
            }
          }
        },
        {
          node = "BTNodeSelector",
          children = {
            bt_remote_weapon,
            bt_action_idle_stroll_for_guard_around_player,
            bt_work_remoteGuard
          }
        }
      }
    },
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").professionType,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = PROFESSION_HUNTER
            }
          }
        },
        {
          node = "BTNodeSelector",
          children = {
            bt_remote_weapon,
            bt_work_Tamed_Pick_Work_Drop,
            {
              node = "BTNodeSequence",
              children = {bt_is_can_store_item, bt_node_store_item}
            },
            bt_action_idle_stroll_for_guard_around_player,
            bt_work_remoteGuard
          }
        }
      }
    },
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").professionType,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = PROFESSION_ARCHITECT
            }
          }
        },
        {
          node = "BTNodeSelector",
          children = {bt_work_worker, bt_action_idle}
        }
      }
    }
  }
}
local bt_tamed = {
  node = "BTNodeSelector",
  param = {tip = "tamed"},
  children = {
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isSleeping,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1
            }
          }
        },
        bt_action_wakeup
      }
    },
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isInWater,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1
            }
          }
        },
        {
          node = "BTNodeSequence",
          param = {
            tip = "stroll_in_water"
          },
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_getRandStollPos",
                subparam = {bb_stollpos = "stollPos"}
              }
            },
            {
              node = "BTNTaskMoveTo",
              param = {bbkey_targetpos = "stollPos", speed = 1}
            }
          }
        }
      }
    },
    bt_dead,
    bt_fire,
    bt_warn,
    bt_need_guard_player,
    bt_need_help_thaw_other_villager,
    bt_interact_look_node,
    bt_temperature_cold,
    bt_worship,
    bt_work,
    bt_action_idle
  }
}
local bt_dance_branch = {
  node = "BTNodeBranch",
  param = {
    tip = "bt_dance_branch"
  },
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = "bb_roundPlayer",
          curValue = 1
        }
      }
    },
    {
      node = "BTNodeSequence",
      param = {tip = ""},
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonSetValue",
            desc = "\232\174\190\231\189\174\232\183\179\232\136\158",
            subparam = {
              valueType = AIFunctionDefsGetDefByKey("valueType").loopAction,
              extraValue = {ACTOR_ANIM_FLAG_DANCE, true},
              value = true
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_getRoundPlaying",
            desc = "",
            subparam = {bb_roundPlayer = 2}
          }
        }
      }
    },
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = "bb_roundPlayer",
              curValue = 0
            }
          }
        },
        {
          node = "BTNodeSequence",
          param = {tip = ""},
          children = {
            bt_action_idle_stroll,
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_getRoundPlaying",
                desc = "",
                subparam = {bb_roundPlayer = 0}
              }
            }
          }
        }
      }
    }
  }
}
local bt_dance = {
  node = "BTNodeCondition",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
          compareType = AIFunctionDefsGetDefByKey("compareType").notequal,
          compareValue = "bb_roundPlayer",
          curValue = 0
        }
      }
    },
    {
      node = "BTNodeBranch",
      param = {
        tip = "bt_danceNew 22"
      },
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = "bb_roundPlayer",
              curValue = 100
            }
          }
        },
        {
          node = "BTNodeSequence",
          param = {
            tip = "bt_branch sleep"
          },
          children = {
            {
              node = "BTNodeSequence",
              param = {
                tip = "is waked up"
              },
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    tip = "waked 111",
                    script = "BTTask_commonSetValue",
                    subparam = {
                      valueType = AIFunctionDefsGetDefByKey("valueType").loopAction,
                      extraValue = {ACTOR_ANIM_FLAG_WAKEUP, true},
                      value = true
                    }
                  }
                },
                {
                  node = "BTNodeWait",
                  param = {wait = 2}
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_sleepOnAndBindBed",
                    subparam = {bb_bedpos = "bedpos"}
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_getRoundPlaying",
                    desc = "",
                    subparam = {bb_roundPlayer = 0}
                  }
                }
              }
            }
          }
        },
        bt_dance_branch
      }
    }
  }
}
local bt_untamed = {
  node = "BTNodeSelector",
  children = {
    bt_Untamed_Escape,
    bt_fire_acttack_unfriendly_player,
    bt_warn,
    bt_need_help_thaw_other_villager,
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isInWater,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1
            }
          }
        },
        {
          node = "BTNodeSequence",
          param = {
            tip = "stroll_in_water"
          },
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_getRandStollPos",
                subparam = {bb_stollpos = "stollPos"}
              }
            },
            {
              node = "BTNTaskMoveTo",
              param = {bbkey_targetpos = "stollPos", speed = 1}
            }
          }
        }
      }
    },
    bt_dance,
    bt_Untamed_NeedTame,
    {node = "BTNodeFail"}
  }
}
local bt_tamed2 = {
  node = "BTNodeSelector",
  param = {
    tip = "bt_tamed new"
  },
  children = {
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isInWater,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 1
            }
          }
        },
        {
          node = "BTNodeSequence",
          param = {
            tip = "stroll_in_water"
          },
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_getRandStollPos",
                subparam = {bb_stollpos = "stollPos"}
              }
            },
            {
              node = "BTNTaskMoveTo",
              param = {bbkey_targetpos = "stollPos", speed = 1}
            }
          }
        }
      }
    },
    bt_dead,
    bt_fire,
    bt_dance
  }
}
local bt_tamed_new = {
  node = "BTNodeSelector",
  children = {
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
              compareType = AIFunctionDefsGetDefByKey("compareType").notequal,
              compareValue = "bb_roundPlayer",
              curValue = 0
            }
          }
        },
        bt_tamed2
      }
    },
    bt_tamed
  }
}
local bt_profession_is_have = {
  node = "BTNodeBranch",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").professionType,
          compareType = AIFunctionDefsGetDefByKey("compareType").more,
          compareValue = PROFESSION_NOT
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = 21,
              compareValue = 0,
              compareType = 2
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonTips",
            desc = "\233\128\154\231\148\168\230\143\144\231\164\186\229\143\182\229\173\144",
            subparam = {
              content = "\232\128\129\229\147\165\229\191\171\233\169\175\230\156\141\230\136\145",
              contentType = 0,
              type = 1,
              targetUin = 0
            }
          }
        },
        {node = "BTNodeFail"}
      }
    },
    {
      node = "BTNodeCondition",
      param = {tip = "untamed"},
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = 21,
              compareValue = 0,
              compareType = 2
            }
          }
        },
        bt_untamed
      }
    }
  }
}
local bt_main = {
  node = "BTNodeSelector",
  children = {
    bt_freezing,
    {
      node = "BTNodeCondition",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonJudge",
            subparam = {
              judgeType = 20,
              compareValue = 100,
              compareType = 1
            }
          }
        },
        bt_neardeath
      }
    },
    bt_Interact_PlayAction,
    bt_profession_is_have,
    bt_tamed_new
  }
}
return bt_main
