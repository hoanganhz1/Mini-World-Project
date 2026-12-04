local function print(...)
  cclog("SmallYakAi__", ...)
end

local ll_BTTask_getRandStollPos = {
  run = function()
    local obj = controller.target.get()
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
local ll_BTTask_IsHurt = {
  run = function()
    local obj = controller.target.get()
    local objId = controller.bb.get("bbKeyBeHurtTargetObjId").actor
    if 0 < objId and AIFunctionMgr:getActorByObjId(obj, objId) and (not controller.luabb.runTimes or 0 >= controller.luabb.runTimes) then
      controller.luabb.runTimes = 2 + math.random(3)
      return controller.success()
    end
    if controller.luabb.runTimes and 0 < controller.luabb.runTimes then
      return controller.success()
    end
    return controller.fail()
  end
}
local ll_BTTask_SubRuntimes = {
  run = function()
    if controller.luabb.runTimes and controller.luabb.runTimes > 0 then
      controller.luabb.runTimes = controller.luabb.runTimes - 1
      if controller.luabb.runTimes == 0 then
        controller.bb.set("bbKeyBeHurtTargetObjId", {actor = 0})
      end
    end
    return controller.success()
  end
}
local ll_BTTask_GetNearBlockPos = {
  run = function()
    local obj = controller.target.get()
    local blockId = controller.subparam.blockId or 1000
    local range = controller.subparam.range or 10
    local isOk, x, y, z = AIFunctionMgr:GetNearestBlockPos(obj, blockId, range, 0, 0, 0)
    if isOk then
      controller.bb.set("findBlockPos", {
        x = x,
        y = y,
        z = z
      })
      return controller.success()
    else
      return controller.fail()
    end
  end
}
local ll_BTTask_Random = {
  run = function()
    local isOK = controller.subparam.rate * 1000 > math.random(1000)
    if isOK then
      return controller.success()
    else
      return controller.fail()
    end
  end
}
local ll_BTTask_Timer = {
  run = function()
    local tickName = controller.subparam.timerName
    local totalTime = controller.subparam.time
    local isFirstExe = controller.subparam.isFirstExe
    controller.luabb.times = controller.luabb.times and controller.luabb.times or {}
    controller.luabb.times[tickName] = controller.luabb.times[tickName] and controller.luabb.times[tickName] + 1 or 0
    if totalTime == controller.luabb.times[tickName] or isFirstExe and controller.luabb.times[tickName] == 0 then
      if controller.luabb.times[tickName] == totalTime then
        controller.luabb.times[tickName] = 0
      end
      return controller.success()
    else
      return controller.fail()
    end
  end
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
        script = "__USE_LOCAL_TABLE_",
        __USE_LOCAL_TABLE_ = ll_BTTask_getRandStollPos,
        subparam = {}
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "stollPos",
        minDistance = 1,
        speed = 0.8,
        CollideHorizontallyStop = false
      }
    }
  }
}
local bt_action_random = {
  node = "BTNodeRandom",
  children = {
    bt_action_idle_stroll,
    {
      node = "BTNodeWait",
      param = {wait = -1004}
    }
  }
}
local bt_action_RunAndPlayAnim = {
  node = "BTNodeSimpleParallel",
  children = {
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "stollPos",
        minDistance = 1,
        speed = 2,
        CollideHorizontallyStop = false
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        desc = "\233\128\154\231\148\168\230\146\173\230\148\190\229\138\168\228\189\156\229\143\182\229\173\144\239\188\140\230\137\128\230\156\137\231\154\132\230\146\173\230\148\190\229\138\168\228\189\156\233\131\189\229\143\175\231\148\168\230\173\164\229\143\182\229\173\144\229\174\158\231\142\176",
        subparam = {}
      }
    }
  }
}
local bt_action_run = {
  node = "BTNodeSequence",
  param = {
    tip = "bt_action_idle_stroll"
  },
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "__USE_LOCAL_TABLE_",
        __USE_LOCAL_TABLE_ = ll_BTTask_getRandStollPos,
        subparam = {}
      }
    },
    bt_action_RunAndPlayAnim
  }
}
local bt_Attacked = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "__USE_LOCAL_TABLE_",
        __USE_LOCAL_TABLE_ = ll_BTTask_IsHurt,
        subparam = {}
      }
    },
    bt_action_run,
    {
      node = "BTNodeTaskLua",
      param = {
        script = "__USE_LOCAL_TABLE_",
        __USE_LOCAL_TABLE_ = ll_BTTask_SubRuntimes,
        subparam = {}
      }
    }
  }
}
local bt_eatFeed = {
  node = "BTNTaskEatFeedBlock",
  param = {blockID = 1753, max_eat_ticks = 50}
}
local bt_graze = {
  node = "BTNodeSequence",
  param = {},
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "__USE_LOCAL_TABLE_",
        __USE_LOCAL_TABLE_ = ll_BTTask_Timer,
        subparam = {
          timerName = "graze",
          time = 100,
          isFirstExe = true
        }
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "__USE_LOCAL_TABLE_",
        __USE_LOCAL_TABLE_ = ll_BTTask_Random,
        tip = "ll_BTTask_Random",
        subparam = {rate = 0.5}
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "__USE_LOCAL_TABLE_",
        __USE_LOCAL_TABLE_ = ll_BTTask_GetNearBlockPos,
        tip = "ll_BTTask_GetNearBlockPos",
        subparam = {blockId = 763, range = 10}
      }
    },
    {
      node = "BTNTaskMoveTo",
      param = {
        bbkey_targetpos = "findBlockPos",
        minDistance = 3,
        speed = 1,
        CollideHorizontallyStop = false
      }
    },
    {
      node = "BTNodeTaskLua",
      param = {
        script = "BTTask_commonPlayAction",
        subparam = {animID = 100114, duration = 5}
      }
    }
  }
}
local ll_BTTask_getHaveFoodPlayer = {
  run = function()
    local obj = controller.target.get()
    local range = controller.subparam.rangeMax or 3
    local itemID = controller.subparam.itemID or 0
    local uin = AIFunctionMgr:FindPlayerHandleSomeItem(obj, itemID, range)
    controller.bb.set("xiying_target", {actor = uin})
    if uin == 0 then
      return controller.fail()
    else
      return controller.success()
    end
  end
}
local bt_xiying = {
  node = "BTNodeSequence",
  children = {
    {
      node = "BTNodeTaskLua",
      param = {
        script = "__USE_LOCAL_TABLE_",
        __USE_LOCAL_TABLE_ = ll_BTTask_getHaveFoodPlayer,
        subparam = {rangeMax = 5, itemID = 11534}
      }
    },
    {
      node = "BTNTaskFollow",
      param = {
        bbkey_followobj = "xiying_target",
        speed = 1.3,
        minDistance = 2
      }
    }
  }
}
local bt_main = {
  node = "BTNodePriority",
  children = {
    bt_Attacked,
    {
      node = "BTNodeSelector",
      children = {
        bt_eatFeed,
        bt_xiying,
        bt_graze,
        bt_action_random
      }
    }
  }
}
return bt_main
