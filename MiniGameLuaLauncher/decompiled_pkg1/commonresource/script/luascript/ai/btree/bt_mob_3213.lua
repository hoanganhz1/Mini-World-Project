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
local bt_fire = {
  node = "BTNodeSelector",
  children = {bt_active_fire, bt_fire_battle_attack_enemy}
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
local bt_free = {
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
              type = "isStandGuard"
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
                    script = "BTTask_simpleFun",
                    subparam = {
                      fun = "setStandGuardPos",
                      workPos = "bb_workPos",
                      standDir = "standDir"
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
                          fun = "findStandGuardPos"
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "setStandGuardPos",
                          workPos = "bb_workPos",
                          standDir = "standDir"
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
                            subparam = {
                              type = "isUsablePos",
                              bb_pos = "bb_workPos",
                              range = 6
                            }
                          }
                        },
                        {
                          node = "BTNodeFail",
                          children = {
                            {
                              node = "BTNodeTaskLua",
                              param = {
                                script = "BTTask_commonCompare",
                                subparam = {type = "clearPos"}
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
              node = "BTNTaskMoveTo",
              param = {
                bbkey_targetpos = "bb_workPos",
                speed = 1,
                minDistance = 0,
                avoidWater = true
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_turnBodyByDir",
                subparam = {standDir = "standDir"}
              }
            }
          }
        },
        {
          node = "BTNodeRandom",
          param = {
            defWeight = 120,
            weight = {80, 20}
          },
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
                      fun = "resetMobHeadDir"
                    }
                  }
                },
                {
                  node = "BTNodeTaskLua",
                  param = {
                    script = "BTTask_commonPlayAction",
                    subparam = {
                      animID = 200202,
                      soundName = "npc.sleep",
                      duration = 30,
                      effectID = 29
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
local bt_returnVillage = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_simpleFun",
        subparam = {
          type = "getGuardWorkPos",
          workPos = "bb_explorePos",
          standDir = "standDir"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "isUsablePos",
          bb_pos = "bb_explorePos",
          range = 8,
          reversal = true
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "isPosOutRange",
          extraValue = {
            comparePos = "bb_explorePos",
            range = 1
          }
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
        minDistance = 0,
        avoidWater = false
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_turnBodyByDir",
        subparam = {standDir = "standDir"}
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
        script = "BTTask_simpleFun",
        subparam = {
          fun = "setGuardObj",
          extraValue = "bb_followObj"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "isNeedFollowTrade"
        }
      }
    },
    {
      node = "BTNTaskFollow",
      param = {
        bbkey_followobj = "bb_followObj",
        speed = 1.3,
        minDistance = 2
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
          extraValue = "ActorDesertBusInessManGuard"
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
              extraValue = "ActorDesertBusInessManGuard",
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
                          extraValue = "ActorDesertBusInessManGuard",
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
                          extraValue = "ActorDesertBusInessManGuard"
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
                          extraValue = "ActorDesertBusInessManGuard"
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
                          type = "ActorDesertBusInessManGuard"
                        }
                      }
                    },
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "setAvoidStand",
                          extraValue = "ActorDesertBusInessManGuard",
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
                      extraValue = "ActorDesertBusInessManGuard"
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
                      type = "ActorDesertBusInessManGuard"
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
                      extraValue = "ActorDesertBusInessManGuard",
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
                      extraValue = "ActorDesertBusInessManGuard"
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
                  extraValue = "ActorDesertBusInessManGuard"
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
                          extraValue = "ActorDesertBusInessManGuard"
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
                          extraValue = "ActorDesertBusInessManGuard",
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
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "removeBed",
                          bedPos = "bb_sitAvoidPos",
                          extraValue = "ActorDesertBusInessManGuard"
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
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_simpleFun",
                        subparam = {
                          fun = "removeBed",
                          bedPos = "bb_tentPos",
                          extraValue = "ActorDesertBusInessManGuard"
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
                          extraValue = "ActorDesertBusInessManGuard",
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
                extraValue = "ActorDesertBusInessManGuard",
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
  children = {bt_avoidStand}
}
local bt_main = {
  node = "BTNodeSelector",
  children = {
    bt_fire,
    bt_avoidStandMain,
    bt_follow,
    bt_returnVillage,
    bt_free
  }
}
return bt_main
