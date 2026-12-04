local bt_fire_battle_attack_behurt = {
  node = "BTNodeSuccess",
  children = {
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNTaskFollow",
          param = {
            bbkey_followobj = "bbKeyBeHurtTargetObjId",
            speed = 1.1,
            minDistance = 1.5,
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
            keeptick = 30
          }
        }
      }
    }
  }
}
local bt_fire_battle_attack_enemy = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "actorIsInvalid",
          extraValue = "enemy_id"
        }
      }
    },
    {
      node = "BTNodeBranch",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonCompare",
            subparam = {
              type = "actorInView",
              extraValue = "enemy_id"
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
                  node = "BTNTaskFollow",
                  param = {
                    bbkey_followobj = "enemy_id",
                    speed = 1.3,
                    minDistance = 2.5,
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
                  param = {bbkey_attackobj = "enemy_id", keeptick = 30}
                }
              }
            }
          }
        },
        {
          node = "BTNodeSuccess",
          children = {
            {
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
local bt_active_fire = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "actorIsInvalid",
          extraValue = "bbKeyBeHurtTargetObjId"
        }
      }
    },
    {
      node = "BTNodeBranch",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonCompare",
            subparam = {
              type = "actorInView",
              extraValue = "bbKeyBeHurtTargetObjId"
            }
          }
        },
        bt_fire_battle_attack_behurt,
        {
          node = "BTNodeSuccess",
          children = {
            node = "BTNodeSequence",
            children = {
              {
                node = "BTNodeTaskLua",
                param = {
                  script = "BTTask_simpleFun",
                  subparam = {
                    fun = "clearHateUin",
                    extraValue = "ActorDesertBusInessMan",
                    attackActor = "bbKeyBeHurtTargetObjId"
                  }
                }
              },
              {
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
    }
  }
}
local bt_active_hate_fire = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "isAttacking"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_simpleFun",
        subparam = {
          fun = "checkHateUinAndAttack",
          extraValue = "ActorDesertBusInessMan"
        }
      }
    }
  }
}
local bt_fire = {
  node = "BTNodeSelector",
  children = {
    bt_active_fire,
    bt_fire_battle_attack_enemy,
    bt_active_hate_fire
  }
}
local bt_action_sleep = {
  node = "BTNodeSelector",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {type = "isSleeping"}
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonCompare",
            subparam = {
              type = "hourCompare",
              extraValue = {min = 9, max = 19},
              reversal = true
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_standUp"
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
                    script = "BTTask_commonCompare",
                    subparam = {
                      type = "isUableBedPos",
                      extraValue = "bedpos"
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonSetValue",
                    subparam = {
                      valueType = AIFunctionDefsGetDefByKey("valueType").value,
                      key = "bb_needResetGuardPos",
                      value = 0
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
                      searchType = 11,
                      equipslot = 0,
                      bempty = true,
                      bbkey_targetpos = "bedpos"
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonSetValue",
                    subparam = {
                      valueType = AIFunctionDefsGetDefByKey("valueType").value,
                      key = "bb_needResetGuardPos",
                      value = 1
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
            minDistance = 2,
            avoidWater = true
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
            script = "BTTask_simpleFun",
            subparam = {
              fun = "informGuard",
              extraValue = 1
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
                    compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                    compareValue = 1,
                    curValue = "bb_needResetGuardPos"
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_simpleFun",
                    subparam = {
                      fun = "findPitchPos",
                      bb_pitch = "pitchPos",
                      bb_pitchDir = "pitchDir",
                      bb_bed = "bedpos"
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_simpleFun",
                    subparam = {
                      fun = "informGuard",
                      extraValue = 4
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
local bt_action_wakeup = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {type = "isSleeping"}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "isAvoidingStand",
          extraValue = "ActorDesertBusInessMan",
          reversal = true
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "hourCompare",
          extraValue = {min = 9, max = 19}
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_wakeAndbedUnOccupied",
        subparam = {bb_bedpos = "bedpos"}
      }
    }
  }
}
local bt_MovetoPitch = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "hourCompare",
          extraValue = {min = 9, max = 19}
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
                script = "BTTask_commonCompare",
                subparam = {
                  type = "isUsablePos",
                  bb_pos = "pitchPos",
                  range = 32
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "bb_needResetGuardPos",
                  value = 0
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
                  searchType = 11,
                  equipslot = 0,
                  bempty = true,
                  bbkey_targetpos = "bedpos"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_simpleFun",
                subparam = {fun = "setBedBind", extraValue = "bedpos"}
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_simpleFun",
                subparam = {
                  fun = "findPitchPos",
                  bb_pitch = "pitchPos",
                  bb_pitchDir = "pitchDir",
                  bb_bed = "bedpos"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_simpleFun",
                subparam = {
                  fun = "setMobWorkPos",
                  workPos = "pitchPos",
                  workDir = "pitchDir"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_simpleFun",
                subparam = {
                  fun = "informGuard",
                  extraValue = 4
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
                script = "BTTask_FindPlaneArea",
                subparam = {
                  bb_pitch = "pitchPos",
                  extraValue = {
                    w = 3,
                    range = 8,
                    blockid = {
                      3,
                      4,
                      5,
                      6,
                      12,
                      13,
                      14,
                      0
                    }
                  }
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_simpleFun",
                subparam = {
                  fun = "setMobWorkPos",
                  workPos = "pitchPos",
                  workDir = "pitchDir"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "bb_needResetGuardPos",
                  value = 3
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
        bbkey_targetpos = "pitchPos",
        speed = 1,
        minDistance = 0.5,
        avoidWater = true
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_sitDown",
        subparam = {
          type = "ActorDesertBusInessMan"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_turnBodyByDir",
        subparam = {standDir = "pitchDir"}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_simpleFun",
        subparam = {
          fun = "informGuard",
          extraValue = 0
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
                  judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
                  compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                  compareValue = 3,
                  curValue = "bb_needResetGuardPos"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_simpleFun",
                subparam = {
                  fun = "informGuard",
                  extraValue = 1
                }
              }
            }
          }
        }
      }
    }
  }
}
local bt_action_idle_lookAround = {
  node = "BTNodeTaskLua",
  param = {
    script = "BTTask_LookAt",
    subparam = {
      searchRange = 4,
      actorwaittime = 2,
      waittimemin = 1,
      waittimemax = 4
    }
  }
}
local bt_specialSale = {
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
          curValue = "bb_saleType"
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
                script = "BTTask_simpleFun",
                subparam = {
                  fun = "exchangeItemFormPlayer",
                  bb_exchange = "exchangeItem",
                  bb_sale = "saleItem",
                  bb_exchangeNum = "exchangeItemNum",
                  bb_saleNum = "saleItemNum",
                  bb_player = "greeted_obj_id",
                  refuseSound = "bb_refuseSoundName"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                subparam = {
                  animID = 100829,
                  soundName = "ent.3212.accept",
                  duration = 2.5,
                  exchangeItemId = "exchangeItem"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "greeted_obj_id",
                  value = {actor = 0}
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
                script = "BTTask_commonPlayAction",
                subparam = {
                  animID = 100828,
                  soundName = "bb_refuseSoundName",
                  duration = 1
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "greeted_obj_id",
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
local bt_camelSale = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonJudge",
        subparam = {
          judgeType = AIFunctionDefsGetDefByKey("judgeType").value,
          compareType = AIFunctionDefsGetDefByKey("compareType").equal,
          compareValue = 2,
          curValue = "bb_saleType"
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
                script = "BTTask_simpleFun",
                subparam = {
                  fun = "camelExchange",
                  bb_exchange = "exchangeItem",
                  bb_sale = "saleItem",
                  bb_exchangeNum = "exchangeItemNum",
                  bb_saleNum = "saleItemNum",
                  bb_player = "greeted_obj_id",
                  refuseSound = "bb_refuseSoundName"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                subparam = {
                  animID = 100829,
                  soundName = "ent.3212.accept",
                  duration = 2.5,
                  exchangeItemId = "exchangeItem"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "greeted_obj_id",
                  value = {actor = 0}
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
                script = "BTTask_commonPlayAction",
                subparam = {
                  animID = 100828,
                  soundName = "bb_refuseSoundName",
                  duration = 1
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "greeted_obj_id",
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
local bt_interact = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "actorIsExist",
          extraValue = "greeted_obj_id"
        }
      }
    },
    {
      node = "BTNodeSelector",
      children = {
        bt_camelSale,
        bt_specialSale,
        {
          node = "BTNodeSuccess"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonSetValue",
        subparam = {
          valueType = AIFunctionDefsGetDefByKey("valueType").value,
          key = "bb_saleType",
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
          key = "greeted_obj_id",
          value = {actor = 0}
        }
      }
    }
  }
}
local bt_pitch = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "hourCompare",
          extraValue = {min = 9, max = 19}
        }
      }
    },
    {
      node = "BTNodeSequence",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonCompare",
            subparam = {type = "isOnGround"}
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
                    script = "BTTask_commonCompare",
                    subparam = {type = "isSitting", reversal = true}
                  }
                },
                bt_MovetoPitch
              }
            },
            {
              node = "BTNodeSequence",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonCompare",
                    subparam = {type = "isSitting"}
                  }
                },
                {
                  node = "BTNodeSimpleParallel",
                  param = {loop = true},
                  children = {
                    {
                      node = "BTNodeRandom",
                      param = {defWeight = 120},
                      children = {
                        {
                          node = "BTNodeSuccess",
                          children = {
                            node = "BTNodeSequence",
                            children = {
                              {
                                node = "BTNodeTaskLua",
                                param = {
                                  script = "BTTask_commonSetValue",
                                  subparam = {
                                    valueType = AIFunctionDefsGetDefByKey("valueType").value,
                                    key = "bb_saleType",
                                    value = 1
                                  }
                                }
                              },
                              {
                                node = "BTNodeTaskLua",
                                param = {
                                  script = "BTTask_simpleFun",
                                  subparam = {
                                    fun = "setExchangeItem",
                                    bb_exchange = "exchangeItem",
                                    bb_sale = "saleItem",
                                    bb_exchangeNum = "exchangeItemNum",
                                    bb_saleNum = "saleItemNum"
                                  }
                                }
                              },
                              {
                                node = "BTNodeTaskLua",
                                param = {
                                  script = "BTTask_commonPlayAction",
                                  subparam = {
                                    exchangeItemId = "exchangeItem",
                                    saleItemId = "saleItem",
                                    bb_exchangeNum = "exchangeItemNum",
                                    bb_saleNum = "saleItemNum",
                                    soundName = "ent.3212.called",
                                    duration = 15,
                                    animID = 100110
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
                                  script = "BTTask_commonSetValue",
                                  subparam = {
                                    valueType = AIFunctionDefsGetDefByKey("valueType").value,
                                    key = "bb_saleType",
                                    value = 2
                                  }
                                }
                              },
                              {
                                node = "BTNodeTaskLua",
                                param = {
                                  script = "BTTask_commonCompare",
                                  subparam = {
                                    type = "haveSaleCamel"
                                  }
                                }
                              },
                              {
                                node = "BTNodeTaskLua",
                                param = {
                                  script = "BTTask_simpleFun",
                                  subparam = {
                                    fun = "setCamelExchangeItem",
                                    bb_exchange = "exchangeItem",
                                    bb_sale = "saleItem",
                                    bb_exchangeNum = "exchangeItemNum",
                                    bb_saleNum = "saleItemNum"
                                  }
                                }
                              },
                              {
                                node = "BTNodeTaskLua",
                                param = {
                                  script = "BTTask_commonPlayAction",
                                  subparam = {
                                    exchangeItemId = "exchangeItem",
                                    saleItemId = "saleItem",
                                    bb_exchangeNum = "exchangeItemNum",
                                    bb_saleNum = "saleItemNum",
                                    isActor = true,
                                    soundName = "ent.3212.called",
                                    duration = 15,
                                    animID = 100110
                                  }
                                }
                              }
                            }
                          }
                        }
                      }
                    },
                    bt_action_idle_lookAround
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
local bt_judgeWorkPos = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {type = "isSitting", reversal = true}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {type = "isSleeping", reversal = true}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "isUsablePos",
          bb_pos = "pitchPos",
          range = 3200
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "isPosOutRange",
          extraValue = {comparePos = "pitchPos", range = 2}
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_standUp"
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_taskExplore",
        subparam = {
          explorePos = "pitchPos",
          stagePos = "bb_curToPos"
        }
      }
    },
    {
      node = "BTNodeSuccess",
      children = {
        {
          node = "BTNTaskMoveTo",
          param = {
            bbkey_targetpos = "bb_curToPos",
            speed = 1,
            minDistance = 0,
            avoidWater = false
          }
        }
      }
    }
  }
}
local bt_judgeSitWorkPos = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {type = "isSitting"}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {type = "isSleeping", reversal = true}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "isUsablePos",
          bb_pos = "pitchPos",
          range = 3200
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "isPosOutRange",
          extraValue = {comparePos = "pitchPos", range = 2}
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_standUp"
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_taskExplore",
        subparam = {
          explorePos = "pitchPos",
          stagePos = "bb_curToPos"
        }
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "bb_curToPos",
        speed = 1,
        minDistance = 0,
        avoidWater = false
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_sitDown",
        subparam = {
          type = "ActorDesertBusInessMan"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_turnBodyByDir",
        subparam = {standDir = "pitchDir"}
      }
    }
  }
}
local bt_free = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {type = "isToEnd"}
      }
    },
    {
      node = "BTNodeSelector",
      children = {
        bt_judgeWorkPos,
        bt_judgeSitWorkPos,
        bt_action_sleep,
        bt_interact,
        bt_pitch
      }
    }
  }
}
local bt_follow = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {type = "isFollow"}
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
                script = "BTTask_simpleFun",
                subparam = {
                  fun = "setFollowObj",
                  extraValue = "bb_followObj"
                }
              }
            },
            {
              node = "BTNTaskFollow",
              param = {
                bbkey_followobj = "bb_followObj",
                speed = 1.2,
                minDistance = 2.5
              }
            }
          }
        }
      }
    }
  }
}
local bt_explore = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {type = "isToEnd", reversal = true}
      }
    },
    {
      node = "BTNodeSuccess",
      children = {
        {
          node = "BTNodeSelector",
          children = {
            bt_follow,
            {
              node = "BTNodeSelector",
              children = {
                {
                  node = "BTNodeSequence",
                  children = {
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_commonCompare",
                        subparam = {
                          type = "isPosOutRange",
                          extraValue = {
                            comparePos = "bb_explorePos",
                            range = 2
                          },
                          reversal = true
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "nextExplore"
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "setExplorePos",
                          extraValue = "bb_explorePos"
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
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "setExplorePos",
                          extraValue = "bb_explorePos"
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_taskExplore",
                        subparam = {
                          explorePos = "bb_explorePos",
                          stagePos = "bb_curToPos"
                        }
                      }
                    },
                    {
                      node = "BTNTaskMoveTo",
                      param = {
                        bbkey_targetpos = "bb_curToPos",
                        speed = 1,
                        minDistance = 1,
                        avoidWater = false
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
local bt_avoidStand = {
  node = "BTNodeBranch",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "isInStandStorm",
          extraValue = "ActorDesertBusInessMan"
        }
      }
    },
    {
      node = "BTNodeBranch",
      children = {
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_commonCompare",
            subparam = {
              type = "isAvoidingStand",
              extraValue = "ActorDesertBusInessMan",
              reversal = true
            }
          }
        },
        {
          node = "BTNodeSelector",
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
                        script = "BTTask_commonCompare",
                        subparam = {
                          type = "isUsablePos",
                          bb_pos = "bb_tentPos",
                          range = 32,
                          reversal = true
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_FindPlaneArea",
                        subparam = {
                          bb_pitch = "bb_tentPos",
                          extraValue = {
                            w = 2,
                            range = 5,
                            blockid = {
                              3,
                              4,
                              5,
                              6,
                              12,
                              13,
                              14,
                              0
                            }
                          },
                          retType = 2,
                          random = false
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
                        script = "BTTask_commonCompare",
                        subparam = {
                          type = "isUsablePos",
                          bb_pos = "bb_tentPos",
                          range = 32
                        }
                      }
                    },
                    {
                      node = "BTNTaskMoveTo",
                      param = {
                        bbkey_targetpos = "bb_tentPos",
                        speed = 2,
                        minDistance = 0,
                        avoidWater = true
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_simpleFun",
                        subparam = {fun = "placeBed", bedPos = "bb_tentPos"}
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_sleepOnAndBindBed",
                        subparam = {bb_bedpos = "bb_tentPos"}
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "setAvoidStand",
                          extraValue = "ActorDesertBusInessMan",
                          value = true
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
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "removeBed",
                          bedPos = "bb_tentPos",
                          extraValue = "ActorDesertBusInessMan"
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_wakeup",
                        subparam = {bb_bedpos = "bb_tentPos"}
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
                            key = "bb_tentPos",
                            value = {
                              x = 0,
                              y = 0,
                              z = 0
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
              node = "BTNodeSelector",
              param = {tip = "sit00000"},
              children = {
                {
                  node = "BTNodeSequence",
                  children = {
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "findSitAvoidStand",
                          avoidStandPos = "bb_sitAvoidPos",
                          extraValue = "ActorDesertBusInessMan"
                        }
                      }
                    },
                    {
                      node = "BTNTaskMoveTo",
                      param = {
                        bbkey_targetpos = "bb_sitAvoidPos",
                        speed = 2,
                        minDistance = 0,
                        avoidWater = true
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_sitDown",
                        subparam = {
                          type = "ActorDesertBusInessMan"
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "setAvoidStand",
                          extraValue = "ActorDesertBusInessMan",
                          value = true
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
                      script = "BTTask_commonSetValue",
                      subparam = {
                        valueType = AIFunctionDefsGetDefByKey("valueType").value,
                        key = "bb_sitAvoidPos",
                        value = {
                          x = 0,
                          y = 0,
                          z = 0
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
          node = "BTNodeSelector",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonCompare",
                subparam = {type = "isSleeping"}
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonCompare",
                subparam = {type = "isSitting"}
              }
            },
            {
              node = "BTNodeSequence",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_getBedPos",
                    subparam = {bb_bedpos = "bb_tentPos"}
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonCompare",
                    subparam = {
                      type = "isUableBedPos",
                      extraValue = "bb_tentPos"
                    }
                  }
                },
                {
                  node = "BTNTaskMoveTo",
                  param = {
                    bbkey_targetpos = "bb_tentPos",
                    speed = 2,
                    minDistance = 0,
                    avoidWater = true
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_sleepOnAndBindBed",
                    subparam = {bb_bedpos = "bb_tentPos"}
                  }
                }
              }
            },
            {
              node = "BTNodeSequence",
              param = {tip = "sit111"},
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_simpleFun",
                    subparam = {
                      fun = "removeBed",
                      bedPos = "bb_tentPos",
                      extraValue = "ActorDesertBusInessMan"
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_getBedPos",
                    subparam = {
                      bb_bedpos = "bb_sitAvoidPos"
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonCompare",
                    subparam = {
                      type = "isUsablePos",
                      bb_pos = "bb_sitAvoidPos",
                      range = 32
                    }
                  }
                },
                {
                  node = "BTNTaskMoveTo",
                  param = {
                    bbkey_targetpos = "bb_sitAvoidPos",
                    speed = 2,
                    minDistance = 0,
                    avoidWater = true
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_sitDown",
                    subparam = {
                      type = "ActorDesertBusInessMan"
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
                    script = "BTTask_simpleFun",
                    subparam = {
                      fun = "setAvoidStand",
                      extraValue = "ActorDesertBusInessMan",
                      value = false
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_simpleFun",
                    subparam = {
                      fun = "removeBed",
                      bedPos = "bb_tentPos",
                      extraValue = "ActorDesertBusInessMan"
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_standUp"
                  }
                }
              }
            }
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
                script = "BTTask_commonCompare",
                subparam = {
                  type = "isAvoidingStand",
                  extraValue = "ActorDesertBusInessMan"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_getBedPos",
                subparam = {bb_bedpos = "bb_tentPos"}
              }
            },
            {
              node = "BTNodeBranch",
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonCompare",
                    subparam = {
                      type = "isUableBedPos",
                      extraValue = "bb_tentPos"
                    }
                  }
                },
                {
                  node = "BTNodeSequence",
                  children = {
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_wakeup",
                        subparam = {bb_bedpos = "bb_tentPos"}
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "removeBed",
                          bedPos = "bb_tentPos",
                          extraValue = "ActorDesertBusInessMan"
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_commonSetValue",
                        subparam = {
                          valueType = AIFunctionDefsGetDefByKey("valueType").value,
                          key = "bb_tentPos",
                          value = {
                            x = 0,
                            y = 0,
                            z = 0
                          }
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "setAvoidStand",
                          extraValue = "ActorDesertBusInessMan",
                          value = false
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
                        script = "BTTask_standUp"
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_wakeup",
                        subparam = {bb_bedpos = "bb_tentPos"}
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "removeBed",
                          bedPos = "bb_sitAvoidPos",
                          extraValue = "ActorDesertBusInessMan"
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "removeBed",
                          bedPos = "bb_tentPos",
                          extraValue = "ActorDesertBusInessMan"
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_commonSetValue",
                        subparam = {
                          valueType = AIFunctionDefsGetDefByKey("valueType").value,
                          key = "bb_tentPos",
                          value = {
                            x = 0,
                            y = 0,
                            z = 0
                          }
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "setAvoidStand",
                          extraValue = "ActorDesertBusInessMan",
                          value = false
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
              script = "BTTask_simpleFun",
              subparam = {
                fun = "setAvoidStand",
                extraValue = "ActorDesertBusInessMan",
                value = false
              }
            }
          }
        }
      }
    }
  }
}
local bt_avoidStandMain = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {type = "isToEnd", reversal = true}
      }
    },
    bt_avoidStand
  }
}
local bt_warn = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_simpleFun",
        subparam = {
          fun = "getPickingCamelPos",
          camelPos = "bb_camelPos"
        }
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "bb_camelPos",
        speed = 1.5,
        minDistance = 3,
        avoidWater = true
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_simpleFun",
        subparam = {
          fun = "informPlayerCloseUI"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        subparam = {
          animID = 100827,
          soundName = "ent.3212.anger",
          duration = 1
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_simpleFun",
        subparam = {
          fun = "clearHateUin",
          extraValue = "ActorDesertBusInessMan",
          attackActor = "bbKeyBeHurtTargetObjId"
        }
      }
    }
  }
}
local bt_warnMain = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {type = "isWarning"}
      }
    },
    {
      node = "BTNodeSelector",
      children = {
        bt_warn,
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_simpleFun",
            subparam = {
              fun = "clearHateUin",
              extraValue = "ActorDesertBusInessMan",
              attackActor = "bbKeyBeHurtTargetObjId"
            }
          }
        }
      }
    }
  }
}
local bt_main = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {type = "isOnGround"}
      }
    },
    {
      node = "BTNodeSelector",
      children = {
        bt_action_wakeup,
        bt_fire,
        bt_warnMain,
        bt_avoidStandMain,
        bt_explore,
        bt_free
      }
    }
  }
}
return bt_main
