local TEST_TEST_TEST = false
return {
  send_debug_data = function()
    local weaponId, comboNum, targetObjId, distance
    if TEST_TEST_TEST then
      weaponId, comboNum, targetObjId, distance = controller.subparam.weaponId, controller.subparam.comboNum, CurMainPlayer:getObjId(), controller.subparam.distance
    else
      weaponId, comboNum, targetObjId, distance = btget_subparam(controller, {
        1,
        2,
        3,
        4
      })
    end
    local task = controller.task
    task.val.ugc_weaponId = weaponId or 0
    task.val.ugc_comboNum = comboNum or 1
    task.val.ugc_targetObjId = targetObjId or 0
    task.val.ugc_distance = distance or 0
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "itemtype",
        val = {
          itemid = weaponId or 0
        }
      }
      local data2 = {valtype = "val", val = comboNum}
      local data3 = {
        valtype = "actor",
        val = {
          actor = targetObjId or 0
        }
      }
      local data4 = {valtype = "val", val = distance}
      local send_data = {
        data1,
        data2,
        data3,
        data4
      }
      controller.sendValToDebug(send_data)
    end
  end,
  will = function()
    local selfActor = controller.target.get("mob")
    if not selfActor or not selfActor:alive() then
      return false
    end
    local task = controller.task
    local targetActor = AIFunctionMgr:getActorByObjId(selfActor, task.val.ugc_targetObjId)
    if not targetActor or not targetActor:alive() then
      return false
    end
    task.val.cache_targetActor = targetActor
    local toolDef = DefMgr:getToolDef(task.val.ugc_weaponId)
    if not toolDef then
      return false
    end
    task.val.cache_weaponDef = toolDef
    local attackDefStrArr = {}
    for i = 0, MAX_ATTACK_CONFIG - 1 do
      if toolDef.AtkComboSeq[i] then
        table.insert(attackDefStrArr, toolDef.AtkComboSeq[i])
      else
        break
      end
    end
    if next(attackDefStrArr) == nil then
      table.insert(attackDefStrArr, "General_NAtk_01")
    end
    task.val.cache_attackDefNum = 0
    task.val.cache_attackDefArr = {}
    for _, v in ipairs(attackDefStrArr) do
      local luaTable = BTService:getAttackDef(v)
      if luaTable then
        task.val.cache_attackDefNum = task.val.cache_attackDefNum + 1
        table.insert(task.val.cache_attackDefArr, luaTable)
      end
    end
    if task.val.cache_attackDefNum == 0 then
      return false
    end
    task.val.cache_comboNum = math.clamp(task.val.ugc_comboNum, 1, task.val.cache_attackDefNum)
    local dis_min = selfActor:getLocoMotion().m_BoundSize + targetActor:getLocoMotion().m_BoundSize + BLOCK_SIZE * 0.2
    local attack_dis = task.val.ugc_distance * BLOCK_SIZE
    if dis_min > attack_dis then
      attack_dis = dis_min
    end
    task.val.cache_attackDis = attack_dis
    local t_pos = targetActor:getPosition()
    if Pos3SquareDistToPos3(selfActor:getPosition(), t_pos) > math.pow(attack_dis, 2) then
      task.val.cache_targetPos = {
        x = t_pos.x,
        y = t_pos.y,
        z = t_pos.z
      }
      return selfActor:getNavigator():canMoveTo(t_pos.x, t_pos.y, t_pos.z, btget_path_range())
    else
      task.val.cache_targetPos = nil
      return true
    end
  end,
  onbeg = function()
    local selfActor = controller.target.get("mob")
    local task = controller.task
    local targetActor = task.val.cache_targetActor
    local weaponId = task.val.ugc_weaponId
    if GetGameInfo():GetRoomHostType() ~= ROOM_SERVER_RENT then
      task.val.cache_eventHandler = SubscribeGameEvent(nil, "Animation_FrameKey", function(context)
        if not (selfActor and selfActor:alive() and targetActor) or not targetActor:alive() then
          return
        end
        if not task.val.cache_attackDefArr or not task.val.cache_comboIndex then
          return
        end
        local defArr = task.val.cache_attackDefArr
        local curDefIdx = task.val.cache_comboIndex + 1
        local param = context:GetParamData()
        local defName = StringSplit(param.eventName, "__")
        if param.objId == selfActor:getObjId() and defArr and defArr[curDefIdx] and defArr[curDefIdx].property.actid_3rd == param.seqId and defName and defName[1] == defArr[curDefIdx].property.name then
          local atkComboData = defArr[curDefIdx].property
          for _, v in ipairs(atkComboData.eventlist) do
            if v.event_name == param.eventName then
              for _, vv in ipairs(v.execution) do
                if vv == "atk_sound_play" then
                  if atkComboData.soundlist[vv] then
                    ActorComponentCallModule(selfActor, "SoundComponent", "playSound", atkComboData.soundlist[vv].filename, 1, 1)
                  end
                elseif vv == "atk_effect_play" then
                  if atkComboData.effectlist[vv] then
                    local playEffName, playEffName_dft
                    for _, eff in ipairs(atkComboData.effectlist[vv]) do
                      if eff.toolid == weaponId then
                        playEffName = eff.filename
                        break
                      elseif eff.toolid == 0 then
                        playEffName_dft = eff.filename
                      end
                    end
                    playEffName = playEffName or playEffName_dft
                    if playEffName then
                      if task.val.cache_effect then
                        ActorComponentCallModule(selfActor, "EffectComponent", "stopBodyEffect", task.val.cache_effect)
                      end
                      ActorComponentCallModule(selfActor, "EffectComponent", "playBodyEffect", playEffName)
                      task.val.cache_effect = playEffName
                    end
                  end
                elseif vv == "atk_decide_do" then
                  local atkEnemyVertor = AIFunctionMgr:CollectAttackableActors(selfActor, atkComboData.name, false)
                  for i = 0, atkEnemyVertor:size() - 1 do
                    AIFunctionMgr:attackActor(selfActor, atkEnemyVertor[i], atkComboData.name)
                  end
                elseif vv == "atk_decide_end" then
                  task.val.cache_eventAtk = true
                  local atkEnemyVertor = AIFunctionMgr:CollectAttackableActors(selfActor, atkComboData.name, false)
                  for i = 0, atkEnemyVertor:size() - 1 do
                    AIFunctionMgr:attackActor(selfActor, atkEnemyVertor[i], atkComboData.name)
                  end
                end
              end
              break
            end
          end
        end
      end)
    end
    if AIFunctionMgr:getBagItemCount(selfActor, weaponId, false) <= 0 then
      AIFunctionMgr:addItemToBags(selfActor, weaponId, 1)
    end
    AIFunctionMgr:equipWeapon(selfActor, weaponId, 1)
    if task.val.cache_targetPos then
      local t_pos = task.val.cache_targetPos
      selfActor:getNavigator():tryMoveTo(t_pos.x, t_pos.y, t_pos.z, 1.3, btget_path_range())
      selfActor:keepLookAt(targetActor, 10, 10)
    end
    if AccountManager and AccountManager:getMultiPlayer() ~= 0 then
      selfActor:getBody():SetModelAnimPlayerCullingMode(0)
    end
  end,
  run = function()
    local selfActor = controller.target.get("mob")
    local task = controller.task
    local targetActor = task.val.cache_targetActor
    local attack_dis = task.val.cache_attackDis
    if task.val.cache_targetPos then
      local checkTag = Pos3SquareDistToPos3(selfActor:getPosition(), task.val.cache_targetPos) <= math.pow(attack_dis, 2) or selfActor:getNavigator():noPath()
      if not checkTag then
        local now_task = controller.wait_until(function()
          return Pos3SquareDistToPos3(selfActor:getPosition(), task.val.cache_targetPos) <= math.pow(attack_dis, 2) or selfActor:getNavigator():noPath()
        end)
        if now_task and task ~= now_task then
          task = now_task
          controller = now_task.controller
        end
        selfActor:getNavigator():clearPathEntity()
      end
    end
    if GetGameInfo():GetRoomHostType() == ROOM_SERVER_RENT then
      if selfActor:alive() and targetActor:alive() then
        if not selfActor:isAttacking() then
          selfActor:attackActor(targetActor)
        end
        controller.wait(0.5)
      end
      return controller.success()
    end
    while selfActor:alive() and targetActor:alive() do
      local comboIdx = task.val.cache_comboIndex or -1
      comboIdx = (comboIdx + 1) % task.val.cache_comboNum
      task.val.cache_comboIndex = comboIdx
      local attackDef = task.val.cache_attackDefArr[comboIdx + 1]
      if type(attackDef) ~= "table" then
        return controller.fail()
      end
      local playSeqId = attackDef.property.actid_3rd
      local selfBody = selfActor:getBody()
      if not selfBody:hasAnimSeq(playSeqId) then
        MiniLog("[lyx] [UGCTask_AttackMeleeCombo] mobID:", selfActor:getMonsterDef().ID, ", not has aniSeqId:", playSeqId)
        return controller.fail()
      end
      selfBody:clearAnimFrameEvent(selfActor:getObjId())
      for _, v in ipairs(attackDef.property.eventlist) do
        selfBody:addAnimFrameEvent(playSeqId, v.event_frame, v.event_name, selfActor:getObjId())
      end
      selfBody:resetAnim(playSeqId)
      local toolDef_speedVal = task.val.cache_weaponDef.AtkSpeed or 1
      toolDef_speedVal = 0 < toolDef_speedVal and toolDef_speedVal or 1
      local atkData_speedVal = attackDef.property.atk_speed or 1
      atkData_speedVal = 0 < atkData_speedVal and atkData_speedVal or 1
      task.val.cache_eventAtk = false
      selfBody:playAnimCheck(playSeqId, attackDef.property.act_loopmode, toolDef_speedVal * atkData_speedVal, attackDef.property.act_level)
      local now_task = controller.wait_until(function()
        local playing = selfBody:hasAnimPlayingById(playSeqId)
        local playEnd = selfBody:hasAnimPlayEnd(playSeqId)
        local playOK = not playing or playing and playEnd
        return playOK and task.val.cache_eventAtk
      end)
      if now_task and task ~= now_task then
        task = now_task
        controller = now_task.controller
      end
      if comboIdx + 1 >= task.val.cache_comboNum then
        break
      end
      if Pos3SquareDistToPos3(selfActor:getPosition(), targetActor:getPosition()) > math.pow(attack_dis, 2) then
        local t_pos = targetActor:getPosition()
        if selfActor:getNavigator():tryMoveTo(t_pos.x, t_pos.y, t_pos.z, 1, btget_path_range()) then
          task.val.cache_targetPos = {
            x = t_pos.x,
            y = t_pos.y,
            z = t_pos.z
          }
        else
          return controller.fail()
        end
      end
    end
    return controller.success()
  end,
  onwait = function()
    local selfActor = controller.target.get("mob")
    local task = controller.task
    local targetActor = task.val.cache_targetActor
    if not targetActor or not targetActor:alive() then
      return false
    end
    selfActor:keepLookAt(targetActor, 10, 10)
    if task.val.cache_targetPos then
      local t_pos = task.val.cache_targetPos
      if Pos3SquareDistToPos3(targetActor:getPosition(), t_pos) > math.pow(BLOCK_SIZE, 2) then
        t_pos = targetActor:getPosition()
        if selfActor:getNavigator():tryMoveTo(t_pos.x, t_pos.y, t_pos.z, 1, btget_path_range()) then
          task.val.cache_targetPos = {
            x = t_pos.x,
            y = t_pos.y,
            z = t_pos.z
          }
          return true
        else
          return false
        end
      end
    end
    return true
  end,
  onend = function()
    local selfActor = controller.target.get("mob")
    selfActor:getNavigator():clearPathEntity()
    selfActor:stopLookAt()
    selfActor:getBody():clearPendingAnimEvents()
    local task = controller.task
    if task.val.cache_attackDefArr and task.val.cache_comboIndex then
      local defArr = task.val.cache_attackDefArr
      local curDefIdx = task.val.cache_comboIndex + 1
      if defArr[curDefIdx] then
        selfActor:getBody():stopAnimBySeqId(defArr[curDefIdx].property.actid_3rd)
      end
    end
    task.val.cache_weaponDef = nil
    task.val.cache_comboNum = nil
    task.val.cache_targetActor = nil
    task.val.cache_attackDis = nil
    task.val.cache_targetPos = nil
    task.val.cache_attackDefNum = nil
    task.val.cache_attackDefArr = nil
    task.val.cache_comboIndex = nil
    task.val.cache_eventAtk = false
    if task.val.cache_effect then
      ActorComponentCallModule(selfActor, "EffectComponent", "stopBodyEffect", task.val.cache_effect)
      task.val.cache_effect = nil
    end
    if task.val.cache_eventHandler then
      UnsubscribeGameEvent(nil, "Animation_FrameKey", task.val.cache_eventHandler)
      task.val.cache_eventHandler = nil
    end
  end,
  release = function()
    if controller and controller.task and controller.task.val and controller.task.val.cache_eventHandler then
      UnsubscribeGameEvent(nil, "Animation_FrameKey", controller.task.val.cache_eventHandler)
      controller.task.val.cache_eventHandler = nil
    end
  end
}
