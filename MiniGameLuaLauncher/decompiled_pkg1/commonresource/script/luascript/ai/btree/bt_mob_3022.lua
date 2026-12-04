local bt_escape = {
  node = "BTNodeCondition",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_checkBeHurt",
        subparam = {
          range = 10,
          bbkey_targetpos = "bbKeyEscapeTargetPos"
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
              extraValue = {ACTOR_ANIM_FLAG_FLEE, true},
              value = true
            }
          }
        },
        {
          node = "BTNodeSuccess",
          children = {
            node = "BTNodeTaskLua",
            param = {
              script = "BTTask_moveTo",
              subparam = {
                bbkey_targetpos = "bbKeyEscapeTargetPos",
                speed = 1.6,
                distance = 1,
                limit = 20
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
              extraValue = {ACTOR_ANIM_FLAG_FLEE, true},
              value = false
            }
          }
        }
      }
    }
  }
}
local bt_action_idle_stroll = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "__USE_LOCAL_TABLE_",
        __USE_LOCAL_TABLE_ = {
          run = function()
            local obj = controller.target.get("mob")
            local pos = {
              x = 0,
              y = 0,
              z = 0
            }
            pos.x, pos.y, pos.z = AIFunctionMgr:GetRandStrollPosBySelf(obj, pos.x, pos.y, pos.z, 8, 8)
            controller.bb.set("stollPos", pos)
            return controller.success()
          end
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_moveTo",
        subparam = {
          bbkey_targetpos = "stollPos",
          speed = 0.8,
          distance = 1,
          limit = 10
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
      actorwaittime = 1,
      waittimemin = 1,
      waittimemax = 4
    }
  }
}
local bt_action_idle_Leisure = {
  node = "BTNodeTaskLua",
  param = {
    script = "BTTask_commonPlayAction",
    subparam = {
      animID = 100162,
      soundName = "ent.3200.relax",
      duration = 5
    }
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
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_moveTo",
                subparam = {
                  bbkey_targetpos = "findChairPos",
                  speed = 1,
                  distance = 1,
                  limit = 20
                }
              }
            },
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
                  duration = 5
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
                subparam = {animID = 100103, duration = 5}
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
local bt_find_my_bed = {
  node = "BTNodeTaskLua",
  param = {
    script = "__USE_LOCAL_TABLE_",
    __USE_LOCAL_TABLE_ = {
      run = function()
        local selfActor = controller.target.get()
        if not selfActor then
          return controller.fail()
        end
        local selfTrader = tolua.cast(selfActor, "ActorTravelingTrader")
        if not selfTrader then
          return controller.fail()
        end
        local bedPos = selfTrader:getBedBindPos()
        controller.bb.set(controller.subparam.bb_bedpos, {
          x = bedPos.x,
          y = bedPos.y,
          z = bedPos.z
        })
        return controller.success()
      end
    },
    subparam = {bb_bedpos = "bedpos"}
  }
}
local bt_goto_my_bed = {
  node = "BTNodeTaskLua",
  param = {
    script = "BTTask_moveTo",
    subparam = {
      bbkey_targetpos = "bedpos",
      speed = 1,
      distance = 1,
      limit = 70,
      enforceWait = 30
    }
  }
}
local bt_check_bedinfo = {
  node = "BTNodeTaskLua",
  param = {
    script = "BTTask_travelingTraderCheckBed",
    subparam = {bb_bedpos = "bedpos"}
  }
}
local bt_goto_target_pos = {
  node = "BTNodeTaskLua",
  param = {
    script = "BTTask_moveTo",
    subparam = {
      bbkey_targetpos = "targetPos",
      speed = 1,
      distance = 1,
      limit = 70,
      enforceWait = 30
    }
  }
}
local bt_check_gohome_first = {
  node = "BTNodeTaskLua",
  param = {
    script = "__USE_LOCAL_TABLE_",
    __USE_LOCAL_TABLE_ = {
      run = function()
        local selfActor = controller.target.get()
        if not selfActor then
          return controller.fail()
        end
        local selfTrader = tolua.cast(selfActor, "ActorTravelingTrader")
        if not selfTrader then
          return controller.fail()
        end
        local pos = selfTrader:GetLastInHomePos()
        if pos.y < 0 then
          return controller.success()
        else
          return controller.fail()
        end
      end
    }
  }
}
local bt_enable_sync_pos = {
  node = "BTNodeTaskLua",
  param = {
    script = "__USE_LOCAL_TABLE_",
    __USE_LOCAL_TABLE_ = {
      run = function()
        local selfActor = controller.target.get()
        if not selfActor then
          return controller.fail()
        end
        local selfTrader = tolua.cast(selfActor, "ActorTravelingTrader")
        if not selfTrader then
          return controller.fail()
        end
        selfTrader:EnableSyncPosition()
        return controller.success()
      end
    }
  }
}
return {
  node = "BTNodeBranch",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonCompare",
        subparam = {
          type = "BBCompareValue",
          extraValue = {
            "bbkey_housingLv",
            0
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
            bt_check_gohome_first,
            {
              node = "BTNodeTaskLua",
              param = {
                script = "__USE_LOCAL_TABLE_",
                __USE_LOCAL_TABLE_ = {
                  run = function()
                    local selfActor = controller.target.get()
                    if not selfActor then
                      return controller.fail()
                    end
                    local selfTrader = tolua.cast(selfActor, "ActorTravelingTrader")
                    if not selfTrader then
                      return controller.fail()
                    end
                    local homePos = selfTrader:GetHomePos()
                    homePos.x, homePos.y, homePos.z = CoordDivBlock(homePos.x, homePos.y, homePos.z)
                    controller.bb.set(controller.subparam.bb_pos, {
                      x = homePos.x,
                      y = homePos.y,
                      z = homePos.z
                    })
                    return controller.success()
                  end
                },
                subparam = {bb_pos = "targetPos"}
              }
            },
            bt_goto_target_pos,
            bt_enable_sync_pos
          }
        },
        bt_escape,
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_travelingTraderLeave",
            subparam = {
              bbkey_inhome = "bbkey_inHome",
              leaveDistance = 40,
              maxWait = 30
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
                  bempty = true,
                  bbkey_targetpos = "bedpos"
                }
              }
            },
            bt_goto_my_bed,
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_sleepOnAndBindBedEx",
                subparam = {bb_bedpos = "bedpos"}
              }
            },
            {
              node = "BTNodeWait",
              param = {wait = 2}
            }
          }
        },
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
        {
          node = "BTNodeRandom",
          param = {
            defWeight = 100,
            weight = {
              50,
              20,
              10,
              20
            }
          },
          children = {
            bt_action_idle_stroll,
            bt_action_idle_lookAround,
            bt_action_idle_Leisure,
            bt_action_idle_sitWander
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
            bt_check_gohome_first,
            bt_find_my_bed,
            bt_goto_my_bed,
            {
              node = "BTNodeSuccess",
              children = {bt_check_bedinfo}
            },
            bt_enable_sync_pos
          }
        },
        bt_escape,
        {
          node = "BTNodeSequence",
          children = {
            {
              node = "BTNodeTaskLua",
              param = {
                script = "__USE_LOCAL_TABLE_",
                __USE_LOCAL_TABLE_ = {
                  run = function()
                    local selfActor = controller.target.get()
                    if not selfActor then
                      return controller.fail()
                    end
                    if AIFunctionMgr:isInTempest(selfActor) or WorldMgr and WorldMgr.isVoidNight and WorldMgr:isVoidNight() then
                      return controller.success()
                    else
                      return controller.fail()
                    end
                  end
                }
              }
            },
            {
              node = "BTNodeSuccess",
              children = {
                node = "BTNodeTaskLua",
                param = {
                  script = "BTTask_wakeup"
                }
              }
            },
            bt_find_my_bed,
            bt_goto_my_bed,
            bt_check_bedinfo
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
                  type = "BBCompareValue",
                  extraValue = {
                    "bbkey_inHome",
                    false
                  }
                }
              }
            },
            {
              node = "BTNodeSuccess",
              children = {
                node = "BTNodeTaskLua",
                param = {
                  script = "BTTask_wakeup"
                }
              }
            },
            bt_find_my_bed,
            bt_goto_my_bed,
            bt_check_bedinfo,
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_commonPlayAction",
                subparam = {
                  animID = 140003,
                  duration = 5,
                  isLoopAnim = true
                }
              }
            },
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_travelingTraderLeave",
                subparam = {
                  bbkey_inhome = "bbkey_inHome",
                  leaveDistance = 40,
                  maxWait = 30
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
                script = "__USE_LOCAL_TABLE_",
                __USE_LOCAL_TABLE_ = {
                  run = function()
                    local selfActor = controller.target.get()
                    if not selfActor or not WorldMgr then
                      return controller.fail()
                    end
                    local hour = WorldMgr:getHours()
                    if 19 <= hour or hour < 8 then
                      return controller.success()
                    else
                      return controller.fail()
                    end
                  end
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
                      judgeType = AIFunctionDefsGetDefByKey("judgeType").isSleeping,
                      compareType = AIFunctionDefsGetDefByKey("compareType").equal,
                      compareValue = 1
                    }
                  }
                },
                {
                  node = "BTNodeSequence",
                  children = {
                    bt_find_my_bed,
                    bt_goto_my_bed,
                    bt_check_bedinfo,
                    {
                      node = "BTNodeTaskLua",
                      param = {
                        script = "BTTask_sleepOnBed",
                        subparam = {bb_bedpos = "bedpos"}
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
              script = "BTTask_wakeup"
            }
          }
        },
        {
          node = "BTNodeTaskLua",
          param = {
            script = "BTTask_travelingTraderHunger",
            subparam = {cd = 5, prob = 20}
          }
        },
        {
          node = "BTNodeRandom",
          param = {
            defWeight = 100,
            weight = {
              50,
              20,
              10,
              20
            }
          },
          children = {
            bt_action_idle_stroll,
            bt_action_idle_lookAround,
            bt_action_idle_Leisure,
            bt_action_idle_sitWander
          }
        }
      }
    }
  }
}
