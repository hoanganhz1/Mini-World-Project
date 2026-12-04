local bt_fire_battle_attack_behurt = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNTaskFollow",
      param = {
        bbkey_followobj = "bbKeyBeHurtTargetObjId",
        speed = 1.1,
        minDistance = 1.5,
        canTeleport = false,
        avoidWater = false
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
local bt_fire = {
  node = "BTNodeSelector",
  children = {bt_active_fire, bt_fire_battle_attack_enemy}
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
        script = "BTTask_getRandStollPos",
        subparam = {
          rangeWidth = 10,
          rangeHeight = 2,
          centerPos = "bb_workPos",
          bb_stollpos = "stollPos"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "isUsablePosCheckBlock",
          bb_pos = "stollPos"
        }
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "stollPos",
        minDistance = 0,
        speed = 0.8,
        CollideHorizontallyStop = false,
        avoidWater = false
      }
    }
  }
}
local bt_alert = {
  node = "BTNodeSelector",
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
              key = "alertTime",
              value = 0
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
                  fun = "findHavePlayerSurround"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonSetValue",
                subparam = {
                  valueType = AIFunctionDefsGetDefByKey("valueType").value,
                  key = "alertTime",
                  value = 3
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                subparam = {animID = 100882, duration = 1}
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_simpleFun",
                subparam = {fun = "mobResetAI"}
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
      waittimemax = 4,
      needSearchPlayer = false
    }
  }
}
local bt_search = {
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
          curValue = "alertTime"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_simpleFun",
        subparam = {
          fun = "numberMinus",
          minuend = "alertTime",
          minus = 1
        }
      }
    },
    {
      node = "BTNodeSimpleParallel",
      param = {loop = true},
      children = {
        bt_action_idle_lookAround,
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_simpleFun",
                subparam = {
                  fun = "findPlayerByMobViewRay",
                  player = "bbKeyBeHurtTargetObjId"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_simpleFun",
                subparam = {fun = "mobResetAI"}
              }
            }
          }
        }
      }
    }
  }
}
local bt_lazy = {
  node = "BTNodeSimpleParallel",
  param = {loop = true},
  children = {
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
                fun = "patrolMobSleep"
              }
            }
          },
          {
            node = "BTNodeTaskLua",
            param = {
              script = "BTTask_commonPlayAction",
              subparam = {animID = 100103, duration = 20}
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
    },
    bt_alert
  }
}
local bt_partol = {
  node = "BTNodeSequence",
  param = {
    tip = "bt_action_idle_stroll"
  },
  children = {
    {
      node = "BTNodeSimpleParallel",
      param = {loop = true},
      children = {
        bt_action_idle_stroll,
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_simpleFun",
                subparam = {
                  fun = "findPlayerByMobViewRay",
                  player = "bbKeyBeHurtTargetObjId"
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_simpleFun",
                subparam = {fun = "mobResetAI"}
              }
            }
          }
        }
      }
    }
  }
}
local bt_slack = {
  node = "BTNodeRandom",
  param = {
    weight = {85, 15}
  },
  children = {bt_partol, bt_lazy}
}
local bt_judgeWorkPos = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "isPosOutRange",
          extraValue = {comparePos = "bb_workPos", range = 16}
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_taskExplore",
        subparam = {
          explorePos = "bb_workPos",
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
local bt_walkAround = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "isUsableCenterPos",
          centerPos = "bb_workPos",
          reversal = true
        }
      }
    },
    {
      node = "BTNodeSequence",
      param = {
        tip = "bt_action_walkAround"
      },
      children = {
        {
          node = "BTNodeSimpleParallel",
          param = {loop = true},
          children = {
            {
              node = "BTNodeSequence",
              param = {
                tip = "bt_action_idle_stroll"
              },
              children = {
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_simpleFun",
                    subparam = {
                      fun = "findRangePosInWater",
                      range = 8,
                      bb_stollpos = "stollPos"
                    }
                  }
                },
                {
                  node = "BTNTaskMoveTo",
                  param = {
                    bbkey_targetpos = "stollPos",
                    minDistance = 1,
                    speed = 1.5,
                    CollideHorizontallyStop = false,
                    avoidWater = false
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
                    script = "BTTask_commonFindTargetPos",
                    subparam = {
                      range = 5,
                      targetType = 3,
                      bbKeyTargetObjId = "bbKeyBeHurtTargetObjId"
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_simpleFun",
                    subparam = {fun = "mobResetAI"}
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
local bt_main = {
  node = "BTNodeSelector",
  children = {
    bt_fire,
    bt_walkAround,
    bt_judgeWorkPos,
    bt_search,
    bt_slack
  }
}
return bt_main
