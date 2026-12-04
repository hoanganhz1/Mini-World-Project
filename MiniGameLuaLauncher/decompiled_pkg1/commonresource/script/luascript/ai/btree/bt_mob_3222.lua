local bt_lootPlayerEquip = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "playerIsDead",
          extraValue = "bbKeyBeHurtTargetObjId"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_simpleFun",
        subparam = {
          fun = "playerDropEquip",
          target = "bb_equip",
          player = "bbKeyBeHurtTargetObjId",
          targetType = "bb_equipType"
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_simpleFun",
        subparam = {
          fun = "findDropItemNear",
          target = "bb_equip",
          targetId = "bb_equipObjId",
          targetPos = "bb_equipdPos"
        }
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "bb_equipdPos",
        minDistance = 1,
        speed = 1,
        CollideHorizontallyStop = false
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_simpleFun",
        subparam = {
          fun = "mobEquipFromBackPack",
          dropItemId = "bb_equipObjId",
          targetType = "bb_equipType"
        }
      }
    }
  }
}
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
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeSuccess",
              children = {bt_lootPlayerEquip}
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
local bt_fire = {
  node = "BTNodeSelector",
  children = {bt_active_fire, bt_fire_battle_attack_enemy}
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
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        subparam = {animID = 100894, duration = 2.5}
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
                  fun = "calculatePlayerEquip",
                  player = "greeted_obj_id"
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
                  value = "greeted_obj_id"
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
                script = "BTTask_simpleFun",
                subparam = {
                  fun = "mobOpenContainer",
                  player = "greeted_obj_id"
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
local bt_main = {
  node = "BTNodeSelector",
  children = {bt_fire, bt_interact}
}
return bt_main
