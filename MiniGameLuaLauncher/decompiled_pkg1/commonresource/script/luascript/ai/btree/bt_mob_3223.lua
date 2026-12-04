local bt_action_escape = {
  node = "BTNodeSelector",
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
            {
              node = "BTNodeTaskLua",
              param = {
                script = "BTTask_DesertVillgerEscape",
                subparam = {
                  range = 16,
                  escapeId = "bbKeyBeHurtTargetObjId",
                  targetPos = "bb_curToPos"
                }
              }
            },
            {
              node = "BTNTaskMoveTo",
              param = {
                bbkey_targetpos = "bb_curToPos",
                minDistance = 2,
                speed = 1.5,
                CollideHorizontallyStop = false
              }
            }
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
    }
  }
}
local bt_main = {
  node = "BTNodeSelector",
  children = {bt_action_escape}
}
return bt_main
