local TEST_TEST_TEST = false
return {
  send_debug_data = function()
    local seqId
    if TEST_TEST_TEST then
      seqId = 600130
    else
      seqId = btget_subparam(controller, {1})
    end
    controller.taskparam.ugc_seqId = seqId
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "val", val = seqId}
      local send_data = {data1}
      controller.sendValToDebug(send_data)
    end
  end,
  will = function()
    local selfActor = controller.target.get()
    if not selfActor or not selfActor:alive() then
      return false
    end
    local selfBody = selfActor:getBody()
    if not selfBody:hasAnimSeq(controller.taskparam.ugc_seqId) then
      MiniLog("[lyx] [UGCTask_PlayAnimationBySeqId] can not find animation SeqId:", controller.taskparam.ugc_seqId)
      return false
    end
    return true
  end,
  onbeg = function()
  end,
  run = function()
    local selfActor = controller.target.get()
    local selfBody = selfActor:getBody()
    selfBody:setFreeAnimLayer(true)
    local playSeqId = controller.taskparam.ugc_seqId
    if selfBody:playAnimCheck(playSeqId) then
      controller.wait_until(function()
        local playing = selfBody:hasAnimPlayingById(playSeqId)
        local playEnd = selfBody:hasAnimPlayEnd(playSeqId)
        local playOK = not playing or playing and playEnd
        return playOK
      end)
      return controller.success()
    else
      return controller.fail()
    end
  end,
  onend = function()
    local selfActor = controller.target.get()
    local selfBody = selfActor:getBody()
    selfBody:setFreeAnimLayer(false)
  end
}
