local config = {
  states = {
    cpp = {
      {"Idle", "IdleState"},
      {"Walk", "WalkState"},
      {"Fly", "FlyState"},
      {"Swim", "SwimState"},
      {
        "ItemSkillUse",
        "ChargeItemSkillState"
      },
      {"Shoot", "ShootState"},
      {
        "PassBall",
        "PassBallState"
      },
      {
        "Tackle",
        "TackleState"
      },
      {
        "ActionIdle",
        "ActionIdleState"
      },
      {"Dig", "DigState"},
      {
        "RangeDig",
        "RangeDigState"
      },
      {
        "ChargeDig",
        "ChargeDigState"
      },
      {
        "ChargeAttack",
        "ChargeAttackState"
      },
      {"Eat", "EatState"},
      {"Use", "UseState"},
      {
        "Jetpack",
        "JetpackState"
      },
      {
        "GravityGunUse",
        "GravityGunUseState"
      },
      {
        "GravityGunCharge",
        "GravityGunChargeState"
      },
      {
        "BlockShot",
        "BlockShotState"
      },
      {
        "Obstruct",
        "ObstructState"
      },
      {"Grab", "GrabState"},
      {
        "DribbleRunBasketBall",
        "DribbleRunBasketBallState"
      },
      {
        "PassBasketBall",
        "PassBasketBallState"
      },
      {
        "ShootBasketBall",
        "ShootBasketBallState"
      },
      {
        "Recover",
        "RecoverState"
      },
      {
        "Exploit",
        "ExploitState"
      },
      {
        "FarmOpen",
        "FarmOpenState"
      },
      {"Music", "MusicState"},
      {
        "Basketball",
        "BasketballState"
      },
      {
        "Football",
        "FootballState"
      },
      {"Sleep", "SleepState"},
      {"Sit", "SitState"},
      {
        "UGCEditor",
        "UGCEditorState"
      },
      {
        "ShieldDefence",
        "ShieldDefenceState"
      },
      {
        "ChargeToFishing",
        "ChargeToFishingState"
      },
      {
        "Fishing",
        "FishingState"
      },
      {
        "ActionBodyIdle",
        "ActionIdleBodyState"
      },
      {
        "PushSnowBall",
        "PushSnowBallState"
      },
      {
        "PushSnowBallShoot",
        "PushSnowBallShootState"
      },
      {
        "ComboAttack",
        "ComboAttackState"
      },
      {
        "UseEmitterMove",
        "UseEmitterMoveState"
      },
      {
        "UseEmitter",
        "UseEmitterState"
      }
    },
    lua = {
      {
        "GunUse",
        "sandboxengine/sandboxengine/sandboxplay/playerstate/GunUseState.lua"
      }
    }
  },
  fsm = {
    move = {
      {
        "Idle",
        "Walk",
        "Fly",
        "Jetpack",
        "Swim",
        "UseEmitterMove"
      },
      {
        "Walk",
        "Idle",
        "Fly",
        "Jetpack",
        "Swim",
        "UseEmitterMove"
      },
      {
        "Fly",
        "Idle",
        "UseEmitterMove"
      },
      {
        "Jetpack",
        "Idle",
        "Walk",
        "Swim",
        "Fly",
        "UseEmitterMove"
      },
      {
        "Swim",
        "Idle",
        "Fly",
        "UseEmitterMove"
      },
      {
        "UseEmitterMove",
        "Idle"
      }
    },
    action = {
      {
        "ActionIdle",
        "ChargeAttack",
        "Dig",
        "RangeDig",
        "ChargeDig",
        "Eat",
        "Use",
        "GunUse",
        "ItemSkillUse",
        "Shoot",
        "PassBall",
        "Tackle",
        "GravityGunUse",
        "GravityGunCharge",
        "BlockShot",
        "Obstruct",
        "Grab",
        "DribbleRunBasketBall",
        "PassBasketBall",
        "ShootBasketBall",
        "Recover",
        "Exploit",
        "FarmOpen",
        "Music",
        "Basketball",
        "Football",
        "Sleep",
        "ShieldDefence",
        "ChargeToFishing",
        "UGCEditor",
        "PushSnowBall",
        "ComboAttack",
        "UseEmitter"
      },
      {"Dig", "ActionIdle"},
      {"RangeDig", "ActionIdle"},
      {"ChargeDig", "ActionIdle"},
      {"GunUse", "ActionIdle"},
      {
        "ChargeAttack",
        "ActionIdle"
      },
      {"Eat", "ActionIdle"},
      {"Use", "ActionIdle"},
      {
        "ItemSkillUse",
        "ActionIdle"
      },
      {"Sleep", "ActionIdle"},
      {
        "GravityGunUse",
        "ActionIdle"
      },
      {
        "GravityGunCharge",
        "ActionIdle"
      },
      {"Recover", "ActionIdle"},
      {"Exploit", "ActionIdle"},
      {"FarmOpen", "ActionIdle"},
      {"Music", "ActionIdle"},
      {
        "ShieldDefence",
        "ActionIdle"
      },
      {
        "UGCEditor",
        "ActionIdle",
        "Dig",
        "Eat",
        "Use",
        "Exploit",
        "GunUse",
        "Shoot",
        "ItemSkillUse",
        "ChargeAttack",
        "ChargeDig",
        "RangeDig",
        "Music"
      },
      {
        "ChargeToFishing",
        "ActionIdle",
        "Fishing"
      },
      {"Fishing", "ActionIdle"},
      {
        "Basketball",
        "ActionIdle",
        "Football",
        "PassBasketBall",
        "ShootBasketBall",
        "DribbleRunBasketBall",
        "Grab",
        "Obstruct",
        "BlockShot",
        "PushSnowBall"
      },
      {
        "PassBasketBall",
        "Basketball"
      },
      {
        "ShootBasketBall",
        "Basketball"
      },
      {
        "DribbleRunBasketBall",
        "Basketball"
      },
      {"Grab", "Basketball"},
      {"Obstruct", "Basketball"},
      {"BlockShot", "Basketball"},
      {
        "Football",
        "ActionIdle",
        "Basketball",
        "Shoot",
        "Tackle",
        "PassBall",
        "PushSnowBall"
      },
      {"Shoot", "Football"},
      {"Tackle", "Football"},
      {"PassBall", "Football"},
      {
        "PushSnowBall",
        "ActionIdle",
        "PushSnowBallShoot",
        "Basketball",
        "Football"
      },
      {
        "PushSnowBallShoot",
        "PushSnowBall"
      },
      {
        "ComboAttack",
        "ActionIdle"
      },
      {"UseEmitter", "ActionIdle"}
    },
    actionBody = {
      {
        "ActionBodyIdle",
        "Sit"
      },
      {
        "Sit",
        "ActionBodyIdle"
      }
    }
  }
}

function F_Controller_Default_onInit(stateController)
  if config.states then
    for i, v in ipairs(config.states.cpp or {}) do
      local classname = v[2]
      print("@@@register addState ", classname)
      stateController:addState(classname)
    end
    for i, v in ipairs(config.states.lua or {}) do
      local stateid = v[1]
      local classname = v[2]
      print("@@@register addStateExByLua ", stateid, classname)
      stateController:addStateExByLua(stateid, classname)
    end
  end
  if config.fsm then
    for fsmname, fsmcfg in pairs(config.fsm) do
      stateController:addFSM(fsmname)
      for _, trans in ipairs(fsmcfg) do
        local stateid = trans[1]
        if stateid then
          for i = 2, #trans do
            print("@@@register addStateTransition ", stateid, "To" .. trans[i], trans[i])
            stateController:addStateTransition(stateid, "To" .. trans[i], trans[i])
          end
          print("@@@register registerStateToFSM ", stateid, fsmname)
          stateController:registerStateToFSM(stateid, fsmname)
        end
      end
    end
  end
end
