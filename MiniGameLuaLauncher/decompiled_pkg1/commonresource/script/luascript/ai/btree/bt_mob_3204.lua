local bt_action_hello = {
  node = "BTNodeTaskLua",
  param = {
    script = "BTTask_LoockAtPlayer",
    subparam = {
      searchRange = 4,
      actorwaittime = 4,
      waittimemin = 1,
      waittimemax = 4
    }
  }
}
local bt_action_idle_stroll = {
  node = "BTNodeSequence",
  param = {
    tip = "bt_action_idle_stroll"
  },
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getSleepState"
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getDesertVillagePos",
        subparam = {
          bb_desertvillagepos = "desertvillagepos"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getRandStollPos",
        subparam = {
          rangeWidth = 10,
          rangeHeight = 2,
          centerPos = "desertvillagepos",
          bb_stollpos = "stollPos"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_desertJudget",
        subparam = {judgettype = 1, bb_stollpos = "stollPos"}
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "stollPos",
        minDistance = 0,
        speed = 0.8,
        CollideHorizontallyStop = false
      }
    },
    bt_action_hello
  }
}
local bt_action_sleep2 = {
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
          node = "BTNodeSequence",
          children = {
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
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_desertJudget",
                subparam = {judgettype = 2, bbkey_targetpos = "bedpos"}
              }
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
local bt_action_sleep = {
  node = "BTNodeCondition",
  param = {
    tip = "bt_action_sleep"
  },
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_notDayTime",
        subparam = {
          enemy_id = "enemy_id",
          bbKeyBeHurtTargetObjId = "bbKeyBeHurtTargetObjId",
          bbKeyAttackTargetObjId = "bbKeyAttackTargetObjId"
        }
      }
    },
    {
      node = "BTNodeSelector",
      children = {
        bt_action_sleep2,
        bt_action_idle_stroll,
        {
          node = "BTNodeWait",
          param = {wait = 1}
        }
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
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_isDayTime"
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
local bt_fire_battle_attack_behurt = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNTaskFollow",
      param = {
        bbkey_followobj = "bbKeyBeHurtTargetObjId",
        speed = 1.3,
        minDistance = 1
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
}
local bt_fire_battle_attack_target = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNTaskFollow",
      param = {
        bbkey_followobj = "bbKeyAttackTargetObjId",
        speed = 1.3,
        minDistance = 1
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_TurnToTarget",
        subparam = {
          bbTargetKey = "bbKeyAttackTargetObjId"
        }
      }
    },
    {
      node = "BTNTaskAttack",
      param = {
        bbkey_attackobj = "bbKeyAttackTargetObjId",
        keeptick = 10
      }
    }
  }
}
local bt_fire_battle_attack_enemy = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNTaskFollow",
      param = {
        bbkey_followobj = "enemy_id",
        speed = 1.3,
        minDistance = 1
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_TurnToTarget",
        subparam = {bbTargetKey = "enemy_id"}
      }
    },
    {
      node = "BTNTaskAttack",
      param = {bbkey_attackobj = "enemy_id", keeptick = 10}
    }
  }
}
local bt_fire = {
  node = "BTNodeSelector",
  param = {tip = "bt_fire1"},
  children = {
    {
      node = "BTNodeBranch",
      children = {
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonJudge",
                subparam = {
                  judgeType = AIFunctionDefsGetDefByKey("judgeType").isActorExist,
                  compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                  extraValue = "bbKeyBeHurtTargetObjId",
                  compareValue = 1
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonCompare",
                subparam = {
                  type = "actorInView",
                  extraValue = "bbKeyBeHurtTargetObjId",
                  range = 8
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
                script = "BTTask_wakeup"
              }
            },
            bt_fire_battle_attack_behurt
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
                    key = "bbKeyBeHurtTargetObjId",
                    value = {actor = 0}
                  }
                }
              }
            }
          }
        }
      }
    },
    {
      node = "BTNodeBranch",
      param = {tip = "bt_fire2"},
      children = {
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonJudge",
                subparam = {
                  judgeType = AIFunctionDefsGetDefByKey("judgeType").isActorExist,
                  compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                  extraValue = "enemy_id",
                  compareValue = 1
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonCompare",
                subparam = {
                  type = "actorInView",
                  extraValue = "enemy_id",
                  range = 8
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
                script = "BTTask_wakeup"
              }
            },
            bt_fire_battle_attack_enemy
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
                    key = "enemy_id",
                    value = {actor = 0}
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
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_wakeup"
              }
            },
            bt_fire_battle_attack_target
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
          listsKey = "famerToolsList",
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
    }
  }
}
local find_crop = {
  node = "BTNodeCondition",
  children = {
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_FindBlock",
            subparam = {
              findBlockType = AI_FIND_CROP,
              findPositionType = 2,
              range = 11,
              rangeY = 10,
              result_blockpos = "bbHackTreeTargetPos"
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_isDayTime"
          }
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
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
            speed = 0.6,
            dist = 6400,
            dig_dist = 200
          }
        },
        {
          node = "BTNodeWait",
          param = {wait = 0.5}
        }
      }
    }
  }
}
local bt_save = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_isDayTime"
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_HaveBagContainer"
      }
    },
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
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "finditem_out_boxpos",
        speed = 1,
        minDistance = 1,
        avoidWater = true
      }
    },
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
local bt_Plant_Seed = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_isDayTime"
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FindBlock",
        subparam = {
          findBlockType = AI_FIND_CUSTOM,
          findCustomBlocks = {102},
          findPositionType = 2,
          range = 11,
          rangeY = 10,
          result_blockpos = "find_CultivatedLand_pos"
        }
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "find_CultivatedLand_pos",
        speed = 1,
        minDistance = 1,
        avoidWater = true
      }
    },
    {
      node = "BTNTaskPlant",
      param = {
        block_pos_key = "find_CultivatedLand_pos",
        speed = 1,
        dist = 1600,
        plant_type = 2,
        isauto_change_land = 1
      }
    }
  }
}
local bt_gossip = {
  node = "BTNodeSelector",
  tip = "gossip",
  children = {
    {
      node = "BTNodeBranch",
      children = {
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_DesertVillgerGossip",
                tip = "get_gossipstate",
                subparam = {gossiptype = 2, state = 2}
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_DesertVillgerGossip",
                tip = "get_gossipstate",
                subparam = {gossiptype = 6}
              }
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
                    script = "BTTask_DesertVillgerGossip",
                    tip = "isgoosiTime",
                    subparam = {gossiptype = 1, state = 1}
                  }
                },
                {
                  node = "BTNodeSequence",
                  children = {
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_DesertVillgerGossip",
                        tip = "clearGossipState",
                        subparam = {gossiptype = 2, state = 0}
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_DesertVillgerGossip",
                        tip = "setintervalTime",
                        subparam = {gossiptype = 0, state = 0}
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_DesertVillgerGossip",
                        subparam = {gossiptype = 7}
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
                    script = "BTTask_DesertVillgerGossip",
                    subparam = {gossiptype = 9}
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_DesertVillgerGossip",
                    tip = "lookat_villger",
                    subparam = {gossiptype = 3, state = 1}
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
                script = "BTTask_DesertVillgerGossip",
                tip = "get_interval_time",
                subparam = {gossiptype = 0, state = 1}
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_DesertVillgerGossip",
                subparam = {gossiptype = 7}
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_DesertVillgerGossip",
                subparam = {gossiptype = 8}
              }
            },
            {
              node = "BTNodeSequence",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_DesertVillgerGossip",
                    tip = "around_gossipState",
                    subparam = {
                      gossiptype = 4,
                      state = 1,
                      gossipId = "gossipId",
                      gossipPos = "gossipPos"
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_DesertVillgerGossip",
                    tip = "set_gossipTime",
                    subparam = {gossiptype = 1, state = 0}
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_DesertVillgerGossip",
                    tip = "setGossipState",
                    subparam = {gossiptype = 2, state = 1}
                  }
                },
                {
                  node = "BTNodeSequence",
                  children = {
                    {
                      node = "BTNTaskMoveTo",
                      desc = "moveto",
                      param = {
                        bbkey_targetpos = "gossipPos",
                        speed = 1.3,
                        minDistance = 2,
                        avoidWater = true
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_DesertVillgerGossip",
                        tip = "lookat_villger",
                        subparam = {gossiptype = 5, gossipId = "gossipId"}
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
}
local bt_inwater = {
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
            script = "BTTask_DesertVillgerGossip",
            tip = "get_gossipstate",
            subparam = {gossiptype = 2, state = 0}
          }
        },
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
}
local bt_inspect = {
  node = "BTNodeSelector",
  children = {
    {
      node = "BTNodeInversion",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_getDesertVillagePos",
          subparam = {
            bb_desertvillagepos = "desertvillagepos"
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
              judgeType = AIFunctionDefsGetDefByKey("judgeType").isInRange,
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 0,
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
                script = "BTTask_wakeup"
              }
            },
            {
              node = "BTNTaskMoveTo",
              param = {
                bbkey_targetpos = "desertvillagepos",
                speed = 1,
                minDistance = 3,
                avoidWater = true
              }
            }
          }
        }
      }
    }
  }
}
local bt_setgossipaction = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeInversion",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_isDayTime"
          }
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_DesertVillgerGossip",
        subparam = {gossiptype = 2, state = 0}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_DesertVillgerGossip",
        subparam = {gossiptype = 7}
      }
    }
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
      node = "BTNodeWait",
      param = {wait = 1.2}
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
local hello_follow_player = {
  node = "BTNodeSimpleParallel",
  param = {loop = false},
  children = {
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNTaskFollow",
          param = {
            bbkey_followobj = "followobjid",
            speed = 1.3,
            minDistance = 3
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_TurnToTarget",
            subparam = {
              bbTargetKey = "followobjid"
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
            script = "BTTask_DesertVillgerGossip",
            subparam = {
              gossiptype = 12,
              followtick = "followtick",
              ticks = 40
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_DesertVillgerGossip",
            subparam = {
              gossiptype = 11,
              followobjid = "followobjid",
              followstate = "followstate"
            }
          }
        }
      }
    }
  }
}
local bt_followplayer = {
  node = "BTNodeBranch",
  children = {
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_DesertVillgerGossip",
            subparam = {
              gossiptype = 10,
              followstate = "followstate",
              followobjid = "followobjid",
              enemy_id = "enemy_id",
              bbKeyBeHurtTargetObjId = "bbKeyBeHurtTargetObjId",
              bbKeyAttackTargetObjId = "bbKeyAttackTargetObjId"
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonCompare",
            subparam = {
              type = "actorInView",
              extraValue = "followobjid",
              range = 16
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
            script = "BTTask_wakeup"
          }
        },
        hello_follow_player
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
              key = "followobjid",
              value = {actor = 0}
            }
          }
        },
        {
          node = "BTNodeFail",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_DesertVillgerGossip",
                subparam = {gossiptype = 7}
              }
            }
          }
        }
      }
    }
  }
}
local bt = {
  node = "BTNodeSelector",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {type = "isOnGround", reversal = true}
      }
    },
    {
      node = "BTNodeFail",
      children = {bt_inspect}
    },
    {
      node = "BTNodeFail",
      children = {bt_action_wakeup}
    },
    {
      node = "BTNodeFail",
      children = {bt_setgossipaction}
    },
    {
      node = "BTNodeFail",
      children = {bt_inwater}
    },
    {
      node = "BTNodeFail",
      children = {bt_interact_look_node}
    },
    bt_followplayer,
    bt_fire,
    bt_action_sleep,
    bt_gossip,
    {
      node = "BTNodeSequence",
      children = {
        bt_action_wakeup,
        {
          node = "BTNodeSelector",
          children = {
            {
              node = "BTNodeLoop",
              children = {find_crop}
            },
            {
              node = "BTNodeLoop",
              children = {bt_work_Tamed_Pick_Work_Drop}
            },
            {
              node = "BTNodeLoop",
              children = {bt_Plant_Seed}
            },
            {
              node = "BTNodeLoop",
              children = {bt_save}
            },
            bt_action_idle_stroll
          }
        }
      }
    }
  }
}
return bt
