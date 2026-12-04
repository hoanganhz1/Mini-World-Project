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
        script = "BTTask_FishingVillagePos",
        subparam = {
          bb_fishingvillagepos = "fishingvillagepos"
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
          centerPos = "fishingvillagepos",
          bb_stollpos = "stollPos"
        }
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
        minDistance = 1,
        canTeleport = false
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
local bt_fire_battle_attack_enemy = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNTaskFollow",
      param = {
        bbkey_followobj = "enemy_id",
        speed = 1.3,
        minDistance = 1,
        canTeleport = false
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
    }
  }
}
local bt_action_sleep2 = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").isSleeping,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 0
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FishingVillagePos",
        subparam = {
          bb_fishingvillagepos = "fishingvillagepos"
        }
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "fishingvillagepos",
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
        script = "BTTask_sleepOnAndBindBedEx",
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
        script = "BTTask_FishingVillageSleepTime",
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
        {
          node = "BTNodeWait",
          param = {wait = 1}
        }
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
                script = "BTTask_FishingVillageGossip",
                tip = "get_gossipstate",
                subparam = {gossiptype = 2, state = 2}
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FishingVillageGossip",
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
                    script = "BTTask_FishingVillageGossip",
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
                        script = "BTTask_FishingVillageGossip",
                        tip = "clearGossipState",
                        subparam = {gossiptype = 2, state = 0}
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_FishingVillageGossip",
                        tip = "setintervalTime",
                        subparam = {gossiptype = 0, state = 0}
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_FishingVillageGossip",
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
                    script = "BTTask_FishingVillageGossip",
                    subparam = {gossiptype = 9}
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_FishingVillageGossip",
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
                script = "BTTask_FishingVillageGossip",
                tip = "get_interval_time",
                subparam = {gossiptype = 0, state = 1}
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FishingVillageGossip",
                subparam = {gossiptype = 7}
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FishingVillageGossip",
                subparam = {gossiptype = 8}
              }
            },
            {
              node = "BTNodeSequence",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_FishingVillageGossip",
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
                    script = "BTTask_FishingVillageGossip",
                    tip = "set_gossipTime",
                    subparam = {gossiptype = 1, state = 0}
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_FishingVillageGossip",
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
                        speed = 1,
                        minDistance = 2,
                        avoidWater = true
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_FishingVillageGossip",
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
local bt_setgossipaction = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FishingVillageSleepTime",
        subparam = {
          enemy_id = "enemy_id",
          bbKeyBeHurtTargetObjId = "bbKeyBeHurtTargetObjId",
          bbKeyAttackTargetObjId = "bbKeyAttackTargetObjId"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FishingVillageGossip",
        subparam = {gossiptype = 2, state = 0}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FishingVillageGossip",
        subparam = {gossiptype = 7}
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
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_FishingVillageWomenWorkTime",
            subparam = {
              enemy_id = "enemy_id",
              bbKeyBeHurtTargetObjId = "bbKeyBeHurtTargetObjId",
              bbKeyAttackTargetObjId = "bbKeyAttackTargetObjId"
            }
          }
        },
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
local bt_save = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FishingVillageWomenWorkTime",
        subparam = {
          enemy_id = "enemy_id",
          bbKeyBeHurtTargetObjId = "bbKeyBeHurtTargetObjId",
          bbKeyAttackTargetObjId = "bbKeyAttackTargetObjId"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FishingVillagePos",
        subparam = {
          bb_fishingvillagepos = "fishingvillagepos"
        }
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "fishingvillagepos",
        speed = 1,
        minDistance = 0,
        avoidWater = true
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FindBlock",
        subparam = {
          findBlockType = AI_FIND_BOX_NOT_FULL,
          findPositionType = 2,
          range = 16,
          rangeY = 5,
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
          storeMode = 1
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        subparam = {animID = 100829, duration = 1}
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
          script = "BTTask_FishingVillagePos",
          subparam = {
            bb_fishingvillagepos = "fishingvillagepos"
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
                bbkey_targetpos = "fishingvillagepos",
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
            script = "BTTask_FishingVillageGossip",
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
local bt_meet_rainbow = {
  node = "BTNodeBranch",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_findRainbow"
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
              compareType = AIFunctionDefsGetDefByKey("compareType").equal,
              compareValue = 0,
              curValue = "isRainbow"
            }
          }
        },
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeSelector",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_FishingVillageWomenWorkTime",
                    subparam = {
                      enemy_id = "enemy_id",
                      bbKeyBeHurtTargetObjId = "bbKeyBeHurtTargetObjId",
                      bbKeyAttackTargetObjId = "bbKeyAttackTargetObjId"
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_FishingVillageOtherTime",
                    subparam = {
                      enemy_id = "enemy_id",
                      bbKeyBeHurtTargetObjId = "bbKeyBeHurtTargetObjId",
                      bbKeyAttackTargetObjId = "bbKeyAttackTargetObjId"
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
                  judgeType = AIFunctionDefsGetDefByKey("judgeType").randomValue,
                  compareType = AIFunctionDefsGetDefByKey("compareType").lessEqual,
                  compareValue = 5,
                  extraValue = 10
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                subparam = {
                  animID = 100865,
                  soundName = "ent.3216.surprise",
                  duration = 1
                }
              }
            },
            {
              node = "BTNodeWait",
              param = {wait = 3}
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "isRainbow",
                  value = 1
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
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_commonSetValue",
          subparam = {
            valueType = AIFunctionDefsGetDefByKey("valueType").value,
            key = "isRainbow",
            value = 0
          }
        }
      }
    }
  }
}
local bt_avoid_tempest = {
  node = "BTNodeBranch",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_isInTempestWeather"
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeSelector",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FishingVillageWomenWorkTime",
                subparam = {
                  enemy_id = "enemy_id",
                  bbKeyBeHurtTargetObjId = "bbKeyBeHurtTargetObjId",
                  bbKeyAttackTargetObjId = "bbKeyAttackTargetObjId"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_FishingVillageOtherTime",
                subparam = {
                  enemy_id = "enemy_id",
                  bbKeyBeHurtTargetObjId = "bbKeyBeHurtTargetObjId",
                  bbKeyAttackTargetObjId = "bbKeyAttackTargetObjId"
                }
              }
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
                  judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
                  compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                  compareValue = 1,
                  curValue = "is_avoid_tempest"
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
                      judgeType = AIFunctionDefsGetDefByKey("judgeType").randomValue,
                      compareType = AIFunctionDefsGetDefByKey("compareType").lessEqual,
                      compareValue = 5,
                      extraValue = 10
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_getRandStollPos",
                    subparam = {
                      rangeWidth = 2,
                      rangeHeight = 1,
                      bb_stollpos = "stollPos"
                    }
                  }
                },
                {
                  node = "BTNTaskMoveTo",
                  param = {
                    bbkey_targetpos = "stollPos",
                    minDistance = 0,
                    speed = 0.5,
                    CollideHorizontallyStop = false
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_FishingVillagePos",
                    subparam = {
                      bb_fishingvillagepos = "fishingvillagepos"
                    }
                  }
                },
                {
                  node = "BTNTaskMoveTo",
                  param = {
                    bbkey_targetpos = "fishingvillagepos",
                    speed = 1,
                    minDistance = 0,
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
                    script = "BTTask_FishingVillagePos",
                    subparam = {
                      bb_fishingvillagepos = "fishingvillagepos"
                    }
                  }
                },
                {
                  node = "BTNTaskMoveTo",
                  param = {
                    bbkey_targetpos = "fishingvillagepos",
                    speed = 1.2,
                    minDistance = 0,
                    avoidWater = true
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonSetValue",
                    subparam = {
                      valueType = AIFunctionDefsGetDefByKey("valueType").value,
                      key = "is_avoid_tempest",
                      value = 1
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
      node = "BTNodeFail",
      children = {
        node = "BTNodeTaskLua",
        param = {
          script = "BTTask_commonSetValue",
          subparam = {
            valueType = AIFunctionDefsGetDefByKey("valueType").value,
            key = "is_avoid_tempest",
            value = 0
          }
        }
      }
    }
  }
}
local bt_hunger_status = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").fullUp,
          compareType = AIFunctionDefsGetDefByKey("compareType").less,
          compareValue = 30
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getRandStollPos",
        subparam = {
          centerPos = "villagepos",
          rangeWidth = 6,
          rangeHeight = 2,
          bb_stollpos = "stollPos"
        }
      }
    },
    {
      node = "BTNodeSimpleParallel",
      children = {
        {
          node = "BTNodeSimpleParallel",
          children = {
            {
              node = "BTNTaskMoveTo",
              param = {
                bbkey_targetpos = "stollPos",
                minDistance = 1,
                speed = 0.3,
                CollideHorizontallyStop = false
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                subparam = {
                  animID = 100103,
                  effectID = "mob_3200_hungery",
                  duration = 1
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
                script = "BTTask_getFollowTick",
                subparam = {followtick = "followtick"}
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                subparam = {soundName = "npc.hungry", duration = 1}
              }
            }
          }
        }
      }
    }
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
        script = "BTTask_FishingVillagePos",
        subparam = {
          bb_fishingvillagepos = "fishingvillagepos"
        }
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "fishingvillagepos",
        speed = 1.2,
        minDistance = 0,
        avoidWater = true
      }
    },
    {
      node = "BTNodeSelector",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_FindPosByNeedType",
            desc = "\232\142\183\229\143\150\233\156\128\230\177\130\231\174\177\229\173\144\228\189\141\231\189\174 ",
            subparam = {
              searchType = 2,
              equipslot = 0,
              bbkey_itemid = "finditem",
              bbkey_targetpos = "BTTask_FindStoragePos",
              findboxid = 801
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
              bbkey_targetpos = "BTTask_FindStoragePos",
              findboxid = 1180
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
              bbkey_targetpos = "BTTask_FindStoragePos",
              findboxid = 1181
            }
          }
        }
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "BTTask_FindStoragePos",
        minDistance = 0,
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
          bbkey_one_takenum = 5,
          bbkey_in_boxpos = "BTTask_FindStoragePos"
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
                      compareType = AIFunctionDefsGetDefByKey("compareType").moreEqual,
                      compareValue = 80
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
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_PutHandItemInBags",
                    subparam = {}
                  }
                }
              }
            },
            bt_need_Tamed_Eat_BagHaveFood,
            {
              node = "BTNodeSequence",
              children = {
                {
                  node = "BTNodeSelector",
                  children = {bt_need_Tamed_Eat_BagHaveNotFood, bt_harvesting_fish}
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
              compareValue = 30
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
local bt_drive_away = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FindEatFishOfSeagulls",
        subparam = {
          mobId = 3622,
          searchRange = 20,
          result_blockpos = "find_seagull_fish_frame_pos",
          bbkey_evictedobj = "bbkey_evictedobj"
        }
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "find_seagull_fish_frame_pos",
        minDistance = 1,
        speed = 1.3,
        CollideHorizontallyStop = false
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        subparam = {
          animID = 100866,
          soundName = "ent.3216.anger",
          duration = 1
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_EvictedActor",
        subparam = {
          bbkey_evictedobj = "bbkey_evictedobj"
        }
      }
    },
    {
      node = "BTNodeWait",
      param = {wait = 1}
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
          script = "BTTask_FishingVillagePos",
          subparam = {
            bb_fishingvillagepos = "fishingvillagepos"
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
              node = "BTNTaskMoveTo",
              param = {
                bbkey_targetpos = "fishingvillagepos",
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
local bt_sun_dried_fish = {
  node = "BTNodeBranch",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          curValue = "isSunDriedFish",
          compareValue = 1
        }
      }
    },
    {
      node = "BTNodeBranch",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_HaveBagContainerEx",
            subparam = {
              itemId = 12520,
              itemCount = 1,
              workType = 1,
              objId = 3216
            }
          }
        },
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonFindTargetPos",
                subparam = {
                  range = 20,
                  targetType = AIFunctionDefsGetDefByKey("findTargetType").block,
                  targetID = 1192,
                  bbKeyTargetPos = "find_sun_fish_frame_pos"
                }
              }
            },
            {
              node = "BTNTaskMoveTo",
              param = {
                bbkey_targetpos = "find_sun_fish_frame_pos",
                minDistance = 1,
                speed = 1,
                CollideHorizontallyStop = false
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_getFishStateByBlockFishFrame",
                subparam = {
                  blockpos = "find_sun_fish_frame_pos",
                  targettype = 0
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_sunFishTakeInBags",
                subparam = {
                  blockpos = "find_sun_fish_frame_pos"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                subparam = {animID = 100105, duration = 0.5}
              }
            },
            {
              node = "BTNodeWait",
              param = {wait = 0.5}
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonSetValue",
            subparam = {
              valueType = AIFunctionDefsGetDefByKey("valueType").value,
              key = "isSunDriedFish",
              value = 0
            }
          }
        }
      }
    },
    {
      node = "BTNodeBranch",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_HaveBagContainerEx",
            subparam = {
              itemId = 12520,
              itemCount = 6,
              workType = 1,
              objId = 3216
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonSetValue",
            subparam = {
              valueType = AIFunctionDefsGetDefByKey("valueType").value,
              key = "isSunDriedFish",
              value = 1
            }
          }
        },
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeSelector",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonSetValue",
                    subparam = {
                      valueType = AIFunctionDefsGetDefByKey("valueType").value,
                      key = "finditem_itemids",
                      value = {
                        {itemid = 12520, num = 6}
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
                      key = "finditem_itemids",
                      value = {
                        {itemid = 12707, num = 6}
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
                      key = "finditem_itemids",
                      value = {
                        {itemid = 12708, num = 6}
                      }
                    }
                  }
                }
              }
            },
            bt_node_find_item
          }
        }
      }
    }
  }
}
local bt_harvesting_fish = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonFindTargetPos",
        subparam = {
          range = 20,
          targetType = AIFunctionDefsGetDefByKey("findTargetType").block,
          targetID = 1192,
          bbKeyTargetPos = "find_dried_fish_frame_pos"
        }
      }
    },
    {
      node = "BTNodeSelector",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_getFishStateByBlockFishFrame",
            subparam = {
              blockpos = "find_dried_fish_frame_pos",
              targettype = 11659
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_getFishStateByBlockFishFrame",
            subparam = {
              blockpos = "find_dried_fish_frame_pos",
              targettype = 12707
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_getFishStateByBlockFishFrame",
            subparam = {
              blockpos = "find_dried_fish_frame_pos",
              targettype = 12708
            }
          }
        }
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "find_dried_fish_frame_pos",
        minDistance = 1,
        speed = 1,
        CollideHorizontallyStop = false
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_getAllSaltFishPutInBags",
        subparam = {
          blockpos = "find_dried_fish_frame_pos",
          bb_fishId = "fishId"
        }
      }
    },
    {
      node = "BTNodeWait",
      param = {wait = 0.5}
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_EquipWeapon",
        subparam = {bbEquipItemId = "fishId", bbEquipItemNum = 1}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        subparam = {
          animID = 100865,
          soundName = "ent.3216.happy"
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
        script = "BTTask_PutHandItemInBags",
        subparam = {}
      }
    }
  }
}
local bt_pick_work_drop = {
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
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        desc = "\233\128\154\231\148\168\230\146\173\230\148\190\229\138\168\228\189\156\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\230\146\173\230\148\190\229\138\168\228\189\156\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
        subparam = {animID = 100829, duration = 0.5}
      }
    }
  }
}
local bt_need_save = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_HaveBagContainerEx",
        subparam = {
          itemId = 11659,
          itemCount = 6,
          workType = 0,
          objId = 3216
        }
      }
    },
    bt_save
  }
}
local bt_work = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_FishingVillageWomenWorkTime",
        subparam = {
          enemy_id = "enemy_id",
          bbKeyBeHurtTargetObjId = "bbKeyBeHurtTargetObjId",
          bbKeyAttackTargetObjId = "bbKeyAttackTargetObjId"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 0,
          curValue = "is_avoid_tempest"
        }
      }
    },
    {
      node = "BTNodeSelector",
      children = {
        bt_need_save,
        bt_drive_away,
        bt_harvesting_fish,
        bt_sun_dried_fish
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
    bt_fire,
    bt_action_sleep,
    {
      node = "BTNodeBranch",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_getSleepState"
          }
        },
        {
          node = "BTNodeSelector",
          children = {
            bt_avoid_tempest,
            bt_need_eat,
            bt_meet_rainbow,
            bt_hunger_status,
            bt_work,
            bt_gossip
          }
        },
        bt_action_wakeup
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_FishingVillageOtherTime",
            subparam = {
              enemy_id = "enemy_id",
              bbKeyBeHurtTargetObjId = "bbKeyBeHurtTargetObjId",
              bbKeyAttackTargetObjId = "bbKeyAttackTargetObjId"
            }
          }
        },
        bt_action_wakeup,
        {
          node = "BTNodeSelector",
          children = {bt_action_idle_stroll}
        }
      }
    }
  }
}
return bt
